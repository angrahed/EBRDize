from ebrdo.reference_data import (
    COO_ISO3,
    EMERGING_EUROPE,
    REGION_MAP,
    TRANSITION_MAP,
    comparator_sets,
    validate_reference_data,
)
from ebrdo.resolve import resolve_name_vec


def test_validate_reference_data():
    assert validate_reference_data() is True


def test_coo_count_and_membership():
    assert len(COO_ISO3) == 41
    assert "CZE" not in COO_ISO3
    assert "KOS" in COO_ISO3


def test_region_transition_keys_equal_coo():
    assert set(REGION_MAP) == set(COO_ISO3)
    assert set(TRANSITION_MAP) == set(COO_ISO3)


def test_comparator_sets_properties():
    sets = comparator_sets()
    assert len(sets["Advanced Europe"]) == 16
    assert "USA" in sets["Advanced Economies"]
    assert "USA" not in sets["Advanced Europe"]
    # Ireland is stripped from every comparator group.
    assert all("IRL" not in s for s in sets.values())
    # EBRD Emerging Europe == Western Balkans + MDA + UKR + TUR.
    assert sets["EBRD Emerging Europe"] == set(EMERGING_EUROPE)


def test_pinned_name_resolutions():
    # These guard against an upstream coco re-mapping.
    got = dict(zip(
        ["Kosovo", "Democratic Republic of the Congo", "Republic of the Congo",
         "Republic of Congo", "Korea", "Micronesia"],
        resolve_name_vec([
            "Kosovo", "Democratic Republic of the Congo", "Republic of the Congo",
            "Republic of Congo", "Korea", "Micronesia",
        ]),
    ))
    assert got["Kosovo"] == "KOS"
    assert got["Democratic Republic of the Congo"] == "COD"
    assert got["Republic of the Congo"] == "COG"
    assert got["Republic of Congo"] == "COG"
    assert got["Korea"] == "KOR"
    assert got["Micronesia"] == "FSM"
