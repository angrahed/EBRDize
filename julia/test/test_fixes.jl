using EBRDo
using Test

@testset "fixes: mixed-scheme + case/accent/whitespace" begin
    @test is_ebrd_coo(["KZ", "KAZ", "Kazakhstan"]; warn = false) == [1, 1, 1]
    @test is_ebrd_coo("kaz") == 1
    @test is_ebrd_coo("  KAZ  ") == 1
    @test is_ebrd_coo("kazakhstan") == 1
    @test ebrd_name("cote d'ivoire") == "Côte d'Ivoire"
    @test ebrd_name("Cote d'Ivoire") == "Côte d'Ivoire"
    @test is_ebrd_coo("KOSOVO") == 1
end

@testset "fixes: no crash + round-trip spellings" begin
    @test is_ebrd_coo("Palestine") == 1
    @test ebrd_name("Macau") == "Macao SAR"
    @test is_ebrd_coo("Kyrgyz Republic") == 1
    @test ebrd_name("Kyrgyz Republic") == "Kyrgyz Republic"
    @test ebrd_name("West Bank and Gaza") == "West Bank and Gaza"
    @test ebrd_name("Taipei China") == "Taipei China"
    @test ebrd_name("Hong Kong SAR") == "Hong Kong SAR"
    nm = ebrd_name(["KGZ", "PSE", "TWN", "HKG", "CZE", "TUR"])
    @test is_ebrd_coo(nm) == [1, 1, 0, 0, 0, 1]
end

@testset "fixes: numeric as ISO-numeric only" begin
    @test is_ebrd_coo(398) == 1                      # KAZ
    @test is_ebrd_coo(276) == 0                      # DEU
    @test ismissing(is_ebrd_coo(2020; warn = false)) # a year
    @test ismissing(is_ebrd_coo(true; warn = false)) # no longer CoW -> Armenia
end

@testset "fixes: comparator dedup / lazy validation / non-string" begin
    @test ebrd_region("DEU"; comparators = ["Advanced Europe", "Advanced Europe"]) ==
          "Advanced Europe"
    nt = (iso3c = ["KAZ"],)
    @test ebrdo(nt, :iso3c; columns = (:coo,),
        comparators = ["IMF EMDEs", "IMF EMMIEs"]) isa NamedTuple
    @test ebrdo(nt, :iso3c; columns = (:combined,),
        comparators = ["IMF EMDEs", "IMF EMMIEs"]) isa NamedTuple
    @test_throws ArgumentError ebrd_region("DEU"; comparators = ["IMF EMDEs", "IMF EMMIEs"])
    @test_throws ArgumentError ebrd_region("DEU"; comparators = [:x])
end

@testset "fixes: overwrite warning" begin
    nt = (iso3c = ["KAZ"], ebrd_coo = [999])
    @test_logs (:warn,) match_mode=:any ebrdo(nt, :iso3c)
end

# Stand-in for a `CategoricalValue` (CategoricalArrays is not a test dependency): text
# that is not an `AbstractString`.
struct Label
    s::String
end
Base.print(io::IO, l::Label) = print(io, l.s)

@testset "fixes: text that is not an AbstractString (categorical columns)" begin
    x = Label.(["Kazakhstan", "Germany", "XKX", "kaz", " POL "])
    @test is_ebrd_coo(x) == [1, 0, 1, 1, 1]
    @test ebrd_name(x) == ["Kazakhstan", "Germany", "Kosovo", "Kazakhstan", "Poland"]
    @test ebrdo((country = x,), :country).ebrd_coo == [1, 0, 1, 1, 1]
    @test is_ebrd_coo([:KAZ, :DEU]) == [1, 0]
end

@testset "fixes: out-of-range numerics are unresolved, not an error" begin
    @test isequal(is_ebrd_coo(["KAZ", "99999999999999999999"]; warn = false),
        [1, missing])
    @test ismissing(is_ebrd_coo(1e30; warn = false))
    @test ismissing(is_ebrd_coo(12345; warn = false))
    @test is_ebrd_coo("0398") == 1                   # leading zeros still parse
end

@testset "fixes: every Kosovo spelling CountryCodes knows resolves" begin
    # CountryCodes standardises these to "Kosovo" but has no ISO3 for it; only the
    # exact aliases used to resolve.
    for k in ["Kosovo (under UNSCR 1244)", "Kosovo under UNSCR 1244/99",
        "Kosovo, Republic of", "Kosovo, Rep.", "Rep. of Kosovo", "kosovo (unscr 1244)"]
        @test is_ebrd_coo(k) == 1
        @test ebrd_name(k) == "Kosovo"
        @test transition_group(k) == "Western Balkans"
    end
    @test is_ebrd_coo("Kosovo, Rep."; origin_scheme = :country_name_en) == 1
    # Other names without an ISO3 stay unresolved.
    @test ismissing(is_ebrd_coo("Yugoslavia"; warn = false))
end

@testset "fixes: non-ISO codes in use for Countries of Operation" begin
    # UVK (IMF) and KSV (World Bank microdata) for Kosovo, WBG (IMF) for West Bank and
    # Gaza, ROM (Romania's ISO alpha-3 code until 2002).
    @test ebrd_name(["UVK", "KSV", "WBG", "ROM"]) ==
          ["Kosovo", "Kosovo", "West Bank and Gaza", "Romania"]
    @test is_ebrd_coo(["uvk", "wbg", " rom "]) == [1, 1, 1]
end

@testset "fixes: classification runs once per distinct value" begin
    x = repeat(["KAZ", "Germany", missing, "XKX", "Wakanda", "kaz"], 500)
    # One entry per distinct input, and for each row its position among them.
    iso3, index = EBRDo._resolve(x; warn = false)
    @test isequal(iso3, ["KAZ", "DEU", "KOS", missing, "KAZ"])
    @test index[1:6] == [1, 2, 0, 3, 4, 5]
    @test index == repeat([1, 2, 0, 3, 4, 5], 500)

    out = ebrdo((c = x,), :c; warn = false)
    @test out.ebrd_coo isa Vector{Union{Int, Missing}}
    @test out.ebrd_name isa Vector{Union{String, Missing}}
    @test isequal(out.ebrd_coo, repeat([1, 0, missing, 1, missing, 1], 500))
    @test isequal(out.ebrd_name,
        repeat(["Kazakhstan", "Germany", missing, "Kosovo", missing, "Kazakhstan"], 500))
    @test isequal(out.ebrd_region,
        repeat(["Central Asia", "Advanced Europe", missing, "South-eastern Europe",
                missing, "Central Asia"], 500))
    @test isequal(out.transition_group,
        repeat(["Central Asia", "Advanced Europe", missing, "Western Balkans",
                missing, "Central Asia"], 500))
    @test isequal(out.combined_group,
        repeat([missing, "Advanced Europe", missing, "EBRD Emerging Europe",
                missing, missing], 500))
    # One warning for the whole column, naming the unresolved value once.
    @test_logs (:warn, r"could not resolve 1 value") is_ebrd_coo(x)
end
