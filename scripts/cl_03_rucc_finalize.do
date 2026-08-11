*===============================================================================
* Project: Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-04-11
* Purpose: Apply sample restrictions and save final rucc datasets
*===============================================================================
version 17
set more off
capture log close _all

log using "log/cl_03_rucc_finalize.log", replace text

local temp "data/outcome/_temp"


use "`temp'/rucc_appended.dta"

gen rural_bin = (rural >= 4)
drop state county year

compress
save "data/outcome/final_rucc_2013.dta", replace


di as result _n "cl_03_rucc_finalize done."
capture log close _all
