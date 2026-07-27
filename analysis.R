# Loudoun County Data Center Expansion & Housing Prices
# Difference-in-Differences analysis using Zillow ZHVI data

library(tidyverse)
library(lubridate)
library(fixest)
# Load the raw Zillow ZHVI county data
zhvi_raw <- read_csv("~/Downloads/County_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month-2.csv")
# Filter to the three Virginia counties: Loudoun (treated), Fauquier & Clarke (control)
va_counties <- zhvi_raw |>
  filter(StateName == "VA",
         RegionName %in% c("Loudoun County", "Fauquier County", "Clarke County"))

# Check we got exactly 3 rows
va_counties |> select(RegionName, StateName)
# Reshape from wide (months as columns) to long (one row per county-month)
va_long <- va_counties |>
  pivot_longer(
    cols = matches("^\\d{4}-\\d{2}-\\d{2}$"),  # the date columns
    names_to = "date",
    values_to = "zhvi"
  ) |>
  mutate(date = ymd(date)) |>
  select(RegionName, date, zhvi)

# Look at the result
va_long
# Figure 1: ZHVI levels for all three counties over time
ggplot(va_long, aes(x = date, y = zhvi, color = RegionName)) +
  geom_line(linewidth = 0.8) +
  scale_y_continuous(labels = scales::dollar) +
  labs(
    title = "Home Values: Loudoun vs Fauquier and Clarke Counties",
    subtitle = "Monthly Zillow Home Value Index, 2000-2025",
    x = NULL, y = "ZHVI", color = "County"
  ) +
  theme_minimal()
# Build the Jan 2015 = 100 index for each county
va_indexed <- va_long |>
  group_by(RegionName) |>
  mutate(
    base = zhvi[date == ymd("2015-01-31")],   # each county's Jan 2015 value
    index = 100 * zhvi / base
  ) |>
  ungroup()

# Create the control average (Fauquier + Clarke) and Loudoun as separate groups
va_index_plot <- va_indexed |>
  mutate(group = if_else(RegionName == "Loudoun County",
                         "Loudoun", "Control (Fauquier + Clarke)")) |>
  group_by(group, date) |>
  summarise(index = mean(index), .groups = "drop")

# Figure 2: Indexed growth, Loudoun vs control average
ggplot(va_index_plot, aes(x = date, y = index, color = group)) +
  geom_line(linewidth = 0.8) +
  geom_hline(yintercept = 100, linetype = "dashed", color = "gray50") +
  labs(
    title = "Indexed Home Value Growth: Loudoun vs Control Average",
    subtitle = "January 2015 = 100",
    x = NULL, y = "Index (Jan 2015 = 100)", color = NULL
  ) +
  theme_minimal()
# Build treatment and post-period indicators for the DiD
did_data <- va_long |>
  mutate(
    treated = if_else(RegionName == "Loudoun County", 1, 0),   # Loudoun = treated
    post = if_else(date >= ymd("2014-01-31"), 1, 0),           # 2014 onward = post
    log_zhvi = log(zhvi)                                        # log for % interpretation
  )

# Difference-in-differences regression
did_model <- feols(log_zhvi ~ treated * post, data = did_data)

# Show the results
summary(did_model)
# Save Figure 1 (levels) as a PNG
fig1 <- ggplot(va_long, aes(x = date, y = zhvi, color = RegionName)) +
  geom_line(linewidth = 0.8) +
  scale_y_continuous(labels = scales::dollar) +
  labs(title = "Home Values: Loudoun vs Fauquier and Clarke Counties",
       subtitle = "Monthly Zillow Home Value Index, 2000-2025",
       x = NULL, y = "ZHVI", color = "County") +
  theme_minimal()
ggsave("figure1_levels.png", fig1, width = 9, height = 5, dpi = 150)

# Save Figure 2 (indexed) as a PNG
fig2 <- ggplot(va_index_plot, aes(x = date, y = index, color = group)) +
  geom_line(linewidth = 0.8) +
  geom_hline(yintercept = 100, linetype = "dashed", color = "gray50") +
  labs(title = "Indexed Home Value Growth: Loudoun vs Control Average",
       subtitle = "January 2015 = 100",
       x = NULL, y = "Index (Jan 2015 = 100)", color = NULL) +
  theme_minimal()
ggsave("figure2_indexed.png", fig2, width = 9, height = 5, dpi = 150)
