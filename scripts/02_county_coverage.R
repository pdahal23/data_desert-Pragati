# ============================================================
# County-level coverage — the symmetric counterpart to
# 01_variable_coverage.R. Instead of "how covered is each
# variable", this asks "how covered is each county".
# One row per county per year: what share of variables that
# county has non-missing data for that year.
# ============================================================

library(haven)
library(dplyr)
library(tidyr)

setwd("/Users/pragatidahal/05_vvn_insights")
panel <- read_dta("/Users/pragatidahal/05_vvn_insights/data/processed/_temp/merged_panel_2008_2024.dta")
# ------------------------------------------------------------
# Drop known geographic artifacts before any analysis:
#   - US territories (state FIPS 60,66,69,72,74,78) — not counties
#   - Retired/pre-2019 Alaska census areas (02201,02232,02280)
#   - New Alaska boroughs formed 2019, minimal historical coverage
#     by construction, not by neglect (02063,02066)
#   - Clifton Forge, VA (51560) — dissolved into Alleghany Co. in 2001
#   - Connecticut planning regions (09110-09190) — replaced counties
#     in 2022
# EDIT this list if you find other artifacts in your own panel.
# ------------------------------------------------------------
artifact_fips <- c(
  "02201", "02232", "02280",                                # retired AK census areas
  "02063", "02066",                                          # new AK boroughs, formed 2019
  "51560",                                                   # Clifton Forge, VA (dissolved 2001)
  "09110", "09120", "09130", "09140", "09150",               # CT planning regions
  "09160", "09170", "09180", "09190"
)
territory_prefixes <- c("60", "66", "69", "72", "74", "78")

n_before <- nrow(panel)
panel <- panel %>%
  filter(!substr(fips, 1, 2) %in% territory_prefixes) %>%
  filter(!fips %in% artifact_fips)
cat("Dropped", n_before - nrow(panel), "rows from geographic artifacts.
")

id_cols <- c("fips", "year", "rural_bin")
# Only pivot/compare numeric columns — non-numeric columns (state names,
# text codes like state_fips, etc.) can't be stacked together in
# pivot_longer(), and aren't "data availability" columns anyway.
datavars <- names(panel)[sapply(panel, is.numeric)]
datavars <- setdiff(datavars, id_cols)
cat("Using", length(datavars), "numeric data columns (excluded",
    length(names(panel)) - length(id_cols) - length(datavars),
    "non-numeric columns).\n")
n_vars <- length(datavars)

long <- panel %>%
  select(fips, year, all_of(datavars)) %>%
  pivot_longer(cols = all_of(datavars), names_to = "variable", values_to = "value")

# per-county, per-year coverage
county_year_coverage <- long %>%
  group_by(fips, year) %>%
  summarize(
    n_vars_total = n(),
    n_available = sum(!is.na(value)),
    coverage_pct = 100 * n_available / n_vars_total,
    .groups = "drop"
  )

# global summary per county, across all years — this is the
# main "county coverage" table
county_summary <- county_year_coverage %>%
  group_by(fips) %>%
  summarize(
    n_years = n(),
    mean_coverage_pct = mean(coverage_pct),
    min_coverage_pct = min(coverage_pct),
    max_coverage_pct = max(coverage_pct),
    .groups = "drop"
  ) %>%
  left_join(panel %>% distinct(fips, rural_bin), by = "fips") %>%
  arrange(mean_coverage_pct)

cat("Worst-covered counties:\n")
print(head(county_summary, 15))

cat("\nBest-covered counties:\n")
print(tail(county_summary, 15))

write.csv(county_year_coverage, "data/processed/county_year_coverage.csv", row.names = FALSE)
write.csv(county_summary, "data/processed/county_coverage_summary.csv", row.names = FALSE)
