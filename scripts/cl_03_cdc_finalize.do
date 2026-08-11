*===============================================================================
* Project: Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-04-11
* Purpose: Apply sample restrictions and save final CDC datasets
*===============================================================================
version 17
set more off
capture log close _all

log using "log/cl_03_CDC.log", replace text

local temp "data/outcome/_temp"


use "`temp'/CDC_1999_2020_appended.dta"

compress
save "data/outcome/_temp/CDC_1999_2020.dta", replace


di as result _n "cl_03_CDC done."
capture log close _all
