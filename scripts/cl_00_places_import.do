*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-02-14
* Purpose: Import CDC source CSV files and save raw .dta files to _temp
*===============================================================================

version 17
set more off

capture log close _all
log using "log/cl_00_places_import.log", replace text

local src "$PROJROOT/data/source/cdc_places"
local out "$PROJROOT/data/outcome/_temp"
local rel "20260316"
*change rel based on what date you download the data

capture mkdir "$PROJROOT/data/outcome"
capture mkdir "$PROJROOT/data/outcome/_temp"

local files : dir "`src'" files "PLACES__County_Data_(GIS_Friendly_Format),_*_release_`rel'.csv"

foreach f of local files {
    local year : subinstr local f "PLACES__County_Data_(GIS_Friendly_Format),_" "", all
    local year : subinstr local year "_release_`rel'.csv" "", all

	di "`f' -> `year'"

    import delimited using "`src'/`f'", clear varnames(1)
    gen places_release = real("`year'")
    gen places_release_date = real("`rel'")
    save "`out'/raw_places_`year'.dta", replace
}

di as result _n "cl_00_places_import done."
log close
