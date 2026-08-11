*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-02-11
* Purpose: Standardize variable names across all FCC files
*          ID convention: fips (str5), state_fips (str2), county_fips (str3),
*                         state (str), county (str), year (int)
* Input  : data/outcome/_temp/raw_tiers_2008_2013.dta
*		   data/outcome/_temp/raw_tiers_2014_2024.dta
*		   
* Output : 	
*   	data/outcome/_temp/renamed_tiers_2008_2013.dta
*   	data/outcome/_temp/renamed_tiers_2014_2024.dta
*===============================================================================

version 17
set more off
capture log close _all
	

log using "log/cl_01_fcc_tiers_standardize.log", replace text

local src "$PROJROOT/data/outcome/_temp"
local out "$PROJROOT/data/outcome/_temp"

*---------------------------------------------------------------
* Program: standardize county-level IDs
*---------------------------------------------------------------
capture program drop _std_county_ids
program define _std_county_ids

    * --- fips: string, 5-digit, zero-padded ---
    capture confirm variable fips
    if !_rc {
        capture confirm string variable fips
        if _rc tostring fips, replace format("%05.0f")
        replace fips = string(real(fips), "%05.0f") if length(fips) < 5
    }

    * --- state_fips: string, 2-digit, zero-padded ---
    capture confirm variable state_fips
    if !_rc {
        capture confirm string variable state_fips
        if _rc tostring state_fips, replace format("%02.0f")
        replace state_fips = string(real(state_fips), "%02.0f") if length(state_fips) < 2
    }

    * --- county_fips: string, 3-digit, zero-padded ---
    capture confirm variable county_fips
    if !_rc {
        capture confirm string variable county_fips
        if _rc tostring county_fips, replace format("%03.0f")
        replace county_fips = string(real(county_fips), "%03.0f") if length(county_fips) < 3
    }

    * --- Labels ---
    capture label variable fips        "5-digit FIPS code"
    capture label variable state_fips  "State FIPS code"
    capture label variable county_fips "County FIPS code"
    capture label variable state       "State abbreviation"
    capture label variable county      "County name"

end


*---------------------------------------------------------------
* 1. County tiers, 2008-2013
*---------------------------------------------------------------
use "`src'/raw_tiers_2008_2013.dta", clear

capture rename state      state_fips
capture rename county     county_fips
capture rename state_name state
capture rename county_name county

rename tier_1 tier_200kbps
rename tier_2 tier_768kbps
rename tier_3 tier_3mbps
rename tier_4 tier_10mbps

_std_county_ids

assert !missing(year)
assert !missing(month)
assert !missing(fips)

save "`out'/renamed_tiers_2008_2013.dta", replace

*---------------------------------------------------------------
* 2. County tiers, 2014-2024
*---------------------------------------------------------------
use "`src'/raw_tiers_2014_2024.dta", clear

capture rename state      state_fips
capture rename county     county_fips
capture rename state_name state
capture rename county_name county

rename tier_1 tier_200kbps
rename tier_2 tier_10mbps
rename tier_3 tier_25mbps
rename tier_4 tier_100mbps

replace tier_100mbps = . if tier_100mbps == -999   // FCC documents this

_std_county_ids

assert !missing(year)
assert !missing(month)
assert !missing(fips)

save "`out'/renamed_tiers_2014_2024.dta", replace



di as result _n "cl_01_fcc_tiers_standardize done."
capture log close _all
