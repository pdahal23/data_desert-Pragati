*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-06-23
* Purpose: Standardize CLH variable names, ID variables, drop territories
*          ID convention: fips (str5), state_fips (str2), county_fips (str3),
*                         state (str), county (str), year (int)
* Input  : data/outcome/_temp/raw_clh_YYYY.dta
* Output : data/outcome/_temp/renamed_clh_YYYY.dta
*===============================================================================
version 17
set more off
capture log close _all
log using "log/cl_01_clh_standardize.log", replace text

local temp "$PROJROOT/data/outcome/_temp"

*---------------------------------------------------------------
* PASS 1: Build union of all variable names across all years
*         Use 2018 (most columns) as type reference
*---------------------------------------------------------------
local master_vars ""

forvalues y = 2009/2023 {
    capture confirm file "`temp'/raw_clh_`y'.dta"
    if _rc continue
    use "`temp'/raw_clh_`y'.dta", clear
    rename *, lower
    ds
    local yr_vars `r(varlist)'
    local master_vars : list master_vars | yr_vars
}

* Store types from 2018 (richest year)
use "`temp'/raw_clh_2018.dta", clear
rename *, lower
local i 0
foreach v of local master_vars {
    local ++i
    local varname_`i' `v'
    capture local vartype_`i' : type `v'
    if _rc local vartype_`i' double    // not in 2018, default numeric
}
local master_n `i'

di as result "Master variable union: `master_n' variables"

*---------------------------------------------------------------
* PASS 2: Standardize each year
*---------------------------------------------------------------
forvalues yr = 2009/2023 {

    capture confirm file "`temp'/raw_clh_`yr'.dta"
    if _rc {
        di as txt "  Skipping `yr' — file not found"
        continue
    }

    use "`temp'/raw_clh_`yr'.dta", clear

    *--- Lowercase all variable names ---
    rename *, lower

	*--- Destring numeric variables that came in as string ---
    local keepstr year state county region
    ds, has(type string)
    local strvars `r(varlist)'
    local cand : list strvars - keepstr
    foreach v of local cand {
        quietly replace `v' = trim(`v')
        quietly replace `v' = "" if inlist(upper(`v'), ///
            "NA", "N/A", "NULL", "MISSING", ".", "..", "---", "X", "*")
        capture destring `v', replace ignore(", %")
    }

    *--- Second pass: catch any remaining string variables ---
    *    (handles cases like ahrf_hpsa_dentist = "1" vs byte)
    ds, has(type string)
    local strvars2 `r(varlist)'
    local cand2 : list strvars2 - keepstr
    foreach v of local cand2 {
        capture destring `v', replace ignore(", %")
    }
    *--- Pad ALL variables missing in this year with . ---
    forvalues i = 1/`master_n' {
        local v `varname_`i''
        capture confirm variable `v'
        if _rc {
            if substr("`vartype_`i''", 1, 3) == "str" {
                gen `vartype_`i'' `v' = ""
            }
            else {
                gen double `v' = .
            }
            di as txt "    Padded: `v' in `yr'"
        }
    }

    *--- Drop territories (statefips > 56) ---
    drop if statefips > 56 | missing(countyfips)

    *--- Standardize ID variables to project convention ---
    tostring countyfips, replace format("%05.0f")
    tostring statefips,  replace format("%02.0f")

    gen str5 fips        = countyfips
    gen str2 state_fips  = statefips
    gen str3 county_fips = substr(countyfips, 3, 3)

    drop countyfips statefips

    *--- Guard against malformed FIPS ---
    drop if !regexm(fips, "^[0-9][0-9][0-9][0-9][0-9]$")

    *--- Confirm year variable ---
    capture confirm variable year
    if _rc gen int year = `yr'

    order fips state_fips county_fips year
	
	*--- Final cleanup: force any remaining non-ID string vars to numeric ---
    *    import excel sometimes reads numeric cells as string (e.g. ahrf_hpsa_dentist)
    local keepstr fips state_fips county_fips year state county region
    ds, has(type string)
    local finalstr `r(varlist)'
    local finalstr : list finalstr - keepstr
    foreach v of local finalstr {
        quietly replace `v' = "" if inlist(upper(`v'), ///
            "NA", "N/A", "NULL", "MISSING", ".", "..", "---", "X", "*")
        capture destring `v', replace ignore(", %")
        if _rc == 0 di as txt "    Final-pass destringed: `v' in `yr'"
    }

    order fips state_fips county_fips year
    compress
    save "`temp'/renamed_clh_`yr'.dta", replace
	}
	
di as result _n "cl_01_clh_standardize done."
capture log close _all
