using EBRDize
using Test

@testset "EBRDize" begin
    include("test_reference_data.jl")
    include("test_canonicalize.jl")
    include("test_coo.jl")
    include("test_names.jl")
    include("test_groups.jl")
    include("test_comparators.jl")
    include("test_conflicts.jl")
    include("test_tables.jl")
    include("test_fixes.jl")
end
