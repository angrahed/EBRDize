using EBRDo
using Test

# The loud guard, mirrored as a CI test, plus pinned resolutions so an upstream
# CountryCodes re-map is caught here rather than silently changing classifications.

@testset "reference data: static consistency" begin
    @test EBRDo._validate_reference_data() === nothing
    @test length(EBRDo._COO) == 41
    @test !("CZE" in EBRDo._COO)
    @test "KOS" in EBRDo._COO
    @test Set(keys(EBRDo._REGION)) == EBRDo._COO
    @test Set(keys(EBRDo._TRANSITION)) == EBRDo._COO
    @test issubset(EBRDo._COO, keys(EBRDo._EBRD_NAME))
    @test issubset(EBRDo._EBRD_EU, EBRDo._COO)
    @test issubset(EBRDo._EMERGING_EUROPE, EBRDo._COO)
end

@testset "reference data: pinned name resolutions" begin
    @test EBRDo._resolve_name("Kosovo") == "KOS"
    @test EBRDo._resolve_name("Republic of Congo") == "COG"
    @test EBRDo._resolve_name("Republic of the Congo") == "COG"
    @test EBRDo._resolve_name("Democratic Republic of the Congo") == "COD"
    @test EBRDo._resolve_name("Korea") == "KOR"
    @test EBRDo._resolve_name("Micronesia") == "FSM"
    # Every comparator name resolves (no silent drops).
    for (_, names) in EBRDo._COMPARATOR_NAMES, n in names

        @test !ismissing(EBRDo._resolve_name(n))
    end
end

@testset "reference data: comparator sets" begin
    sets = EBRDo._COMPARATOR_SETS[]
    @test Set(keys(sets)) == Set(ebrd_comparator_groups())
    # Ireland is always excluded.
    @test !("IRL" in sets["IMF Advanced Economies"])
    # Containment relationships hold after resolution.
    @test issubset(sets["Advanced Europe"], sets["Advanced Economies"])
    @test length(sets["Advanced Europe"]) == 16
    @test "USA" in sets["Advanced Economies"]
    @test !("USA" in sets["Advanced Europe"])
    @test sets["EBRD Emerging Europe"] == EBRDo._EMERGING_EUROPE
end
