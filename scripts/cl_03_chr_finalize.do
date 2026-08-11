*===============================================================================
* Project: Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-03-17
* Purpose: Apply sample restrictions and save final CHR dataset
* Input  : data/outcome/_temp/constructed_chr_2010_2025.dta
* Output : data/outcome/chr_2010_2025_final.dta
*===============================================================================

version 17
set more off
capture log close _all

log using "log/cl_03_chr_final.log", replace text

use "data/outcome/_temp/constructed_chr_2010_2025.dta", clear

* Use any restrictions if needed


save "data/outcome/final_chr_2010_2025.dta", replace

di as result _n "cl_03_chr done."
capture log close _all
