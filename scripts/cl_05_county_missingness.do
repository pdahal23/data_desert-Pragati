*===============================================================================
* Data Deserts are not Random — county-level missingness (short version)
*===============================================================================
version 17
set more off

use "$PROJROOT/data/outcome/_temp/merged_panel_2008_2024.dta", clear
isid fips year

* missingness across every column (fips/year are never missing, so they
* don't distort the rate; drop them from the count with `rowmiss' below
* if you want it exact)
egen n_miss = rowmiss(_all)
gen miss_share_row = n_miss / c(k)

preserve
    collapse (mean) county_miss_rate = miss_share_row (first) rural_bin, by(fips)
    label var county_miss_rate "Share of columns missing, avg across 2008-2024"

    summarize county_miss_rate, detail
    histogram county_miss_rate, percent width(0.02) ///
        title("County-level data missingness, 2008-2024") ///
        xtitle("Share of variable-years missing") graphregion(color(white))
    graph export "figures/01_missingness_hist.png", replace width(1600)

    ttest county_miss_rate, by(rural_bin)

    export delimited "data/outcome/county_missingness.csv", replace
restore
