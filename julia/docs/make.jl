using Documenter
using EBRDize

DocMeta.setdocmeta!(EBRDize, :DocTestSetup, :(using EBRDize); recursive = true)

makedocs(;
    modules = [EBRDize],
    sitename = "EBRDize.jl",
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
    deploydocs(; repo = "github.com/angrahed/EBRDize", devbranch = "main")
end
