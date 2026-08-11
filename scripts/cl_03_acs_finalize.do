*===============================================================================
* Project: Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-02-11
* Purpose: Apply sample restrictions and save final ACS dataset
* Input  : data/outcome/_temp/constructed_ACS_2009_2023.dta
* Output : data/outcome/_temp/ACS_2009_2023_county.dta

*===============================================================================

version 17
set more off
capture log close _all

log using "log/cl_03_acs_finalize.log", replace text

use "data/outcome/_temp/constructed_acs_2009_2023.dta", clear

* Apply restrictions once we discuss them

compress
save "data/outcome/final_acs_2009_2023.dta", replace

di as result _n "cl_03_acs_finalize done."
capture log close _all
