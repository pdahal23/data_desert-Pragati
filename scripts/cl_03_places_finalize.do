*===============================================================================
* Project: Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-02-11
* Purpose: Apply sample restrictions and save final PLACES dataset
* Input : data/outcome/_temp/constructed_PLACES_2020_2025.dta
* Output : data/outcome/places_2020_2025_county.dta
*===============================================================================

version 17
set more off
capture log close _all

log using "log/cl_03_places_finalize.log", replace text

use "data/outcome/_temp/constructed_PLACES_2020_2025.dta", clear

* Apply restrictions once we discuss them

compress
save "data/outcome/final_places_2020_2025.dta", replace

di as result _n "cl_03_places_finalize done."
capture log close _all
