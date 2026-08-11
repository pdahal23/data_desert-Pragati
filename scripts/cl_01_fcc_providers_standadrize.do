*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-02-11
* Purpose: Standardize variable names across all FCC files

* Input  :  data/outcome/_temp/raw_holding_companies.dta		  
			
* Output : data/outcome/_temp/renamed_holding_companies.dta
*===============================================================================


log using "log/cl_01_fcc_providers_standarize.log", replace text

local src "$PROJROOT/data/outcome/_temp"
local out "$PROJROOT/data/outcome/_temp"


forvalues y = 1999/2008 {
    foreach mm in 06 12 {

        * Skip non-existent periods
        if (`y' == 1999 & "`mm'" == "06") continue
        if (`y' == 2008 & "`mm'" == "12") continue

        local in  "`src'/raw_holding_companies_`mm'_`y'.dta"
        local out "`out'/renamed_holding_companies_`mm'_`y'.dta"

        * Skip missing files
        capture confirm file "`in'"
        if _rc {
            di as txt "skip (missing): `in'"
            continue
        }

        use "`in'", clear

        *-------------------------------------------------------
        * Standardize state variable
        *-------------------------------------------------------
        capture confirm variable state
        if _rc {
            foreach v in State state_name statename ///
                         Stateabbreviation StateAbbreviation {

                capture confirm variable `v'

                if !_rc {
                    rename `v' state
                    continue, break
                }
            }
        }

        capture confirm variable state
        if _rc gen str2 state = ""



        *-------------------------------------------------------
        * Standardize holding company count
        *-------------------------------------------------------
        capture rename NumberofHoldingCompanies n_holding_companies
        capture rename numberofholdingcompanies n_holding_companies



        *-------------------------------------------------------
        * Standardize ZIP code variable name
        *-------------------------------------------------------
        capture confirm variable zipcode

        if _rc {
            foreach z in zip ZIP Zipcode ZipCode zip_code {

                capture confirm variable `z'

                if !_rc {
                    rename `z' zipcode
                    continue, break
                }
            }
        }



        *-------------------------------------------------------
        * Standardize ZIP code format
        *-------------------------------------------------------
        capture confirm variable zipcode

        if !_rc {

            capture confirm string variable zipcode

            if _rc {
                tostring zipcode, replace format("%05.0f")
            }

            replace zipcode = ///
                string(real(zipcode), "%05.0f") ///
                if length(zipcode) < 5
        }



        *-------------------------------------------------------
        * Clean text fields
        *-------------------------------------------------------
        replace state = strtrim(state)

        capture replace zipcode = strtrim(zipcode)

        capture replace n_holding_companies = ///
            strtrim(n_holding_companies)



        *-------------------------------------------------------
        * Drop blank rows from XLS imports
        *-------------------------------------------------------
        gen byte _blank = missing(state)

        capture replace _blank = ///
            _blank & missing(zipcode)

        capture replace _blank = ///
            _blank & missing(n_holding_companies)

        drop if _blank
        drop _blank



        *-------------------------------------------------------
        * Add time identifiers
        *-------------------------------------------------------
        capture drop year
        capture drop month

        gen int  year  = `y'
        gen byte month = real("`mm'")



        *-------------------------------------------------------
        * Keep standardized schema
        *-------------------------------------------------------
        capture confirm variable zipcode
        local has_zip = !_rc

        capture confirm variable n_holding_companies
        local has_nhc = !_rc

        if `has_nhc' & `has_zip' {
            keep year month state zipcode n_holding_companies
        }
        else if `has_nhc' {
            keep year month state n_holding_companies
        }
        else if `has_zip' {
            keep year month state zipcode
        }
        else {
            keep year month state
        }

        order year month state, first



        *-------------------------------------------------------
        * Validation checks
        *-------------------------------------------------------
        assert !missing(year)
        assert !missing(month)
        assert !missing(state)

        if `has_zip' {
            assert !missing(zipcode)
        }



        *-------------------------------------------------------
        * Save standardized dataset
        *-------------------------------------------------------
        save "`out'", replace

        di as result "saved: `out'"
    }
}

di as result _n "cl_01_fcc_providers_standarize done."
capture log close _all
