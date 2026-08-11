*===============================================================================
* Project:  Data Dashboard
* File   : cl_01_CDC.do
* Author : Pragati Dahal
* Date   : 2026-02-11
* Purpose: Standardize CDC county-year data
*          Output: fips (str5), year (int), merge-ready panel
*===============================================================================

version 17
set more off
capture log close _all

log using "log/cl_01_CDC.log", replace text

local temp "data/outcome/_temp"

*---------------------------------------------------------------*
* 1. Load raw CDC data
*---------------------------------------------------------------*
use "`temp'/raw_CDC_1999_2020.dta", clear

*---------------------------------------------------------------*
* 2. Validate and construct FIPS
*---------------------------------------------------------------*

rename countycode fips

* Force string format
tostring fips, replace force

* Enforce 5-digit FIPS (zero-padded)
replace fips = substr("00000" + fips, -5, 5)

label variable fips "County FIPS code (5-digit string)"

*---------------------------------------------------------------*
* 3. Ensure year consistency
*---------------------------------------------------------------*

capture confirm variable year
if _rc {
    di as error "ERROR: year variable not found"
    exit 1
}

* Force numeric year
capture confirm numeric variable year
if _rc {
    destring year, replace force
}

label variable year "Calendar year"

*---------------------------------------------------------------*
* 4. Validate panel structure
*---------------------------------------------------------------*

* Check duplicates before enforcing uniqueness
duplicates report fips year

* Enforce uniqueness (required for 1:1 merge later)
capture isid fips year
if _rc {
    di as error "ERROR: fips-year does not uniquely identify observations"
    exit 1
}

*---------------------------------------------------------------*
* 5. Save cleaned dataset
*---------------------------------------------------------------*

compress
save "`temp'/renamed_CDC_1999_2020.dta", replace

*---------------------------------------------------------------*
* 6. Completion message
*---------------------------------------------------------------*
di as result _n "cl_01_CDC done."

capture log close _all
