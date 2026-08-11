*===============================================================================
* Project: Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-04-20
* Purpose: Apply sample restrictions and save final FCC datasets
* Input  : data/outcome/_temp/constructed_fcc_post_2008.dta
*
* Output : data/outcome/fcc_post2008_final.dta
*===============================================================================

version 17
set more off
capture log close _all
log using "log/cl_03_fcc_post2008_final.log", replace text


* Panel is not same-month balanced across years:
*   2008 only has December; 2024 only has June
* Strategy: keep the latest available month per county-year

use "data/outcome/_temp/constructed_fcc_2008_2024.dta", clear

keep if inrange(year, 2008, 2024)
drop if missing(fips)

keep if _merge == 3 | (year == 2008 & month == 12 & _merge == 1)
drop _merge

bysort year fips: egen max_month = max(month)
keep if month == max_month
drop max_month

isid year fips


save "data/outcome/final_fcc_2008_2024.dta", replace

di as result _n "cl_03_fcc_2008_2024_final done."
capture log close _all

