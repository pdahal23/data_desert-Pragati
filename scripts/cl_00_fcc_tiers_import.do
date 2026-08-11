*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-02-11
* Purpose: Import FCC source files and save raw .dta files to data/outcome/_temp
* Source: form-477-county-data-internet-access-services (2008-2024)
*===============================================================================

version 17
set more off
capture log close _all
	

log using "log/cl_00_fcc_tiers_import.log", replace text

local src "$PROJROOT/data/source/fcc"
local out "$PROJROOT/data/outcome/_temp"

capture mkdir "$PROJROOT/data/outcome"
capture mkdir "$PROJROOT/data/outcome/_temp"

import delimited "`src'/county_tiers_200812_201312.csv", clear varnames(1)
save "`out'/raw_tiers_2008_2013.dta", replace	

import delimited "`src'/county_tiers_201406_202406.csv", clear varnames(1)
save "`out'/raw_tiers_2014_2024.dta", replace

di as result _n "cl_00_fcc_tiers_import done."
capture log close _all
