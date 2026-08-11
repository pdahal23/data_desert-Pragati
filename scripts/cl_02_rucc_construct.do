*===============================================================================
* Project: Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-04-11
* Purpose: Append RUCC files (scalable; works with 1 or multiple files)
*===============================================================================

version 17
set more off
capture log close _all

log using "log/cl_02_rucc_construct.log", replace text

local temp "data/outcome/_temp"

*---------------------------------------------------------------*
* 1. Load base CDC file
*---------------------------------------------------------------*
use "`temp'/renamed_rucc.dta", clear

*---------------------------------------------------------------*
* 2. Append additional files if they exist
*---------------------------------------------------------------*

*---------------------------------------------------------------*
* 3. Save final dataset
*---------------------------------------------------------------*
compress
save "`temp'/rucc_appended.dta", replace

*---------------------------------------------------------------*
* 5. Completion message
*---------------------------------------------------------------*
di as result _n "cl_02_rucc_construct done."

capture log close _all
