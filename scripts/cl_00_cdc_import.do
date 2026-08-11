*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-04-4
* Purpose: Import CDC source CSV files and save raw .dta files to _temp
*===============================================================================

version 17
set more off

capture log close _all
log using "log/cl_00_CDC.log", replace text

local src "data/source/cdc_wonder"
local out "data/outcome/_temp"
*change rel based on what date you download the data

capture mkdir "data/outcome"
capture mkdir "`out'"

* 1. County-level CSVs → .dta


import delimited "`src'/Underlying Cause of Death, 1999-2020.csv", clear varnames(1)
save "`out'/raw_CDC_1999_2020.dta", replace

di as result _n "cl_00_CDC done."
capture log close _all
