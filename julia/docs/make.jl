using Documenter
using EBRDo

DocMeta.setdocmeta!(EBRDo, :DocTestSetup, :(using EBRDo); recursive = true)

makedocs(;
    modules = [EBRDo],
    sitename = "EBRDo.jl",
    authors = "Anton Grahed",
    format = Documenter.HTML(; prettyurls = get(ENV, "CI", "false") == "true"),
    pages = [
        "Home" => "index.md",
        "Getting started" => "getting_started.md",
        "Groups & comparators" => "groups.md",
        "Tables.jl integration" => "tables.md",
        "API" => "api.md"
    ],
    warnonly = get(ENV, "CI", "false") != "true"
)

if get(ENV, "CI", "false") == "true"
    deploydocs(; repo = "github.com/angrahed/EBRDo", devbranch = "main")
end
