library(tidyverse)
library(readxl)


# Define a function that parses the files:
# headers, dates, and state names are mixed up in the first column;
#--> month rows are matched by regex; state names (separate columns) are carried
#down with fill();
read_region <- function(file, sheet) {
  raw <- read_excel(file, sheet = sheet, skip = 3, col_names = FALSE)
  
  raw |>
    set_names(c("label", "households", "persons", "cost", "cost_households", 
                "cost_person")) |>
    mutate(
      is_month = str_detect(label, "^[A-Z][a-z]{2} \\d{4}$"),
      state = if_else(is_month | label %in% c("Total") | is.na(label),
                         NA_character_, label)
    ) |>
    fill(state, .direction = "down") |>
    filter(is_month, !is.na(state), state != sheet) |>
    mutate(
      date = my(label),
      across(households:cost_person, ~ na_if(.x, "--")),
      across(households:cost_person, as.numeric),
      region = sheet,
      source_file = basename(file)
    ) |>
    select(state, date, region, households, persons, cost, cost_households,
           cost_person)
}


#Parse all the region sheets
files <- list.files("data", pattern = "\\.xlsx$", full.names = TRUE)
sheets <- c("NERO", "MARO", "SERO", "MWRO", "SWRO", "MPRO", "WRO")
snap_raw <- expand_grid(file = files, sheet = sheets) |>
  pmap(\(file, sheet) read_region(file, sheet)) |>
  list_rbind()


#glimpse data to find anomalous patterns and data
snap_raw |> summarise(across(households:cost_person, ~ sum(is.na(.x)))) 
#consistent NA values --> missing row-level

snap_raw |>
  filter(is.na(cost)) |>
  count(state, sort = TRUE)
#Three territories (American Samoa, Commonwealth of the Northern Mariana Islands
#, Puerto Rico) missing
#for all 84 months

snap_raw |>
  filter(is.na(cost_person)) |>
  count(date) |>
  arrange(date) |>
  print(n = 30)
#latest published month is 2026-04

#Trying to find the base and break for ITS analysis
snap_raw |>
  filter(state == "California") |>
  ggplot(aes(date, cost_person)) +
  geom_line() +
  geom_vline(xintercept = as.Date("2020-03-01"), linetype = "dashed",
             color = "blue") +
  geom_vline(xintercept = as.Date("2023-03-01"), linetype = "dashed",
             color = "red") +
  scale_x_date(date_breaks = "6 months", date_labels = "%y-%m") +
  labs(x = NULL, y = "Cost per person ($)") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

snap_raw |>
  filter(state %in% c("California", "Texas", "New York", "Ohio", "Wyoming")) |>
  ggplot(aes(date, cost_person)) +
  geom_line() +
  facet_wrap(~ state, scales = "free_y") +
  geom_vline(xintercept = as.Date("2023-03-01"), linetype = "dashed",
             color = "red")

start_date <- as.Date("2021-02-01")
break_date <- as.Date("2023-03-01")

# Extreme values
snap_raw |> slice_min(cost_person, n = 10) |>
  select(state, date, persons, cost, cost_person)

snap_raw |>
  filter(state == "Wyoming", date >= as.Date("2022-06-01"),
         date <= as.Date("2022-10-01")) |>
  select(date, persons, cost, cost_person)
#*Wyoming 2022-08 reports negative cost. Neighboring months show no offsetting
#surplus, so this is a one-off accounting reversal (persons account remain);
#negative per-person benefit is logically impossible -> set to NA

snap_raw |> filter(cost < 0) |> select(state, date, persons, cost, cost_person)
#Wyoming 2022-08 is the only negative value

snap_raw |> slice_max(cost_person, n = 10) |>
  select(state, date, persons, cost, cost_person)

snap_raw |>
  filter(state == "Minnesota", date >= as.Date("2021-05-01"),
         date <= as.Date("2021-09-01")) |>
  select(date, persons, cost, cost_person)
#Minnesota 2021-07 to 08: issuance timing shift;
#Real reporting feature, adds noise but no bias

#Clean
snap <- snap_raw |>
  mutate(across(c(cost, cost_person, cost_households),
                ~ if_else(cost_person < 0, NA_real_, .x))) |>
  filter(!is.na(cost_person), date >= start_date) # Row dropped entirely;

national <- snap |>
  summarise(persons = sum(persons), cost = sum(cost), .by = date) |>
  mutate(cost_person = cost / persons) |>
  arrange(date)

write_csv(snap, "data/snap_clean.csv")
write_csv(national,"data/national_clean.csv")
