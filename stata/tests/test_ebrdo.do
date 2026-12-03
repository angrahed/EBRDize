*! test_ebrdo.do  --  assertion-based test suite for the ebrdo command
* Run in batch:  stata-mp -b do tests/test_ebrdo.do   (then inspect the .log)

clear all
set more off

* Put the package directory on the adopath. Run this do-file from the stata/ folder
* (e.g. `stata-mp -b do tests/test_ebrdo.do`) so the package and its .dta are found.
local here = subinstr("`c(pwd)'", "/tests", "", .)
adopath ++ "`here'"

* =====================================================================
display as text _n "{hline 60}" _n "TEST 1: core classification (default comparators)" _n "{hline 60}"
clear
input str30 country byte exp_coo str40 exp_name str40 exp_reg str40 exp_tr str40 exp_cmb
"Kazakhstan"   1 "Kazakhstan"          "Central Asia"                         "Central Asia"         ""
"KAZ"          1 "Kazakhstan"          "Central Asia"                         "Central Asia"         ""
"KZ"           1 "Kazakhstan"          "Central Asia"                         "Central Asia"         ""
"Germany"      0 "Germany"             "Advanced Europe"                      "Advanced Europe"      "Advanced Europe"
"USA"          0 "United States"       ""                                     ""                     ""
"Ireland"      0 "Ireland"             ""                                     ""                     ""
"Kosovo"       1 "Kosovo"              "South-eastern Europe"                 "Western Balkans"      "EBRD Emerging Europe"
"XKX"          1 "Kosovo"              "South-eastern Europe"                 "Western Balkans"      "EBRD Emerging Europe"
"BGR"          1 "Bulgaria"            "South-eastern Europe"                 "EBRD-EU"              "EBRD-EU"
"CZE"          0 "Czechia"             ""                                     ""                     ""
"TWN"          0 "Taipei China"        ""                                     ""                     ""
"HKG"          0 "Hong Kong SAR"       ""                                     ""                     ""
"PSE"          1 "West Bank and Gaza"  "Southern and Eastern Mediterranean"   "Southern and Eastern Mediterranean" ""
"CHN"          0 "China"               ""                                     ""                     "IMF EMMIEs"
"BGD"          0 "Bangladesh"          ""                                     ""                     "IMF LIDCs"
"Wakanda"      . ""                    ""                                     ""                     ""
end

ebrdo country
assert ebrd_coo         == exp_coo
assert ebrd_name        == exp_name
assert ebrd_region      == exp_reg
assert transition_group == exp_tr
assert combined_group   == exp_cmb
display as result "TEST 1 PASSED"

* =====================================================================
display as text _n "TEST 2: Unicode and apostrophe spellings"
clear
input str10 iso
"TUR"
"CIV"
end
ebrdo iso
assert ebrd_name == "Türkiye"        if iso == "TUR"
assert ebrd_region == "Türkiye"      if iso == "TUR"
assert ebrd_name == `"Côte d'Ivoire"' if iso == "CIV"
assert ebrd_region == "Sub-Saharan Africa" if iso == "CIV"
display as result "TEST 2 PASSED"

* =====================================================================
display as text _n "TEST 3: comparators() option and abbreviate"
clear
input str10 iso
"USA"
"JPN"
"HRV"
"ARM"
end
ebrdo iso, comparators("Advanced Economies") abbreviate
assert ebrd_region == "Advanced Economies" if inlist(iso,"USA","JPN")
assert ebrd_region == "CEB"                 if iso == "HRV"
assert ebrd_region == "EEC"                 if iso == "ARM"
display as result "TEST 3 PASSED"

* =====================================================================
display as text _n "TEST 4: combined advanced() bucket"
clear
input str10 iso
"USA"
end
ebrdo iso, advanced("Advanced Economies")
assert combined_group == "Advanced Economies" if iso == "USA"
display as result "TEST 4 PASSED"

* =====================================================================
display as text _n "TEST 5: conflict detection"
clear
input str10 iso
"DEU"
end
capture ebrdo iso, comparators("Advanced Europe" "Advanced Economies")
assert _rc != 0
* disjoint selection must NOT error
clear
input str10 iso
"CHN"
"BGD"
end
capture ebrdo iso, comparators("IMF EMMIEs" "IMF LIDCs")
assert _rc == 0
assert ebrd_region == "IMF EMMIEs" if iso == "CHN"
assert ebrd_region == "IMF LIDCs"  if iso == "BGD"
display as result "TEST 5 PASSED"

* =====================================================================
display as text _n "TEST 6: replace, prefix, iso3 options"
clear
input str10 iso
"KAZ"
"DEU"
end
ebrdo iso, iso3(myiso)
assert myiso == "KAZ" if iso == "KAZ"
* re-running without replace must error
capture ebrdo iso
assert _rc != 0
* with replace it must succeed
ebrdo iso, replace
assert ebrd_coo == 1 if iso == "KAZ"
* prefix
ebrdo iso, prefix(x_)
assert x_ebrd_coo == 1 if iso == "KAZ"
display as result "TEST 6 PASSED"

* =====================================================================
display as text _n "TEST 7: unknown comparator group errors"
clear
input str10 iso
"DEU"
end
capture ebrdo iso, comparators("Not A Group")
assert _rc != 0
display as result "TEST 7 PASSED"

* =====================================================================
display as text _n "TEST 8: replace preserves a colliding input column (C2)"
clear
input str20 ebrd_name
"Kazakhstan"
"Germany"
end
capture ebrdo ebrd_name, replace
assert _rc == 0
assert _N == 2
assert ebrd_coo == 1 in 1
assert ebrd_coo == 0 in 2
display as result "TEST 8 PASSED"

* =====================================================================
display as text _n "TEST 9: conflict error leaves data and order intact (C3)"
clear
input str10 iso
"DEU"
"KAZ"
"USA"
end
gen long origrow = _n
capture ebrdo iso, comparators("Advanced Europe" "Advanced Economies")
assert _rc != 0
assert origrow == _n            // row order untouched
assert _N == 3
capture confirm variable ebrdo_key
assert _rc != 0                 // no leftover temp vars
capture confirm variable xw_iso3
assert _rc != 0
* data-independent: errors even when no conflicting country is present
clear
input str10 iso
"KAZ"
end
capture ebrdo iso, comparators("Advanced Europe" "Advanced Economies")
assert _rc != 0
display as result "TEST 9 PASSED"

* =====================================================================
display as text _n "TEST 10: encoded (value-labeled) input resolves (M2)"
clear
input str20 cname
"Kazakhstan"
"Germany"
end
encode cname, gen(cnum)
ebrdo cnum
assert ebrd_coo == 1 in 1
assert ebrd_coo == 0 in 2
display as result "TEST 10 PASSED"

* =====================================================================
display as text _n "TEST 11: comparators trimming and empty default (M4)"
clear
input str10 iso
"DEU"
end
ebrdo iso, comparators("  Advanced Europe  ")
assert ebrd_region == "Advanced Europe"
ebrdo iso, comparators("") replace
assert ebrd_region == "Advanced Europe"   // empty -> default
display as result "TEST 11 PASSED"

* =====================================================================
display as text _n "TEST 12: iso3() collision and if/in rejected (S4/S3)"
clear
input str10 iso
"KAZ"
end
capture ebrdo iso, iso3(ebrd_coo)
assert _rc != 0
ebrdo iso, iso3(myiso)
assert myiso == "KAZ"
capture ebrdo iso if iso == "KAZ"
assert _rc != 0
capture ebrdo iso in 1
assert _rc != 0
display as result "TEST 12 PASSED"

* =====================================================================
display as text _n "TEST 13: broadened official-name matching (S5)"
clear
input str40 cname
"Republic of Korea"
"Russian Federation"
"United Republic of Tanzania"
"Palestine"
"Ivory Coast"
end
ebrdo cname
assert ebrd_name == "Russia" in 2
assert ebrd_coo == 0 in 1                  // Korea, not a COO, but resolved
assert ebrd_name == "Tanzania" in 3
assert ebrd_name == "West Bank and Gaza" in 4   // curated alias (regex-only in R/Julia)
assert ebrd_coo == 1 in 5
assert ebrd_name == `"Côte d'Ivoire"' in 5
display as result "TEST 13 PASSED"

* =====================================================================
display as text _n "TEST 14: sort order/marker preserved (S1)"
clear
input str10 iso
"USA"
"KAZ"
"DEU"
end
sort iso
ebrdo iso
assert "`: sortedby'" == "iso"
display as result "TEST 14 PASSED"

* =====================================================================
* UVK (IMF) and KSV (World Bank microdata) for Kosovo, WBG (IMF) for West Bank and
* Gaza, ROM (Romania's ISO alpha-3 code until 2002); the long Kosovo spellings the other
* ports match by pattern; ISO-numeric codes written with leading zeros.
display as text _n "TEST 15: non-ISO codes, long Kosovo spellings, zero-padded numerics"
clear
input str40 country byte exp_coo str40 exp_name
"UVK"                          1 "Kosovo"
"KSV"                          1 "Kosovo"
"WBG"                          1 "West Bank and Gaza"
"ROM"                          1 "Romania"
"Kosovo (under UNSCR 1244)"    1 "Kosovo"
"Kosovo under UNSCR 1244/99"   1 "Kosovo"
"Kosovo, Republic of"          1 "Kosovo"
"Kosovo, Rep."                 1 "Kosovo"
"Rep. of Kosovo"               1 "Kosovo"
"kosovo (unscr 1244)"          1 "Kosovo"
"008"                          1 "Albania"
"Yugoslavia"                   . ""
end
ebrdo country
assert ebrd_coo  == exp_coo
assert ebrd_name == exp_name
assert transition_group == "Western Balkans" if ebrd_name == "Kosovo"
display as result "TEST 15 PASSED"

* =====================================================================
display as text _n "TEST 16: out-of-range numerics are unresolved, not an error"
clear
input double code
398
1e30
12345
end
capture noisily ebrdo code
assert _rc == 0
assert ebrd_coo == 1 in 1
assert missing(ebrd_coo) in 2
assert missing(ebrd_coo) in 3
clear
input str30 code
"KAZ"
"99999999999999999999"
end
capture noisily ebrdo code
assert _rc == 0
assert ebrd_coo == 1 in 1
assert missing(ebrd_coo) in 2
display as result "TEST 16 PASSED"

display as result _n "{hline 60}" _n "ALL TESTS PASSED" _n "{hline 60}"
