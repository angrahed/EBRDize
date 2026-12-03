using EBRDo
using Test

@testset "COO indicator" begin
    @test is_ebrd_coo("KAZ") == 1
    @test is_ebrd_coo("KOS") == 1
    @test is_ebrd_coo("EGY") == 1
    @test is_ebrd_coo("TUR") == 1
    @test is_ebrd_coo("CZE") == 0
    @test is_ebrd_coo("USA") == 0
    @test is_ebrd_coo("DEU") == 0
    @test is_ebrd_coo("IRL") == 0
    @test ismissing(is_ebrd_coo("Wakanda"; warn = false))

    # Vector form, mixed resolvable / unresolvable.
    @test isequal(is_ebrd_coo(["KAZ", "USA", "Wakanda"]; warn = false),
        [1, 0, missing])

    # Every reference COO is flagged as a COO.
    @test all(==(1), is_ebrd_coo(collect(EBRDo._COO); origin_scheme = :iso3c))
end

@testset "COO country names" begin
    expected = [EBRDo._EBRD_NAME[iso3] for iso3 in EBRDo._COO_LIST]
    coos = ebrd_coos()

    @test coos isa Vector{String}
    @test coos == expected
    @test length(coos) == 41
    @test length(unique(coos)) == 41
    @test all(name -> !isempty(name), coos)

    @test "Türkiye" in coos
    @test "Côte d'Ivoire" in coos
    @test "West Bank and Gaza" in coos
    @test "Kosovo" in coos
    @test !("Czechia" in coos)
    @test all(==(1), is_ebrd_coo(coos))

    # Mutating one result cannot affect the package data or a later result.
    coos[1] = "Changed"
    push!(coos, "Added")
    @test ebrd_coos() == expected
end
