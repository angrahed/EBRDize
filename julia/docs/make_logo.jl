# Writes docs/src/assets/logo.svg. Run from the package root (julia/):  julia docs/make_logo.jl
#
# A hex map of countries, west to east and north to south, from western Europe and Scandinavia
# to Central Asia, with the southern and eastern Mediterranean below. Each tile is coloured by
# the group EBRDo gives its country: the EBRD's economies of operation by region, the default
# comparator group (Advanced Europe), or none of the groups selected. The map is stylised, not
# drawn to scale.
using Printf

const COLOURS = Dict(
    'P' => "#9558B2",   # central Europe and the Baltic states
    'R' => "#CB3C33",   # south-eastern Europe, Türkiye, the southern and eastern Mediterranean
    'G' => "#389826",   # eastern Europe and the Caucasus, Central Asia
    'B' => "#4063D8",   # Advanced Europe, the default comparator group
    '.' => "#E4EAFB")   # in no selected group: Russia, Afghanistan, Iran
# One string per row of tiles, north first; even rows sit half a tile to the right; a space is sea.
const MAP = (" BPP..",      # Scandinavia, the Baltic states, Russia
             "BBPGGG",      # the United Kingdom, Germany, Poland, Ukraine, Kazakhstan
             "BBPRGG",      # France, Austria, Hungary, Serbia, the Caucasus, Uzbekistan
             " BRRG.",      # Italy, the western Balkans, Türkiye, Turkmenistan, Afghanistan
             "RR RR.")      # Morocco, Tunisia, Egypt, Jordan, Iran
const A = 42                # a tile's circumradius in the lattice, in a 512 × 512 box
const GAP, ROUND = 6, 12    # the space between tiles, and the stroke that rounds their corners

f(x) = @sprintf("%.1f", x)

function tiles()
    w, h = sqrt(3) * A, 1.5A
    t = [((j - 1) * w + (iseven(i) ? w / 2 : 0), (i - 1) * h, c)
         for (i, row) in enumerate(MAP) for (j, c) in enumerate(row) if c != ' ']
    xs, ys = first.(t), getindex.(t, 2)
    dx, dy = 256 - (minimum(xs) + maximum(xs)) / 2, 256 - (minimum(ys) + maximum(ys)) / 2
    return [(x + dx, y + dy, c) for (x, y, c) in t]
end

# A pointy-topped hexagon whose rounded outline stops GAP / 2 short of the lattice cell.
function hexagon(x, y)
    r = (A * cosd(30) - GAP / 2 - ROUND / 2) / cosd(30)
    return "M" * join((f(x + r * cosd(90 + 60k)) * " " * f(y + r * sind(90 + 60k)) for k in 0:5), "L") * "Z"
end

function logo()
    io = IOBuffer()
    println(io, """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" role="img" aria-labelledby="title desc">""")
    println(io, """  <title id="title">EBRDo.jl</title>""")
    println(io, """  <desc id="desc">A hex map of countries from western Europe to Central Asia, with the southern and """ *
                """eastern Mediterranean below, each tile coloured by the group EBRDo puts its country in. Purple, red """ *
                """and green tiles are the EBRD's economies of operation, by region: central Europe and the Baltic """ *
                """states; south-eastern Europe, Türkiye and the southern and eastern Mediterranean; eastern Europe, """ *
                """the Caucasus and Central Asia. Blue tiles are the default comparator group, Advanced Europe, and """ *
                """pale tiles are countries in no selected group.</desc>""")
    println(io, """  <!-- Written by docs/make_logo.jl; change the map there. -->""")
    names = Dict('P' => "Central Europe and the Baltic states.",
                 'R' => "South-eastern Europe, Türkiye and the southern and eastern Mediterranean.",
                 'G' => "Eastern Europe and the Caucasus, and Central Asia.",
                 'B' => "Advanced Europe, the default comparator group.",
                 '.' => "Countries in no selected group.")
    all = tiles()
    for c in "PRGB."
        println(io, """  <!-- $(names[c]) -->""")
        println(io, """  <g fill="$(COLOURS[c])" stroke="$(COLOURS[c])" stroke-width="$ROUND" stroke-linejoin="round">""")
        for (x, y, k) in all
            k == c && println(io, """    <path d="$(hexagon(x, y))"/>""")
        end
        println(io, "  </g>")
    end
    println(io, "</svg>")
    return String(take!(io))
end

write(joinpath(@__DIR__, "src", "assets", "logo.svg"), logo())
