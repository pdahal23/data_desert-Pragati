*===============================================================================
* Project: Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-02-15
* Purpose: Append standardized CDC PLACES yearly files into one panel
* Input  : data/outcome/_temp/renamed_places.dta
* Output : data/outcome/_temp/constructed_places_2020_2025.dta
*===============================================================================

version 17
set more off

capture log close _all
log using "log/cl_02_places_construct.log", replace text

local temp "$PROJROOT/data/outcome/_temp"
local start_year 2020
local end_year   2025
local loaded 0

forvalues y = `start_year'/`end_year' {
    local f "`temp'/renamed_places_`y'.dta"
    capture confirm file "`f'"
    if _rc continue

    if `loaded' == 0 {
        use "`f'", clear
        local loaded 1
    }
    else {
        append using "`f'"
    }
}


sort year fips
isid year fips

order year fips state county

compress
save "`temp'/constructed_places_2020_2025.dta", replace

di as result "cl_02_places_construct completed."
log close

