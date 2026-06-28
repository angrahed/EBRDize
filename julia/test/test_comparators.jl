using EBRDize
using Test

@testset "comparators: default is Advanced Europe only" begin
    @test ebrd_region("DEU") == "Advanced Europe"          # in Advanced Europe
    @test ismissing(ebrd_region("USA"))                    # not in Advanced Europe
    @test transition_group("FRA") == "Advanced Europe"
end

@testset "comparators: custom selection" begin
    @test ebrd_region("USA"; comparators = ["Advanced Economies"]) == "Advanced Economies"
    @test ebrd_region("JPN"; comparators = ["Advanced Economies"]) == "Advanced Economies"
    @test ebrd_region("CHN"; comparators = ["IMF EMMIEs"]) == "IMF EMMIEs"
    @test ebrd_region("BGD"; comparators = ["IMF LIDCs"]) == "IMF LIDCs"
    # Two disjoint groups at once.
    @test ebrd_region("CHN"; comparators = ["IMF EMMIEs", "IMF LIDCs"]) == "IMF EMMIEs"
    @test ebrd_region("BGD"; comparators = ["IMF EMMIEs", "IMF LIDCs"]) == "IMF LIDCs"
    # Country in none of the selected groups → missing.
    @test ismissing(ebrd_region("USA"; comparators = ["IMF LIDCs"]))
end

@testset "comparators: Ireland always omitted" begin
    @test ismissing(ebrd_region("IRL"; comparators = ["IMF Advanced Economies"]))
    @test ismissing(transition_group("IRL"; comparators = ["IMF Advanced Economies"]))
    @test is_ebrd_coo("IRL") == 0   # still resolves as a (non-COO) country
end

@testset "combined group" begin
    @test combined_group("BGR") == "EBRD-EU"
    @test combined_group("UKR") == "EBRD Emerging Europe"
    @test combined_group("ALB") == "EBRD Emerging Europe"      # Western Balkans
    @test combined_group("DEU") == "Advanced Europe"
    @test combined_group("CHN") == "IMF EMMIEs"
    @test combined_group("BGD") == "IMF LIDCs"
    @test ismissing(combined_group("Wakanda"; warn = false))
    # The advanced bucket is selectable.
    @test combined_group("USA"; advanced = "Advanced Economies") == "Advanced Economies"
    @test ismissing(combined_group("USA"))                     # default Advanced Europe excludes USA
    @test_throws ArgumentError combined_group("USA"; advanced = "IMF EMMIEs")
end

@testset "comparators: unknown group errors" begin
    @test_throws ArgumentError ebrd_region("DEU"; comparators = ["Not A Group"])
end
