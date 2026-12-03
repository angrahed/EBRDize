import pandas as pd
import pytest


@pytest.fixture
def vals():
    """Convert a classifier Series to a plain list, mapping <NA> -> None."""
    def _vals(s):
        return [None if pd.isna(x) else x for x in list(s)]
    return _vals
