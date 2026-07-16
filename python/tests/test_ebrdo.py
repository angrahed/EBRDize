import warnings

import pandas as pd
import pytest

from ebrdo import ebrdo


def make_input():
    return pd.DataFrame(
        {"country": ["Kazakhstan", "Germany", "Kosovo", "XKX", "Ireland", "Wakanda"]}
    )


def test_adds_five_columns_with_default_names():
    out = ebrdo(make_input(), warn=False)
    assert list(out.columns) == [
        "country", "ebrd_coo", "ebrd_name", "ebrd_region", "transition_group",
        "combined_group",
    ]


def test_expected_values(vals):
    out = ebrdo(make_input(), warn=False)
    assert vals(out["ebrd_coo"]) == [1, 0, 1, 1, 0, None]
    assert vals(out["ebrd_name"]) == [
        "Kazakhstan", "Germany", "Kosovo", "Kosovo", "Ireland", None,
    ]
    assert out["ebrd_region"].iloc[1] == "Advanced Europe"   # Germany
    assert pd.isna(out["ebrd_region"].iloc[4])               # Ireland excluded
    assert pd.isna(out["ebrd_region"].iloc[5])               # Wakanda unresolved


def test_original_frame_untouched_by_default():
    df = make_input()
    ebrdo(df, warn=False)
    assert list(df.columns) == ["country"]


def test_inplace_mutates_and_returns_same_object():
    df = make_input()
    out = ebrdo(df, inplace=True, warn=False)
    assert out is df
    assert "ebrd_coo" in df.columns


def test_column_subset_and_col_names():
    out = ebrdo(make_input(), columns=("coo", "name"),
                col_names={"name": "country_ebrd"}, warn=False)
    assert list(out.columns) == ["country", "ebrd_coo", "country_ebrd"]


def test_auto_detect_by_name_hint():
    df = pd.DataFrame({"iso3c": ["KAZ", "DEU"], "other": [1, 2]})
    out = ebrdo(df, warn=False)
    assert list(out["ebrd_coo"]) == [1, 0]


def test_auto_detect_prefers_iso3c_over_country():
    # iso3c holds the codes; a decoy `country` column holds junk. Hint priority picks iso3c.
    df = pd.DataFrame({"country": ["xxx", "yyy"], "iso3c": ["KAZ", "DEU"]})
    out = ebrdo(df, warn=False)
    assert list(out["ebrd_coo"]) == [1, 0]


def test_auto_detect_by_content():
    df = pd.DataFrame({"value": [1, 2, 3], "place": ["KZ", "DE", "XKX"]})
    out = ebrdo(df, warn=False)
    assert list(out["ebrd_coo"]) == [1, 0, 1]


def test_explicit_country_by_string():
    df = pd.DataFrame({"a": ["KAZ", "DEU"], "b": ["DEU", "KAZ"]})
    out = ebrdo(df, country="b", warn=False)
    assert list(out["ebrd_coo"]) == [0, 1]


def test_preserves_custom_index(vals):
    df = make_input().set_axis([10, 20, 30, 40, 50, 60])
    out = ebrdo(df, warn=False)
    assert list(out.index) == [10, 20, 30, 40, 50, 60]
    assert out.loc[20, "ebrd_region"] == "Advanced Europe"


def test_rejects_non_dataframe():
    with pytest.raises(TypeError):
        ebrdo(["KAZ", "DEU"])


def test_overwrite_warns():
    df = pd.DataFrame({"country": ["KAZ"], "ebrd_coo": [99]})
    with pytest.warns(UserWarning, match="overwriting"):
        ebrdo(df)
