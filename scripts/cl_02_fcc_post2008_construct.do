*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-02-11
* Purpose: Build post-2008 FCC merged file (tiers + connections)
*===============================================================================

version 17
set more off
capture log close _all

log using "log/cl_02_fcc_post2008_construct.log", replace text

local temp "$PROJROOT/data/outcome/_temp"

*---------------------------------------------------------------
* 1. Append tiers 2008-2013 + 2014-2024
*---------------------------------------------------------------
use "`temp'/renamed_tiers_2008_2013.dta", clear
isid year month fips
append using "`temp'/renamed_tiers_2014_2024.dta"
sort year month fips
isid year month fips
save "`temp'/constructed_tiers_2008_2024.dta", replace

*---------------------------------------------------------------
* 2. Merge tiers + connections
*---------------------------------------------------------------
use "`temp'/constructed_tiers_2008_2024.dta", clear
isid year month fips

capture confirm string variable fips
if _rc tostring fips, replace format("%05.0f")
replace fips = string(real(fips), "%05.0f") if length(fips) < 5

preserve
use "`temp'/renamed_connections_2009_2024.dta", clear
isid year month fips
restore

merge 1:1 year month fips using "`temp'/renamed_connections_2009_2024.dta"
tab _merge

* there exist unmatched because: 
* tiers has 2008-12 but connections do not
* connections are missing 2021-12 and 2022-06
* some counties changed FIPS/name over time

order fips state_fips county_fips state county year month
sort fips year month

save "`temp'/constructed_fcc_2008_2024.dta", replace

di as result _n "cl_02_fcc_2008_2024_construct done."
capture log close _all
