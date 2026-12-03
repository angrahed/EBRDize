"""Input -> canonical ISO3 resolution. Every classifier funnels its country vector
through :func:`to_iso3`, so membership tests are independent of whether the input is
ISO2, ISO3, ISO-numeric, or a country name. Resolution runs once per unique value.

Each unique value is resolved INDEPENDENTLY in priority order (overrides -> ISO3 ->
ISO2 -> ISO-numeric -> name); the first hit wins. Nothing is inferred from a value's
neighbours, so mixed-scheme columns, case/accent variants, and the EBRD-specific
spellings all resolve, and a value never crashes (it just becomes ``None``).

Ported from the R package's ``R/resolve.R``.
"""

from __future__ import annotations

import functools
import warnings

import numpy as np
import pandas as pd

from . import _coco
from .reference_data import (
    CODE_ALIASES, ENGINE_ISO3_TO_CANONICAL, KOSOVO_ALIASES, NAME_OVERRIDES,
)

# Match by hint PRIORITY (used by auto-detection in tables.py).
GUESS_MIN_SIMILARITY = 0.5

_CASCADE = ("iso3c", "iso2c", "iso3n", "country.name")


@functools.lru_cache(maxsize=1)
def override_lookup():
    """Case-insensitive override map (Kosovo aliases + name fixes + code aliases).

    Keyed lowercase. Kosovo aliases take precedence over the generic name overrides on
    key collisions, matching R's ``c(kosovo_aliases, name_overrides, code_aliases)``
    then de-dup order.
    """
    merged = {}
    for source in (KOSOVO_ALIASES, NAME_OVERRIDES, CODE_ALIASES):
        for key, val in source.items():
            lk = key.lower()
            if lk not in merged:
                merged[lk] = val
    return merged


def _is_missing(v):
    if v is None:
        return True
    try:
        return bool(pd.isna(v))
    except (TypeError, ValueError):
        return False


def _normalize(value):
    """Stringify one raw input value the way R/Stata do; ``None`` if missing.

    Numerics count as ISO-numeric only when integer-valued: ``398 -> "398"`` but
    ``2020`` stays ``"2020"`` (and simply fails to resolve), ``398.5 -> "398.5"``.
    Booleans are never country codes.
    """
    if isinstance(value, bool):  # checked before int: bool is a subclass of int
        return None
    if _is_missing(value):
        return None
    if isinstance(value, (int, np.integer)):
        return str(int(value))
    if isinstance(value, (float, np.floating)):
        return str(int(value)) if float(value).is_integer() else str(value)
    return str(value).strip()


def _gated(values, scheme, keep):
    """Send only the values passing ``keep(v)`` (already upper-cased) to coco.

    coco's ISO2/ISO3 conversion scans *substrings* of longer strings (e.g. "GERMANY"
    under ISO2 matches ER/GE/MA), so we must restrict each code scheme to genuine
    fixed-width codes first — mirroring ``countrycode``'s exact matching.
    """
    idx = [i for i, v in enumerate(values) if v is not None and keep(v)]
    out = [None] * len(values)
    if idx:
        res = _coco.to_iso3_scheme([values[i].upper() for i in idx], scheme)
        for i, r in zip(idx, res):
            out[i] = r
    return out


def _iso3n_key(v):
    """Canonical ISO-numeric string for one normalized value, or ``None``.

    Only genuine integer strings are ISO-numeric (mirrors R's ``^[0-9]+$`` gate), and
    only within 0..999: ISO-numeric codes have three digits, so a long digit string is
    an id, not a code. Leading zeros are dropped (``"008"`` -> ``"8"``), as R's
    ``as.integer`` and Julia's ``parse`` do; coco matches the unpadded form only.
    """
    if v is not None and v.isascii() and v.isdigit() and int(v) <= 999:
        return str(int(v))
    return None


def resolve_scheme(values, scheme):
    """Resolve a list of normalized strings under a single scheme; ``None`` if unresolved."""
    if scheme == "iso3n":
        return _gated([_iso3n_key(v) for v in values], "iso3n", lambda v: True)
    if scheme == "iso3c":
        return _gated(values, "iso3c", lambda v: len(v) == 3 and v.isalpha())
    if scheme == "iso2c":
        return _gated(values, "iso2c", lambda v: len(v) == 2 and v.isalpha())
    # country.name / regex matcher (case/accent tolerant). The engine's own code for
    # Kosovo is mapped to the canonical key.
    return [ENGINE_ISO3_TO_CANONICAL.get(r, r)
            for r in _coco.to_iso3_scheme(values, scheme)]


def resolve_cascade(uniques, origin=None):
    """Resolve unique (already-normalized) values to ISO3 by the per-value cascade.

    ``origin`` (optional) restricts the cascade to a single scheme; overrides are always
    applied first. ``None`` where unresolved.
    """
    out = [None] * len(uniques)

    ov = override_lookup()
    for i, v in enumerate(uniques):
        if v is not None:
            hit = ov.get(v.lower())
            if hit is not None:
                out[i] = hit

    schemes = _CASCADE if origin is None else (origin,)
    for scheme in schemes:
        idx = [i for i, r in enumerate(out) if r is None]
        if not idx:
            break
        res = resolve_scheme([uniques[i] for i in idx], scheme)
        for i, r in zip(idx, res):
            out[i] = r
    return out


def resolve_name_vec(values):
    """Resolve a list of country names to ISO3 (override-aware); ``None`` if unresolved."""
    norm = [_normalize(v) for v in values]
    return resolve_cascade(norm, "country.name")


def to_iso3(x, origin=None, warn=True):
    """Resolve a country vector to canonical ISO3 (Kosovo -> ``"KOS"``).

    Operates on the unique non-missing values and scatters the result back. Missing
    inputs and unresolvable values both become ``None``. Returns a plain list the same
    length as ``x``.
    """
    norm = [_normalize(v) for v in x]
    uniques = list(dict.fromkeys(v for v in norm if v is not None))
    if not uniques:
        return [None] * len(norm)

    resolved = resolve_cascade(uniques, origin)
    mapping = dict(zip(uniques, resolved))

    if warn:
        bad = [u for u in uniques if mapping[u] is None]
        if bad:
            shown = ", ".join(repr(b) for b in bad)
            warnings.warn(
                f"EBRDo: could not resolve {len(bad)} value(s) to a country: {shown}.",
                stacklevel=2,
            )

    return [mapping.get(v) if v is not None else None for v in norm]
