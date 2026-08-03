"""EBRD classifications over a canonical ISO3. Each exported helper accepts a vector of
country identifiers (ISO2 / ISO3 / name) and returns a value, sharing the per-ISO3 logic
with the :func:`ebrdo` umbrella through the ``*_from_iso3`` builders.

Ported from the R package's ``R/classify.R``.
"""

from __future__ import annotations

import numpy as np
import pandas as pd

from . import _coco
from .reference_data import (
    ABBREV_MAP,
    ADVANCED_GROUPS,
    COMPARATOR_ORDER,
    COO_ISO3,
    EBRD_EU,
    EBRD_NAME_MAP,
    EMERGING_EUROPE,
    REGION_MAP,
    TRANSITION_MAP,
    comparator_sets,
)
from .resolve import to_iso3

_COO_SET = set(COO_ISO3)
_EBRD_EU_SET = set(EBRD_EU)
_EMERGING_EUROPE_SET = set(EMERGING_EUROPE)


# ----- internal per-ISO3 column builders -------------------------------------

def coo_from_iso3(iso3):
    """1 if an EBRD COO, 0 if another country, ``None`` if unresolved."""
    return [None if c is None else (1 if c in _COO_SET else 0) for c in iso3]


def name_from_iso3(iso3):
    """EBRD-spelled name; falls through to coco's short English name for non-overrides."""
    out = [EBRD_NAME_MAP.get(c) if c is not None else None for c in iso3]
    miss = [i for i, (c, o) in enumerate(zip(iso3, out)) if o is None and c is not None]
    if miss:
        names = _coco.iso3_to_name([iso3[i] for i in miss])
        for i, nm in zip(miss, names):
            out[i] = nm
    return out


def display_name(codes):
    """Name for a code, falling back to the code itself (for error messages)."""
    nm = name_from_iso3(codes)
    return [c if n is None else n for c, n in zip(codes, nm)]


def abbreviate_labels(labels):
    return [ABBREV_MAP.get(x, x) for x in labels]


def group_from_iso3(iso3, group_map, plan, abbreviate):
    """Native EBRD group, falling to the comparator ``plan`` for non-COO countries."""
    out = [group_map.get(c) if c is not None else None for c in iso3]
    for i, (c, o) in enumerate(zip(iso3, out)):
        if o is None and c is not None:
            out[i] = plan.get(c)
    if abbreviate:
        out = abbreviate_labels(out)
    return out


def check_advanced(advanced):
    if advanced not in ADVANCED_GROUPS:
        raise ValueError(
            f"`advanced` must be one of {ADVANCED_GROUPS}; got {advanced!r}."
        )


def combined_from_iso3(iso3, advanced):
    """Collapsed grouping: EBRD-EU > EBRD Emerging Europe > advanced > EMMIEs > LIDCs."""
    check_advanced(advanced)
    sets = comparator_sets()
    adv, emmie, lidc = sets[advanced], sets["IMF EMMIEs"], sets["IMF LIDCs"]
    out = []
    for c in iso3:
        if c is None:
            out.append(None)
        elif c in _EBRD_EU_SET:
            out.append("EBRD-EU")
        elif c in _EMERGING_EUROPE_SET:
            out.append("EBRD Emerging Europe")
        elif c in adv:
            out.append(advanced)
        elif c in emmie:
            out.append("IMF EMMIEs")
        elif c in lidc:
            out.append("IMF LIDCs")
        else:
            out.append(None)
    return out


# ----- comparator selection -> conflict-checked plan -------------------------

def _normalize_selected(selected):
    if selected is None:
        return ["Advanced Europe"]
    if isinstance(selected, str):
        selected = [selected]
    cleaned = list(dict.fromkeys(s.strip() for s in selected if s and s.strip()))
    return cleaned or ["Advanced Europe"]


def comparator_plan(selected):
    """Compile a comparator selection into an ``{iso3: group}`` mapping.

    A country may fall in at most one selected group; overlapping selections (e.g.
    Advanced Europe is a subset of Advanced Economies, IMF EMDEs is the union of IMF
    EMMIEs and IMF LIDCs) raise an error naming the offending countries.
    """
    selected = _normalize_selected(selected)
    sets = comparator_sets()
    unknown = [g for g in selected if g not in sets]
    if unknown:
        raise ValueError(
            f"Unknown comparator group(s): {unknown}. "
            f"Available: {ebrd_comparator_groups()}."
        )
    membership: "dict[str, list[str]]" = {}
    for g in selected:
        for code in sets[g]:
            membership.setdefault(code, []).append(g)
    conflicts = {c: gs for c, gs in membership.items() if len(gs) > 1}
    if conflicts:
        names = display_name(list(conflicts))
        detail = "; ".join(
            f"{nm} ({code}): {' & '.join(gs)}"
            for nm, (code, gs) in zip(names, conflicts.items())
        )
        raise ValueError(
            "EBRDo: comparator groups overlap; each country may fall in at most one "
            f"selected group. {detail}"
        )
    return {code: gs[0] for code, gs in membership.items()}


# ----- input handling for the vector helpers ---------------------------------

def _prepare(x):
    """Return (values_list, index_or_None, is_scalar) for any accepted input."""
    if isinstance(x, pd.Series):
        return list(x), x.index, False
    if isinstance(x, pd.Categorical):
        return list(x), None, False
    if isinstance(x, (list, tuple, np.ndarray, pd.Index)):
        return list(x), None, False
    return [x], None, True  # scalar


def _box(results, index, is_scalar, dtype):
    if is_scalar:
        r = results[0]
        return pd.NA if r is None else r
    return pd.Series(results, index=index, dtype=dtype)


# ----- exported vector helpers -----------------------------------------------

def ebrd_coos() -> list[str]:
    """EBRD Countries of Operation by name, in canonical reference order."""
    return [EBRD_NAME_MAP[code] for code in COO_ISO3]


def ebrd_comparator_groups():
    """Accepted comparator group names, in display order."""
    return list(COMPARATOR_ORDER)


def ebrd_coo(x, origin=None, warn=True):
    """1 if an EBRD Country of Operation, 0 otherwise, missing if unresolved."""
    values, index, scalar = _prepare(x)
    iso3 = to_iso3(values, origin=origin, warn=warn)
    return _box(coo_from_iso3(iso3), index, scalar, "Int8")


def ebrd_name(x, origin=None, warn=True):
    """EBRD-spelled English country name."""
    values, index, scalar = _prepare(x)
    iso3 = to_iso3(values, origin=origin, warn=warn)
    return _box(name_from_iso3(iso3), index, scalar, "string")


def ebrd_region(x, comparators="Advanced Europe", abbreviate=False, origin=None, warn=True):
    """Official EBRD region group (comparator groups fill non-COO countries)."""
    plan = comparator_plan(comparators)
    values, index, scalar = _prepare(x)
    iso3 = to_iso3(values, origin=origin, warn=warn)
    return _box(group_from_iso3(iso3, REGION_MAP, plan, abbreviate),
                index, scalar, "string")


def transition_group(x, comparators="Advanced Europe", abbreviate=False, origin=None,
                     warn=True):
    """EBRD Transition Report group (comparator groups fill non-COO countries)."""
    plan = comparator_plan(comparators)
    values, index, scalar = _prepare(x)
    iso3 = to_iso3(values, origin=origin, warn=warn)
    return _box(group_from_iso3(iso3, TRANSITION_MAP, plan, abbreviate),
                index, scalar, "string")


def combined_group(x, advanced="Advanced Europe", origin=None, warn=True):
    """A single collapsed grouping."""
    values, index, scalar = _prepare(x)
    iso3 = to_iso3(values, origin=origin, warn=warn)
    return _box(combined_from_iso3(iso3, advanced), index, scalar, "string")
