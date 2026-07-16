"""Adapter around ``country_converter`` (coco), the ISO/name harmonization engine.

This is the Python analog of R's ``countrycode`` / Julia's ``CountryCodes.jl``. All
scheme conversions (ISO2/ISO3/ISO-numeric/name -> ISO3) and the fallback English name
lookup go through here so the rest of the package never touches coco directly.

Two coco quirks are handled here:

* ``convert(..., not_found=None)`` *keeps the input value* for unmatched entries rather
  than returning ``None``; a falsy ``not_found`` (e.g. ``""``) is ignored the same way.
  We therefore pass a distinctive truthy sentinel and translate it back to ``None``.
* a single name that matches several regexes comes back as a *list* (e.g.
  ``"Taipei China" -> ["CHN", "TWN"]``); we collapse it to the first match.
"""

from __future__ import annotations

import functools
import logging

_SENTINEL = "\x00__EBRDO_NOT_FOUND__\x00"  # truthy, can never be a real ISO3

# coco's per-scheme source names.
SCHEME_SRC = {
    "iso3c": "ISO3",
    "iso2c": "ISO2",
    "iso3n": "ISOnumeric",
    "country.name": "regex",
    "country_name": "regex",
}


@functools.lru_cache(maxsize=1)
def converter():
    """Return a single memoized ``CountryConverter`` instance."""
    import country_converter as coco

    # coco logs a warning per unmatched value; silence it (we surface our own warning).
    logging.getLogger("country_converter").setLevel(logging.ERROR)
    return coco.CountryConverter()


def _clean(result):
    """Map coco's sentinel/keep-input results back to ``None``; flatten multi-matches."""
    out = []
    for r in result:
        if isinstance(r, list):  # multi-regex match -> take the first ISO3
            r = next((x for x in r if x != _SENTINEL), None)
        out.append(None if (r is None or r == _SENTINEL) else r)
    return out


def to_iso3_scheme(values, scheme):
    """Convert a list of values to ISO3 under a single coco scheme.

    Returns a list the same length as ``values``; unmatched entries are ``None``.
    """
    values = list(values)
    if not values:
        return []
    src = SCHEME_SRC[scheme]
    result = converter().convert(values, src=src, to="ISO3", not_found=_SENTINEL)
    if not isinstance(result, list):  # coco returns a scalar for a length-1 input
        result = [result]
    return _clean(result)


def iso3_to_name(iso3_values):
    """Map ISO3 codes to coco's short English name; unmatched -> ``None``."""
    iso3_values = list(iso3_values)
    if not iso3_values:
        return []
    result = converter().convert(iso3_values, src="ISO3", to="name_short",
                                 not_found=_SENTINEL)
    if not isinstance(result, list):
        result = [result]
    return _clean(result)
