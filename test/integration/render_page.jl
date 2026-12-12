# The page driver of `docs/render_page.jl`, which renders the `.jmd` pages of `weave/` into
# Markdown. `test/fixtures/page.expected.md` is the recorded reference rendering of
# `test/fixtures/page.jmd` (code hidden, a chunk's printed output in its place, GitHub Markdown);
# the comparison drops trailing spaces and collapses runs of blank lines, which Markdown does not
# read.

using Test

include(joinpath(@__DIR__, "..", "..", "docs", "render_page.jl"))

const FIXTURES = joinpath(@__DIR__, "..", "fixtures")

module FixtureModule
using Markdown
using Markdown: MD, Paragraph, LineBreak
_linebreak(io) = show(io, "text/markdown", MD(Paragraph([LineBreak()])))
function fixture_run(k)
    show(stdout, "text/markdown", Markdown.parse("## Method $(k)"))
    _linebreak(stdout)
    show(stdout, "text/markdown", Markdown.parse("[Plots](method$(k).md)"))
    _linebreak(stdout)
    show(stdout, "text/markdown",
        Markdown.parse("**Simulation crashed after $(k) of 10 time steps: solver error – Unstable.**"))
    _linebreak(stdout)
    show(stdout, "text/markdown", Markdown.parse("![fixture](figures/method$(k).png)"))
    nothing
end
end

normalise(s) = strip(replace(join(rstrip.(split(s, '\n')), '\n'), r"\n{3,}" => "\n\n"))

# The reference page is Weave 0.10.12's output on Julia 1.13, whose Markdown standard library
# prints a hard line break, `LineBreak()`, as an empty line; Julia 1.15 prints it as a line that
# holds only `\`. On a Julia other than 1.13 the comparison drops such a line first.
hardbreaks(s) = VERSION.minor == 13 ? s : replace(s, r"^\\$"m => "")

# Writes `text` to `<dir>/<name>` and returns its path.
function page(dir, text; name = "page.jmd")
    path = joinpath(dir, name)
    write(path, text)
    path
end

# The `ArgumentError` that `f()` throws, or `nothing` where it throws none.
function argument_error(f)
    try
        f()
    catch e
        e isa ArgumentError && return e
        rethrow()
    end
    nothing
end

@testset "The fixture renders as its reference page" begin
    out = joinpath(mktempdir(), "out")
    path = render_page(joinpath(FIXTURES, "page.jmd"), out, FixtureModule)
    @test path == joinpath(out, "page.md")
    @test isfile(path)
    @test normalise(hardbreaks(read(path, String))) ==
          normalise(read(joinpath(FIXTURES, "page.expected.md"), String))
end

@testset "A chunk runs in the output directory" begin
    dir = mktempdir()
    caller = mkpath(joinpath(dir, "caller"))
    chunk = "```julia\nwrite(\"written.txt\", \"x\"); nothing\n```\n"
    src = page(dir, "# Page\n\n" * chunk)
    bad = page(dir, "# Page\n\n" * chunk * "\n```julia\nerror(\"boom\")\n```\n"; name = "bad.jmd")
    # `pwd()` returns the resolved path, and a temporary directory can lie below a link, such as
    # `/var` on macOS, so the directories are compared by `realpath`
    cd(caller) do
        path = render_page(src, "out", Module())
        @test path == joinpath("out", "page.md")
        @test realpath(pwd()) == realpath(caller)
        @test isfile(joinpath(caller, "out", "written.txt"))
        @test read(joinpath(caller, "out", "written.txt"), String) == "x"
        @test !isfile(joinpath(caller, "written.txt"))

        @test_throws LoadError render_page(bad, "out2", Module())
        @test realpath(pwd()) == realpath(caller)
        @test isfile(joinpath(caller, "out2", "written.txt"))
        @test !isfile(joinpath(caller, "written.txt"))
    end
end

@testset "An exception in a chunk propagates" begin
    dir = mktempdir()
    src = page(dir, "# Page\n\n```julia\nerror(\"boom\")\n```\n")
    out = joinpath(dir, "out")
    err = try
        render_page(src, out, Module())
        nothing
    catch e
        e
    end
    @test err isa LoadError
    @test err.file == "$(src):4"
    @test err.line == 1
    @test err.error isa ErrorException
    @test err.error.msg == "boom"
    @test !isfile(joinpath(out, "page.md"))
end

@testset "A chunk whose value is not nothing is refused" begin
    dir = mktempdir()
    src = page(dir, "# Page\n\n```julia\n1 + 1\n```\n")
    out = joinpath(dir, "out")
    err = argument_error(() -> render_page(src, out, Module()))
    @test err isa ArgumentError
    @test occursin("$(src):4", err.msg)
    @test !isfile(joinpath(out, "page.md"))
    # an empty chunk evaluates to `nothing` and writes nothing
    src = page(dir, "# Page\n\n```julia\n```\n"; name = "empty.jmd")
    @test read(render_page(src, out, Module()), String) == "# Page\n\n"
end

@testset "What the pages do not use is refused" begin
    dir = mktempdir()
    out = joinpath(dir, "out")
    cases = ("options.jmd" => ("# Page\n\n```julia; echo = true\nnothing\n```\n", 3),
        "inline.jmd" => ("# Page\n\nThe sum is `j 2 + 3`.\n", 3),
        "inline-julia.jmd" => ("# Page\n\nThe sum is `julia 2 + 3`.\n", 3),
        "unclosed.jmd" => ("# Page\n\n```julia\nnothing\n\nText.\n", 3))
    for (name, (text, line)) in cases
        src = page(dir, text; name)
        err = argument_error(() -> render_page(src, out, Module()))
        @test err isa ArgumentError
        @test err !== nothing && occursin("$(src):$(line)", err.msg)
        @test !isfile(joinpath(out, first(splitext(name)) * ".md"))
    end
end

@testset "Other chunk fences, inline code lines and a YAML header are refused" begin
    dir = mktempdir()
    out = joinpath(dir, "out")
    fence = "a chunk fence other than ```julia is not supported"
    bang = "an inline code line `! …` is not supported"
    yaml = "a YAML header is not supported"
    cases = ("tilde.jmd" => ("# Page\n\n~~~julia\nnothing\n~~~\n", 3, fence),
        "tilde-braces.jmd" => ("# Page\n\n~~~{julia}\nnothing\n~~~\n", 3, fence),
        "braces.jmd" => ("# Page\n\n```{julia}\nnothing\n```\n", 3, fence),
        "bang.jmd" => ("# Page\n\n! 2 + 3\n", 3, bang),
        "yaml.jmd" => ("---\ntitle: Page\n---\n\n# Page\n", 1, yaml))
    for (name, (text, line, phrase)) in cases
        src = page(dir, text; name)
        err = argument_error(() -> render_page(src, out, Module()))
        @test err isa ArgumentError
        @test err !== nothing && err.msg == "$(src):$(line): $(phrase)"
        @test !isfile(joinpath(out, first(splitext(name)) * ".md"))
    end
    # the same characters elsewhere are text
    text = "# Page\n\nA line with ! 2 + 3 and ~~~julia inside.\n\n" *
           "![figure](figure.png)\n\n---\n\nText.\n"
    src = page(dir, text; name = "text.jmd")
    @test read(render_page(src, out, Module()), String) == text
end

@testset "A page without a chunk is copied" begin
    dir = mktempdir()
    text = "# Poincaré\n\nA paragraph with `code`, Δt and – a dash.\n\n```math\n" *
           "I_{1} = \\oint_{\\gamma} \\vartheta_{i} (q) \\, dq^{i}\n```\n\nThe end, no newline"
    src = page(dir, text)
    out = joinpath(dir, "new", "out")
    path = render_page(src, out, Module())
    @test isdir(out)
    @test read(path) == codeunits(text)
end

@testset "Chunk fences, output and an existing page" begin
    dir = mktempdir()
    out = joinpath(dir, "out")
    mkpath(out)
    write(joinpath(out, "page.md"), "an old page that is longer than the new one\n" ^ 10)
    # an opener and a closer with trailing spaces; output without a final newline
    src = page(dir, "Before\n```julia  \nprint(\"out\"); nothing\n```  \nAfter\n")
    path = render_page(src, out, Module())
    @test read(path, String) == "Before\nout\nAfter\n"
end
