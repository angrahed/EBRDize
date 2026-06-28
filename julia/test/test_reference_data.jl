using EBRDize
using Test

# The loud guard, mirrored as a CI test, plus pinned resolutions so an upstream
# CountryCodes re-map is caught here rather than silently changing classifications.

@testset "reference data: static consistency" begin
    @test EBRDize._validate_reference_data() === nothing
    @test length(EBRDize._COO) == 42
    @test "KOS" in EBRDize._COO
    @test Set(keys(EBRDize._REGION)) == EBRDize._COO
    @test Set(keys(EBRDize._TRANSITION)) == EBRDize._COO
    @test issubset(EBRDize._COO, keys(EBRDize._EBRD_NAME))
    @test issubset(EBRDize._EBRD_EU, EBRDize._COO)
    @test issubset(EBRDize._EMERGING_EUROPE, EBRDize._COO)
end

@testset "reference data: pinned name resolutions" begin
    @test EBRDize._resolve_name("Kosovo") == "KOS"
    @test EBRDize._resolve_name("Republic of Congo") == "COG"
    @test EBRDize._resolve_name("Republic of the Congo") == "COG"
    @test EBRDize._resolve_name("Democratic Republic of the Congo") == "COD"
    @test EBRDize._resolve_name("Korea") == "KOR"
    @test EBRDize._resolve_name("Micronesia") == "FSM"
    # Every comparator name resolves (no silent drops).
    for (_, names) in EBRDize._COMPARATOR_NAMES, n in names

        @test !ismissing(EBRDize._resolve_name(n))
    end
end

@testset "reference data: comparator sets" begin
    sets = EBRDize._COMPARATOR_SETS[]
    @test Set(keys(sets)) == Set(ebrd_comparator_groups())
    # Ireland is always excluded.
    @test !("IRL" in sets["IMF Advanced Economies"])
    # Containment relationships hold after resolution.
    @test issubset(sets["Advanced Europe"], sets["Advanced Economies"])
    @test length(sets["Advanced Europe"]) == 16
    @test "USA" in sets["Advanced Economies"]
    @test !("USA" in sets["Advanced Europe"])
    @test sets["EBRD Emerging Europe"] == EBRDize._EMERGING_EUROPE
end
