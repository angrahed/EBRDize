{smcl}
{* *! version 0.2.0  ebrdo}{...}
{viewerjumpto "Syntax" "ebrdo##syntax"}{...}
{viewerjumpto "Description" "ebrdo##description"}{...}
{viewerjumpto "Options" "ebrdo##options"}{...}
{viewerjumpto "Remarks" "ebrdo##remarks"}{...}
{viewerjumpto "Examples" "ebrdo##examples"}{...}
{viewerjumpto "Author" "ebrdo##author"}{...}
{title:Title}

{phang}
{bf:ebrdo} {hline 2} Harmonize countries in the EBRD style


{marker syntax}{...}
{title:Syntax}

{p 8 15 2}
{cmd:ebrdo} {varname} [{cmd:,} {opt com:parators("namelist")}
{opt adv:anced("name")} {opt abbr:eviate} {opt pre:fix(name)}
{opt iso3(newvar)} {opt replace}]

{pstd}
{it:varname} is a variable holding a country identifier in any of ISO 3166
alpha-2, alpha-3, numeric, or country-name form.


{marker description}{...}
{title:Description}

{pstd}
{cmd:ebrdo} harmonizes the country variable {it:varname} and adds five
variables to the dataset in memory, classifying each country in the style of
the European Bank for Reconstruction and Development (EBRD):

{p2colset 9 28 30 2}{...}
{p2col:{bf:ebrd_coo}}1 if the country is an EBRD Country of Operation, 0 if it
resolves to another country, and missing ({cmd:.}) if it cannot be resolved{p_end}
{p2col:{bf:ebrd_name}}EBRD-spelled English country name (e.g. Czechia, T{c u:}rkiye,
Taipei China, Hong Kong SAR){p_end}
{p2col:{bf:ebrd_region}}official EBRD region group{p_end}
{p2col:{bf:transition_group}}grouping used in the EBRD {it:Transition Report}{p_end}
{p2col:{bf:combined_group}}a single combined grouping{p_end}
{p2colreset}{...}

{pstd}
Resolution is done with a bundled crosswalk (ISO codes plus a large
alternate-name dictionary); it requires no external commands. Non-COO countries
may be placed into comparator groups, controlled by {opt comparators()}.
{cmd:ebrdo} is the Stata companion to the Julia ({cmd:EBRDo.jl}) and R
({cmd:EBRDo}) packages.


{marker options}{...}
{title:Options}

{phang}
{opt comparators("namelist")} is a space-separated list of double-quoted
comparator group names to place non-COO countries into, for the
{bf:ebrd_region} and {bf:transition_group} columns. The default is
{cmd:"Advanced Europe"}. A country not in any selected group is left missing.
Ireland is always excluded. Overlapping selections raise an error. Valid names:

{p 12 12 2}
{cmd:"Advanced Europe"}, {cmd:"Advanced Economies"},
{cmd:"IMF Advanced Economies"}, {cmd:"IMF EMDEs"}, {cmd:"IMF EMMIEs"},
{cmd:"IMF LIDCs"}, {cmd:"EBRD Emerging Europe"}.

{phang}
{opt advanced("name")} chooses which advanced bucket {bf:combined_group} uses:
{cmd:"Advanced Europe"} (default), {cmd:"Advanced Economies"}, or
{cmd:"IMF Advanced Economies"}.

{phang}
{opt abbreviate} shortens the long EBRD region labels to {bf:CEB}, {bf:EEC},
{bf:SEMED}, and {bf:SSA}.

{phang}
{opt prefix(name)} prepends {it:name} to each created variable name.

{phang}
{opt iso3(newvar)} additionally saves the resolved ISO3 code in {it:newvar}.

{phang}
{opt replace} overwrites the created variables if they already exist.


{marker remarks}{...}
{title:Remarks}

{pstd}
Matching is case-insensitive and accent-insensitive. Kosovo has no official
ISO3 code; {cmd:ebrdo} adopts {cmd:KOS} and accepts the common aliases
{cmd:XKX}, {cmd:XK}, {cmd:KV}, {cmd:RKS}, {cmd:UVK} (IMF), {cmd:KSV} (World Bank),
{cmd:"Kosovo"} and the common long forms such as {cmd:"Kosovo (under UNSCR 1244)"}
and {cmd:"Kosovo, Rep."}. {cmd:WBG} (the IMF's code for West Bank and Gaza) and
{cmd:ROM} (Romania's ISO code until 2002) are accepted too. Missing/unresolved
values are returned as {cmd:.} ({bf:ebrd_coo}) and {cmd:""} (the string
variables). Stata 14 or later is required for the accented names.

{pstd}
A numeric {it:varname} is read as its ISO-3166 numeric code, unless it carries a
value label (e.g. from {help encode:encode}), in which case the labels are decoded
and matched as names. {cmd:ebrdo} classifies all observations ({bf:if}/{bf:in}/
{bf:by:} are not supported), preserves the data's sort order, and leaves the data
unchanged if it errors (e.g. on overlapping {opt comparators()}).


{marker examples}{...}
{title:Examples}

{pstd}Add all five columns, auto-detecting the form of {cmd:country}:{p_end}
{phang2}{cmd:. ebrdo country}{p_end}

{pstd}Use a different comparator group and abbreviate region labels:{p_end}
{phang2}{cmd:. ebrdo iso3, comparators("Advanced Economies") abbreviate}{p_end}

{pstd}Select two disjoint comparator groups and also keep the ISO3 code:{p_end}
{phang2}{cmd:. ebrdo country, comparators("IMF EMMIEs" "IMF LIDCs") iso3(iso3c)}{p_end}


{marker author}{...}
{title:Author}

{pstd}Anton Grahed.{p_end}
{pstd}Part of the EBRDo family of packages (Julia, R, Stata).{p_end}
