*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-03-16
* Purpose: Standardize ACS files
*          Keep ID variables: fips (str5) and year (int)
* Input  :
*   Collaborator-provided ACS files:
*   data/outcome/_temp/y_acs_final.dta
* Output :
*   data/outcome/_temp/renamed_acs_y.dta
*===============================================================================

version 17
set more off
capture log close _all

log using "log/cl_01_acs_standarize.log", replace text

local temp "$PROJROOT/data/outcome/_temp"

*---------------------------------------------------------------
* 1. ACS files 2009-2023
*---------------------------------------------------------------
forvalues y = 2009/2023 {

    local in  "`temp'/`y'_acs_final.dta"
    local out "`temp'/renamed_acs_`y'.dta"

    capture confirm file "`in'"
    if _rc {
        di as txt "skip (missing): `in'"
        continue
    }

    use "`in'", clear

    * Standardize FIPS variable name
	capture rename GEOID     fips
	capture rename geoid     fips
	capture rename county_id fips
	capture rename countyid  fips
	capture rename FIPS      fips
	capture rename County    fips
	capture rename NAME    	 county

	
    * Add year
    capture drop year
    gen int year = `y'

    * Standardize fips format
    capture confirm string variable fips
    if _rc tostring fips, replace format("%05.0f")

    replace fips = strtrim(fips)
    replace fips = regexr(fips, "\.0+$", "")
    replace fips = string(real(fips), "%05.0f") if length(fips) < 5

    order year fips, first
    sort year fips

    save "`out'", replace
    di as result "saved: `out'"
}
  
di as result _n "cl_01_acs_standarize done."
capture log close _all
