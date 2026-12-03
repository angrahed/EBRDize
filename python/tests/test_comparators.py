import pandas as pd

from ebrdo import combined_group, ebrd_comparator_groups, ebrd_region


def test_default_comparator_is_advanced_europe():
    assert ebrd_region("DEU", warn=False) == "Advanced Europe"
    assert pd.isna(ebrd_region("USA", warn=False))  # US not in Advanced Europe


def test_custom_comparator_selection(vals):
    assert vals(ebrd_region(["USA", "JPN"], comparators="Advanced Economies",
                            warn=False)) == ["Advanced Economies", "Advanced Economies"]


def test_ireland_always_excluded():
    assert pd.isna(ebrd_region("IRL", comparators="IMF Advanced Economies", warn=False))


def test_comparator_groups_introspection():
    groups = ebrd_comparator_groups()
    assert len(groups) == 7
    assert groups[0] == "Advanced Europe"
    assert "EBRD Emerging Europe" in groups


def test_combined_precedence(vals):
    got = combined_group(["BGR", "UKR", "DEU", "CHN", "BGD", "USA"], warn=False)
    assert vals(got) == [
        "EBRD-EU", "EBRD Emerging Europe", "Advanced Europe", "IMF EMMIEs",
        "IMF LIDCs", None,
    ]


def test_combined_advanced_bucket(vals):
    assert vals(combined_group(["USA", "DEU"], advanced="Advanced Economies",
                               warn=False)) == ["Advanced Economies", "Advanced Economies"]


def test_combined_rejects_non_advanced_bucket():
    import pytest
    with pytest.raises(ValueError):
        combined_group("USA", advanced="IMF EMMIEs", warn=False)


def test_unknown_group_raises():
    import pytest
    with pytest.raises(ValueError):
        ebrd_region("DEU", comparators="Not A Group", warn=False)
