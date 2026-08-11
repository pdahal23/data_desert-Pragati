# ============================================================
# Variable-level coverage — mirrors the logic in her
# cl_02_dashboard_data.R, adapted to your Stata panel.
# One row per variable per year: what share of counties have
# non-missing data for that variable that year.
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

# pivot long: one row per fips-year-variable
long <- panel %>%
  select(fips, year, all_of(datavars)) %>%
  pivot_longer(cols = all_of(datavars), names_to = "variable", values_to = "value")

# per-variable, per-year coverage
var_year_coverage <- long %>%
  group_by(variable, year) %>%
  summarize(
    n_counties_total = n(),
    n_available = sum(!is.na(value)),
    coverage_pct = 100 * n_available / n_counties_total,
    .groups = "drop"
  )

# global summary per variable, across all years
var_summary <- var_year_coverage %>%
  group_by(variable) %>%
  summarize(
    years_available = sum(coverage_pct > 0),
    mean_coverage_pct = mean(coverage_pct),
    .groups = "drop"
  ) %>%
  arrange(mean_coverage_pct)

cat("Worst-covered variables:\n")
print(head(var_summary, 15))

write.csv(var_year_coverage, "data/processed/variable_year_coverage.csv", row.names = FALSE)
write.csv(var_summary, "data/processed/variable_summary.csv", row.names = FALSE)
