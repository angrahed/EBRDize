*! version 0.2.0  ebrdize : harmonize countries in the EBRD style
*! Anton Grahed

program define ebrdize
    version 14.0
    syntax varname [if] [in] [, COMParators(string asis) ADVanced(string asis) ///
        ABBReviate PREfix(name) ISO3(name) replace ]

    if `"`if'"' != "" | `"`in'"' != "" {
        di as error "ebrdize: {bf:if}/{bf:in} are not allowed; ebrdize classifies all observations."
        exit 198
    }
    local cvar `varlist'
    local presort : sortedby

    * ---- output variable names --------------------------------------------
    local outcoo   `prefix'ebrd_coo
    local outname  `prefix'ebrd_name
    local outreg   `prefix'ebrd_region
    local outtrans `prefix'transition_group
    local outcomb  `prefix'combined_group
    local fixedout `outcoo' `outname' `outreg' `outtrans' `outcomb'
    local outvars `fixedout'
    if "`iso3'" != "" local outvars `outvars' `iso3'

    * iso3() must not collide with one of the five fixed output names
    if "`iso3'" != "" {
        if `: list iso3 in fixedout' {
            di as error "ebrdize: {bf:iso3(`iso3')} collides with an output variable name."
            exit 198
        }
    }

    * ---- existence check (without replace) --------------------------------
    if "`replace'" == "" {
        foreach v of local outvars {
            capture confirm new variable `v'
            if _rc {
                di as error "variable {bf:`v'} already exists; specify {bf:replace}"
                exit 110
            }
        }
    }

    * ---- reserved temporary names -----------------------------------------
    capture confirm new variable ebrdize_key
    if _rc {
        di as error "ebrdize needs a temporary variable {bf:ebrdize_key}; please rename your variable"
        exit 110
    }
    capture ds xw_*
    if "`r(varlist)'" != "" {
        di as error "ebrdize needs temporary variables {bf:xw_*}; please rename your variables"
        exit 110
    }

    * ---- parse comparators (quoted full names, trimmed) -------------------
    local nsel 0
    local rest `"`comparators'"'
    while `"`rest'"' != "" {
        gettoken tok rest : rest
        local tok = ustrtrim(`"`tok'"')
        if `"`tok'"' != "" {
            local ++nsel
            local g`nsel' `"`tok'"'
        }
    }
    if `nsel' == 0 {
        local nsel 1
        local g1 "Advanced Europe"
    }
    local selflags ""
    forvalues i = 1/`nsel' {
        _ebrd_groupflag `"`g`i''"'
        if "`s(flag)'" == "" {
            di as error `"ebrdize: unknown comparator group "`g`i''""'
            di as error `"valid groups: "Advanced Europe" "Advanced Economies" "IMF Advanced Economies" "IMF EMDEs" "IMF EMMIEs" "IMF LIDCs" "EBRD Emerging Europe""'
            exit 198
        }
        local fl`i' `s(flag)'
        local lab`i' `"`s(label)'"'
        local selflags `selflags' `s(flag)'
    }

    * ---- parse advanced (single name) -------------------------------------
    local adv : subinstr local advanced `"""' "", all
    local adv = ustrtrim("`adv'")
    if "`adv'" == "" local adv "Advanced Europe"
    if !inlist("`adv'", "Advanced Europe", "Advanced Economies", "IMF Advanced Economies") {
        di as error `"ebrdize: advanced() must be one of "Advanced Europe" "Advanced Economies" "IMF Advanced Economies""'
        exit 198
    }
    _ebrd_groupflag "`adv'"
    local advflag `s(flag)'
    local advlabel "`adv'"

    * ---- locate the reference datasets ------------------------------------
    * Search the adopath; fall back to the directory holding ebrdize.ado.
    quietly findfile ebrdize_keys.dta
    local xwkeys `"`r(fn)'"'
    if `"`xwkeys'"' == "" {
        quietly findfile ebrdize.ado
        if `"`r(fn)'"' != "" {
            local adodir = substr(`"`r(fn)'"', 1, ///
                length(`"`r(fn)'"') - length("ebrdize.ado"))
            capture confirm file `"`adodir'ebrdize_keys.dta"'
            if !_rc local xwkeys `"`adodir'ebrdize_keys.dta"'
        }
    }
    if `"`xwkeys'"' == "" {
        di as error "ebrdize: reference dataset {bf:ebrdize_keys.dta} not found."
        di as error `"Put the package directory on the adopath, e.g.:"'
        di as error `"    {bf:adopath ++ "<path to EBRDize/stata>"}"'
        exit 601
    }
    local xwdir = substr(`"`xwkeys'"', 1, ///
        length(`"`xwkeys'"') - length("ebrdize_keys.dta"))
    local xwclass `"`xwdir'ebrdize_class.dta"'
    capture confirm file `"`xwclass'"'
    if _rc {
        quietly findfile ebrdize_class.dta
        local xwclass `"`r(fn)'"'
    }
    if `"`xwclass'"' == "" {
        di as error "ebrdize: reference dataset {bf:ebrdize_class.dta} not found."
        exit 601
    }

    * ---- conflict detection, BEFORE touching the user's data --------------
    * Overlap is a property of the group definitions, not the user's data, so it is
    * checked against the reference table (preserved/restored, never mutating the data).
    if `nsel' > 1 {
        preserve
        quietly use `"`xwclass'"', clear
        tempvar nhit
        quietly egen `nhit' = rowtotal(`selflags')
        quietly count if `nhit' > 1
        local nconf = r(N)
        if `nconf' > 0 {
            quietly levelsof xw_iso3 if `nhit' > 1, local(bad) clean
        }
        restore
        if `nconf' > 0 {
            di as error "ebrdize: comparator groups overlap; each country may fall in at most one selected group."
            foreach b of local bad {
                di as error "    conflict: `b'"
            }
            exit 198
        }
    }

    * ---- build the lookup key (before any drop, so a colliding input survives) --
    tempvar order key
    quietly gen long `order' = _n
    capture confirm string variable `cvar'
    if _rc {
        local vlab : value label `cvar'
        if "`vlab'" != "" {
            tempvar dec
            quietly decode `cvar', gen(`dec')          // value-labeled numeric -> names
            quietly gen `key' = ustrlower(ustrtrim(`dec'))
        }
        else {
            quietly gen `key' = ustrlower(ustrtrim(strofreal(`cvar', "%18.0g")))
        }
    }
    else {
        quietly gen `key' = ustrlower(ustrtrim(`cvar'))
    }
    rename `key' ebrdize_key

    * now that the input is captured, overwriting outputs is safe (even if the country
    * variable's own name collides with an output name)
    if "`replace'" != "" {
        foreach v of local outvars {
            capture drop `v'
        }
    }

    * ---- merge: key -> ISO3 -> classification -----------------------------
    quietly merge m:1 ebrdize_key using `"`xwkeys'"', ///
        keep(master match) keepusing(xw_iso3) nogenerate
    quietly merge m:1 xw_iso3 using `"`xwclass'"', ///
        keep(master match) nogenerate keepusing(xw_coo xw_name xw_region ///
        xw_trans xw_adv_eur xw_adv_econ xw_imf_ae xw_imf_emde xw_imf_emmie ///
        xw_imf_lidc xw_ebrd_eu xw_emerg_eur)

    * ---- build outputs ----------------------------------------------------
    quietly {
        gen byte `outcoo' = xw_coo
        gen strL `outname' = xw_name
        gen strL `outreg'  = xw_region
        gen strL `outtrans' = xw_trans
        forvalues i = 1/`nsel' {
            replace `outreg' = `"`lab`i''"' if `fl`i'' == 1 & `outreg' == "" & !missing(xw_iso3)
            replace `outtrans' = `"`lab`i''"' if `fl`i'' == 1 & `outtrans' == "" & !missing(xw_iso3)
        }
        gen strL `outcomb' = ""
        replace `outcomb' = "EBRD-EU"              if xw_ebrd_eu == 1   & `outcomb' == ""
        replace `outcomb' = "EBRD Emerging Europe" if xw_emerg_eur == 1 & `outcomb' == ""
        replace `outcomb' = `"`advlabel'"'         if `advflag' == 1    & `outcomb' == ""
        replace `outcomb' = "IMF EMMIEs"           if xw_imf_emmie == 1 & `outcomb' == ""
        replace `outcomb' = "IMF LIDCs"            if xw_imf_lidc == 1  & `outcomb' == ""
        if "`iso3'" != "" gen str3 `iso3' = xw_iso3
    }

    * ---- abbreviate region labels -----------------------------------------
    if "`abbreviate'" != "" {
        foreach v in `outreg' `outtrans' {
            quietly replace `v' = "CEB"   if `v' == "Central Europe and the Baltic states"
            quietly replace `v' = "EEC"   if `v' == "Eastern Europe and the Caucasus"
            quietly replace `v' = "SEMED" if `v' == "Southern and Eastern Mediterranean"
            quietly replace `v' = "SSA"   if `v' == "Sub-Saharan Africa"
        }
    }

    * ---- labels, cleanup, restore order -----------------------------------
    label variable `outcoo'   "EBRD Country of Operation (1/0)"
    label variable `outname'  "EBRD-spelled country name"
    label variable `outreg'   "EBRD region group"
    label variable `outtrans' "EBRD Transition Report group"
    label variable `outcomb'  "EBRD combined group"

    quietly compress `outname' `outreg' `outtrans' `outcomb'
    capture drop xw_*
    drop ebrdize_key
    if "`presort'" != "" {
        sort `presort'
    }
    else {
        sort `order'
    }

    * ---- summary ----------------------------------------------------------
    quietly count if missing(`outcoo')
    local nun = r(N)
    quietly count
    local nclass = r(N) - `nun'
    di as text "ebrdize: classified " as result `nclass' as text " of " ///
        as result r(N) as text " observations (" as result `nun' as text " unresolved)."
end

* helper: map a full group name to its crosswalk flag variable + canonical label
program define _ebrd_groupflag, sclass
    args name
    sreturn clear
    if      `"`name'"' == "Advanced Europe"         sreturn local flag xw_adv_eur
    else if `"`name'"' == "Advanced Economies"      sreturn local flag xw_adv_econ
    else if `"`name'"' == "IMF Advanced Economies"  sreturn local flag xw_imf_ae
    else if `"`name'"' == "IMF EMDEs"               sreturn local flag xw_imf_emde
    else if `"`name'"' == "IMF EMMIEs"              sreturn local flag xw_imf_emmie
    else if `"`name'"' == "IMF LIDCs"               sreturn local flag xw_imf_lidc
    else if `"`name'"' == "EBRD Emerging Europe"    sreturn local flag xw_emerg_eur
    sreturn local label `"`name'"'
end
