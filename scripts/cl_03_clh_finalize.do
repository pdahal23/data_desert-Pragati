*===============================================================================
* Project: Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-04-20
* Purpose: Apply sample restrictions and save final FCC datasets
* Input  : data/outcome/_temp/constructed_fcc_post_2008.dta
*
* Output : data/outcome/fina_clh_2008_final.dta
*===============================================================================

version 17
set more off
capture log close _all
log using "log/cl_03_clh_finalize.log", replace text


use "data/outcome/_temp/constructed_clh_2009_2023.dta", clear

keep if inrange(year, 2009, 2023)
drop if missing(fips)

isid year fips

compress
save "data/outcome/final_clh_2009_2023.dta", replace

di as result _n "cl_03_clh_finalize done."
capture log close _all


