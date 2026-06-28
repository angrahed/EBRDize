using EBRDize
using Test

# Input format independence: ISO2, ISO3, and country name resolve to the same
# classification. Kosovo (no native ISO3) is reachable through every common alias.

@testset "canonicalize: format-agnostic" begin
    @test is_ebrd_coo("KZ") == is_ebrd_coo("KAZ") == is_ebrd_coo("Kazakhstan") == 1
    @test is_ebrd_coo("DE") == is_ebrd_coo("DEU") == is_ebrd_coo("Germany") == 0
    @test ebrd_name("KZ") == ebrd_name("KAZ") == ebrd_name("Kazakhstan") == "Kazakhstan"
end

@testset "canonicalize: Kosovo aliases" begin
    for k in ["KOS", "XKX", "XKK", "RKS", "KV", "XK", "Kosovo", "Republic of Kosovo"]
        @test is_ebrd_coo(k) == 1
        @test ebrd_name(k) == "Kosovo"
    end
end

@testset "canonicalize: missing and unresolved propagate" begin
    @test ismissing(is_ebrd_coo(missing))
    @test ismissing(ebrd_name(missing))
    @test ismissing(is_ebrd_coo("Wakanda"; warn = false))
    @test isequal(is_ebrd_coo(["KAZ", missing, "Wakanda"]; warn = false),
        [1, missing, missing])
end

@testset "canonicalize: explicit origin_scheme" begin
    @test is_ebrd_coo("TR"; origin_scheme = :iso2c) == 1          # Türkiye
    @test is_ebrd_coo("Türkiye"; origin_scheme = :country_name_en) == 1
    @test ismissing(is_ebrd_coo("Wakanda"; origin_scheme = :iso3c, warn = false))
end
