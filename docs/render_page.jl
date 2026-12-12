# The page driver of `docs/weave.jl` and the `weave/*.jl` drivers. It renders a `.jmd` page into
# GitHub Markdown: a chunk's code is not shown, and what it prints takes its place in the page.
# It uses Base alone, so that the drivers run in any environment that loads the problem modules.

"""
    render_page(source, out_dir, mod)

Render the page `source` into `<out_dir>/<name of source without its extension>.md`, create
`out_dir` where it does not exist, and return the path of the page written.

Each line outside a chunk is copied unchanged, a fenced block other than a `julia` chunk (such as
```` ```math ````) included. A chunk opens with a line equal to ```` ```julia ```` and closes with a
line equal to ```` ``` ````, each up to trailing spaces. Its code is evaluated in `mod` by
`Base.include_string(mod, code, "<source>:<n>")`, with `n` the page line of its first code line,
in the working directory `out_dir`, where the pages write their figures and plot pages; the
caller's working directory is restored afterwards. What the chunk prints to standard output takes
its place in the page.

A page fails rather than carry an error or a value: an exception of a chunk propagates as
`include_string` raises it, and a chunk whose value is not `nothing`, a chunk header with options,
inline code (`` `j …` `` or `` `julia …` ``) and a chunk that is not closed each throw an
`ArgumentError` that names the page and the line. So do three more forms of a chunk, of inline
code and of options: a chunk opened by ```` ~~~julia ````, ```` ~~~{julia} ```` or
```` ```{julia} ````, a line that starts with `!` and white space, and a YAML header, a first
line equal to `---`. A page that fails writes no page file.
"""
function render_page(source::AbstractString, out_dir::AbstractString, mod::Module)
    lines = readlines(source; keep = true)
    mkpath(out_dir)
    page = IOBuffer()
    i = 1
    while i <= length(lines)
        line = lines[i]
        if startswith(line, "```julia")
            rstrip(line) == "```julia" ||
                throw(ArgumentError("$(source):$(i): a chunk header with options is not supported"))
            j = findnext(l -> rstrip(l) == "```", lines, i + 1)
            j === nothing && throw(ArgumentError("$(source):$(i): the chunk is not closed"))
            name = "$(source):$(i + 1)"
            code = join(lines[(i + 1):(j - 1)])
            value, output = mktemp() do path, io
                result = cd(out_dir) do
                    redirect_stdout(io) do
                        Base.include_string(mod, code, name)
                    end
                end
                close(io)
                (result, read(path, String))
            end
            value === nothing || throw(ArgumentError(
                "$(name): the chunk's value is a $(typeof(value)), not nothing"))
            write(page, output)
            isempty(output) || endswith(output, '\n') || write(page, '\n')
            i = j + 1
        else
            occursin(r"`j |`julia ", line) &&
                throw(ArgumentError("$(source):$(i): inline code is not supported"))
            startswith(line, r"~~~\{?julia|```\{julia") && throw(ArgumentError(
                "$(source):$(i): a chunk fence other than ```julia is not supported"))
            startswith(line, r"!\s") && throw(ArgumentError(
                "$(source):$(i): an inline code line `! …` is not supported"))
            i == 1 && rstrip(line) == "---" &&
                throw(ArgumentError("$(source):$(i): a YAML header is not supported"))
            write(page, line)
            i += 1
        end
    end
    path = joinpath(out_dir, first(splitext(basename(source))) * ".md")
    write(path, take!(page))
    return path
end
