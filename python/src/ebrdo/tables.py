"""The :func:`ebrdo` umbrella: add EBRD classification columns to a pandas DataFrame.

Ported from the R package's ``R/ebrdo.R`` and ``R/utils.R``.
"""

from __future__ import annotations

import warnings

import pandas as pd

from .classify import (
    check_advanced,
    combined_from_iso3,
    comparator_plan,
    coo_from_iso3,
    group_from_iso3,
    name_from_iso3,
)
from .reference_data import REGION_MAP, TRANSITION_MAP
from .resolve import GUESS_MIN_SIMILARITY, to_iso3

DEFAULT_OUT_NAMES = {
    "coo": "ebrd_coo",
    "name": "ebrd_name",
    "region": "ebrd_region",
    "transition": "transition_group",
    "combined": "combined_group",
}

_VALID_COLUMNS = tuple(DEFAULT_OUT_NAMES)

# Column names that conventionally hold a country identifier (matched by priority).
COUNTRY_NAME_HINTS = [
    "iso3c", "iso3", "iso2c", "iso2", "country", "country_name", "countryname",
    "country.name", "economy", "nation", "ccode",
]


def resolve_out_names(col_names):
    out = dict(DEFAULT_OUT_NAMES)
    if col_names:
        unknown = set(col_names) - set(out)
        if unknown:
            raise ValueError(
                f"Unknown col_names key(s): {sorted(unknown)}. "
                f"Valid roles: {list(DEFAULT_OUT_NAMES)}."
            )
        out.update(col_names)
    return out


def warn_overwrite(existing, new_names):
    clash = [n for n in new_names if n in set(existing)]
    if clash:
        warnings.warn(f"EBRDo: overwriting existing column(s): {clash}.", stacklevel=3)


def _candidate_columns(df, n=1000):
    """Object/string/categorical columns, each as a list of up to ``n`` string values."""
    out = {}
    for col in df.columns:
        s = df[col]
        if s.dtype == object or isinstance(s.dtype, (pd.StringDtype, pd.CategoricalDtype)):
            out[col] = [None if pd.isna(v) else str(v) for v in s.head(n).tolist()]
    return out


def auto_detect_country(df):
    """Find the country column: by name hint priority, else by content match rate."""
    lc = {str(c).lower(): c for c in df.columns}
    # Match by hint PRIORITY (iso3c > iso2c > country > ...), not column position.
    for h in COUNTRY_NAME_HINTS:
        if h in lc:
            return lc[h]

    best, best_score = None, -1.0
    for col, vals in _candidate_columns(df).items():
        nonnull = [v for v in vals if v is not None]
        if not nonnull:
            continue
        iso3 = to_iso3(nonnull, warn=False)
        score = sum(c is not None for c in iso3) / len(nonnull)
        if score >= GUESS_MIN_SIMILARITY and score > best_score:
            best, best_score = col, score
    if best is None:
        raise ValueError(
            "EBRDo: could not detect a country column. Pass `country` naming the "
            "column that holds country identifiers."
        )
    return best


def _resolve_colname(df, country):
    if country is None:
        return auto_detect_country(df)
    if isinstance(country, str):
        if country not in df.columns:
            raise KeyError(f"EBRDo: column {country!r} not found.")
        return country
    raise TypeError("`country` must be a column name (str) or None.")


def build_ebrd_cols(values, index, comparators, advanced, abbreviate, columns,
                    col_names, origin, warn):
    """Build the requested EBRD columns from a vector of country identifiers.

    Returns a dict of ``{output_name: pandas.Series}`` in the requested order.
    """
    bad = [c for c in columns if c not in _VALID_COLUMNS]
    if bad:
        raise ValueError(f"Unknown column(s): {bad}. Valid: {list(_VALID_COLUMNS)}.")
    out_names = resolve_out_names(col_names)
    iso3 = to_iso3(list(values), origin=origin, warn=warn)
    plan = comparator_plan(comparators)
    check_advanced(advanced)

    builders = {
        "coo": lambda: (coo_from_iso3(iso3), "Int8"),
        "name": lambda: (name_from_iso3(iso3), "string"),
        "region": lambda: (group_from_iso3(iso3, REGION_MAP, plan, abbreviate), "string"),
        "transition": lambda: (group_from_iso3(iso3, TRANSITION_MAP, plan, abbreviate), "string"),
        "combined": lambda: (combined_from_iso3(iso3, advanced), "string"),
    }
    cols = {}
    for key in columns:
        data_list, dtype = builders[key]()
        cols[out_names[key]] = pd.Series(data_list, index=index, dtype=dtype)
    return cols


def ebrdo(data, country=None, *, comparators="Advanced Europe",
          advanced="Advanced Europe", abbreviate=False,
          columns=("coo", "name", "region", "transition", "combined"),
          col_names=None, origin=None, warn=True, inplace=False):
    """Add EBRD classification columns to a pandas DataFrame.

    Augments ``data`` with EBRD indicators and group variables, keyed on a country
    column (values in ISO2, ISO3, ISO-numeric, or country-name form). The country column
    is auto-detected, so ``ebrdo(df)`` works; pass ``country`` to name it explicitly.

    Columns added (default names): ``ebrd_coo`` (1 if an EBRD Country of Operation, 0
    otherwise, missing if unresolved), ``ebrd_name`` (EBRD-spelled English name),
    ``ebrd_region`` (official EBRD region group), ``transition_group`` (Transition Report
    group), and ``combined_group``.

    Parameters
    ----------
    data : pandas.DataFrame
    country : str, optional
        The country column name. ``None`` (default) auto-detects it.
    comparators : str or sequence of str
        Comparator groups to place non-COO countries into, for the region and transition
        columns (default ``"Advanced Europe"``). Overlapping selections raise an error.
        Ireland is always excluded.
    advanced : str
        Which advanced bucket ``combined_group`` uses: ``"Advanced Europe"``,
        ``"Advanced Economies"``, or ``"IMF Advanced Economies"``.
    abbreviate : bool
        If ``True``, shorten region labels to CEB/EEC/SEMED/SSA.
    columns : sequence of str
        Which columns to add; any of ``"coo"``, ``"name"``, ``"region"``,
        ``"transition"``, ``"combined"``.
    col_names : dict, optional
        Override output column names, keyed by role, e.g. ``{"name": "country_ebrd"}``.
    origin : str, optional
        Coding scheme of the country column (``"iso3c"``, ``"iso2c"``, ``"iso3n"``, or
        ``"country.name"``). ``None`` (default) guesses per value.
    warn : bool
        Warn about values that cannot be resolved and about column overwrites.
    inplace : bool
        If ``True``, add columns to ``data`` in place and return it. Otherwise (default)
        return a modified copy, leaving ``data`` untouched.

    Returns
    -------
    pandas.DataFrame
        ``data`` (or a copy) with the classification columns added.
    """
    if not isinstance(data, pd.DataFrame):
        raise TypeError(
            f"EBRDo: don't know how to ebrdo an object of type {type(data).__name__}; "
            "pass a pandas DataFrame."
        )
    cc = _resolve_colname(data, country)
    cols = build_ebrd_cols(data[cc], data.index, comparators, advanced, abbreviate,
                           columns, col_names, origin, warn)
    if warn:
        warn_overwrite(data.columns, cols.keys())
    target = data if inplace else data.copy()
    for name, col in cols.items():
        target[name] = col
    return target
