*===============================================================================
* Project: Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-04-20
* Purpose: Apply sample restrictions and save final FCC datasets
* Input  : data/outcome/_temp/constructed_fcc_pre2008.dta
*
* Output : data/outcome/fcc_pre2008_final.dta
*===============================================================================

version 17
set more off
capture log close _all
log using "log/cl_03_fcc_pre2008_final.log", replace text

use "data/outcome/_temp/constructed_FCC_pre_2008.dta", clear

keep if inrange(year, 1999, 2008)

bysort year state zipcode: egen max_month = max(month)
keep if month == max_month
drop max_month

foreach v in state zipcode n_holding_companies {
    drop if missing(`v')
}
foreach v in year month state zipcode n_holding_companies {
    assert !missing(`v')
}

compress
save "data/outcome/_temp/FCC_1999_2008_zip.dta", replace


di as result _n "cl_03_fcc_pre2008_final done."
capture log close _all
