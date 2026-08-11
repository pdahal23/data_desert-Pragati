/*===========================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-02-15
* Purpose: Import CLH source files and save raw .dta files to data/outcome/_temp
* Source : https://www.ahrq.gov/data/innovations/clh-data.html
===========================================================*/

version 17
set more off
capture log close _all
log using "log/cl_00_clh_import.log", replace text

local src "$PROJROOT/data/source/clh"
local out "$PROJROOT/data/outcome/_temp"

capture mkdir "$PROJROOT/data/outcome"
capture mkdir "$PROJROOT/data/outcome/_temp"

local n_raw 0
local allfiles : dir "`src'" files "*"

foreach f of local allfiles {
    if !regexm("`f'", "^clh_([0-9][0-9][0-9][0-9])_county_2_0\.xlsx") continue
    local yr = regexs(1)
    di as txt "Importing `f' → raw_clh_`yr'.dta"
    import excel using "`src'/`f'", sheet("Data") firstrow clear
    save "`out'/raw_clh_`yr'.dta", replace
    local ++n_raw
}

di as result _n "cl_00_clh_import done. Files imported: `n_raw'"
capture log close _all
