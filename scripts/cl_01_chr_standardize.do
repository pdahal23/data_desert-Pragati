*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-03-15
* Purpose: Harmonize CHR variable names across years using crosswalk
*          Standardize ID variables to project convention
*          ID convention: fips (str5), state_fips (str2), county_fips (str3),
*                         state (str), county (str), year (int)
* Input  : data/outcome/_temp/raw_chr_YYYY.dta
* Output : data/outcome/_temp/renamed_chr_YYYY.dta
*===============================================================================

version 17
set more off
capture log close _all


log using "log/cl_01_chr_standardize.log", replace text

local temp "$PROJROOT/data/outcome/_temp"
*---------------------------------------------------------------
* 1. Load crosswalk
*---------------------------------------------------------------
use "`temp'/raw_chr_crosswalk.dta", clear
drop if old_name == new_name
tempfile crosswalk
save `crosswalk'

*---------------------------------------------------------------
* 2. Load drop list
*---------------------------------------------------------------
use "`temp'/raw_chr_v_drops.dta", clear
tempfile droplist
save `droplist'

*---------------------------------------------------------------
* 3. Loop over years
*---------------------------------------------------------------
	local keepstr ///
    fips state_fips county_fips ///
    state county year
	
foreach yr of numlist 2010/2025 {

    capture confirm file "`temp'/raw_chr_`yr'.dta"
    if _rc {
        di as txt "  Skipping `yr' — file not found"
        continue
    }


    * --- Load rename pairs ---
    use `crosswalk', clear
    keep if year == `yr'
    local n_rename = _N
    forvalues i = 1/`n_rename' {
        local old`i' = old_name[`i']
        local new`i' = new_name[`i']
    }

    * --- Load drop list ---
    use `droplist', clear
    keep if year == `yr'
    local n_drop = _N
    forvalues i = 1/`n_drop' {
        local drop`i' = old_name[`i']
    }

    * --- Load CHR data ---
    use "`temp'/raw_chr_`yr'.dta", clear

    * Drop v-code header row imported as data (releaseyear == "year")
   capture confirm string variable releaseyear
	if !_rc {
    drop if releaseyear == "year"
	}

    * --- Apply renames ---
    forvalues i = 1/`n_rename' {
    capture rename `old`i'' `new`i''
	}
    * --- Drop duplicate v-code variables ---
    forvalues i = 1/`n_drop' {
    capture drop `drop`i''
	}

    * --- Standardize ID variables ---
    capture rename digitfipscode     fips
    capture rename statefipscode     state_fips
    capture rename countyfipscode    county_fips
    capture rename stateabbreviation state
    capture rename name              county

    foreach v in fips state_fips county_fips {
        capture confirm string variable `v'
        if _rc {
            if "`v'" == "fips"        tostring `v', replace format("%05.0f")
            if "`v'" == "state_fips"  tostring `v', replace format("%02.0f")
            if "`v'" == "county_fips" tostring `v', replace format("%03.0f")
        }
    }
    capture replace fips        = string(real(fips), "%05.0f")        if length(fips) < 5
    capture replace state_fips  = string(real(state_fips), "%02.0f")  if length(state_fips) < 2
    capture replace county_fips = string(real(county_fips), "%03.0f") if length(county_fips) < 3

    drop if !regexm(fips, "^[0-9][0-9][0-9][0-9][0-9]$")

    capture confirm string variable releaseyear
    if !_rc destring releaseyear, replace

    capture confirm variable year
    if _rc gen int year = `yr'

 *   label variable fips        "5-digit FIPS code"       Put in cl_03
 *   label variable state_fips  "State FIPS code"
 *   label variable county_fips "County FIPS code"
 *   label variable state       "State abbreviation"
 *   label variable county      "County name"
 *   label variable year        "CHR release year"

    *-----------------------------------------------------------*
    * Destring numeric variables
    *-----------------------------------------------------------*
	
    ds, has(type string)
    local strvars `r(varlist)'
    local cand : list strvars - keepstr

    foreach v of local cand {
    quietly replace `v' = trim(`v')
    quietly replace `v' = "" if inlist(upper(`v'), ///
        "NA", "N/A", "NULL", "MISSING", ".", "..", "---")
    capture destring `v', replace ignore(",%")
	}

    compress
    save "`temp'/renamed_chr_`yr'.dta", replace
}

di as result _n "cl_01_chr_standardize done."
capture log close _all
