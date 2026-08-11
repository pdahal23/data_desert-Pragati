*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-03-15
* Purpose: Append harmonized CHR files into a single county-year panel
* Input  : data/outcome/_temp/renamed_chr_y.dta
* Output : data/outcome/_temp/constructed_chr_county.dta
*===============================================================================

version 17
set more off
capture log close _all

log using "log/cl_02_chr_construct.log", replace text

local temp "$PROJROOT/data/outcome/_temp"

*---------------------------------------------------------------
* 1. Append all years
*---------------------------------------------------------------
local first 1

foreach yr of numlist 2010/2025 {

    capture confirm file "`temp'/renamed_chr_`yr'.dta"
    if _rc continue

    if `first' {
        use "`temp'/renamed_chr_`yr'.dta", clear
        local first 0
    }
    else {
        append using "`temp'/renamed_chr_`yr'.dta"
    }
}

*---------------------------------------------------------------
* 2. Clean panel
*---------------------------------------------------------------
* Drop state-level summary rows
drop if county_fips == "000"


order fips state_fips county_fips state county year 

save "`temp'/constructed_chr_2010_2025.dta", replace

di as result _n "cl_02_chr_construct done."
capture log close _all
