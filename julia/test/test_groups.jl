using EBRDo
using Test

@testset "region vs transition groups" begin
    # Bulgaria and Romania: South-eastern Europe (region) but EBRD-EU (transition).
    @test ebrd_region("BGR") == "South-eastern Europe"
    @test transition_group("BGR") == "EBRD-EU"
    @test ebrd_region("ROU") == "South-eastern Europe"
    @test transition_group("ROU") == "EBRD-EU"

    # Kosovo: South-eastern Europe (region) but Western Balkans (transition).
    @test ebrd_region("KOS") == "South-eastern Europe"
    @test transition_group("KOS") == "Western Balkans"

    # Identical in both groupings.
    @test ebrd_region("TUR") == transition_group("TUR") == "Türkiye"
    @test ebrd_region("KAZ") == transition_group("KAZ") == "Central Asia"
    @test ebrd_region("ARM") == transition_group("ARM") == "Eastern Europe and the Caucasus"
    @test ebrd_region("EGY") == transition_group("EGY") ==
          "Southern and Eastern Mediterranean"
    @test ebrd_region("KEN") == transition_group("KEN") == "Sub-Saharan Africa"
    @test ebrd_region("HRV") == "Central Europe and the Baltic states"
end

@testset "region abbreviations" begin
    @test ebrd_region("HRV"; abbreviate = true) == "CEB"
    @test ebrd_region("ARM"; abbreviate = true) == "EEC"
    @test ebrd_region("EGY"; abbreviate = true) == "SEMED"
    @test ebrd_region("KEN"; abbreviate = true) == "SSA"
    # Groups without an abbreviation are unchanged.
    @test ebrd_region("KAZ"; abbreviate = true) == "Central Asia"
    @test transition_group("BGR"; abbreviate = true) == "EBRD-EU"
end

@testset "non-COO and unresolved groups" begin
    # Non-COO outside the selected comparators → missing.
    @test ismissing(ebrd_region("USA"))
    @test ismissing(transition_group("USA"))
    @test ismissing(ebrd_region("CZE"))
    @test ismissing(transition_group("CZE"))
    @test ismissing(ebrd_region("Wakanda"; warn = false))
end
