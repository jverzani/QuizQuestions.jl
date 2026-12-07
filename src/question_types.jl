abstract type Question end

mutable struct Stringq <: Question
    re::Regex
    filter::Regex
    label
    hint
    explanation
    placeholder
end

"""
    stringq(re::Regex; filter::Regex=r"", label="", hint="", explanation="", placeholder="")

Match string answer with regular expression

Arguments:

* `re`: a regular expression for grading

* `filter`: a regular expression for what to remove from the string before matching (e.g. `r"\\s"` to remove whitespace)

* `label`: optional label for the form element

* `hint`: optional plain-text hint that can be seen on hover

* `explanation`: text to display on a wrong selection

* `placeholder`: text shown when input widget is initially drawn

## Example

```
re = Regex("^abc")
stringq(re, label="First 3 letters...")
```

"""
stringq(re::Regex; filter::Regex=r"", label="", hint="", explanation="",  placeholder=nothing) =
    Stringq(re, filter, label, hint, explanation, placeholder)

##
mutable struct Scriptq <: Question
    funct::AbstractString
    label
    hint
    explanation
    placeholder
end

"""
    scriptq(funct::AbstractString, runonce::AbstractString=""; label="", hint="", explanation="", placeholder="")

Check string answer with custom script

Arguments:

* `funct`: a string representing the name of a JavaScript function/closure of signature `(str: string): boolean`

* `label`: optional label for the form element

* `hint`: optional plain-text hint that can be seen on hover

* `explanation`: text to display on a wrong selection

* `placeholder`: text shown when input widget is initially drawn

## Example

```javascript
// in JavaScript
function threshold(t) {
    return (input) => input >= t;
}
```

```julia
# in Julia
stringq("threshold(42)", label="A large number")
```

"""
scriptq(funct::AbstractString; label="", hint="", explanation="",  placeholder=nothing) =
    Scriptq(funct, label, hint, explanation, placeholder)

##
mutable struct Numericq <: Question
    val
    atol
    units
    label
    hint
    explanation
    placeholder
end

"""
    numericq(value, atol=1e-3; label="", hint="", units="", explanation="", placeholder=nothing)

Match a numeric answer

Arguments:

* `value`: the numeric answer

* `atol`: ``|\\mathrm{answer} - \\mathrm{value}| \\le \\mathrm{atol}`` is used to determine correctness

* `label`: optional label for the form element

* `hint`: optional plain-text hint that can be seen on hover

* `units`: a string indicating expected units

* `placeholder`: text shown when input widget is initially drawn

"""
function numericq(val, atol=1e-3, args...;
                  label="",
                  hint="", units::AbstractString="",
                  explanation="",
                  placeholder=nothing)

    Numericq(val, atol,  units, label, hint, explanation, placeholder)
end

numericq(val::Int; kwargs...) = numericq(val, 0; kwargs...)



##
mutable struct Radioq <: Question
    choices
    answer
    values
    labels
    label
    hint
    explanation
    inline
end

"""
    radioq(choices, answer; label="", hint="", explanation="", keep_order=false)

Multiple choice question (one of several)

Arguments:

* `choices`: indexable collection of choices. As seen in the example, choices can be formatted with markdown.

* `answer::Int`: index of correct choice

* `keep_order::Boolean`: if `true` keeps display order of choices, otherwise they are shuffled

* `inline::Bool`: hint to render inline (or not) if supported

* `label`: optional label for the form element

* `hint`: optional plain-text hint that can be seen on hover

* `explanation`: text to display on a wrong selection

## Example:

```
choices = ["beta", raw"``\\beta``", "`beta`"]
answer = 2
radioq(choices, answer; hint="Which is the Greek symbol?")
```

"""
function radioq(choices, answer::Integer;
                label="", hint="", explanation="",
                inline::Bool=(hint!=""),
                keep_order::Bool=false)
    inds = collect(1:length(choices))
    values = copy(inds)
    labels = choices
    !keep_order && shuffle!(inds)

    Radioq(choices[inds], findfirst(isequal(answer), inds),
           values, labels[inds], label, hint, explanation, inline)
end

##
mutable struct Buttonq <: Question
    choices
    answer
    label
    hint
    explanation
    colors
end

const old_colors = (GREEN="#FF0000AA",
              RED = "#00AA33AA",
              BLUE = nothing)

#https://github.com/JuliaLang/julia-logo-graphics/blob/master/images/julia-colors.svg
#https://gist.github.com/lopspower/03fb1cc0ac9f32ef38f4
const julia_colors = (GREEN="#3898261A",
                      RED = "#CB3C331A",
                      BLUE = "#4063D81A",
                      PURPLE = "#9558B21A")
#D3D3D366 was this bg color
"""
    buttonq(choices, answer; label="", hint="", [colors])

Use buttons for multiple choice (one of many). Show answer after first click.

Arguments:

* `choices`: indexable collection of choices. As seen in the example, choices can be formatted with markdown.

* `answer::Int`: index of correct choice

* `label`: optional label for the form element

* `hint`: optional plain-text hint that can be seen on hover

* `explanation`: text to display on a wrong selection

* `colors` a named tuple with colors for `GREEN`, `RED`, and `BLUE`

## Example:

```
choices = ["beta", raw"``\\beta``", "`beta`"]
answer = 2
explanation = "The other two answers are not a symbol, but a name"
buttonq(choices, answer; label="Which is the Greek symbol?",
        explanation=explanation)
```
"""
function buttonq(choices, answer::Integer;
                 label="", hint="", explanation="",
                 colors=julia_colors
                 )

    answers = [i == answer ? "correct" : "incorrect" for i ∈ eachindex(choices)]
    Buttonq(choices, answers, label, hint, explanation, colors)
end





##
mutable struct Multiq <: Question
    choices
    answer
    values
    labels
    label
    hint
    explanation
    inline
end

"""
    multiq(choices, answers; label="", hint="", explanation="", keep_order=false)

Multiple choice question (one *or more* of several)

Arguments:

* `choices`: indexable collection of choices. As seen in the example, choices can be formatted with markdown.

* `answers::Vector{Int}`: index of correct choice(s)

* `keep_order::Boolean`: if `true` keeps display order of choices, otherwise they are shuffled

* `inline::Bool`: hint to render inline (or not) if supported

* `label`: optional label for the form element

* `hint`: optional plain-text hint that can be seen on hover

* `explanation`: text to display on a wrong selection

## Example

```
choices = ["pear", "tomato", "banana"]
answers = [1,3]
multiq(choices, answers; label="yellow foods", hint="not the red one!")
```

"""
function multiq(choices, answers;
                label="", hint="", explanation="",
                inline::Bool=(hint!=""),
                keep_order::Bool=false)
    inds = collect(1:length(choices))
    values = copy(inds)
    labels = choices
    !keep_order && shuffle!(inds)

    Multiq(choices[inds], findall(in(answers), inds),
           values, labels[inds], label, hint, explanation, inline)
end

## ----
mutable struct MultiButtonq <: Question
    choices
    answer
    values
    labels
    label
    hint
    explanation
    inline
end

"""
    multibuttonq(choices, answers; label="", hint="", explanation="", keep_order=false)

Multiple choice question (zero, one *or more* of several) using buttons and a "done" button to reveal  the answers and whether the user input is correct.

Arguments:

* `choices`: indexable collection of choices. As seen in the example, choices can be formatted with markdown.

* `answers::Vector{Int}`: index of correct choice(s)

* `keep_order::Boolean`: if `true` keeps display order of choices, otherwise they are shuffled

* `inline::Bool`: hint to render inline (or not) if supported

* `label`: optional label for the form element

* `hint`: optional plain-text hint that can be seen on hover

* `explanation`: text to display on a wrong selection

## Example

```
choices = ["pear", "tomato", "banana"]
answers = [1,3]
multibuttonq(choices, answers; label="yellow foods", hint="not the red one!")
```

"""
function multibuttonq(choices, answers;
                label="", hint="", explanation="",
                inline::Bool=(hint!=""),
                      keep_order::Bool=false)

    inds = collect(1:length(choices))
    values = copy(inds)
    labels = choices
    !keep_order && shuffle!(inds)

    MultiButtonq(choices[inds], findall(in(answers), inds),
           values, labels[inds], label, hint, explanation, inline)
end

##
mutable struct Matchq <: Question
    questions
    choices
    answer
    label
    hint
    explanation
end

"""
    matchq(questions, choices, answers; label="", hint="", explanation="")
    matchq(d::Dictionary; label="", hint="", explanation="")

Use a drop down to select the right match for each question.

Arguments:

* `questions`: Indexable collection of questions

* `choices`: indexable collection of choices for each question. As seen in the example, choices can be formatted with markdown.

* `answers`: for each question, the index from `choices` of the correct answer

* `d`: As an alternative, a dictionary of questions and answers can be specified. The choices will be taken from the values then randomized, the answers will be computed

* `label`: optional label for the form element

* `hint`: optional plain-text hint that can be seen on hover

* `explanation`: text to display on a wrong selection

## Examples

```
questions = ("Select a Volvo", "Select a Mercedes", "Select an Audi")
choices = ("XC90", "A4", "GLE 350", "X1") # may be more than questions
answer = (1,3,2) # indices of correct
matchq(questions, choices, answer)
```

This example uses a dictionary to specify the questions and choices:

```
d = Dict("Select a Volvo" => "XC90", "Select a Mercedes" => "GLE 250")
matchq(d)
```

"""
function matchq(questions, choices, answers;
                label="", hint="", explanation="")

    @assert length(questions) == length(answers)

    Matchq(questions, choices, answers,
           label, hint, explanation)
end

function matchq(d::AbstractDict; kwargs...)

    questions = collect(keys(d))
    choices = collect(values(d))
    n = length(questions)
    inds = shuffle(1:n)

    matchq(questions, choices[inds], sortperm(inds); kwargs...)
end



"""
    booleanq(ans; [label, hint, explanation])
True of false questions:

## Example:

```
booleanq(true; label="Does it hurt...")
```

"""
function booleanq(ans::Bool;
                  labels::Vector=["true", "false"],
                  label="", hint::AbstractString="", explanation="",
                  inline::Bool=true)
    choices = labels[1:2]
    ans = 2 - ans
    radioq(choices, ans;
           label=label, hint=hint, explanation=explanation,
           inline=inline, keep_order=true)
end

"""
    yesnoq(ans; [label, hint, explanation])

Boolean question with `yes` or `no` labels.

Examples:

```
yesnoq("yes")
yesnoq(true)
```

"""
yesnoq(ans::AbstractString, args...; kwargs...) = radioq(["Yes", "No"], ans == "yes" ? 1 : 2, args...; keep_order=true, kwargs...)
yesnoq(ans::Bool, args...; kwargs...) = yesnoq(ans ? "yes" : "no", args...;kwargs...)

## --------

abstract type FillBlankQ <: Question end

mutable struct FillBlankChoiceQ <: FillBlankQ
    question
    choices
    answer
    label
    hint
    explanation
end

mutable struct FillBlankStringQ <: FillBlankQ
    question
    re::Regex
    label
    hint
    explanation
    placeholder
end

mutable struct FillBlankNumericQ <: FillBlankQ
    question
    val
    atol
    label
    hint
    explanation
    placeholder
end


"""
    fillblankq(question answer::Regex; placeholder=nothing, [label, hint, explanation])
    fillblankq(question, choices, answer; keep_order=false,[label, hint, explanation])
    fillblankq(question, val, atol=0; placeholder=nothing, [label, hint, explanation])

Present a fill-in-the-blank question where the blank can be a selection, a number, or a string graded by a regular expression.

* `question`: A string. Use `____` (4 or more under scores) to indicate the blank.

Other rguments from `stringq`, `radioq`, and `numericq`

## Examples
```
question = "The quick brown fox jumped over the ____ dog"
fillblankq(question, r"lazy")
fillblankq(question, ("lazy", "brown", "sleeping"), 1)
fillblankq("____ ``+ 2  = 4``", 2)
```
"""
fillblankq(question, answer::Regex; label="", hint="", explanation="",
           placeholder=nothing) =
    FillBlankStringQ(question, answer, label, hint, explanation, placeholder)


function fillblankq(question, choices, answer; label="", hint="", explanation="",
                    keep_order=false)

    if !keep_order
        inds = collect(1:length(choices))
        values = copy(inds)
        labels = choices
        !keep_order && shuffle!(inds)
        choices = choices[inds]
        answer = findfirst(isequal(answer), inds)
    end


    FillBlankChoiceQ(question, choices, answer, label, hint, explanation)
end

fillblankq(question, val::Real, atol=0; label="", hint="", explanation="",
           placeholder=nothing) =
    FillBlankNumericQ(question, val, atol, label, hint, explanation, placeholder)

## ------

mutable struct HotspotQ <: Question
    imgfile
    xs
    ys
    label
    hint
    explanation
    correct_answer
    alt
    regions
end

"""
    hotspotq(imagefile, xs, ys=(0,1); label="", hint="", explanation="",
        correct_answer=nothing, alt="Image for the question", regions=nothing)

Question type to check if user clicks in a specified region of an image.

* `imgfile`: File of an image. The images will be encoded and embedded in the web page.

* `xs`: iterable specifying `(xmin, xmax)` with `0 <= xmin <= xmax <= 1`

* `ys`: iterable specifying `(ymin, ymax)`

* `correct_answer`: A text snippet of JavaScript which can be specified to add more complicated logic to test if an answer is correct. It must use `x` and `y` for the coordinates of the click.

* `alt`: alternative text describing the image for screen-reader users. Strongly encouraged: the default is generic.

* `regions`: a collection of `name => (x, y)` pairs. These are shown as a group of radio buttons beside the image, so the question can be answered with a keyboard or a screen reader; choosing one grades the point `(x, y)` (same coordinates as `xs` and `ys`, with `y` measured from the bottom). When not given, a 2×2, 3×3 or 4×4 grid of regions ("Top left", ...) is used, the smallest one in which some region's center is a correct answer. Give `regions` when `correct_answer` is specified or the correct area is small.

## Examples

```
using Plots
p1 = plot(x -> x^2, axis=nothing, legend=false)
p2 = plot(x -> x^3, axis=nothing, legend=false)
p3 = plot(x -> -x^2, axis=nothing, legend=false)
p4 = plot(x -> -x^3, axis=nothing, legend=false)
l = @layout [a b; c d]
p = plot(p1, p2, p3, p4, layout=l)
imgfile = tempname() * ".png"
savefig(p, imgfile)
hotspotq(imgfile, (0,1/2), (0, 1/2), label="What best matches the graph of ``f(x) = -x^4``?",
         alt="Four graphs in a 2 by 2 grid")
```

With named regions for the keyboard alternative:

```
regions = ["Top left: x²" => (1/4, 3/4), "Top right: x³" => (3/4, 3/4),
           "Bottom left: -x²" => (1/4, 1/4), "Bottom right: -x³" => (3/4, 1/4)]
hotspotq(imgfile, (0,1/2), (0, 1/2); regions=regions,
         label="What best matches the graph of ``f(x) = -x^4``?")
```

!!! note
    The display of the image is not adjusted by this question type and must
    be managed separately.

"""
function hotspotq(imgfile, xs, ys=(0,1);
                  label = "", hint="", explanation="",
                  correct_answer=nothing,
                  alt="Image for the question",
                  regions=nothing)
    q = HotspotQ(imgfile, xs, ys, label, hint, explanation, correct_answer,
                 alt, regions)
    if isnothing(regions) && (!isnothing(correct_answer) || isnothing(_default_grid(xs, ys)))
        @warn "hotspotq: pass `regions` so the question can be answered without a mouse"
    end
    q
end

# n×n grid of `name => (x, y)` pairs, centers of the cells, y from the bottom
function _grid_regions(n)
    rows = n == 2 ? ["Top", "Bottom"] : n == 3 ? ["Top", "Middle", "Bottom"] : nothing
    cols = n == 2 ? ["left", "right"] : n == 3 ? ["left", "center", "right"] : nothing
    [(isnothing(rows) ? "Row $i, column $j" : "$(rows[i]) $(cols[j])") =>
        ((j - 1/2)/n, 1 - (i - 1/2)/n) for i ∈ 1:n for j ∈ 1:n]
end

# smallest grid with a cell center inside the correct rectangle
function _default_grid(xs, ys)
    x₀, x₁ = extrema(xs)
    y₀, y₁ = extrema(ys)
    for n ∈ 2:4
        rs = _grid_regions(n)
        any(x₀ <= p[1] <= x₁ && y₀ <= p[2] <= y₁ for (_, p) ∈ rs) && return rs
    end
    nothing
end

function _hotspot_regions(x::HotspotQ)
    !isnothing(x.regions) && return collect(x.regions)
    rs = isnothing(x.correct_answer) ? _default_grid(x.xs, x.ys) : nothing
    isnothing(rs) ? _grid_regions(3) : rs
end


## ----
mutable struct PlotlyLightQ <: Question
    p
    xs
    ys
    label
    hint
    explanation
    correct_answer
end

"""
    plotlylightq(p, xs=(-Inf, Inf), ys=(-Inf, Inf);
                 label="", hint="", explanation="",
                 correct_answer=nothing)


From a plotly graph of a function present a question about the `x-y` point on a graph shown on hover. (For figures with multiple graphs, the hover of the first one is taken. For parameterized plots, the hover may be computed in an unexpected manner.)

By default, correct answers select a value on the graph with `x` in the range specified by `xs` and `y` in the range specified by `ys`.

For keyboard and screen-reader users, an "Or enter an x value" input is shown below the graph; the point of the first trace nearest the entered `x` is graded as if it were clicked.

* `xs`: specifies interval for selected point `[x₀,x₁]`, defaults to `(-Inf,Inf)`

* `ys`: range `[y₀,y₁]`

* `correct_answer`: When specified, allows more advanced notions of correct. This is a JavaScript code snippet with `x` and `y` representing the hovered point on the graph that is highlighted on clicking.

## Examples

```
using PlotlyLight
xs = range(0, 2pi, length=100)
ys = sin.(xs)
p = Plot(Config(x=xs, y=ys))
plotlylightq(p, (3,Inf); label="Click a value with ``x>3``")
```

An example where the default grading script needs modification. Note
also, the `x`, `y` values refer to the *first* graph. (One could
modify their definition in `correct answer`; they are found through
`x=e.points[0].x`, `y=e.points[0].y`.)

```
xs = range(0, 2pi, length=100)
ys = sin.(xs)
p = Plot(Config(x=xs, y=ys));
push!(p.data, Config(x=xs, y=cos.(xs)));  # add layer
question = "Click a value where `sin(x)` is increasing"
# evalute pi/2 as no pi in JavaScript, also Inf -> Infinity
correct_answer = "((x >= 0 && x <= $(pi/2)) || (x >= $(3pi/2) && x <= $(2pi)))"
plotlylightq(p; label=question, correct_answer=correct_answer)
```

!!! note
    The use of `PlotlyLight` graphics works with `Weave` and `Pluto`, but is unusable from `quarto` and `Documenter`.

"""
function plotlylightq(p, xs=(-Inf, Inf), ys=(-Inf,Inf);
                  label = "", hint="", explanation="",
                  correct_answer=nothing)
    PlotlyLightQ(p, xs, ys, label, hint, explanation, correct_answer)
end

## -----

struct Scorecard <: Question
    values
    ONCOMPLETION::Bool
    NOT_COMPLETED_MSG
    WHICH_PERCENT::Symbol
end

"""
    scorecard(values; oncompletion::Bool=false, not_completed_msg::String="", which_attempt=:completed)

Add a scorecard

* `values` is a collection of pairs, `interval => message`. See below. The default summarizes the number of correct/attempted of the number of questions attempted and the total number of questions.

* The `oncompletion` flag can be set to only show the message if all the questions have been attempted. When set, and not all questions have been attempted, the `not_completed_msg` message is shown.

* `which_percent` is either `:correct` or `:attempted`

The interval is specified as `(l,r)`, with `0 <= l < r <= 100`, or *optionally* as `(l,r,interval_type)` where `interval_type`, a string, is one of `"[]"`, `"[)"`,`"(]"`, or `"()"`. The default interval type is `"[)"` unless `r` is `100`, in which case it is `"[]"`.

The message is shown when the percent correct/attempted is in the interval. The following values are substituted, when present:

- `{{:total_questions}}` - the number of total questions
- `{{:correct}}` - the number of correct answers
- `{{:attempted}}` - the number of attempted questions
- `{{:total_attempts}}` -- the number of attempts.

The message may have Markdown formatting.


Example
```
vals = [(0,99)=>"Keep trying",
          (99, 100) => "You got {{:correct}} **correct** of {{:total_questions}} total *questions*"]
scorecard(vals)
```
"""
function scorecard(values=[(0,99) =>
                           "You have {{:correct}} *correct* in {{:attempted}} *attempted* questions. There are {{:total_questions}} total questions to try.",
                           (99,100) => "You have {{:correct}} *correct* of the {{:total_questions}} total questions to try.",
                           ];
                   oncompletion::Bool=false,
                   not_completed_msg::String = "",
                   which_percent=:completed)

    function _tohtml(txt)
        txt = _markdown_to_html(txt)
        txt = replace(txt, "&#123;" => "{") # replace
        txt = replace(txt, "&#125;" => "}")
        txt = chomp(txt)
        txt
    end

    NOT_COMPLETED_MSG = oncompletion ? not_completed_msg : ""
    Scorecard(
        [first(pair) => _tohtml(pair[end]) for pair ∈ values],
        oncompletion,
        chomp(_markdown_to_html(NOT_COMPLETED_MSG)),
        Symbol(which_percent)
    )

end
