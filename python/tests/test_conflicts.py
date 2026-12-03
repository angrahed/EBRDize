import pytest

from ebrdo import ebrd_region, transition_group

# Each pair overlaps (subset or union relationships among the groups).
OVERLAPPING = [
    ["Advanced Europe", "Advanced Economies"],
    ["Advanced Europe", "IMF Advanced Economies"],
    ["Advanced Economies", "IMF Advanced Economies"],
    ["IMF EMDEs", "IMF EMMIEs"],
    ["IMF EMDEs", "IMF LIDCs"],
]


@pytest.mark.parametrize("selection", OVERLAPPING)
def test_overlapping_selections_raise(selection):
    with pytest.raises(ValueError, match="overlap"):
        ebrd_region("DEU", comparators=selection, warn=False)


def test_disjoint_selection_is_allowed():
    # IMF EMMIEs and IMF LIDCs partition IMF EMDEs, so together they are disjoint.
    out = ebrd_region(["CHN", "BGD"], comparators=["IMF EMMIEs", "IMF LIDCs"], warn=False)
    assert list(out.dropna()) == ["IMF EMMIEs", "IMF LIDCs"]


def test_conflict_message_names_country():
    with pytest.raises(ValueError) as exc:
        ebrd_region("DEU", comparators=["Advanced Europe", "Advanced Economies"], warn=False)
    msg = str(exc.value)
    assert "overlap" in msg and "Germany" in msg and "Advanced Europe" in msg


def test_conflict_is_data_independent():
    # The overlap is a property of the group definitions, not of the input data:
    # it raises even when no conflicting country appears in the input.
    with pytest.raises(ValueError, match="overlap"):
        transition_group(["KAZ"], comparators=["Advanced Europe", "Advanced Economies"],
                         warn=False)
