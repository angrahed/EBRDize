import pandas as pd

from ebrdo import ebrd_coo, ebrd_coos, is_ebrd_coo
from ebrdo.reference_data import COO_ISO3, EBRD_NAME_MAP


def test_basic_flags(vals):
    assert vals(ebrd_coo(["KAZ", "KOS", "EGY", "TUR"], warn=False)) == [1, 1, 1, 1]
    assert vals(ebrd_coo(["CZE", "USA", "DEU", "IRL"], warn=False)) == [0, 0, 0, 0]


def test_unresolved_is_na():
    assert pd.isna(ebrd_coo("Wakanda", warn=False))
    out = ebrd_coo(["KAZ", "Wakanda"], warn=False)
    assert out.iloc[0] == 1 and pd.isna(out.iloc[1])


def test_every_reference_coo_is_flagged(vals):
    out = ebrd_coo(COO_ISO3, origin="iso3c", warn=False)
    assert vals(out) == [1] * len(COO_ISO3)


def test_dtype_is_nullable_int():
    out = ebrd_coo(["KAZ", "USA", "Wakanda"], warn=False)
    assert str(out.dtype) == "Int8"
    assert out.iloc[0] == 1 and out.iloc[1] == 0 and pd.isna(out.iloc[2])


def test_is_ebrd_coo_alias():
    assert is_ebrd_coo is ebrd_coo


def test_scalar_returns_scalar():
    assert ebrd_coo("KAZ", warn=False) == 1
    assert ebrd_coo("USA", warn=False) == 0
    assert pd.isna(ebrd_coo("Wakanda", warn=False))


def test_ebrd_coos_matches_canonical_reference_order():
    assert ebrd_coos() == [EBRD_NAME_MAP[code] for code in COO_ISO3]


def test_ebrd_coos_contains_41_unique_names_with_ebrd_spellings():
    names = ebrd_coos()
    assert len(names) == 41
    assert len(set(names)) == 41
    assert all(isinstance(name, str) for name in names)
    assert {"Türkiye", "Côte d'Ivoire", "West Bank and Gaza", "Kosovo"} <= set(names)
    assert "Czechia" not in names


def test_every_name_returned_by_ebrd_coos_is_classified_as_a_coo(vals):
    assert vals(ebrd_coo(ebrd_coos(), warn=False)) == [1] * 41


def test_ebrd_coos_returns_a_fresh_list():
    names = ebrd_coos()
    names.pop()
    assert len(ebrd_coos()) == 41
