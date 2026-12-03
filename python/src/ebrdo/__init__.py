"""EBRDo: harmonize countries in the EBRD style (Python port).

Add EBRD classification columns to a pandas DataFrame with :func:`ebrdo`, or classify a
vector of country identifiers with the standalone helpers. Country identifiers may be
ISO2, ISO3, ISO-numeric, or country names (mixed schemes, case- and accent-tolerant);
Kosovo has no official ISO3 and is accepted as ``KOS``, ``XKX``, ``XK``, ``KV``,
``UVK``, ``KSV``, ``"Kosovo"``, and any spelling the name matcher recognises as Kosovo.

>>> import pandas as pd, ebrdo
>>> ebrdo.ebrd_name("TUR")
'Türkiye'
"""

from .classify import (
    combined_group,
    ebrd_comparator_groups,
    ebrd_coo,
    ebrd_coos,
    ebrd_name,
    ebrd_region,
    transition_group,
)
from .tables import ebrdo

# Alias matching the Julia port's predicate name (the output column is `ebrd_coo`).
is_ebrd_coo = ebrd_coo

__version__ = "0.1.0"

__all__ = [
    "ebrdo",
    "ebrd_coo",
    "ebrd_coos",
    "is_ebrd_coo",
    "ebrd_name",
    "ebrd_region",
    "transition_group",
    "combined_group",
    "ebrd_comparator_groups",
    "__version__",
]
