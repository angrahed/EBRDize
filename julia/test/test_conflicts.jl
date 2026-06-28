using EBRDize
using Test

# Conflict detection is data-driven: overlapping comparator selections error, while
# disjoint ones do not. No country may fall into two selected groups.

@testset "overlapping comparators error" begin
    @test_throws ArgumentError ebrd_region("DEU";
        comparators = ["Advanced Europe", "Advanced Economies"])
    @test_throws ArgumentError ebrd_region("DEU";
        comparators = ["Advanced Economies", "IMF Advanced Economies"])
    @test_throws ArgumentError ebrd_region("DEU";
        comparators = ["Advanced Europe", "IMF Advanced Economies"])
    @test_throws ArgumentError ebrd_region("CHN";
        comparators = ["IMF EMDEs", "IMF EMMIEs"])
    @test_throws ArgumentError ebrd_region("BGD";
        comparators = ["IMF EMDEs", "IMF LIDCs"])
end

@testset "disjoint comparators do not error" begin
    @test ebrd_region("CHN"; comparators = ["IMF EMMIEs", "IMF LIDCs"]) == "IMF EMMIEs"
    @test ebrd_region("DEU";
        comparators = ["Advanced Europe", "IMF LIDCs"]) == "Advanced Europe"
    @test ismissing(ebrd_region("USA"; comparators = ["IMF EMMIEs", "IMF LIDCs"]))
end

@testset "conflict message names country and groups" begin
    err = try
        ebrd_region("DEU"; comparators = ["Advanced Europe", "Advanced Economies"])
        nothing
    catch e
        e
    end
    @test err isa ArgumentError
    msg = sprint(showerror, err)
    @test occursin("overlap", msg)
    @test occursin("Germany", msg)            # a conflicting country, by EBRD name
    @test occursin("Advanced Europe", msg)
end
