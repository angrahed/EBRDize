import pandas as pd

from ebrdo import ebrd_region, transition_group


def test_region_vs_transition_diverge(vals):
    # Bulgaria & Romania: region = South-eastern Europe, transition = EBRD-EU.
    assert vals(ebrd_region(["BGR", "ROU"], warn=False)) == [
        "South-eastern Europe", "South-eastern Europe",
    ]
    assert vals(transition_group(["BGR", "ROU"], warn=False)) == ["EBRD-EU", "EBRD-EU"]
    # Kosovo: region = South-eastern Europe, transition = Western Balkans.
    assert vals(ebrd_region(["KOS"], warn=False)) == ["South-eastern Europe"]
    assert vals(transition_group(["KOS"], warn=False)) == ["Western Balkans"]


def test_region_and_transition_agree_elsewhere(vals):
    for code, label in [("KAZ", "Central Asia"), ("ARM", "Eastern Europe and the Caucasus"),
                        ("TUR", "Türkiye")]:
        assert vals(ebrd_region([code], warn=False)) == [label]
        assert vals(transition_group([code], warn=False)) == [label]


def test_abbreviation(vals):
    assert vals(ebrd_region(["HRV", "ARM", "EGY", "KEN"], abbreviate=True, warn=False)) == [
        "CEB", "EEC", "SEMED", "SSA",
    ]
    # Central Asia / Türkiye have no abbreviation.
    assert vals(ebrd_region(["KAZ", "TUR"], abbreviate=True, warn=False)) == [
        "Central Asia", "Türkiye",
    ]


def test_non_coo_and_unresolved_are_na():
    # A non-COO country not in the default comparator (Advanced Europe) -> NA.
    assert pd.isna(ebrd_region("USA", warn=False))
    assert pd.isna(transition_group("USA", warn=False))
    assert pd.isna(ebrd_region("CZE", warn=False))
    assert pd.isna(transition_group("CZE", warn=False))
    assert pd.isna(ebrd_region("Wakanda", warn=False))
