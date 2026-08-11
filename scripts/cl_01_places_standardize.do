*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-02-15
* Purpose: Standardize CDC PLACES ID variables across yearly files
*          ID convention: fips (str5), state (str), county (str), year (int)
* Input  : data/outcome/_temp/raw_PLACES.dta
* Output : data/outcome/_temp/renamed_PLACES.dta
*===============================================================================

	version 17
	set more off

	capture log close _all
	log using "log/cl_01_places_standardize.log", replace text

	local temp "$PROJROOT/data/outcome/_temp"
	local start_year  2020
	local end_year    2025
	local nsaved      0

forvalues y = `start_year'/`end_year' {

    capture confirm file "`temp'/raw_places_`y'.dta"
    if _rc continue

    use "`temp'/raw_places_`y'.dta", clear

    * Normalize variable names to lowercase for stable cross-year logic
    rename *, lower

    * Harmonize ID and name variables
    capture rename statedesc        state
    capture rename countyname       county
    capture rename countyfips       fips
    capture rename totalpopulation  total_population
    capture rename totalpop18plus   total_population_18plus

    * Drop metadata variables not needed downstream
    capture drop stateabbr places_release places_release_date geolocation

    * Add panel year from filename; drop any pre-existing year variable
    capture drop year
    gen int year = `y'

    * Clean string ID variables
	foreach v in fips county state {

    capture confirm string variable `v'
    if _rc tostring `v', replace

    replace `v' = strtrim(`v')
	}
	
    * Remove trailing ".0" artefacts and zero-pad FIPS to 5 digits
    replace fips = regexr(fips, "\.0+$", "")
    replace fips = substr("00000" + fips, length("00000" + fips) - 4, 5)

    order year fips state county
    save "`temp'/renamed_places_`y'.dta", replace
    local nsaved = `nsaved' + 1
}

di as result "cl_01_places_standardize completed."
log close
