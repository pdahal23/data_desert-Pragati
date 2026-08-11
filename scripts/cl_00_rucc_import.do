*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-02-11
* Purpose: Import RUCC source files and save raw .dta files to data/outcome/_temp
* Source: https://www.ers.usda.gov/data-products/rural-urban-continuum-codes
*===============================================================================

version 17
set more off
capture log close _all
	

log using "log/cl_00_rucc_import.log", replace text

local src "$PROJROOT/data/source/rucc"
local out "$PROJROOT/data/outcome/_temp"

capture mkdir "$PROJROOT/data/outcome"
capture mkdir "$PROJROOT/data/outcome/_temp"

import excel "`src'/ruralurbancodes2013.xls", clear firstrow

save "`out'/raw_rucc.dta", replace	


di as result _n "cl_00_rucc_import done."
capture log close _all
