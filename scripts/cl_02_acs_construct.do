*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-03-16
* Purpose: Build merged ACS file
*===============================================================================

version 17
set more off
capture log close _all

log using "log/cl_02_acs_construct.log", replace text

local temp "$PROJROOT/data/outcome/_temp"
local loaded 0

forvalues y = 2009/2023 {

    local f "`temp'/renamed_acs_`y'.dta"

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

capture confirm variable fips
if !_rc {
    capture confirm string variable fips
    if _rc tostring fips, replace format("%05.0f")

    replace fips = strtrim(fips)
    replace fips = regexr(fips, "\.0+$", "")
    replace fips = substr("00000" + fips, strlen("00000" + fips) - 4, 5)
}

capture drop county_id

sort year fips
isid year fips

order year fips, first

compress
save "`temp'/constructed_acs_2009_2023.dta", replace


di as result _n "cl_02_acs_construct done."
capture log close
