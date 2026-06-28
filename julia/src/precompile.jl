@setup_workload begin
    @compile_workload begin
        # __init__ has not run yet during precompilation; build the comparator sets
        # explicitly (CountryCodes' data is loaded as a dependency).
        _ensure_loaded!()

        ebrdize((; iso3c = ["KAZ", "DEU", "KOS", "TUR", "HKG", "USA"]), :iso3c;
            warn = false)
        ebrdize((; country = ["Kazakhstan", "Germany", "Kosovo"]), :country;
            origin_scheme = :country_name_en,
            comparators = ["Advanced Economies"], warn = false)

        is_ebrd_coo(["POL", "USA"]; warn = false)
        is_ebrd_coo("Kazakhstan"; warn = false)
        ebrd_name(["TWN", "MAC", "FRA"]; warn = false)
        ebrd_region(["DEU", "POL"]; warn = false)
        transition_group(["BGR", "KOS"]; warn = false)
        combined_group(["UKR", "RUS", "DEU"]; warn = false)
    end
end
