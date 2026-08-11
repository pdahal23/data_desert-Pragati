*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-06-23
* Purpose: Append harmonized CLH files into a single county-year panel
*          Create baseline-fixed covariates (2010–2015 avg) for CS-DiD
* Input  : data/outcome/_temp/renamed_clh_YYYY.dta
* Output : data/outcome/final_clh_2009_2023.dta
*===============================================================================

version 17
set more off
capture log close _all
log using "log/cl_02_clh_construct.log", replace text

local temp "$PROJROOT/data/outcome/_temp"

*---------------------------------------------------------------
* 1. Append all years
*---------------------------------------------------------------
local first 1

foreach yr of numlist 2009/2023 {

    capture confirm file "`temp'/renamed_clh_`yr'.dta"
    if _rc continue

    if `first' {
        use "`temp'/renamed_clh_`yr'.dta", clear
        local first 0
    }
    else {
        append using "`temp'/renamed_clh_`yr'.dta"
    }
}

*---------------------------------------------------------------
* 2. Clean panel
*---------------------------------------------------------------
* Drop state-level summary rows
drop if county_fips == "000"

order fips state_fips county_fips year

isid fips year


compress
save "`temp'/constructed_clh_2009_2023.dta", replace

di as result _n "cl_02_clh_construct done."
capture log close _all
