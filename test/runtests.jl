using QuizQuestions
using Test

@testset "QuizQuestions.jl" begin
    @test numericq(1).atol == 0
    @test numericq(1, 1e-3; hint="hint").hint == "hint"

    @test stringq(r"abc").re == r"abc"
    @test_throws MethodError stringq("abc") # need regular expression

    @test radioq(["one","two", "three"], 1, keep_order=true).answer == 1
    @test radioq(1:3, 1, keep_order=true).answer == 1

    @test buttonq(["one","two", "three"], 1).answer == ["correct", "incorrect", "incorrect"]

    @test multiq(("one","two","three"), (2, 3), label="Primes?").label == "Primes?"

    @test fillblankq("question ____", r"1", label="one").label == "one"
    @test fillblankq("question ____", ("1","2","3"), 1, label="one").label == "one"
    @test fillblankq("question ____", 1, label="one").label == "one"

    d = Dict("Select a Volvo" => "XC90", "Select a Mercedes" => "GLE 350",
             "Select an Audi" => "A4")
    r = matchq(d)
    i = rand(1:3)
    @test d[r.questions[i]] == r.choices[r.answer[i]]

    r = @test_logs (:warn,) hotspotq("empty", (0,0), (1,1); explanation="XXX")
    @test r.explanation == "XXX"
    r = @test_logs hotspotq("empty", (0,1/2), (0,1/2); alt="graphs")
    @test r.alt == "graphs"
    @test first.(QuizQuestions._hotspot_regions(r)) == ["Top left", "Top right", "Bottom left", "Bottom right"]
    r = hotspotq("empty", (0,1), correct_answer="true", regions=["A" => (0.1, 0.2)])
    @test QuizQuestions._hotspot_regions(r) == ["A" => (0.1, 0.2)]

    r = plotlylightq("empty"; label="XXX")
    @test r.label == "XXX"

    r = scorecard([(0,60) => "not passing",
                   (60,70) => "D range",
                   (70, 80) => "C range",
                   (80, 90) => "B range",
                   (90, 100) => """
# Congratulations
You will get an **A**. You got {{:correct}}/{{:total_questions}}.
"""])
    @test r.ONCOMPLETION == false # default setting

    @testset "accessibility of html output" begin
        html(q) = sprint(io -> show(io, MIME("text/html"), q))
        for q ∈ (numericq(1), stringq(r"a"), radioq(1:2, 1), buttonq(["a","b"], 1),
                 multiq(1:3, [1]), multibuttonq(1:3, [1]), matchq(["A","B"], ["a","b"], [1,2]),
                 fillblankq("x ____", r"1"))
            h = html(q)
            @test occursin("role='status'", h)   # feedback is announced
            @test !occursin("disabled = true", h) # focus is not lost
            @test !occursin("Χ", h)               # no Greek Chi as a cross
        end
        h = html(radioq(["yes", "no"], 1; label="Is it?", explanation="because"))
        @test occursin(r"<span id=\"qlabel_\w+\">", h)
        @test occursin(r"role=\"radiogroup\" aria-labelledby=\"qlabel_\w+\"", h)
        # explanation is not inside the message box, which is overwritten when grading
        @test occursin(r"_message'[^>]*></div>\s*<div id=\"explanation_", h)
        @test occursin("aria-label=\"Choose one answer\"", html(radioq(["yes", "no"], 1)))
        @test !occursin("<p>", html(buttonq(["*a*", "b"], 1)))
        @test occursin(r"aria-labelledby=\"qlabel_\w+\"", html(numericq(1; label="L")))
    end

end
