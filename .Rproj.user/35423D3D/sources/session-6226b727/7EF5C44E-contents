library(tidyverse)

federalGroup <- read_csv("data/federal_group.csv")
earlyGroup <- read_csv("data/early_group.csv")
stateBreaks <- read_csv("data/state_breaks.csv")
intervention <- as.Date("2023-03-01")

dir.create("figures", showWarnings = FALSE)


itsFederal <- lm(cost_person ~ time + post + timeOfPost, data = federalGroup)

federalGroup <- federalGroup |>
  mutate(
    fitted = predict(itsFederal),
    noPolicy = coef(itsFederal)[1] + coef(itsFederal)[2] * time
  )

mainPlot <- ggplot(federalGroup, aes(date)) +
  geom_point(aes(y = cost_person), alpha = 0.4, size = 1.2) +
  geom_line(aes(y = fitted), linewidth = 0.9) +
  geom_line(aes(y = noPolicy),
            data = filter(federalGroup, post == 1, date <= as.Date("2024-03-01")),
            linetype = "dashed", colour = "grey45", linewidth = 0.8) +
  geom_vline(xintercept = intervention, linetype = "dotted") +
  labs(
    x = NULL,
    y = "Benefit per person ($)",
    title = "Emergency Allotments end, March 2023",
    subtitle = "34 states that kept EA until the federal termination\nDashed line = trend if the policy had not changed"
  ) +
  theme_minimal()

mainPlot
ggsave("figures/01_main.png", mainPlot, width = 8, height = 5, dpi = 300)


breakPlot <- stateBreaks |>
  filter(exitType != "unclear") |>
  mutate(state = fct_reorder(state, breakEst)) |>
  ggplot(aes(breakEst, state, colour = exitType, shape = exitType)) +
  geom_point(size = 2.2) +
  geom_vline(xintercept = intervention, linetype = "dotted") +
  scale_colour_manual(
    values = c(leftEarly = "#B45309", waitedForFederal = "#1D4ED8"),
    labels = c("Left EA early", "Waited for federal end")
  ) +
  scale_shape_manual(
    values = c(leftEarly = 17, waitedForFederal = 16),
    labels = c("Left EA early", "Waited for federal end")
  ) +
  labs(
    x = NULL, y = NULL, colour = NULL, shape = NULL,
    title = "Estimated break point by state",
    subtitle = "Each point is the month that minimises residual sum of squares\nDotted line = federal termination, March 2023"
  ) +
  theme_minimal() +
  theme(legend.position = "top",
        axis.text.y = element_text(size = 7))

breakPlot
ggsave("figures/02_breaks.png", breakPlot, width = 7, height = 11, dpi = 300)



compareGroups <- bind_rows(
  federalGroup |> mutate(grp = "Waited for federal end (34 states)"),
  earlyGroup |> mutate(grp = "Left EA early (13 states)")
) |>
  mutate(grp = fct_relevel(grp, "Waited for federal end (34 states)"))

placeboPlot <- ggplot(compareGroups, aes(date, cost_person)) +
  geom_line(linewidth = 0.7) +
  geom_vline(xintercept = intervention, linetype = "dashed", colour = "red") +
  facet_wrap(~ grp) +
  labs(
    x = NULL,
    y = "Benefit per person ($)",
    title = "The same date, two different stories",
    subtitle = "Red line = March 2023. States that had already dropped EA show no break there."
  ) +
  theme_minimal()

placeboPlot
ggsave("figures/03_placebo.png", placeboPlot, width = 9, height = 4.5, dpi = 300)
