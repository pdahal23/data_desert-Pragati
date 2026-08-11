*===============================================================================
* Project:  Data Dashboard
* Author : Pragati Dahal
* Date   : 2026-02-11
* Purpose: Import FCC source files and save raw .dta files to data/outcome/_temp
* Sources:  form-477-data-zip-codes-number-high-speed-service-providers (1999-2008)
*===============================================================================

version 17
set more off
capture log close _all
	

log using "log/cl_00_fcc_providers_import.log", replace text

local src "$PROJROOT/data/source/fcc"
local out "$PROJROOT/data/outcome/_temp"
capture mkdir "data/outcome"
capture mkdir "`out'"


*---------------------------------------------------------------
* 1. Holding companies from XLS (1999–2004) * means 1–3 providers
*---------------------------------------------------------------
local files "hzip1299_revised.xls hzip0600_revised.xls hzip1200_revised.xls hzip0601_revised.xls HZIP1201.XLS HZIP0602.XLS HZIP1202.XLS HZIP0603.XLS                                                              HZIP1203.XLS HZIP0604.XLS HZIP1204.XLS"
local mms   "12 06 12 06 12 06 12 06 12 06 12"
local years "1999 2000 2000 2001 2001 2002 2002 2003 2003 2004 2004"

forvalues i = 1/11 {
    local infile : word `i' of `files'
    local mm     : word `i' of `mms'
    local yyyy   : word `i' of `years'
    import excel "`src'/`infile'", clear cellrange(A2) firstrow
    save "`out'/raw_holding_companies_`mm'_`yyyy'.dta", replace
}

*---------------------------------------------------------------
* 2. Holding companies from PDF (2005–2008) * means 1–3 providers
*---------------------------------------------------------------
local pdftotext "/opt/homebrew/bin/pdftotext"
local pdfs : dir "`src'" files "hzip*.pdf"

foreach f of local pdfs {
    local code = substr(subinstr("`f'", ".pdf", "", .), 5, 4)
    local mm   = substr("`code'", 1, 2)
    local yyyy = "20`=substr("`code'", 3, 2)'"
	
    shell "`pdftotext'" -layout "`src'/`f'" "`out'/tmp_pdf.txt"
    infix str244 line 1-244 using "`out'/tmp_pdf.txt", clear
    replace line = subinstr(line, char(12), "", .)
    replace line = itrim(strtrim(line))
    keep if regexm(line, "^[A-Z][A-Z] [0-9][0-9][0-9][0-9][0-9] ([0-9]+|[*])$")
    split line, parse(" ") gen(tok)
    rename (tok1 tok2 tok3) (Stateabbreviation ZipCode NumberofHoldingCompanies)
    keep Stateabbreviation ZipCode NumberofHoldingCompanies
    save "`out'/raw_holding_companies_`mm'_`yyyy'.dta", replace
    erase "`out'/tmp_pdf.txt"
}

di as result _n "cl_00_fcc_providers_import done."
capture log close _all
