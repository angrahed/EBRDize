import pandas as pd

from ebrdo import ebrd_coo, is_ebrd_coo
from ebrdo.reference_data import COO_ISO3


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
