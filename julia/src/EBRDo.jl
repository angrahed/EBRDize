module EBRDo

import CountryCodes
using Tables
using PrecompileTools

export ebrdo,
       ebrdo!,
       is_ebrd_coo,
       ebrd_coos,
       ebrd_name,
       ebrd_region,
       transition_group,
       combined_group,
       ebrd_comparator_groups

include("reference_data.jl")
include("canonicalize.jl")
include("names.jl")
include("classify.jl")
include("tables.jl")

function __init__()
    _validate_reference_data()
    _ensure_loaded!()
    return nothing
end

include("precompile.jl")

end # module EBRDo
