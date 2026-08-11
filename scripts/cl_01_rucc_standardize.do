*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-02-15
* Purpose: Standardize RUCC variables across yearly files
*          ID convention: fips (str5), state (str), county (str), rural (byte)
* Input  : data/outcome/_temp/raw_rucc.dta
* Output : data/outcome/_temp/renamed_rucc.dta
*===============================================================================

	version 17
	set more off

	capture log close _all
	log using "log/cl_01_rucc_standardize.log", replace text

	local temp "$PROJROOT/data/outcome/_temp"
	
	    use "`temp'/raw_rucc.dta", clear
		
		capture rename County_Name      county
		capture rename FIPS       		fips
		capture rename State	        state
		capture rename RUCC_2013		rural
		
		gen year = 2013
		
		order year fips state county
		keep  year fips state county rural
    save "`temp'/renamed_rucc.dta", replace
	
	di as result "cl_01_rucc_standardize completed."
	log close
