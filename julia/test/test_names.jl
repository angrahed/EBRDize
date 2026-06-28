using EBRDize
using Test

@testset "EBRD-spelled names" begin
    # EBRD overrides over CountryCodes' default English spellings.
    @test ebrd_name("CZE") == "Czechia"
    @test ebrd_name("TUR") == "Türkiye"
    @test ebrd_name("TWN") == "Taipei China"
    @test ebrd_name("HKG") == "Hong Kong SAR"
    @test ebrd_name("MAC") == "Macao SAR"
    @test ebrd_name("PSE") == "West Bank and Gaza"
    @test ebrd_name("KGZ") == "Kyrgyz Republic"
    @test ebrd_name("CIV") == "Côte d'Ivoire"
    @test ebrd_name("MKD") == "North Macedonia"
    @test ebrd_name("KOS") == "Kosovo"
    # Non-overridden countries fall through to CountryCodes.
    @test ebrd_name("FRA") == "France"
    @test ebrd_name("USA") == "United States"
    @test ismissing(ebrd_name("Wakanda"; warn = false))

    # Names resolve through any input form before being re-spelled.
    @test ebrd_name("Turkey") == "Türkiye"
    @test ebrd_name("TR") == "Türkiye"
    @test ebrd_name(["TWN", "HKG", "FRA"]) == ["Taipei China", "Hong Kong SAR", "France"]
end
