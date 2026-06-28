using EBRDize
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
    @test is_ebrd_coo(nm) == [1, 1, 0, 0, 1, 1]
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
    @test ebrdize(nt, :iso3c; columns = (:coo,),
        comparators = ["IMF EMDEs", "IMF EMMIEs"]) isa NamedTuple
    @test ebrdize(nt, :iso3c; columns = (:combined,),
        comparators = ["IMF EMDEs", "IMF EMMIEs"]) isa NamedTuple
    @test_throws ArgumentError ebrd_region("DEU"; comparators = ["IMF EMDEs", "IMF EMMIEs"])
    @test_throws ArgumentError ebrd_region("DEU"; comparators = [:x])
end

@testset "fixes: overwrite warning" begin
    nt = (iso3c = ["KAZ"], ebrd_coo = [999])
    @test_logs (:warn,) match_mode=:any ebrdize(nt, :iso3c)
end
