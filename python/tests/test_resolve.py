import pandas as pd

from ebrdo import ebrd_coo, ebrd_name
from ebrdo.resolve import to_iso3

KOSOVO_INPUTS = ["KOS", "XK", "XKX", "XKK", "RKS", "KV", "Kosovo", "Kosovo*", "Kosova",
                 "Republic of Kosovo"]


def test_kosovo_aliases_all_resolve(vals):
    assert to_iso3(KOSOVO_INPUTS, warn=False) == ["KOS"] * len(KOSOVO_INPUTS)
    assert vals(ebrd_coo(KOSOVO_INPUTS, warn=False)) == [1] * len(KOSOVO_INPUTS)
    assert set(vals(ebrd_name(KOSOVO_INPUTS, warn=False))) == {"Kosovo"}


def test_format_independence():
    # Kazakhstan via ISO2, ISO3, ISO-numeric, and name all map to the same ISO3.
    assert to_iso3(["KZ", "KAZ", "398", "Kazakhstan"], warn=False) == ["KAZ"] * 4


def test_missing_and_unresolved_propagate():
    assert to_iso3([None, float("nan"), pd.NA, "Wakanda", "KAZ"], warn=False) == [
        None, None, None, None, "KAZ",
    ]


def test_explicit_origin_respected():
    assert to_iso3(["TR"], origin="iso2c", warn=False) == ["TUR"]
    assert to_iso3(["Germany"], origin="iso2c", warn=False) == [None]
    assert to_iso3(["DEU"], origin="iso3c", warn=False) == ["DEU"]
    assert to_iso3(["276"], origin="iso3n", warn=False) == ["DEU"]


def test_resolution_is_once_per_unique():
    # Duplicate values collapse to the same result (a correctness + perf contract).
    assert to_iso3(["KAZ", "KAZ", "kaz", "  KAZ  "], warn=False) == ["KAZ"] * 4
