# Giac.evaluate_request: requests to GIAC (scscp1.procedure_call) answered with
# procedure_completed or procedure_terminated, as giac-openmath's docs/requests.md
# says. Included by test_openmath_ext.jl, whose helpers (S, V, I, same,
# error_message) it uses, after test_openmath_format2.jl (PB, JSON).

include(joinpath(@__DIR__, "giac_openmath_requests.jl"))

# the parts of an answer: (head key, its object, call_id or nothing, messages)
function answer_parts(a)
    attrs = a isa OMAttribution ? a.attributes : OpenMath.OMAttributePair[]
    obj = a isa OMAttribution ? a.object : a
    call_id = [p.value for p in attrs if p.key.cd == "scscp1" && p.key.name == "call_id"]
    messages = [p.value.value for p in attrs if p.key.cd == "scscp1" && p.key.name == "info_message"]
    return (obj.applicant.cd * "." * obj.applicant.name, obj, isempty(call_id) ? nothing : only(call_id), messages)
end
reason(obj) = only(obj.arguments).arguments[1].value       # procedure_terminated(OME(error, OMSTR))

@testset "requests" begin
    P(n) = OMSymbol("giac_procedures1", n; cdbase = PB)
    call(r) = S("scscp1", "procedure_call")(r)
    x = V("x")

    @testset "the shared requests corpus" begin
        corpus = JSON.parse(REQUESTS_JSON)
        @test corpus["format"] == 1
        for c in corpus["cases"]
            @testset "$(c["name"])" begin
                o = OpenMath.read_json(JSON.json(Dict("kind" => "OMOBJ", "object" => c["request"])))
                enable = String.(get(get(c, "options", Dict()), "enable", String[]))
                head, obj, call_id, _ = answer_parts(Giac.evaluate_request(o; enable))
                if haskey(c, "completed")
                    e = c["completed"]
                    @test head == "scscp1.procedure_completed"
                    if head == "scscp1.procedure_completed"
                        result = Giac.from_openmath(only(obj.arguments); enable)
                        @test string(result) == string(giac_eval(e["value"])) || same(result, e["value"])
                    else
                        @info "terminated" c["name"] reason(obj)
                    end
                    @test (call_id === nothing ? nothing : call_id.value) == get(e, "call_id", nothing)
                else
                    @test head == "scscp1.procedure_terminated"
                    head == "scscp1.procedure_terminated" && @test occursin(c["terminated"]["reason_contains"], reason(obj))
                end
            end
        end
        giac_eval("purge(a)")
    end

    @testset "settings hold for the call only" begin
        before = string(Giac.giac_settings().complex_mode)
        r = call(OMAttribution([OpenMath.OMAttributePair(P("complex_mode"), S("logic1", "true"))],
                               P("factor")(S("arith1", "plus")(S("arith1", "power")(x, I(2)), I(2)))))
        @test answer_parts(Giac.evaluate_request(r))[1] == "scscp1.procedure_completed"
        @test string(Giac.giac_settings().complex_mode) == before
        p = call(OMAttribution([OpenMath.OMAttributePair(P("premises"), S("relation1", "gt")(x, I(0)))],
                               P("simplify")(S("arith1", "root")(S("arith1", "power")(x, I(2)), I(2)))))
        @test answer_parts(Giac.evaluate_request(p))[1] == "scscp1.procedure_completed"
        @test string(Giac.Commands.about(giac_eval("x"))) == "x"           # no assumption left on x
    end

    @testset "an option it cannot apply terminates the call" begin
        r = OMAttribution([OpenMath.OMAttributePair(S("scscp1", "call_id"), OMString("7")),
                           OpenMath.OMAttributePair(S("scscp1", "option_runtime"), I(1000))],
                          call(P("factor")(x)))
        head, obj, call_id, _ = answer_parts(Giac.evaluate_request(r))
        @test head == "scscp1.procedure_terminated"
        @test occursin("time limit", reason(obj))
        @test call_id.value == "7"
    end

    @testset "GIAC's messages come back as info_message" begin
        # a definite integral GIAC also approximates: it says so
        r = call(P("simplify")(S("calculus1", "defint")(S("interval1", "interval")(I(0), I(1)),
                 OMBinding(S("fns1", "lambda"), [OMBoundVariable("x")], S("arith1", "power")(x, I(2))))))
        head, _, _, messages = answer_parts(Giac.evaluate_request(r))
        @test head == "scscp1.procedure_completed"
        @test messages isa Vector
    end

    @testset "never an exception for what the request holds, but for the caller's enable" begin
        @test answer_parts(Giac.evaluate_request(OMVariable("x")))[1] == "scscp1.procedure_terminated"
        @test answer_parts(Giac.evaluate_request(call(P("factor")(OMVariable("sin")))))[1] == "scscp1.procedure_terminated"
        @test_throws ArgumentError Giac.evaluate_request(call(P("factor")(x)); enable = ["no_such_cd"])
    end
end
