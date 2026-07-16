import pandas as pd

from ebrdo import ebrd_name


def test_ebrd_spellings(vals):
    got = ebrd_name(
        ["CZE", "TUR", "KGZ", "PSE", "CIV", "MKD", "KOS", "TWN", "HKG", "MAC"],
        warn=False,
    )
    assert vals(got) == [
        "Czechia", "Türkiye", "Kyrgyz Republic", "West Bank and Gaza",
        "Côte d'Ivoire", "North Macedonia", "Kosovo", "Taipei China",
        "Hong Kong SAR", "Macao SAR",
    ]


def test_fallthrough_to_coco(vals):
    # Non-COO codes with no EBRD override fall through to coco's short English name.
    assert vals(ebrd_name(["FRA", "USA", "CHN"], warn=False)) == [
        "France", "United States", "China",
    ]


def test_resolves_through_any_input_form(vals):
    # Turkey by name, ISO2, ISO3 all re-spell to the EBRD form.
    assert vals(ebrd_name(["Turkey", "TR", "TUR"], warn=False)) == [
        "Türkiye", "Türkiye", "Türkiye",
    ]


def test_unresolved_is_na():
    assert pd.isna(ebrd_name("Wakanda", warn=False))


def test_dtype_is_string():
    assert str(ebrd_name(["TUR", "Wakanda"], warn=False).dtype) == "string"
