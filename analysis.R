library(tidyverse)

nationalData <- read_csv("data/national_clean.csv")
stateData <- read_csv("data/snap_clean.csv")
intervention <- as.Date("2023-03-01")


nationalForModel <- nationalData |>
  arrange(date) |>
  mutate(
    time = row_number(),
    post = if_else(date >= intervention, 1, 0),
    timeOfPost = cumsum(post)
  )

nationalForModel |>
  filter(date >= as.Date("2022-12-01"), date <= as.Date("2023-06-01")) |>
  select(date, time, post, timeOfPost, cost_person)

itsa <- lm(cost_person ~ time + post + timeOfPost, data = nationalForModel)
summary(itsa)


stateData |>
  filter(state %in% c("Texas", "Idaho", "Florida", "California", "New York", "Montana")) |>
  ggplot(aes(date, cost_person)) +
  geom_line() +
  facet_wrap(~ state, scales = "free_y") +
  geom_vline(xintercept = intervention, linetype = "dashed", colour = "red")


findBreak <- function(oneState) {
  oneState <- arrange(oneState, date) |> mutate(t = row_number())
  candidates <- 7:(nrow(oneState) - 6)
  rssAll <- map_dbl(candidates, \(k) {
    tryThis <- mutate(oneState,
                      post = as.integer(t >= k),
                      timeOfPost = pmax(0, t - k + 1))
    sum(resid(lm(cost_person ~ t + post + timeOfPost, data = tryThis))^2)
  })
  tibble(
    breakEst = oneState$date[candidates[which.min(rssAll)]],
    rssBest = min(rssAll),
    rssFlat = sum(resid(lm(cost_person ~ t, data = oneState))^2)
  )
}

tfpCheck <- stateData |>
  filter(date < as.Date("2023-01-01")) |>
  nest(data = -state) |>
  mutate(fit = map(data, findBreak)) |>
  select(state, fit) |>
  unnest(fit) |>
  mutate(gain = 1 - rssBest / rssFlat) |>
  arrange(breakEst)

print(tfpCheck, n = 60)

stateBreaks <- stateData |>
  nest(data = -state) |>
  mutate(fit = map(data, findBreak)) |>
  select(state, fit) |>
  unnest(fit) |>
  mutate(gain = 1 - rssBest / rssFlat) |>
  arrange(breakEst)

print(stateBreaks, n = 60)


clearOnes <- c("Wisconsin", "California", "Montana", "Missouri")
noisyOnes <- c("North Dakota", "Wyoming", "Arkansas", "Guam")
borderOnes <- c("Florida", "Georgia", "Nebraska", "Kentucky", "Indiana", "Nevada")

checkBreak <- function(pickStates) {
  stateData |>
    filter(state %in% pickStates) |>
    left_join(stateBreaks, by = "state") |>
    ggplot(aes(date, cost_person)) +
    geom_line() +
    geom_vline(aes(xintercept = breakEst), colour = "red", linetype = "dashed") +
    facet_wrap(~ state, scales = "free_y")
}

checkBreak(c(clearOnes, noisyOnes))
checkBreak(borderOnes)


stateBreaks <- stateBreaks |>
  mutate(
    exitType = case_when(
      gain < 0.35 ~ "unclear",
      breakEst <= as.Date("2022-12-01") ~ "leftEarly",
      TRUE ~ "waitedForFederal"
    )
  )

count(stateBreaks, exitType)
print(filter(stateBreaks, exitType == "leftEarly"), n = 30)


poolStates <- function(pickType, useCost = TRUE) {
  out <- stateData |>
    semi_join(filter(stateBreaks, exitType == pickType), by = "state") |>
    summarise(persons = sum(persons), cost = sum(cost), .by = date) |>
    arrange(date) |>
    mutate(
      cost_person = cost / persons,
      time = row_number(),
      post = if_else(date >= intervention, 1, 0),
      timeOfPost = cumsum(post)
    )
  out
}

earlyGroup <- poolStates("leftEarly")
federalGroup <- poolStates("waitedForFederal")

summary(lm(cost_person ~ time + post + timeOfPost, data = federalGroup))
summary(lm(cost_person ~ time + post + timeOfPost, data = earlyGroup))


ggplot(federalGroup, aes(date, persons)) +
  geom_line() +
  geom_vline(xintercept = intervention, linetype = "dashed", colour = "red") +
  labs(x = NULL, y = "SNAP participants")

summary(lm(persons ~ time + post + timeOfPost, data = federalGroup))
summary(lm(persons ~ time + post + timeOfPost, data = earlyGroup))

stateData |>
  filter(date >= as.Date("2025-01-01")) |>
  summarise(persons = sum(persons), .by = date) |>
  print(n = 20)

federalShort <- federalGroup |> filter(date <= as.Date("2025-01-01"))
summary(lm(persons ~ time + post + timeOfPost, data = federalShort))

federalCostShort <- federalGroup |> filter(date <= as.Date("2025-09-01"))
summary(lm(cost_person ~ time + post + timeOfPost, data = federalCostShort))

write_csv(federalGroup, "data/federal_group.csv")
write_csv(earlyGroup, "data/early_group.csv")
write_csv(stateBreaks, "data/state_breaks.csv")