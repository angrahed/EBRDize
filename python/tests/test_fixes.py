import warnings

import pandas as pd
import pytest

from ebrdo import ebrd_coo, ebrd_name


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
