import warnings

import pandas as pd
import pytest

from ebrdo import ebrd_coo, ebrd_name, transition_group


def test_mixed_scheme_per_value(vals):
    # ISO2 / ISO3 / ISO-numeric / name in one call, each resolved independently.
    assert vals(ebrd_coo(["KZ", "KAZ", "Kazakhstan", "398"], warn=False)) == [1, 1, 1, 1]


def test_case_space_accent_tolerance(vals):
    assert vals(ebrd_coo(["  kaz  ", "KOSOVO", "kazakhstan"], warn=False)) == [1, 1, 1]
    assert vals(ebrd_name(["cote d'ivoire", "CÔTE D'IVOIRE"], warn=False)) == [
        "Côte d'Ivoire", "Côte d'Ivoire",
    ]


def test_numeric_is_iso_numeric_only(vals):
    # 398 = Kazakhstan; a bare year is not a country; booleans are never codes.
    assert vals(ebrd_coo([398, 276, 2020, True, False], warn=False)) == [1, 0, None, None, None]


def test_ebrd_spellings_roundtrip(vals):
    assert vals(ebrd_name(["Macau", "Palestine"], warn=False)) == [
        "Macao SAR", "West Bank and Gaza",
    ]
    assert ebrd_coo("Palestine", warn=False) == 1  # West Bank and Gaza is a COO


def test_regex_only_names_resolve(vals):
    # coco's regex matcher catches these (the crosswalk-only ports would miss them).
    assert vals(ebrd_coo(["Republic of Congo", "Korea", "Ivory Coast"], warn=False)) == [
        0, 0, 1,
    ]


def test_missing_propagates(vals):
    assert vals(ebrd_coo([None, float("nan"), pd.NA, "KAZ"], warn=False)) == [
        None, None, None, 1,
    ]


def test_explicit_origin_restricts_scheme():
    # "Germany" is not a valid ISO2 code, so origin="iso2c" must not resolve it.
    assert pd.isna(ebrd_coo("Germany", origin="iso2c", warn=False))
    assert ebrd_coo("TR", origin="iso2c", warn=False) == 1


def test_unresolved_warning_is_emitted():
    with pytest.warns(UserWarning, match="could not resolve"):
        ebrd_coo(["KAZ", "Wakanda"])



def test_non_iso_codes_for_countries_of_operation(vals):
    # UVK (IMF) and KSV (World Bank microdata) for Kosovo, WBG (IMF) for West Bank and
    # Gaza, ROM (Romania's ISO alpha-3 code until 2002).
    assert vals(ebrd_name(["UVK", "KSV", "WBG", "ROM"], warn=False)) == [
        "Kosovo", "Kosovo", "West Bank and Gaza", "Romania",
    ]
    assert vals(ebrd_coo(["uvk", "wbg", " rom "], warn=False)) == [1, 1, 1]


def test_every_kosovo_spelling_the_matcher_knows_resolves(vals):
    # country_converter recognises these as Kosovo under its own code (XKX), which is
    # not EBRDo's canonical key: they used to come back as "not a Country of Operation".
    spellings = [
        "Kosovo (under UNSCR 1244)", "Kosovo under UNSCR 1244/99", "Kosovo, Republic of",
        "Kosovo, Rep.", "Rep. of Kosovo", "kosovo (unscr 1244)",
    ]
    assert vals(ebrd_coo(spellings, warn=False)) == [1] * len(spellings)
    assert set(vals(ebrd_name(spellings, warn=False))) == {"Kosovo"}
    assert vals(transition_group(spellings, warn=False)) == (
        ["Western Balkans"] * len(spellings)
    )
    assert ebrd_coo("Kosovo, Rep.", origin="country.name", warn=False) == 1
    # Other names without an ISO3 stay unresolved.
    assert pd.isna(ebrd_coo("Yugoslavia", warn=False))


def test_categorical_input_resolves_like_its_labels(vals):
    x = pd.Categorical(["Kazakhstan", "Germany", "XKX", "kaz", " POL "])
    assert vals(ebrd_coo(x, warn=False)) == [1, 0, 1, 1, 1]
    assert vals(ebrd_name(pd.Series(x), warn=False)) == [
        "Kazakhstan", "Germany", "Kosovo", "Kazakhstan", "Poland",
    ]


def test_iso_numeric_strings_with_leading_zeros(vals):
    # "008" is how ISO 3166-1 writes Albania's numeric code.
    assert vals(ebrd_name(["008", "8", "0398", "398"], warn=False)) == [
        "Albania", "Albania", "Kazakhstan", "Kazakhstan",
    ]


def test_out_of_range_numerics_are_unresolved(vals):
    assert vals(ebrd_coo(["KAZ", "99999999999999999999"], warn=False)) == [1, None]
    assert vals(ebrd_coo([1e30, 12345], warn=False)) == [None, None]
