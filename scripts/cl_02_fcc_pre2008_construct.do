*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-02-11
* Purpose: Append pre-2008 holding companies
*          
*===============================================================================

version 17
set more off
capture log close _all

log using "log/cl_02_fcc_pre2008_construct.log", replace text

local temp "$PROJROOT/data/outcome/_temp"

* 3. Append holding companies (pre-2008)
local loaded_first 0

forvalues y = 1999/2008 {
    foreach mm in 06 12 {
        if (`y' == 1999 & "`mm'" == "06") continue
        if (`y' == 2008 & "`mm'" == "12") continue

        local f "`temp'/renamed_holding_companies_`mm'_`y'.dta"
        capture confirm file "`f'"
        if _rc {
            di as txt "skip (missing): `f'"
            continue
        }

        if `loaded_first' == 0 {
            use "`f'", clear
            local loaded_first 1
        }
        else {
            append using "`f'"
        }
    }
}

if `loaded_first' == 0 {
    di as error "No holding company files found."
    log close
    exit 498
}

sort year month state
save "`temp'/constructed_FCC_pre_2008.dta", replace

