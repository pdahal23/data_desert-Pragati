*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-04-11
* Purpose: Append CDC files (scalable; works with 1 or multiple files)
*===============================================================================

version 17
set more off
capture log close _all

log using "log/cl_02_CDC.log", replace text

local temp "data/outcome/_temp"

*---------------------------------------------------------------*
* 1. Load base CDC file
*---------------------------------------------------------------*
use "`temp'/renamed_CDC_1999_2020.dta", clear

*---------------------------------------------------------------*
* 2. Append additional files if they exist
*---------------------------------------------------------------*

*---------------------------------------------------------------*
* 3. Validate structure after append
*---------------------------------------------------------------*

* Check duplicates
duplicates report fips year

* Enforce uniqueness
capture isid fips year
if _rc {
    di as error "ERROR: fips-year not unique after append"
    exit 1
}

*---------------------------------------------------------------*
* 4. Save final dataset
*---------------------------------------------------------------*
compress
save "`temp'/CDC_appended.dta", replace

*---------------------------------------------------------------*
* 5. Completion message
*---------------------------------------------------------------*
di as result _n "cl_02_CDC done."

capture log close _all
