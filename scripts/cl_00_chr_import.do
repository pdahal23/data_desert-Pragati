*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-02-15
* Purpose: Import CHR source files and auxiliary lookup tables
*          and save raw .dta files to data/outcome/_temp
* Source : countyhealthrankings.org/health-data/methodology-and-sources/data-documentation
*===============================================================================

version 17
set more off
capture log close _all
log using "log/cl_00_chr_import.log", replace text

local src "$PROJROOT/data/source/chr"
local out "$PROJROOT/data/outcome/_temp"

capture mkdir "$PROJROOT/data/outcome"
capture mkdir "$PROJROOT/data/outcome/_temp"

*---------------------------------------------------------------
* 1. Import raw CHR analytic files
*---------------------------------------------------------------
local n_raw 0

* List ALL files, then filter inside loop (macOS glob quirk workaround)
local allfiles : dir "`src'" files "*"

foreach f of local allfiles {
    if !regexm("`f'", "^analytic_data([0-9][0-9][0-9][0-9])") continue
    local yr = regexs(1)
    di as txt "Importing `f' → raw_chr_`yr'.dta"
    import delimited "`src'/`f'", varnames(1) case(lower) clear
    save "`out'/raw_chr_`yr'.dta", replace
    local ++n_raw
}

*---------------------------------------------------------------
* 2. Convert crosswalk CSV → .dta
*---------------------------------------------------------------
import delimited "`src'/chr_crosswalk.csv", clear varnames(1)
save "`out'/raw_chr_crosswalk.dta", replace
di as txt "Saved raw_chr_crosswalk.dta"

*---------------------------------------------------------------
* 3. Convert v-code drop list CSV → .dta
*---------------------------------------------------------------
import delimited "`src'/chr_v_drops.csv", clear varnames(1)
save "`out'/raw_chr_v_drops.dta", replace
di as txt "Saved raw_chr_v_drops.dta"

assert `n_raw' > 0

capture log close _all

di as result _n "cl_00_chr_import done."
capture log close _all
