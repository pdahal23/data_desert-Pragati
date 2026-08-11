*===============================================================================
* Project: Data Dashboard
* Author : Pragati Dahal
* Date   : 02.05.2026
* Purpose: Create final dataset
*===============================================================================

version 17
set more off

*-------------------------------------------------------------------------------
* PROJECT ROOT
*-------------------------------------------------------------------------------
global PROJROOT "/Users/pragatidahal/05_vvn_insights"
cd "$PROJROOT"
capture mkdir log
capture log close _all
log using "log/_master.log", replace text

*-------------------------------------------------------------------------------
* CLEANING PIPELINE
*-------------------------------------------------------------------------------
do "programs/cl_00_fcc_tiers_import.do"
do "programs/cl_01_fcc_tiers_standardize.do"


do "programs/cl_00_fcc_connections_import.do"
do "programs/cl_01_fcc_connections_standardize.do"

do "programs/cl_02_fcc_post2008_construct.do"

do "programs/cl_03_fcc_post2008_finalize.do"

do "programs/cl_00_chr_import.do"
do "programs/cl_01_chr_standardize.do"
do "programs/cl_02_chr_construct.do"
do "programs/cl_03_chr_finalize.do"

do "programs/cl_00_clh_import.do"
do "programs/cl_01_clh_standardize.do"
do "programs/cl_02_clh_construct.do"
do "programs/cl_03_clh_finalize.do"

do "programs/cl_00_rucc_import.do"
do "programs/cl_01_rucc_standardize.do"
do "programs/cl_02_rucc_construct.do"
do "programs/cl_03_rucc_finalize.do"


do "programs/cl_00_places_import.do"
do "programs/cl_01_places_standardize.do"
do "programs/cl_02_places_construct.do"
do "programs/cl_03_places_finalize.do"

do "programs/cl_01_acs_standardize.do"
do "programs/cl_02_acs_construct.do"
do "programs/cl_03_acs_finalize.do"

do "programs/cl_04_merge_panel.do"

di as result "Master pipeline finished successfully."
capture log close _all


