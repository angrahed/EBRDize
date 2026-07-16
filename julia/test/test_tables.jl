using EBRDo
using DataFrames
using Tables
using Test

@testset "Tables.jl: NamedTuple in / NamedTuple out" begin
    nt = (iso3c = ["KAZ", "DEU", "KOS"],)
    out = ebrdo(nt, :iso3c)
    @test out isa NamedTuple
    @test out.iso3c == nt.iso3c                                   # original preserved
    @test out.ebrd_coo == [1, 0, 1]
    @test out.ebrd_name == ["Kazakhstan", "Germany", "Kosovo"]
    @test isequal(out.ebrd_region, [
        "Central Asia", "Advanced Europe", "South-eastern Europe"])
end

@testset "Tables.jl: DataFrame round-trip" begin
    df = DataFrame(iso3c = ["KAZ", "DEU", "KOS"])
    out = ebrdo(df, :iso3c)                                     # extension returns a DataFrame
    @test out isa DataFrame
    @test names(out) == ["iso3c", "ebrd_coo", "ebrd_name", "ebrd_region",
        "transition_group", "combined_group"]
    @test out.ebrd_coo == [1, 0, 1]
    # NamedTuple result also round-trips manually.
    @test DataFrame(ebrdo((iso3c = ["FRA"],), :iso3c)).ebrd_name == ["France"]
end

@testset "Tables.jl: in-place ebrdo!" begin
    df = DataFrame(iso3c = ["POL", "USA"])
    ret = ebrdo!(df, :iso3c)
    @test ret === df
    @test df.ebrd_coo == [1, 0]
    @test df.ebrd_region[1] == "Central Europe and the Baltic states"
end

@testset "Tables.jl: custom output names and column subset" begin
    out = ebrdo((iso3c = ["TUR"],), :iso3c;
        columns = (:coo, :name), names = (name = :country,))
    @test keys(out) == (:iso3c, :ebrd_coo, :country)
    @test out.country == ["Türkiye"]
end

@testset "Tables.jl: origin_scheme override and guessing" begin
    # Column not named after a scheme → guessed from data.
    out = ebrdo((country = ["Kazakhstan", "Germany"],), :country)
    @test out.ebrd_coo == [1, 0]
    # Explicit override.
    out2 = ebrdo((c = ["KZ", "DE"],), :c; origin_scheme = :iso2c)
    @test out2.ebrd_coo == [1, 0]
end

@testset "Tables.jl: input format independence" begin
    a = ebrdo((c = ["KAZ", "DEU", "KOS"],), :c)
    b = ebrdo((c = ["KZ", "DE", "XK"],), :c)
    c = ebrdo((c = ["Kazakhstan", "Germany", "Kosovo"],), :c)
    @test a.ebrd_coo == b.ebrd_coo == c.ebrd_coo
    @test isequal(a.ebrd_region, b.ebrd_region)
    @test isequal(a.ebrd_region, c.ebrd_region)
    @test a.ebrd_name == b.ebrd_name == c.ebrd_name
end

@testset "Tables.jl: missing input propagates" begin
    out = ebrdo((iso3c = ["KAZ", missing],), :iso3c; warn = false)
    @test isequal(out.ebrd_coo, [1, missing])
    @test isequal(out.ebrd_name, ["Kazakhstan", missing])
end

@testset "Tables.jl: rejects non-table and missing column" begin
    @test_throws ArgumentError ebrdo([1, 2, 3], :iso3c)
    @test_throws ArgumentError ebrdo((iso3c = ["KAZ"],), :nope)
end
