# ============================================================
# Data Deserts are not Random — VVN data story
# Fully self-contained: reads your merged Stata panel directly,
# computes county-level missingness, and builds VVN figures.
# No geospatial / shapefile data used.
# ============================================================

library(haven)      # read Stata .dta
library(dplyr)
library(ggplot2)
library(vvnthemes)

set_vvn_defaults()

# ------------------------------------------------------------
# Step 1: Read your merged panel
# EDIT this path to wherever merged_panel_2008_2024.dta actually is
# ------------------------------------------------------------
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
cat("Dropped", n_before - nrow(panel), "rows from geographic artifacts.\n")

# ------------------------------------------------------------
# Step 2: Row-level missingness across all data columns
# Excludes the ID/structural columns from the missingness count
# EDIT this list if your panel has other non-data columns
# ------------------------------------------------------------
id_cols <- c("fips", "year", "rural_bin")
# Only pivot/compare numeric columns — non-numeric columns (state names,
# text codes like state_fips, etc.) can't be stacked together in
# pivot_longer(), and aren't "data availability" columns anyway.
datavars <- names(panel)[sapply(panel, is.numeric)]
datavars <- setdiff(datavars, id_cols)
cat("Using", length(datavars), "numeric data columns (excluded",
    length(names(panel)) - length(id_cols) - length(datavars),
    "non-numeric columns).\n")

panel <- panel %>%
  mutate(miss_share_row = rowMeans(is.na(across(all_of(datavars)))))

# ------------------------------------------------------------
# Step 3: Collapse to one row per county — average missingness
# across all years and all variables
# ------------------------------------------------------------
county_miss <- panel %>%
  group_by(fips) %>%
  summarize(
    county_miss_rate = mean(miss_share_row),
    rural_bin = first(rural_bin),
    .groups = "drop"
  )

cat("N counties:", nrow(county_miss), "\n")
print(summary(county_miss$county_miss_rate))

# ------------------------------------------------------------
# Figure 1 — distribution of county-level missingness
# ------------------------------------------------------------
fig1 <- ggplot(county_miss, aes(x = county_miss_rate)) +
  geom_histogram(binwidth = 0.02, boundary = 0) +
  scale_fill_vvn("main") +
  labs(
    title    = "Data availability is not evenly spread across counties",
    subtitle = "Share of variable-years missing, 2008-2024",
    x = "Share of variable-years missing", y = "Number of counties"
  ) +
  vvn_source("Merged county panel: FCC, ACS, CHR, PLACES, CLH")

vvn_save(fig1, "figures/01_missingness_hist.png")

# ------------------------------------------------------------
# Figure 2 — missingness by rurality (no geospatial data needed,
# rural_bin already lives in your merged panel from the RUCC merge)
# ------------------------------------------------------------
county_miss_lab <- county_miss %>%
  filter(!is.na(rural_bin)) %>%   # drops 3 counties (02158, 11000, 46102) where
                                   # the rurality merge failed due to 2015 FIPS
                                   # renames (Kusilvak AK, Oglala Lakota SD) --
                                   # too few to report, not a real finding
  mutate(rural_lab = ifelse(rural_bin == 1, "Rural", "Non-rural"))

fig2 <- ggplot(county_miss_lab, aes(x = rural_lab, y = county_miss_rate)) +
  geom_boxplot() +
  scale_fill_vvn("main") +
  labs(
    title = "Rural counties see more missing data",
    x = NULL, y = "Share of variable-years missing"
  ) +
  vvn_source("Merged county panel: FCC, ACS, CHR, PLACES, CLH")

vvn_save(fig2, "figures/02_missingness_by_rural.png")

# ------------------------------------------------------------
# Table — rural vs. non-rural comparison, with a t-test
# ------------------------------------------------------------
summary_tbl <- county_miss_lab %>%
  group_by(rural_lab) %>%
  summarize(
    n_counties = n(),
    mean_missing = mean(county_miss_rate),
    .groups = "drop"
  )
print(summary_tbl)

t_result <- t.test(county_miss_rate ~ rural_bin, data = county_miss_lab)
print(t_result)

# vvn_table(summary_tbl, title = "Missingness by rurality",
#           source_note = "Merged county panel, 2008-2024")
# ^ verify vvn_table()'s exact arguments against the live docs before using

# ------------------------------------------------------------
# Save the county-level dataset for reuse in index.qmd narrative
# ------------------------------------------------------------
write.csv(county_miss_lab, "data/processed/county_missingness.csv", row.names = FALSE)
