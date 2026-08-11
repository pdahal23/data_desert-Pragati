*===============================================================================
* Project: Broadband and Health
* Author : Pragati Dahal, Le Wang, Huaiyang Zhong
* Date   : 2026-04-21
* Purpose: Merge FCC, ACS, CHR, PLACES, CLH
* Input  : final_chr_2010_2025.dta
*          final_fcc_2008_2024.dta
*          final_acs_2009_2023.dta
*          final_places_2020_2025.dta
*          final_clh_2009_2023.dta
* Output : data/outcome/merged_panel_2008_2024.dta
*===============================================================================
version 17
set more off
capture log close _all
log using "log/cl_04_merge_panel.log", replace text

local out  "$PROJROOT/data/outcome"
local temp "$PROJROOT/data/outcome/_temp"

*------------------------------------------------------------------------------*
* Step 1: Load FCC as base (2008–2025)
*------------------------------------------------------------------------------*
use "`out'/final_fcc_2008_2024.dta", clear
isid fips year

*------------------------------------------------------------------------------*
* Step 2: Merge CHR
*------------------------------------------------------------------------------*
preserve
use "`out'/final_chr_2010_2025.dta", clear
tempfile chr
save `chr'
restore

merge 1:1 fips year using `chr', keep(1 3)
tab _merge
count if _merge == 1
drop _merge

*------------------------------------------------------------------------------*
* Step 3: Merge ACS
*------------------------------------------------------------------------------*
preserve
use "`out'/final_acs_2009_2023.dta", clear
capture drop NAME county_id
tempfile acs
save `acs'
restore

merge 1:1 fips year using `acs', keep(1 3)
tab _merge
drop _merge

*------------------------------------------------------------------------------*
* Step 4: Merge PLACES
*------------------------------------------------------------------------------*
preserve
use "`out'/final_places_2020_2025.dta", clear
capture drop state county
tempfile places
save `places'
restore

merge 1:1 fips year using `places', keep(1 3)
tab _merge
drop _merge

*------------------------------------------------------------------------------*
* Step 5: Merge CLH
*------------------------------------------------------------------------------*
preserve
use "`out'/final_clh_2009_2023.dta", clear
capture drop state county region state_fips county_fips
tempfile clh
save `clh'
restore

merge 1:1 fips year using `clh', keep(1 3)
tab _merge
drop _merge

*------------------------------------------------------------------------------*
* Step 6: Merge RUCC (rural, time-invariant — applies to all panel years)
*------------------------------------------------------------------------------*
preserve
use "`out'/final_rucc_2013.dta", clear
drop if missing(fips)
keep fips rural_bin
isid fips
tempfile rucc
save `rucc'
restore

merge m:1 fips using `rucc', keep(1 3)
tab _merge
drop _merge

isid fips year

*------------------------------------------------------------------------------*
* Step 7: Drop variables with no non-missing value in any row
*------------------------------------------------------------------------------*

local droplist
foreach v of varlist _all {
    capture confirm string variable `v'
    if !_rc {
        quietly count if !missing(`v') & trim(`v') != ""
    }
    else {
        quietly count if !missing(`v')
    }
    if r(N) == 0 local droplist `droplist' `v'
}

local ndrop : word count `droplist'
di as text _n "Empty variables dropped: " as result `ndrop'
if `ndrop' > 0 {
    di as text "`droplist'"
    drop `droplist'
}

isid fips year

compress
save "`temp'/merged_panel_2008_2024.dta", replace

log close
di as result _n "cl_04_merge_panel done."
capture log close _all
