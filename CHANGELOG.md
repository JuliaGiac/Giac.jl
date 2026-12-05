# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- **The value and GIAC's messages through every extension**, documented in
  `diagnostics.md` ("Through the extensions") and tested for Symbolics,
  SymbolicUtils and MathJSON (`test/test_diagnostics_extensions.jl`): the
  conversion, the computation and the conversion back inside
  `evaluate_with_diagnostics`, the value in the extension's own type.
- **`Giac.evaluate_request`** (GiacOpenMathExt): a request to GIAC, an
  OpenMath `scscp1.procedure_call`, answered with `procedure_completed` (the
  result in OpenMath, the `call_id`, GIAC's messages as `info_message`) or
  `procedure_terminated` (the reason), as giac-openmath's `docs/requests.md`
  says. Premises through `assuming`, complex mode through `with_settings`,
  for the call only. `option_runtime` terminates the call (no time limit
  yet). `series` answers the part before the order term. Tested on the
  requests corpus, embedded in `test/giac_openmath_requests.jl` by
  `test/update_openmath_table.jl`.
- **GiacOpenMathExt on the giac-openmath table's format 2** (at ece952e).
  Only official Content Dictionaries are used by default, both ways; the
  others are used when listed in `enable` (`to_openmath(g; enable)`,
  `Giac.giac_source(o; enable, exact)`, `Giac.from_openmath(o; enable, exact)`).
  `sign` ↔ `giac_math1.sign`, at JuliaGiac's base. Each symbol must be at its
  CD's base, inherited from the enclosing object (an `OMObject`'s included).
  Request symbols are refused outside `scscp1.procedure_call`, and requests
  are not evaluated yet. A bound variable named as a GIAC constant is renamed
  (`i` in a sum becomes `i_1`). The tests read giac-openmath's shared corpus,
  embedded in `test/giac_openmath_corpus.jl`.
- `upstream-bugs.md`: bugs in packages Giac.jl depends on (first entry:
  LibPARI 0.18's `Gen` finalizer switching tasks, fixed in LibPARI 0.19).
- **GiacOpenMathExt: Giac ↔ OpenMath** (with OpenMath.jl loaded, not
  registered yet). `OpenMath.to_openmath(g::GiacExpr)` and
  `Giac.from_openmath(o)` (evaluated by GIAC; `Giac.giac_source(o)` gives the
  input, not evaluated) follow the giac-openmath table
  (https://github.com/JuliaGiac/giac-openmath), embedded at a commit and
  checked by SHA-256 (`test/update_openmath_table.jl` updates it). What the
  table refuses or does not list is an `OpenMath.OpenMathConversionError`
  with the table's reason; an OpenMath variable named like a GIAC constant or
  command is refused too. `evaluate_with_diagnostics(() -> Giac.from_openmath(o))`
  gives the value and GIAC's messages. Tested on its own CI job
  (`CI-OpenMath.yml`, `test/run_openmath_tests.jl`), including against
  OpenMath.jl's Symbolics phrasebook: an expression written to OpenMath by
  OpenMath.jl from Symbolics and read by this one gives what Giac.jl's
  Symbolics bridge gives, and the other way round.

- **`GiacBlockArraysExt`: block matrices of expressions with BlockArrays.jl**,
  ported from Kahli Burke's `ergonomics` branch. Products of conforming block
  matrices of `GiacExpr` work and stay partitioned (the extension gives
  ArrayLayouts the lazy zeros it builds only for `Number` types). The
  partition lines in LaTeX will come with the typesetting.

- **Symbolic matrices, Kronecker products and matrix calculus**, ported from
  Kahli Burke's `ergonomics` branch. `@matsym A[n, n] P[n, n]::posdef x[n]`
  declares matrices as single symbols, of sizes that may be names, whose
  products do not commute; a `MatExpr` is kept canonical, so
  `(A*B)' == B'*A'`, `inv(A*B) == inv(B)*inv(A)`, `P' == P`, `Q'*Q == I` for
  an orthogonal `Q`, and a 1×1 term equals its transpose. `tr` and `det`
  give scalars (`tr(A*B) == tr(B*A)`, `det(2A*B) == 2^n*det(A)*det(B)`),
  `substitute(M, A => entries)` the explicit matrix, `[A B; C D]` block
  matrices with `inv` and `det` by the Schur complement, and
  `quadratic_form(f, x)` the matrix of a quadratic form. `kron` of symbolic
  matrices, with the mixed-product rule; `vectorize(E, X)` turns a linear
  matrix equation (Lyapunov, Sylvester) into the linear system of its
  entries, with `vec`, `vech` and the commutation and duplication matrices.
  `differential` applies the product rule (`d(X⁻¹) = -X⁻¹ dX X⁻¹`,
  `d det M = det M tr(M⁻¹ dM)`), also to scalars in scalar variables;
  `∇`, `jacobian` and `hessian` take matrix symbols, and
  `derivative(f, x => A*x)` is the derivative along a direction. A
  `MatExpr` shows as plain text and as LaTeX. Not ported: the rules engine
  (`simplest`, `equivalent`, `rewrite`, `matrix_identities`, the sign facts
  recorded for `posdef` and `orthogonal` symbols) and the textbook LaTeX
  typesetting. New exported names: `@matsym`, `MatExpr`, `quadratic_form`,
  `differential`, `derivative`, `vectorize`, `vech`.

- **Fresh identifiers** (MathInterchange's feedback, point 4):
  `is_free_identifier(name)` checks that no value, assumption, GIAC command,
  reserved constant (`i`, `e`, `pi`, `D`, …) or physical unit (`_name`)
  captures a name; `fresh_identifier(prefix)` returns a free name no other
  call returns; `with_fresh_identifiers(f, n)` gives `n` of them to a block
  and purges them afterwards.
- **`Giac.giac_source(t; names, exact = true)`**: the Giac source text of a
  SymbolicUtils expression, unevaluated, so a caller can record what Giac
  receives before it evaluates anything (`to_giac` builds the value, and Giac
  evaluates each node). Exact numbers, Giac relations, `and`, `or`, `not`;
  an `ArgumentError` on a float or an unknown function in exact mode
  (requested by MathInterchange to replace their own string translation).

- **`to_symbolicutils(...; strict_symbols = true)`**: a Giac name absent from
  `symbols` is an `ArgumentError` instead of a new `Real` symbol, for callers
  to whom an identifier outside their request means something unexpected
  came back (requested by MathInterchange after their acceptance check).

- **`giac_version()`** returns the version of the GIAC library as a
  `VersionNumber`, read from GIAC's `version()` banner (MathInterchange's
  feedback, point 7).
- **Documentation**: a "Threads and global state" page stating what
  concurrent use guarantees and what is shared (point 8), and a section on
  passing an input unevaluated with `quote` and applying each step
  explicitly (point 3).
- **`assumptions(x)` reads what GIAC assumes of a variable as a structured
  record** (`Giac.Assumptions`), instead of the string `about(x)` prints:
  the domain, the union of intervals with open or closed ends, the excluded
  points, or the value of an assigned variable, with GIAC's record kept in
  `raw` (MathInterchange's feedback, point 6). It holds only what reached
  GIAC; a condition GIAC does not keep, such as `x != 3`, does not appear.
- **`GiacSymbolicUtilsExt`: exact conversion between Giac and SymbolicUtils,
  with SymbolicUtils alone** (MathInterchange's feedback, point 5).
  `to_symbolicutils(g; symbols, exact = true)` keeps numbers exact (`Int` or
  `BigInt`, `Rational{BigInt}`), radicals and constants unevaluated
  (`sqrt(2)`, never `1.414…`; `2π` is not folded into a float) and takes the
  caller's mapping from Giac names to symbols. `to_giac(::BasicSymbolic;
  names, exact = true)` builds the Giac expression node by node, comparisons
  and `&`/`|` included. In exact mode a float or an unknown function is an
  `ArgumentError`.

- **Equations as values**, ported from Kahli Burke's `ergonomics` branch
  (step 4b of the port). `lhs(eq)` and `rhs(eq)` give the sides of `a ~ b`;
  arithmetic with an equation applies to both sides (`(2x + 3 ~ y) - 3` is
  `2x ~ y - 3`, `eq + (a ~ b)` adds side by side); `isolate(eq, x)` solves
  for `x` and gives `x ~ …`, a vector of equations when there are several
  solutions; `substitute` takes equations as rules (`substitute(e, y ~ 2x)`,
  a vector of them, or mixed with pairs). Between arrays, `A ~ B` is the
  array of equations between entries, with `I`, `s*I` or one value as the
  right side; `solve(eqs, X)` solves for the free entries of a matrix
  unknown, such as `P` in the Lyapunov equation `P*A + A'*P ~ -I`. New
  exported functions: `lhs`, `rhs`, `isolate`.

- **`GiacMatrix` is an `AbstractMatrix{GiacExpr}`, and Julia arrays of
  expressions get symbolic linear algebra**, ported from Kahli Burke's
  `ergonomics` branch (step 4a of the port). Slicing (`M[:, 1]`), `A'`,
  broadcasting and Julia's generic array code apply to a Giac matrix, and
  `Matrix(M)` gives its entries as a `Matrix{GiacExpr}`. On any
  `AbstractMatrix{GiacExpr}`: `A ± I`, `s*I - A` for a symbolic `s`,
  scaling by an expression, block concatenation (`[A I; I A']`), `det`,
  `inv` and `A \ b` by Giac, `eigvals`/`eigen`/`eigvecs` (numeric
  eigenvalues by real part, then imaginary part), `rank`, `nullspace`,
  `exp` and the 5-argument `mul!`. A `GiacMatrix` stays one under scaling
  by a number or an expression, exact division (`σ/2`), negation, `± I`
  and `kron`. Generated commands accept a `Matrix{GiacExpr}` as they
  accept a `GiacMatrix`. New exported functions: `∇`, `jacobian` and
  `hessian`.
- **`@giac_matrix` declares matrices of symbolic entries**, with a structure,
  a property and assumptions on the entries: `@giac_matrix A[2, 3] P[2, 2]
  [posdef] W[3, 3] [skew] V[2, 2]::(upper, real)`. The structures
  (`symmetric`, `skew`, `diagonal`, `upper`, `lower`) are ported from Kahli
  Burke's `ergonomics` branch; the syntax is the one agreed with
  MathInterchange, with Symbolics-style brackets and entries named like the
  arrays of `@giac_var` (`P₁_₂`). `posdef` and `negdef` make the matrix
  symmetric with a positive (negative) diagonal, and
  `Giac.matrix_properties(M)` gives what a matrix was declared with.
- **`taylor` and `collect_terms`**, ported from Kahli Burke's `ergonomics`
  branch. `taylor(f, x => a, n)` is the Taylor polynomial of `f` about
  `x = a` up to total degree `n`, in one or several variables (the point as a
  vector or a tuple, which keeps `π` exact), entry by entry for an array.
  `collect_terms(e, vars)` groups `e` by monomials in `vars` with collected,
  normalized coefficients, in graded order; `Giac.coefficients(e, vars)`
  (unexported) gives them as a `Dict`.
- **`assuming(f, conditions...)` puts GIAC assumptions in force for one
  block** and undoes them afterwards, after an error too (scoped assumptions
  as in Kahli Burke's `ergonomics` branch, restored as MathInterchange
  suggested). Conditions are relations (`k > 0`) or domains (`n => :integer`);
  they combine and add to what a variable was declared with, and when the
  block ends each variable gets back the state GIAC held for it, and every
  setting is put back. A condition already decided true is skipped, one
  decided false is an error. The GIAC lock is held for the whole block.
- **`giac_settings()` and `with_settings(f; …)`**: the settings that change
  results (`complex_mode`, `approx_mode`, `angle_radian`,
  `complex_variables`, `epsilon`, `digits`) as one record, and set for one
  block with every setting restored afterwards (MathInterchange's feedback:
  with `complex_mode` on, `simplify(sqrt(x^2))` is `x`).

- **`@exact` keeps the numbers of symbolic code exact**, ported from Kahli
  Burke's ergonomics branch. A float literal is read from its shortest
  decimal form and becomes the exact Giac fraction: `@exact 0.1 + 0.2` is
  `3/10` (Julia gives `0.30000000000000004`), `2.5e-3` is `1/400`, and
  `@exact solve(x^2 - 0.5, x)` gives `-1/2*sqrt(2)` and `1/2*sqrt(2)`, not
  floats. `big(0.1)` and `big"0.1"` are `1/10` too. `π`, `pi` and `ℯ` become
  Giac's constants (`@exact 2π * x` is `2*pi*x`), `sqrt(2)` and `cbrt(2)` of
  an integer literal become roots, `2^(1/3)` and `2^-1` powers of the Giac
  integer, and `1/2` of two integer literals the Giac fraction. Integer
  literals and integer arithmetic, names (a float held in a variable), `Base.pi`,
  quoted code and the code of other macros are left as written. Names
  assigned in the macro's own block are bound to Giac integers and
  fractions. See "Exact Numbers" in the Core API page.

### Changed

- **`Giac.Commands.purge(x)` returns what `x` held**: its value, its
  assumption record, or `x` itself when it held nothing, instead of GIAC's
  string "No such variable x" (point 7).
- **Loading Giac logs the wrapper library's path at `Debug` level**, not
  `Info`, so it no longer appears in doctests (point 9).

- **`a ~ b` is built by GIAC's `equal`** instead of printing both sides and
  parsing `"a=b"`, so a float keeps all its digits
  (`x ~ 0.123456789012345`).

- **A Julia `Bool` converts to the integer 1 or 0**, as in Julia arithmetic
  (`Bool <: Integer`), instead of GIAC's logical constant: `x + true` is
  `x+1`. This is what gives `I` its 1s and 0s in symbolic matrices. GIAC's
  logical constants remain `giac_eval("true")` and `giac_eval("false")`.
- **Julia's array functions keep their generic meaning on a `GiacMatrix`**
  (`reverse`, `sort`, `cumsum`, `axes`, `copy`, `rank`, `nullspace`, `dot`,
  `cross`, …) instead of calling the GIAC command of the same name; the
  command is still `Giac.Commands.<name>` or `invoke_cmd`.
- **`Giac.Commands` does not export a command whose name Giac exports as its
  own function**, so `using Giac, Giac.Commands` does not make the name
  ambiguous: `taylor` is Giac's Taylor polynomial, and GIAC's `taylor`
  command (with its remainder term) is `Giac.Commands.taylor`.

- **`GiacLibPARIExt` accepts LibPARI 0.19** (PARI 2.19.1, `PARI_jll`
  200.1900.100): the `LibPARI` compat becomes `"0.17, 0.18, 0.19"`. The
  extension uses only `pari`, `gp_eval`, `Gen` and `PariType`, which 0.19
  keeps. GIAC_jll 2.1.0, built on PARI 2.19, needs LibPARI 0.19 to share an
  environment with LibPARI.
- **`Rational(g)` of a complex fraction raises `InexactError`**, as
  `Rational(3//4 + 1//2*im)` does; it raised `ArgumentError` while parsing
  the Gaussian numerator.
- **The parts of a GIAC value are taken as stored**, not printed and
  evaluated again: `numer`, `denom`, `real_part`, `imag_part`,
  `symb_argument`, `arguments` and vector elements. A part evaluated again
  is not always the part: `arguments(giac_eval("3_m"))` was `[3, 1_m]` (the
  unit `_m` evaluates to the quantity `1_m`), which made walking a physical
  unit recurse without end; it is now `[3, _m]`. Numbers are read as before:
  a GIAC double is still read from the decimal GIAC prints for it
  (`to_julia(giac_eval("0.1+0.2"))` is `0.3`). Ported from Kahli Burke's
  `ergonomics` branch.

- **Giac matrices iterate over their entries, like Julia matrices** (#33).
  For a matrix with Giac's matrix subtype (`matrix[...]`, `idn(n)`):
  `length`, linear indexing, `first`, `sum`, `in`, `map`, `keys` and
  iteration work entry by entry in column-major order, not row by row:
  `sum(matrix[[1,2],[3,4]])` is `10` (it was the column sums `[4,6]`), and
  `for row in M` no longer yields rows. `collect(::GiacMatrix)` returns a
  `Matrix`. `transpose` of a flat list gives a 1×n row, and `u'` is that row
  conjugated, so `u .* u'` is an outer product as in Julia; note that
  `u' * u` is now the one-element list `[14]` rather than `14`. `B'`
  transposes a matrix (it only conjugated before).

- **Declaring a variable with `@giac_var` resets it.** Each declared name is
  purged first, so a value bound with `:=` and any earlier assumption
  (including one made with `assume`) are removed: `@giac_var x` after
  `@giac_var x::positive` gives back a plain `x`. Functions such as
  `@giac_var u(t)` are not purged.
- **The documentation carries the JuliaGiac visual identity** and links back
  to <https://juliagiac.github.io/>: the JuliaGiac mark in the sidebar and in
  the landing page hero, a favicon, the JuliaGiac palette for the landing
  page accent, name gradient and glow and for links in the dark theme
  (`docs/src/assets/juliagiac.css`), an "All JuliaGiac projects" button on
  the landing page and a footer naming JuliaGiac and Giac's authors.

- **The Pluto documentation page now covers reactive notebooks in general.**
  `docs/src/pluto.md` becomes `docs/src/notebooks.md`, "Using Giac.jl with
  reactive notebooks", with two sections: Pluto (the previous content) and
  KaimonSlate, which presents GiacSlate.jl, its install, a first cell and its
  example notebooks, and links to the GiacSlate documentation. The page's URL
  changes from `/pluto/` to `/notebooks/`; the landing page card now reads
  "Reactive notebooks".

- **The SymPy bridge is tested by its own CI job, not by the main matrix.**
  `SymPy.jl` reaches Python through PyCall, so `GiacSymPyExt` cannot
  precompile unless the Python `sympy` module is importable. With `SymPy` in
  the `test` target, every cell of the main matrix failed at precompile time
  over a missing Python package — including `Symbolics -> SymbolicsSymPyExt`,
  which is not this package's extension at all.

  `SymPy` is out of the `test` target, and `.github/workflows/CI-SymPy.yml`
  provisions Python (`PYTHON: ""`, so PyCall uses its own Conda interpreter
  and SymPy.jl installs the module it needs) and runs
  `test/test_sympy_conversion.jl` standalone. This follows the LibPARI bridge
  job, with one deliberate difference: LibPARI is *also* covered by the main
  matrix, and SymPy is not.

  That job also collects and uploads coverage, which the LibPARI one does not
  need to: LibPARI is in the `test` target and the matrix covers it, whereas
  moving SymPy out would otherwise report the extension's lines as entirely
  unhit.

  `test/test_sympy_conversion.jl` gained its own `using Test` and `using Giac`.
  It had been relying on `runtests.jl` to load them, which would have made the
  standalone job fail before its first assertion.

### Added

- **Approximate equality, `a ≈ b`, for Giac expressions** (design and tests by
  Kahli Burke, from the `ergonomics` branch). Expressions without free symbols
  compare by numeric value with Julia's tolerances (`sqrt(GiacExpr(2)) ≈
  1.4142135623730951`); expressions in symbols are approximately equal when
  they are equal or when the numeric coefficients of their monomials are
  (`1.0000000001x + y ≈ x + y`). Also against Julia numbers, in either order.
- **`GiacExpr(x)` for any Julia number** (Kahli Burke): the same as
  `convert(GiacExpr, x)`, so `GiacExpr(3//4)` and `GiacExpr.(M)` for a numeric
  matrix work.
- **`giac_eval` accepts any string** (Kahli Burke), such as a `SubString` from
  `split`.

- **Documentation of threads and the default context**
  (`docs/src/developer/memory.md`, "Threads"): the default context is per OS
  thread, so a `:=` binding or a setting made from
  a task on another thread is not seen from the main thread. Use an explicit
  `GiacContext`, which every thread shares, or `@async` tasks, which stay on
  their thread.
- **Broadcasting over Giac lists and matrices** ([#33](https://github.com/JuliaGiac/Giac.jl/pull/33),
  fixes [#20](https://github.com/JuliaGiac/Giac.jl/issues/20) and
  [#34](https://github.com/JuliaGiac/Giac.jl/issues/34)). `convert.(Float64, u)`
  on a Giac list, `x .+ 1` and `sin.(x)` on a scalar `GiacExpr`, and
  comprehensions over a `matrix[...]` (`[a for a in m]` gives a matrix of its
  entries) now work. `GiacExpr` and `GiacMatrix` define `axes`,
  `IteratorSize` and `broadcastable` according to their shape; `//` accepts
  `GiacExpr` operands.

- **`@giac_var` declares variables with assumptions, arrays of variables and
  renamed variables** ([#35](https://github.com/JuliaGiac/Giac.jl/pull/35),
  adapted from SymPyCore.jl's `@syms`). `@giac_var x::positive`,
  `n::(integer, >=(0))`, `y::(<(c))` (the bound is evaluated where the macro
  is called), `x [positive, real]` and `x [domain = v -> v > 0]` attach
  assumptions through Giac's `assume` and `additionally`. `@giac_var z[1:3]`
  and `m[1:2, -1:1]` declare arrays of subscripted variables (`z₁`, `m₁_₋₁`),
  with ranges that may use variables (`a[1:n]`) and assumptions on every
  element (`u[1:2]::positive`). `v => "𝑣"` and `w(t) => "W"` bind a Julia
  variable to another Giac name. The plain and function forms behave as
  before. The macro does no `eval` while expanding, so it can be used inside
  functions and in other packages, and an unknown assumption, or an
  assumption on a function such as `u(t)`, is an error at expansion time.
  Documented in `docs/src/variables.md`.

- **`evaluate_with_diagnostics`: GIAC log messages returned apart from the
  value.** Some GIAC commands report information on their log stream
  (stderr) instead of in their result. A definite integral with no closed
  form, such as Serret's `integrate(ln(1+x)/(1+x^2), x, 0, 1)`, is returned
  unevaluated while GIAC prints the estimate `// ∫ ~= 0.272198261288`.
  `evaluate_with_diagnostics(f)` runs `f()` and returns a `GiacEvalResult`
  with `value` (what `f` returned, unchanged), `diagnostics` (one
  `GiacDiagnostic(level, text, raw, kind)` per line, with `level` a
  `DiagnosticLevel.T`: `INFO`, `WARNING` or `ERROR`, and `kind` what the
  message says: `:estimate`, `:assumption`, `:choice`, `:unchecked`,
  `:interpretation`, or `:info`/`:warning`/`:error`) and `log` (the raw
  text). `:assumption`, `:choice` and `:unchecked` qualify the value. `integrate` still returns a `GiacExpr`: the estimate is GIAC's hint,
  not a requested numeric evaluation, and never becomes the value. The
  capture is installed on the C++ context by the wrapper, so it covers the
  `invoke_cmd` fast path (`apply_func1`/`apply_funcN`) as well as
  `giac_eval`. A `context` keyword also captures a dedicated `GiacContext`.
  Captures nest, and the log stream is restored if `f` throws. With
  `libgiac_julia_jll` 0.6 or later the capture is the wrapper's
  `log_capture_*` API on the C++ context; with an older wrapper, such as the
  current 0.5.2, stderr (where GIAC's log stream writes by default) is
  redirected to a temporary file instead, so the function works today. See
  `docs/src/diagnostics.md`.
- **`Differential` operator** (spec 068): canonical SciML/ModelingToolkit-style
  partial-differentiation operator. `Differential(x)(f)` for a declared function
  `f(x, y)` returns a `DerivativeExpr` representing `∂f/∂x`. Composition handles
  cross and higher-order partials: `Differential(y)(Differential(x)(f))` is
  `∂²f/∂y∂x` (right-to-left Leibniz convention — see *Fixed* below);
  `Differential(x)(Differential(x)(f))` is `∂²f/∂x²` (adjacent same-variable
  steps collapse). Mono-variable functions also work: `Differential(t)(u)`.
- **Symbolics-compatible algebraic surface on `Differential`**:
  `Differential(t)^n` for `n ≥ 0` returns an order-`n` operator —
  `Differential(t)^2 === Differential(t, 2)` and `Differential(t)^0 === identity`,
  matching Symbolics.jl. `Differential * Differential` composes via Julia's
  generic `∘`, so `(Differential(y) * Differential(x))(f) ==
  (Differential(y) ∘ Differential(x))(f) == Differential(y)(Differential(x)(f))`.
- **`expand_derivatives`** (Symbolics.jl parity): forces evaluation of a
  `DerivativeExpr` to a plain `GiacExpr` (delegates to GIAC's `diff`), and is
  the identity on any other value. Lets code written in the Symbolics.jl style
  (`expand_derivatives(Differential(x)(expr))`) run unchanged on Giac.jl. Note
  that Giac.jl's bare-expression branch already evaluates eagerly, so the
  no-op fallback covers the common case.
- **Two-argument `Differential(var, n)` shorthand**: `Differential(x, 2)(f)`
  is exactly equivalent to `Differential(x)(Differential(x)(f))`, matching
  Symbolics.jl's `Differential(x, 2)` form. The default `Differential(var)`
  is `Differential(var, 1)`. Applies uniformly to function-form and
  bare-expression operands.
- **Bare-expression differentiation** via `Differential` (spec 068):
  `Differential(x)(x^2 + y*x)` returns the plain `GiacExpr` `2*x + y`,
  matching SymPy.jl's `diff(expr, var)` and Symbolics.jl's `Differential`.
- **Multi-variable partial derivative support**: `DerivativeExpr` now records
  an ordered sequence of `(variable, order)` differentiation steps, enabling
  cross partials and arbitrary-depth composition. The single-step case is the
  original mono-variable behavior.
- **Math-convention `n`-th derivative display**: high-order derivatives
  (`n ≥ 4`) now render with parenthesized superscript notation in `Base.show`
  rather than long strings of primes. So `D(u, 5)` displays as `D: u⁽⁵⁾(t)`
  (instead of `D: u'''''(t)`). The same applies to `DerivativePoint` display.
  `Base.string` for `DerivativePoint` keeps prime notation regardless of order
  because GIAC consumes prime-form initial-condition strings.
- See `docs/migration/d_to_differential.md` for a full mapping table from the
  deprecated `D` shapes to `Differential`.
- **`examples/07_odes_pdes.jl`**: new Pluto notebook walking through symbolic
  ODE solutions (first-order, harmonic, damped, third-order, RLC, forced) and
  PDE expressions (heat, wave, transport, separation of variables for the heat
  equation) using the canonical `Differential` operator. Linked from
  `docs/src/pluto.md`.

### Deprecated

- **`D` operator** (spec 068): every call shape (`D(u)`, `D(u, n)`, `D(D(u))`,
  `D(d::DerivativeExpr, n)`) now emits a one-time-per-call-site
  `Base.depwarn` pointing to the `Differential` replacement. `D` will be
  removed in the next published release. The multi-arg ambiguity case
  (`D(f)` on `f(x, y)`) raises `ArgumentError` instead of warning, since
  the previous silent-default-to-first-variable behavior was a correctness
  hazard. The `D(d::DerivativeExpr)` chained call also now requires the
  underlying derivative to be mono-variable; partial derivatives of mixed
  variables must be composed via `Differential(var)(d)`.

### Changed

- **`DerivativeExpr` internal layout** (spec 068): the `varname::String` and
  `order::Int` fields are replaced by `steps::Vector{Tuple{String, Int}}`.
  This is an internal change — no user code is expected to construct
  `DerivativeExpr` directly. Public arithmetic (`+`, `-`, `*`, `/`, `^`),
  equation (`~`), and string-conversion behavior is preserved.


### Added

- **`GiacSymPyExt` implements bidirectional Giac ↔ SymPy conversion**
  (080-sympy-bridge): the Giac.jl ↔ SymPy.jl bridge now converts in both
  directions via direct C++ Gen tree traversal (no string serialization):
  - `to_sympy(::GiacExpr)` → `SymPy.Sym`: preserves symbolic functions
    (`sin`, `cos`, `exp`, `sqrt`, `ln` → `log`, …), rational/complex numbers,
    arbitrary-precision integers, and maps GIAC constants to SymPy
    (`pi` → `SymPy.PI`, `e` → `SymPy.E`, `i` → `SymPy.IM`).
  - `to_giac(::SymPy.Sym)` → `GiacExpr`: rebuilds SymPy's internal form back
    to GIAC idioms (`Pow(x, 1/2)` → `sqrt(x)`, `Mul(x, Pow(y, -1))` → `x/y`,
    SymPy singletons `Zero`/`One`/`NegativeOne`/`Half` → GIAC literals,
    `log` → `ln`, `PI`/`E`/`I` → `pi`/`e`/`i`). Arbitrary-precision integers
    are transferred via direct GMP binary access.
  The extension loads automatically when `SymPy` is loaded alongside `Giac`.
  Non-scalar SymPy matrices are refused with an `ErrorException`.

- **`SECURITY.md`**, a reporting channel and an honest account of what
  `giac_eval` exposes, plus a short notice in the README. Every claim in it was
  checked against the `GIAC_jll` this package requires rather than taken from
  the Giac sources:

  * `secure_run` is active — `cd`, `write`, `fopen` and `archive` all raise
    `Running in secure mode`, and no file is created. `system()` is not
    defined as a Giac command on standard builds; `system("id")` stays inert.
  * **`open` differs by platform**: it reports secure mode on Linux and macOS
    but not on Windows. Found by CI rather than assumed. No file appears on
    any platform, which is the property the suite asserts everywhere; the
    message is asserted only where it holds.
  * **The `read*` family is not guarded.** `read16` returns the bytes of any
    readable file. `read` opens the file too but evaluates it as Giac source
    rather than returning it — a distinction worth stating precisely, since
    both are often described as "reads a file". Upstream gap; the fix is two
    lines in Giac's `_read`.
  * Giac's timeout does abort a runaway computation, **but cannot be used
    in-process**: once it fires the interrupt state is process-wide and
    sticky, every later evaluation raises, and neither `restart` nor a fresh
    `GiacContext` recovers it. That is why no convenience wrapper for it is
    exported — an API whose success leaves the library unusable is a trap.

- **`test/test_security.jl`** asserts the posture on every run, so a libgiac
  built without `secure_run` fails the suite instead of shipping quietly. The
  unguarded `read*` behaviour is pinned too: if it starts failing, Giac has
  been fixed upstream and the document needs updating.

### Fixed

- **The MCP server returns GIAC's messages with the result.** The
  `giac_eval` tool answered with the value only, so a client never saw what
  GIAC assumed, chose or repaired. When GIAC says something, the result now
  comes first and a block `GIAC messages:` follows; an error keeps them too.
  The tool description tells the client so.
- **The MCP server's error results work with ModelContextProtocol 0.7**,
  which names the flag `is_error`: the `isError` keyword of earlier versions
  was a `MethodError` instead of an answer to the client.
- **`evaluate_with_diagnostics` no longer fails on a log that is not UTF-8**:
  GIAC can write such bytes (a syntax error quoted freed memory, fixed in the
  JuliaGiac fork; some builds write Latin-1). They are read as Latin-1, so
  `log`, `text` and `raw` are always valid strings.

- **`to_symbolicutils` maps Giac's `ln` to `log`**: `integrate(1/v, v)`,
  `ln(abs(v))`, came back as an `ArgumentError` in exact mode ("no exact
  SymbolicUtils form for the function ln") instead of `log(abs(x))`;
  `giac_source` already wrote `log` as `ln` (reported by MathInterchange).
- **The warning about invalid UTF-8 in a command's help text no longer
  fails**: it read `help_result.name`, while the field is `command`, so the
  warning itself threw (`FieldError`) instead of reporting the command.
- **Help text with Latin-1 bytes is decoded**: some GIAC builds return help
  tables with bytes that are not valid UTF-8 (402 such commands on the
  Julia 1.10 CI). `giac_help` now reads each such byte as Latin-1, so the
  text is valid UTF-8 and `search_commands_by_description` searches it
  instead of skipping it.
- **`isapprox` no longer depends on fixed temporary names**: a value bound to
  `giacjl_isapprox_t1` changed its answer. It now uses fresh identifiers,
  purged afterwards.
- **`giac_type` and `subtype` read the stored value** instead of printing
  the expression and evaluating the printed form again (ported from Kahli
  Burke's `ergonomics` branch). The printed form is not always the value: the
  name of a physical unit taken apart from `3_m`, `_m`, is an identifier, but
  `"_m"` evaluates to the quantity `1_m`, so `giac_type` said `SYMB` and
  `is_identifier` was false. Type queries are also faster.
- **GIAC objects are freed only under the GIAC lock** (ported from Kahli
  Burke's `ergonomics` branch). Julia runs finalizers on whichever thread
  collects garbage, possibly while another thread is inside GIAC, whose
  objects share non-atomic reference counts; finalizers of `GiacExpr`,
  `GiacContext` and `GiacMatrix`, and CxxWrap's finalizers of `Gen`,
  `GiacContext` and `std::vector<Gen>` objects, now only queue what is to be
  freed, and the next task to take the GIAC lock frees it. The handle tables
  and the remaining unlocked wrapper calls (`list_commands`, `help_count`,
  the tier-1 helpers, rational and complex accessors, `substitute`'s vector
  path) go through the lock too. Using Giac from several tasks or threads at
  once is now memory-safe; calls are still serialized.
- **The package extensions call GIAC only under the GIAC lock.** The
  Symbolics, SymPy, MathJSON and Nemo bridges built and walked GIAC objects
  through the wrapper without the lock, so a conversion could run inside GIAC
  at the same time as another task, or as the freeing of queued objects; with
  several threads this corrupted the heap. `to_giac(::Num)`, `to_symbolics`,
  `to_mathjson` and `to_giac` from MathJSON now take the lock once around the
  whole conversion, and `to_giac`/`to_nemo` for Nemo around the GIAC part,
  with the expression read kept alive by `GC.@preserve`. The SymPy bridge does
  not hold the GIAC lock while it calls Python, which could deadlock against
  Python's GIL: `to_sympy` reads the GIAC object under the lock and builds the
  `Sym` after releasing it, and `to_giac(::Sym)` reads the SymPy expression
  before taking the lock. Results and errors are unchanged. The LibPARI,
  TermInterface and MCP extensions call only Giac's API, which already locks.
  A test checks `ext/*.jl` for wrapper calls reachable without the lock.
- **An expression is kept alive while its handle is in use.** Code that
  passed `expr.ptr` on let the collector finalize `expr` before the handle
  was looked up, so a temporary could print as `<unknown>` (or a collected
  `GiacContext` evaluate in the default one). Every such call now holds its
  owner under `GC.@preserve`.
- **A `GiacMatrix` releases its expression when collected.** Its finalizer
  did nothing, so every matrix built by `GiacMatrix(::AbstractMatrix)`,
  matrix arithmetic, `inv` or `transpose` kept its GIAC value until the end
  of the session.
- **Complex fractions convert to Julia.** GIAC stores a complex number with a
  rational part, such as `(3+2*i)/4` or `1/3+2/5*i`, as a fraction with a
  Gaussian-integer numerator; `to_julia` raised `ArgumentError` on it (and on
  any vector holding one). It now returns a `Complex{Rational}`:
  `to_julia(giac_eval("(3+2*i)/4")) === 3//4 + 1//2*im`. `Complex(g)` and
  `convert(Complex, g)` accept a fraction, complex or real (a real one raised
  `MethodError`). Ported from Kahli Burke's `ergonomics` branch.
- **`evalf` to some digits no longer changes GIAC's `epsilon`.** GIAC's
  `evalf` of a `rootof` to `n` digits sets `epsilon` to `10⁻ⁿ` for the
  session, after which numeric integrals (`romberg`, `integrate` with float
  bounds) return their last two estimates instead of a value.
  `Giac.Commands.evalf(x, n)` and `invoke_cmd(:evalf, x, n)` now put
  `epsilon` back, which also covers `to_julia` of a `rootof`, reduced with
  `evalf(x, 18)`. Ported from Kahli Burke's `ergonomics` branch.

- **`to_giac` no longer overflows the stack on irrational constants**
  ([#89](https://github.com/JuliaGiac/Giac.jl/issues/89)). With Symbolics 7,
  `Num(pi)` unwraps to `identity(π)` around the `Irrational` `π`. SymbolicUtils
  treats an `Irrational` as a literal number whose `unwrap_const` is itself,
  so `to_giac(Num(pi))`, `to_giac(Num(ℯ))` and `to_giac(x + pi)` recursed until
  `StackOverflowError`; the branch meant for these constants came after and
  was never reached. Irrational constants are now converted first: `π` to
  `pi`, `ℯ` to `exp(1)` (previously an identifier named `e`, which GIAC does
  not treat as Euler's number), `γ` to `euler_gamma`, and the golden ratio `φ`
  to the exact `(1+sqrt(5))/2`. A constant with no GIAC equivalent, such as
  `catalan`, throws an `ArgumentError` instead of hanging. `identity(c)`
  wrappers are unwrapped.

- **`GiacContext` now isolates evaluations.** The type has always been public
  and `giac_eval(expr, ctx)` has always taken one, but the context was
  ignored: every evaluation funnelled into a single process-wide
  `giac::context`, so a `:=` binding made through one context was visible from
  every other and from the default.

  ```julia
  c1, c2 = GiacContext(), GiacContext()
  giac_eval("zz := 7", c1)
  giac_eval("zz", c1)   # 7
  giac_eval("zz", c2)   # zz   — was 7
  giac_eval("zz")       # zz   — was 7
  ```

  The wrapper gained the entry point for this in
  [libgiac-julia-wrapper#4](https://github.com/JuliaGiac/libgiac-julia-wrapper/pull/4),
  closing its issue #3; this is what makes it reach users. Note which overload
  is needed: `giac_eval(ctx, str)` returns a `std::string` and loses the gen,
  `giac_eval(str, ctx)` returns a `Gen`.

  `GiacContext()` now owns a `giac::context` and releases it through its
  finalizer.

  **The default context deliberately keeps the old behaviour.** Anything that
  does not name a context shares one process-wide context, because the tier-1
  paths, introspection and the conversion helpers re-parse printed expressions
  through the context-free entry point — moving the default would split the
  package in two.

  **Known limitation.** A `GiacExpr` carries its gen, not the context that
  produced it, so an operation that re-parses it resolves free identifiers
  against the *default* context:

  ```julia
  giac_eval("ww := 100")              # default
  c = GiacContext()
  giac_eval("ww := 7", c)             # isolated

  giac_eval("ww + x", c)              # 7+x   — Giac substitutes eagerly, fine
  f = giac_eval("quote(ww) + x", c)   # ww+x  — the identifier survives
  simplify(f)                          # x+100 — resolved against the default
  ```

  The scope is narrow, since eager substitution means an identifier rarely
  survives evaluation, but the failure is silent rather than an error. Lifting
  it means making `GiacExpr` carry its context and removing the string round
  trip from the tier-1 paths — the same work, not a follow-up patch.

- **`GiacMCPExt` honours its own contract.** Its tool description says "each
  call is independent — variable bindings (a := 5) do NOT persist across
  calls", which one shared context could not deliver; a user binding leaked
  into later calls. Each call now evaluates in a fresh `GiacContext`.

- **`to_julia` no longer drops four digits from a symbolic constant.**

  ```julia
  to_julia(giac_eval("pi"))   # was 3.14159265359, now 3.141592653589793
  to_julia(giac_eval("e"))    # was 2.71828182846, now 2.718281828459045
  ```

  `_convert_by_type` reduces a constant through `evalf` and reads the decimal
  back. With no digit argument Giac reduces to a `DOUBLE` and prints it at the
  global `Digits` — 12 — so `sqrt(2)`, `sin(1)` and every recognised constant
  arrived truncated. Past 15 digits Giac builds a `REAL` instead, whose
  decimal is faithful, so the call now asks for 18: a `Float64` needs 17 to
  round-trip, and one more absorbs the double rounding that still costs an ulp
  on values such as `sqrt(2)` at exactly 17.

  This closes a disagreement introduced by the previous release: `float` was
  fixed to reduce at 18 digits while `to_julia` was left at the default, so the
  two gave different answers for the same expression. They now agree, and both
  agree with Julia's own `sqrt(2.0)`, `sin(1.0)` and friends.

  The issue #19 fixed point is unchanged: `inf`, `-inf` and `undef` are
  constant by having no free symbols but cannot be reduced, and still come back
  as `GiacExpr` rather than recursing.

### Added

- **The numeric constructors on `GiacExpr`**: `Integer`, every concrete
  `Signed`/`Unsigned` width including `BigInt`, `Rational` and
  `Rational{T}`, `Complex` and `Complex{T}`, plus the `convert` methods that
  were missing beside them (`convert(Integer, g)`, `convert(BigInt, g)`,
  `convert(Rational{T}, g)`, `convert(ComplexF64, g)`).

  `convert(T, ::GiacExpr)` had been written for a handful of concrete targets
  and the matching constructors never were, so `convert(Int64, g)` worked
  while `Int64(g)` raised `MethodError`. `convert` does not fall back to a
  constructor for a user type, so neither direction filled the other in. This
  is the same gap the float family had before v0.14.4.

  Purely additive: each constructor delegates to the `convert` that already
  existed wherever there is one, so nothing changes about what is accepted or
  how a refusal is reported.

  * `Integer(g)` yields `Int64` or `BigInt` by magnitude, so
    `Integer(giac_eval("2^200"))` stays exact; narrowing that to `Int64`
    raises `InexactError` rather than wrapping.
  * `Bool` is an `Integer` in Julia but neither `Signed` nor `Unsigned`,
    which keeps it out of the parametric constructor and with the
    `convert(Bool, ::GiacExpr)` that already handled it.

### Added

- **`AbstractFloat(::GiacExpr)`**, and with it `float`. Only the constructor
  is declared: `Base.float(x) = AbstractFloat(x)` is defined on `Any` rather
  than on `Number` (`base/float.jl`), so `float` follows even though
  `GiacExpr` is not a `Number` — and code reaching for the constructor is
  served too, which a bare `float` method would miss.

  Integers and hardware floats land on `Float64`, big integers and MPFR
  `REAL`s on `BigFloat`, `CPLX` on `Complex`, and a vector maps elementwise.
  Giac's non-finite atoms map to `Inf`, `-Inf` and `NaN`; anything carrying a
  free symbol, and anything that is not a number, raises `ArgumentError`.

  Two details worth stating, because the obvious implementations get them
  wrong:

  * A `REAL` keeps the precision its own decimal carries. Giac prints a
    `REAL` at the value's own precision, so `parse(BigFloat, string(ex))`
    alone would round it to the ambient `precision(BigFloat)` — 78 digits by
    default, whatever Giac computed.
  * The symbolic branch reduces through `evalf(ex, 18)`, not 16. A `Float64`
    needs 17 digits to round-trip, and rounding the exact value to 17 first
    still costs an ulp on values such as `sqrt(2)`: at 16 digits, 8 of 19
    tested values disagreed with Julia's own; at 18, none do.

- **The concrete float constructors**, and the `convert` methods to match:
  `Float64(::GiacExpr)`, `BigFloat(::GiacExpr)`, any `T<:AbstractFloat`
  through one parametric constructor, plus `convert(T, ::GiacExpr)` and
  `convert(AbstractFloat, ::GiacExpr)`. `convert(Float64, ::GiacExpr)`
  already existed; the constructors did not, so `convert` worked where
  `Float64(g)` raised `MethodError`.

  A value that is not a single real number raises `InexactError` rather than
  silently yielding a part of itself — `Float64(giac_eval("2 + 3i"))` and
  `Float64(giac_eval("[1,2]"))` both refuse.

### Changed

- **`convert(Float64, ::GiacExpr)` accepts what `float` accepts.** It covered
  `INT`, `ZINT`, `DOUBLE`, `REAL` and `FRAC` and refused the rest, so it and
  `float` disagreed on `pi`, `e`, `sqrt(2)` and the non-finite atoms. It now
  falls back to `AbstractFloat`. For genuinely symbolic input it raises
  `ArgumentError`, where it used to raise `MethodError`.

### Fixed

- **`LibPARI.pari` no longer raises on a Giac-native `REAL`.**
  `GiacLibPARIExt` recovers a `REAL`'s bit width by searching for the width
  whose re-encoding reproduces Giac's printed decimal character for
  character. That verification goes back out through `string(::BigFloat)`,
  which renders MPFR's *shortest round-tripping* decimal — a different
  decimal from Giac's own fixed-digit rendering of the same bits:

  ```julia
  julia> r = Giac.Commands.evalf(giac_eval("pi"), 20);

  julia> string(r)                       # Giac's rendering
  "3.1415926535897932385"

  julia> setprecision(() -> string(parse(BigFloat, string(r))), BigFloat, 62)
  "3.1415926535897932383"                # MPFR's, for the same 62 bits
  ```

  The two forms agree for any `REAL` that reached Giac *through* Julia, which
  is every value the suite covered, so the gap went unnoticed. For a `REAL`
  Giac built itself with `evalf(x, d)` they differ, no width verified, and
  the search raised: `LibPARI.pari(Giac.Commands.evalf(giac_eval("pi"), 100))`
  threw an `ArgumentError` inviting a bug report.

  The search is unchanged where it closes. Where it does not, the bridge now
  falls back to the narrowest width that holds every digit Giac printed —
  never fewer, so nothing Giac showed is dropped. What a printed decimal
  cannot carry is Giac's internal width, and the wrapper exposes no accessor
  for it: `get_precision` takes a `GiacContext`, not a `Gen`, and is the
  global `Digits`. Covered by tests over `evalf` at 20, 30, 50, 75 and 100
  digits, alongside the existing PARI-origin widths.

- **Reals now cross faithfully on Windows.** Two independent upstream defects
  had to be fixed before an MPFR value could survive the crossing; neither is
  in Giac.jl, and fixing only the first left the symptom unchanged. Surfaced
  by [#22](https://github.com/JuliaGiac/Giac.jl/pull/22) and diagnosed with
  the probe in [#26](https://github.com/JuliaGiac/Giac.jl/pull/26).

  **1 — the type tag.** `class gen` stored its type tag as a bitfield
  (`unsigned char type:5; unsigned char type_unused:3;`). GCC fuses adjacent
  bitfield writes into one wider store and picks the bit placement in a
  version-dependent way, so `GIAC_jll` (built with GCC 8) and
  `libgiac_julia_jll` (GCC 10) disagreed about which bits held `type`:
  libgiac wrote a gen tagged `_REAL`, the wrapper read back `_DOUBLE_`.
  Every MPFR value therefore reached Julia truncated to twelve significant
  digits on Windows — identically at 64, 128, 256, 512 and 1024 bits, since
  53 bits is all a mis-tagged `DOUBLE` ever had.
  [Yggdrasil#13717](https://github.com/JuliaPackaging/Yggdrasil/pull/13717)
  ships `GIAC_jll` v2.0.2 with `GIAC_TYPE_ON_8BITS=1` — `type` becomes a
  plain byte at offset 0, a layout no compiler can rearrange — and aligns
  `preferred_gcc_version` with the wrapper's;
  [Yggdrasil#14478](https://github.com/JuliaPackaging/Yggdrasil/pull/14478)
  rebuilds `libgiac_julia_jll` as v0.5.1 against it.

  **2 — the MinGW decimal parser.** With the tag corrected, Windows still
  truncated. GIAC guarded the MPFR branch of `chartab2gen` with
  `#if !defined __MINGW_H && defined HAVE_LIBMPFR`, so under MinGW it never
  parsed a decimal literal into an MPFR real and fell back to `strtod` — a
  `double`. Since `convert(GiacExpr, ::BigFloat)` reaches GIAC through
  `giac_eval(string(x))`, every wide real entering Giac.jl on Windows was
  rebuilt from 53 bits. The signature differs from defect 1: the tag now
  reads `REAL`, but the width comes back 64 whatever was asked for.
  [Yggdrasil#14776](https://github.com/JuliaPackaging/Yggdrasil/pull/14776)
  ships `GIAC_jll` v2.0.3 with the guard corrected, and
  [Yggdrasil#14781](https://github.com/JuliaPackaging/Yggdrasil/pull/14781)
  rebuilds `libgiac_julia_jll` as v0.5.2 against it.

  The `@test_broken` markers that guarded the affected `GiacLibPARIExt`
  assertions on Windows are gone; those assertions are now plain `@test` on
  every platform, so a regression fails the suite instead of hiding in it.
  Both `windows-latest` jobs are green on the JLL pair this release requires.

### Changed

- **`[compat]` requires the fixed binaries**: `GIAC_jll` `"2.0.1"` →
  `"2.0.3"` and `libgiac_julia_jll` `"0.5"` → `"0.5.2"`. Necessary, not
  cosmetic — `libgiac_julia_jll` is a CxxWrap shim bound to exactly one GIAC
  ABI, and every earlier pair carries at least one of the two defects above.
  `libcxxwrap_julia_jll` moves `"0.14.9"` → `"0.14.10"` to match what the
  wrapper itself requires; only 0.14.10+ ships artifacts for Julia 1.13/1.14,
  so this is also what lets Giac.jl load there rather than failing with "GIAC
  wrapper library not found".

  `GIAC_jll` v2.0.2 additionally enables GSL, LAPACK (via `OpenBLAS32_jll`),
  GLPK and PARI in the GIAC build, which were all disabled in v2.0.1.
### Added

- **`GiacNemoExt` bidirectional bridge to Nemo.jl** (081-nemo-oscar-bridge):
  a package extension (loaded automatically when `Nemo` is loaded alongside
  `Giac`) providing two entry points, modelled on the LibPARI bridge:
  - `Giac.to_giac(::Nemo.RingElem)` — Nemo → Giac (outward). Supports
    `ZZRingElem`, `QQFieldElem`, univariate polynomials over `ZZ`/`QQ`,
    `FqFieldElem` (prime & non-prime), `AbsSimpleNumFieldElem`, and
    `ZZMatrix`/`QQMatrix`. Arbitrary-precision integers are preserved as
    `ZINT`; number-field elements are rebuilt already reduced mod their
    defining polynomial.
  - `Giac.to_nemo(::GiacExpr, parent)` — Giac → Nemo (inward). The caller
    supplies the destination parent ring (`ZZ`, `QQ`, a univariate
    `PolyRing`, an `AbsSimpleNumField`, an `FqField`, or a `MatSpace`),
    because Nemo elements are parent-typed while a `GiacExpr` is an untyped
    symbolic tree.
  Round trips are value-preserving, not representation-preserving:
  factored Giac forms arrive in Nemo expanded; variable names survive both
  crossings, term order does not. Compare with `==`, never `string`.

  Documented refusals (v1): transcendental functions (`sin`, `cos`, `exp`,
  `ln`, `sqrt`, `log10`, …), the constants `pi`/`e`, real/complex balls
  (`ArbFieldElem`/`AcbFieldElem`), p-adics, non-integer rationals into `ZZ`,
  and multivariate polynomials. Reals are refused to avoid silent precision
  loss via a printed decimal (the same trap the LibPARI bridge warns about).
  Full mapping table, refusal list and limitations in
  `docs/src/extensions/nemo.md`. `Nemo = "0.56"` compat.

## [0.14.3] - 2026-08-07

### Changed

- **`GiacLibPARIExt` accepts LibPARI 0.18** — compat widened from `"0.17"`
  to `"0.17, 0.18"`. LibPARI 0.18.0 changed nothing in its core API: it
  narrows *its own* optional Symbolics bridge to Symbolics 7, which Giac.jl
  already requires (`Symbolics = "7"`). Without this, installing Giac.jl
  alongside LibPARI holds the latter back at 0.17.

- **`ModelContextProtocol` compat widened from `"0.4"` to `"0.4, 0.6"`**
  ([#60](https://github.com/s-celles/Giac.jl/pull/60),
  [#61](https://github.com/s-celles/Giac.jl/pull/61)). 0.5 is skipped
  deliberately, matching upstream. This PR was initially blocked: forcing
  MCP to its latest compatible version left `LibPARI` unresolvable, since
  the registered LibPARI 0.18.0 still capped its own MCP compat at `"0.4"`.
  Unblocked by releasing
  [LibPARI.jl 0.18.1](https://github.com/s-celles/LibPARI.jl/releases/tag/v0.18.1),
  which widens that bound the same way.

- **The macOS CI jobs run natively on `aarch64`** instead of asking for `x64`.
  `macos-latest` is Apple Silicon; `setup-julia` v2 tolerated the mismatch,
  but v3 rejects it outright (*"x64 arch has been requested on a macOS runner
  that has an arm64 (Apple Silicon) architecture"*), which is why
  [#52](https://github.com/s-celles/Giac.jl/pull/52) fails on macOS. All four
  binary dependencies — `GIAC_jll`, `libgiac_julia_jll`,
  `libcxxwrap_julia_jll` and `PARI_jll` — ship an `aarch64-apple-darwin`
  build, so nothing is lost by moving. Expressed as `exclude`/`include` rather
  than by dropping the `arch` matrix dimension, so only the two macOS check
  names change.

### Fixed

- **The docs build no longer warns about `api/core.md`'s HTML output size**
  (103.68 KiB against a 100 KiB soft threshold). The page legitimately carries
  the full core-API docstring set plus worked examples; `docs/make.jl` now
  lists it in `size_threshold_ignore`, Documenter's own recommended
  alternative to raising the general limit. The `missing_docs` warning for
  the ~2000 auto-generated `Giac.Commands` functions stays in `warnonly` by
  design — `commands_submodule.md` documents their usage pattern rather than
  each function individually, and `checkdocs_ignored_modules` was tried and
  rejected: it drops the whole submodule from Documenter's known bindings,
  breaking the `@ref`s that already resolve for `invoke_cmd`, `hold_cmd`,
  `release` and `Giac.Commands` itself.

- **The documentation is no longer deployed twice on every push to `main`.**
  Both `documentation.yml` and `CI.yml`'s `docs` job built the docs *and*
  pushed to `gh-pages`, so the two raced; the merge of
  [#58](https://github.com/s-celles/Giac.jl/pull/58) is where one lost, with
  `error: failed to push some refs`. Earlier pushes passed on luck, not
  correctness — the published docs were never wrong, only the CI colour was.
  The `docs` job is removed and the dedicated workflow kept, since it also
  covers tags (`tags: '*'`), which Documenter needs for versioned
  deployments. Its job is renamed to `Documentation` because the `Protect
  main` ruleset requires a status check under that exact name: without the
  rename, every pull request would wait forever on a check no workflow
  produced.

- **The LibPARI bridge's real-number tests no longer fail the suite on
  Windows**, and the platform difference behind them is documented rather than
  hidden. `main` was red on both Windows runners with 23 failures, all of them
  in `test_libpari_ext.jl`, all in reals.

  The cause is not Giac and not the bridge: it is a known ABI bug between the
  two binaries. `class gen` stored its tag as a bitfield, GCC fuses adjacent
  bitfield writes with version-dependent bit placement, and `GIAC_jll` is
  built with GCC 8 against `libgiac_julia_jll`'s GCC 10 — so libgiac writes a
  gen tagged `_REAL` and the wrapper reads back `_DOUBLE_`. The suite observes
  it directly: `Giac.giac_type(wide) == REAL` evaluates to `DOUBLE == REAL`.

  Everything else follows. Giac.jl believes it holds a `Float64`, prints at
  the global `Digits` — default 12 — and every real crosses truncated to
  twelve significant digits, identically at 64, 128, 256, 512 and 1024 bits,
  because 53 bits is all a mis-tagged `DOUBLE` ever had. Raising `Digits`
  would change nothing: the precision is lost at the tag, not at the printer.

  Fix in flight upstream:
  [Yggdrasil#13717](https://github.com/JuliaPackaging/Yggdrasil/pull/13717)
  bumps `GIAC_jll` to v2.0.2 with `GIAC_TYPE_ON_8BITS=1`, making the ABI
  compiler-invariant, followed by a `libgiac_julia_jll` bump. Same root cause
  as [#22](https://github.com/s-celles/Giac.jl/pull/22) and the probe in
  [#26](https://github.com/s-celles/Giac.jl/pull/26).

  One thing this did establish about the bridge itself: its decode *verifies
  itself* by re-encoding the candidate and comparing printed forms, and that
  check is blind here. Re-encoding the truncated value also prints twelve
  digits, the forms agree, and a wrong answer is confirmed. The check
  establishes the printer's self-consistency, not its fidelity — the two
  coincide only where the tag is right.

  The affected assertions are now marked `@test_broken` on Windows rather than
  skipped, so that when the two JLLs land the suite reports *unexpected
  passes* and tells whoever did it to delete the markers. Everything else
  in the bridge passes on Windows: integers, rationals, complex numbers,
  polynomials, vectors, matrices, refusals, variable names, the PARI stack
  check and the piracy check. A `DOUBLE`, needing no more than twelve digits,
  crosses correctly.

  The documentation said Giac's printer emits a `REAL` at the value's own
  precision "rather than at a global setting", presented as a measured fact.
  It was measured on Linux only. Corrected, with a dedicated section and a
  warning admonition on the reals section.

### Added

- **Dependabot for the pinned GitHub Actions** (`.github/dependabot.yml`),
  completing the automation added alongside CompatHelper. CompatHelper watches
  Julia dependencies and never looks at workflows, so nothing tracked the
  actions themselves — four of the eight pinned were one to three majors
  behind when this was written: `actions/checkout` v4 → v7.0.1,
  `codecov/codecov-action` v4 → v7.0.0, `julia-actions/setup-julia` v2 →
  v3.0.2, `julia-actions/cache` v2 → v3.2.0. Configured for one PR per action
  rather than a combined bump, so a failure is attributable to the action that
  caused it.

  This required one line in `.gitignore`. That file ignores everything by
  default (`*`) and allows files back a pattern at a time; the allowlist
  covered `.github/workflows/*.yml`, which does not reach the root of
  `.github/`, and GitHub requires the Dependabot config at exactly
  `.github/dependabot.yml`. The added line is a single negation for that one
  path — no other file changes status.

- **CompatHelper** and a **downgrade CI job**, closing two gaps in the
  repository's automation.

  `CompatHelper` opens a PR when a dependency's newest release falls outside
  this package's `[compat]` ceiling. LibPARI.jl already ran it; Giac.jl did
  not, despite having far more to watch. It would have caught a live problem:
  `ModelContextProtocol` was pinned to `"0.4"` while 0.6.1 was current, so
  `Pkg.add(Giac)` silently downgraded a user's MCP by two breaking minors.
  Configured with `subdirs = ["", "docs"]` so `docs/Project.toml` is covered
  too.

  `CI-Downgrade.yml` resolves the hard `[deps]` to the lowest versions
  `[compat]` claims to support and runs the suite there, on Julia 1.10 — the
  floor Julia, since some floors are not installable on newer versions. It is
  the complement to CompatHelper, which only ever raises ceilings: nothing
  else in CI tests the floors, because the main matrix always resolves to the
  newest compatible versions.

  The job deliberately skips the weak dependencies. A weakdep floor is a
  *pairwise* promise, but `Pkg.test` resolves the whole test target at once
  and would force all five weakdeps to their floors simultaneously — a
  combination that is unsatisfiable and that no user encounters, since one
  loads a single extension rather than five floor-pinned ones together.

- **`GiacTermInterfaceExt` now implements `head` and `children`**, completing
  the TermInterface protocol. TermInterface's `iscall` docstring makes them
  mandatory — *"If `iscall(x)` is true, then also `isexpr(x)` must be true.
  […] This means that, `head(x)` and `children(x)` must be defined. Together
  with `operation(x)` and `arguments(x)."* — but the extension defined only
  `iscall`/`isexpr`/`operation`/`arguments`/`maketerm`, so a consumer written
  against the protocol's documented spelling hit a `MethodError` exactly where
  `operation`/`arguments` would have answered.

  Giac is a language in which every expression node is a function call, so the
  two spellings coincide: `head` is `operation` and `children` is `arguments`.
  `sorted_children` needs no method — TermInterface defaults it to `children`,
  and Giac stores its arguments in order. On a leaf, where `isexpr` is false
  and the protocol requires nothing, `head`/`children` raise the same
  `ArgumentError` that `operation`/`arguments` raise rather than inventing a
  head for a node that has none. Closes
  [#41](https://github.com/s-celles/Giac.jl/issues/41).

- **A documentation page for the TermInterface extension**
  (`docs/src/extensions/terminterface.md`), which the extension previously
  lacked. It documents the protocol table and calls out a trap for anyone
  writing a traversal: a Giac numeric literal is a `GiacExpr`, **not** a
  `Number` — `giac_eval("42") isa Number` is `false`, and `to_julia` is what
  unwraps it — so a walk over `Number` / symbol / call looks exhaustive while
  silently dropping every literal. Dispatch on `isexpr` instead. The same
  shape caught SymbolicUtils.jl
  ([JuliaSymbolics/SymbolicUtils.jl#1024](https://github.com/JuliaSymbolics/SymbolicUtils.jl/issues/1024)).
  The caveat is repeated in the extension module's own header comment.

- **LibPARI.jl bridge**: values can now cross between Giac and
  [PARI/GP](https://pari.math.u-bordeaux.fr/) through a new weak-dependency
  package extension `GiacLibPARIExt` on
  [`LibPARI.jl`](https://github.com/s-celles/LibPARI.jl) 0.17. Two entry
  points, one per direction: `to_giac(g::LibPARI.Gen)` outward and a method
  on LibPARI's own `pari(e::GiacExpr)` inward — no second inward name. The
  bridge is hosted here rather than in LibPARI.jl because hosting means
  paying the CI cost, and `PARI_jll` (19 MB, ~13 dependencies) is far cheaper
  for Giac.jl to pull than `GIAC_jll` (73 MB, ~56 dependencies) would be the
  other way round.

  The bridge is **value-preserving and name-preserving, not
  representation-preserving**: PARI's variable priority is process-global and
  Giac orders by its own rules, so round trips are compared with `==` (PARI's
  `gequal`) and never with `string`. It covers `T_INT`, `T_FRAC`, `T_REAL`,
  `T_COMPLEX`, `T_POL`, `T_VEC`, `T_COL`, `T_VECSMALL`, `T_LIST` and `T_MAT`
  outward, and `INT`, `ZINT`, `FRAC`, `DOUBLE`, `REAL`, `CPLX`, `IDNT`,
  polynomial `SYMB` and `VECT` inward. Everything else is refused with an
  `ArgumentError` that names the tag it could not translate.

  Reals cross carrying the *value's* own precision rather than the ambient
  `setprecision(LibPARI.Gen, …)` setting, and never through a printed decimal
  — injecting a PARI real into GP as text silently truncates a 512-bit value
  to 128 bits. Known limitations (`T_COL`/`T_VECSMALL`/`T_LIST` widening to
  `T_VEC`, float tags not surviving, `MOD` and string types refused) are
  documented in `docs/src/extensions/libpari.md` and each is pinned by a test.

  The bridge has a dedicated CI job that runs its tests against a project
  containing only Giac and LibPARI, so a bridge failure is attributable and
  an accidental dependence on another extension would be caught.

### Fixed

- **Two `[compat]` lower bounds were unsatisfiable**, found by the new
  downgrade job on its first run:

  - `GIAC_jll = "2"` claimed support for 2.0.0, but `libgiac_julia_jll` 0.5
    requires `GIAC_jll >= 2.0.1`, so that floor could never resolve. Now
    `"2.0.1"`.
  - `CxxWrap = "0.16, 0.17"` claimed support for 0.16, but CxxWrap 0.16
    requires `libcxxwrap_julia_jll` 0.13 while this package pins 0.14.9, so
    0.16 could never resolve either. Now `"0.17"`.

  Neither is a functional narrowing — no user could have been resolved onto
  those versions; the bounds simply described versions that do not work. With
  them corrected, the full suite passes at the floors on Julia 1.10.

- **`to_julia` on a `STRNG` now returns the characters, not GIAC's printed
  literal.** `to_julia(giac_eval("\"hello\""))` answered `"\"hello\""` — the
  source literal, double quotes included — where the documented conversion
  table promises `STRNG` → `String`. Every caller had to strip the quotes,
  and stripping is not enough in general: GIAC escapes an embedded quote by
  doubling it, so `a"b` prints as `"a""b"` and dropping the first and last
  character leaves `a""b`.

  `_convert_to_string` returned `string(g)`, which is GIAC's *print* form,
  while the wrapper had exposed the payload directly as `strng_value` all
  along without the conversion path using it. It now reads the characters
  from the wrapper, so `to_julia(giac_eval("\"hello\""))` is `"hello"`, an
  empty GIAC string converts to `""`, and Unicode content survives intact. A
  `STRNG` holding digits still converts to a `String` — the characters are
  the value, and `to_julia` does not re-parse them.

  `strng_value` dereferences the payload *without checking the tag* — handed
  anything else it segfaults the process rather than raising. The helper
  therefore checks the tag itself, and checks it on the very `Gen` it is about
  to dereference: `giac_type` would not do, because it re-parses the printed
  form and reports the type of the result, which is a different `Gen` from the
  cached one being read. No expression is known where the two disagree, but
  that is not a gap to leave open in front of a segfault.

  **Behaviour change.** Code that worked around the old output — stripping
  the first and last character, matching on `"\"...\""`, or comparing against
  a quoted literal — must drop the workaround. Code that used `string(expr)`
  to obtain the literal form is unaffected: `string` still prints the GIAC
  literal, quotes and all.

## [0.14.2] - 2026-07-24

### Fixed

- **`latex` and `mathml` no longer re-evaluate their argument**:
  `latex(ifactor(360))` returned `"360"` instead of the factorization, and
  the same expression rendered as `360` in any notebook that consumes the
  `text/latex` MIME type (Pluto, Jupyter, KaimonSlate).
  GIAC evaluates command arguments, and `ifactor(360)` is the product
  `2^3*3^2*5`, which evaluates straight back to `360` — so the form was
  lost before it could be typeset. `invoke_cmd` now quotes the `GiacExpr`
  arguments of the rendering commands listed in `Giac.RENDER_COMMANDS`
  (`:latex`, `:mathml`), on both the direct-`Gen` fast path and the string
  path, so they typeset the expression as given:
  `latex(ifactor(360))` → `"5\cdot 2^{3}\cdot 3^{2}"`. Every other command
  keeps GIAC's normal evaluation semantics. Reported by
  [@kahliburke](https://github.com/kahliburke).

### Fixed

- **Partial-derivative pretty-print convention (right-to-left Leibniz)**: the
  multi-step `Base.show` for `DerivativeExpr` previously printed
  `Differential(y)(Differential(x)(f))` as `D: ∂²f/∂x∂y`, which is consistent
  with the index/`f_{xy}` convention but inconsistent with the operator-product
  reading `(∂/∂y)(∂/∂x)f = ∂²f/∂y∂x`. The display now uses the right-to-left
  Leibniz convention — the **rightmost** variable in `∂ⁿf/∂v₁…∂vₙ` is applied
  **first**, the leftmost last — so the same expression now prints as
  `D: ∂²f/∂y∂x`. The `steps` field (innermost-first) and the GIAC-side
  `diff(diff(f(x,y),x),y)` string are unchanged; only the human-facing
  ∂-notation flips. By Schwarz/Clairaut the underlying value is symmetric
  for sufficiently smooth functions, so this is purely a notation fix.

## [0.14.1] - 2026-05-11

### Added

- **MCP server integration**: `giac_mcp_server()` exposes Giac's CAS engine
  to MCP-aware LLM clients (Claude Desktop, Claude Code, Cursor, …) through
  a new weak-dependency package extension `GiacMCPExt` on
  [`ModelContextProtocol.jl`](https://github.com/JuliaSMLM/ModelContextProtocol.jl).
  The server advertises two tools — `giac_eval` (Giac/Xcas expression in →
  textual result out, with `CallToolResult(isError=true, ...)` for genuine
  Julia exceptions) and `giac_search` (keyword in → matching command names
  out, with a prefix-then-substring fallback so LLM-style queries like
  `"matrix"` or `"prime"` surface relevant commands). The MCP `initialize`
  handshake's `serverInfo.version` defaults to the running Giac.jl version
  so clients always see the right number. Users who do not load
  `ModelContextProtocol.jl` are unaffected — no transitive dependency, no
  precompilation cost. See `docs/src/extensions/mcp.md` for the full setup
  guide.

- **Example MCP prompts in the documentation**: `docs/src/extensions/mcp.md`
  now ships a curated "Example prompts" gallery — French and English
  direct-style prompts (`factorise avec giac x²-1`, `with giac, factor
  x^4 - 1`) plus natural-language, story-style prompts that exercise the
  LLM's judgement when routing to `giac_eval` (e.g., *"between which two
  integers does the real root of x^3 + x - 1 = 0 lie?"*, *"my password is
  the prime just after one billion — what is it?"*). A separate
  `giac_search` block shows catalogue-discovery prompts
  (*"which commands deal with matrices?"*).

- **Direct `Gen` fast path for `invoke_cmd` / `giac_cmd` (spec 069)**: the
  generic command dispatcher now bypasses the GIAC parser when all arguments
  have a direct `Gen` representation (`GiacExpr`, `Int32`, Int32-fitting
  `Int64`, finite `Float64`). The path resolves arguments through
  `_get_gen_or_eval` / `Gen(Int32(x))` / `Gen(Float64(x))` and routes to
  `apply_func0`/`apply_func1`/`apply_func2`/`apply_func3` (positional, zero
  `StdVector` allocation) for arity 0–3 and `apply_funcN` with a
  `StdVector{Gen}` for arity ≥ 4. Geometric-mean speed-up across the standard
  workload mix is ≈ 1.5× with per-workload wins up to ≈ 2× on commands whose
  result is a long symbolic expression (`factor`, `expand`). The existing
  string-concatenation path is preserved as a fallback for `Rational`,
  `Complex`, `AbstractIrrational`, `AbstractVector`, `GiacMatrix`,
  `±Inf`/`NaN`, `Symbol`, `String`, `DerivativeCondition`, `DerivativePoint`,
  `Function`, `BigInt`, `Int128`, and out-of-Int32-range `Int64` — all
  existing call shapes continue to work unchanged. Beyond the speed-up, the
  fast path structurally eliminates the `Gen → string → parse → Gen`
  round-trip class of bug that motivated `_giac_subst_vec_tier1` (spec 065).
  Set `GIAC_INVOKE_CMD_STRING_PATH=1` to disable globally.

- **`CONTRIBUTORS.md`**: a top-level acknowledgements file listing the
  people who built, reviewed, and inspired this package — Giac authors
  (Bernard Parisse & Renée De Graeve), the original `Giac.jl`
  (Harald Hofstaetter), Julia ecosystem reviewers (Viral B. Shah,
  Mosè Giordano, Max Horn), code contributors (John Verzani),
  feature/bug-report contributors (Thibault Duretz), and methodology
  inspiration (Sam Abbott). Linked from the README.

### Fixed

- **`D` operator now accepts Unicode identifiers**: `D(ϕ)` on a function
  variable defined as `@giac_var 𝑧 ϕ(𝑧)` previously failed with
  `ArgumentError: D() requires a function expression like u(t)`. The
  internal parser regex (`_parse_function_expr`) only matched ASCII
  letters, even though GIAC C++ and Julia both accept Unicode names. The
  regex now uses Unicode letter/number classes (`\p{L}`, `\p{N}`), so
  Greek letters, mathematical italics, and other Unicode identifiers work
  with `D(u)`, `D(u, n)`, and chained forms. Reported by
  [@tduretz](https://github.com/tduretz).

- **`is_constant` now recognizes the GIAC `infinity` and `undef`
  atoms.** Previously, `is_constant(giac_eval("inf"))` returned `false`
  because `infinity` was treated as a free identifier. After this fix,
  any expression built from these atoms — including `inf`, `+inf`,
  `-inf`, `+infinity`, `-infinity`, `unsigned_inf`, `1/0` (which GIAC
  evaluates to `+infinity`), and `0/0` (which evaluates to `undef`) —
  is correctly classified as a constant. `Giac.Constants.is_giac_constant`
  picks up these atoms via a name-based fallback, since GIAC's internal
  `==` reports `infinity == infinity` as `false`. As a follow-on fix,
  `to_julia` no longer infinitely recurses on these irreducible atoms
  (`evalf` is a no-op on them); it returns the `GiacExpr` unchanged,
  matching the prior public behavior. Closes
  [#19](https://github.com/s-celles/Giac.jl/issues/19).

  Note: names like `nan`, `NaN`, `unsigned_infinity`, and `undefined`
  are *not* GIAC atoms — GIAC parses them as ordinary free identifiers
  (e.g. `nan + 1` yields `nan+1` exactly like `xyz + 1` yields `xyz+1`),
  so they remain non-constant.

## [0.14.0] - 2026-05-02

### Added

- **`build_function` Symbolics backend (Tier 3)**: a new `backend::Symbol`
  keyword on `build_function` selects the evaluation engine. The default
  `backend = :giac` is unchanged from v0.13. The new `backend = :symbolics`
  (requires `using Symbolics`) round-trips the expression through
  `to_symbolics` and compiles it via `Symbolics.build_function`, returning a
  native Julia callable that is autodiff-friendly (ForwardDiff, SciML
  solvers) and typically at least an order of magnitude faster in hot
  loops. Documented in
  [`docs/src/julia_functions.md`](docs/src/julia_functions.md), with a
  comparison table and a runtime benchmark.

  Error paths: `backend = :symbolics` without `using Symbolics`, free
  symbols not bound by `vars`, GIAC heads with no `to_symbolics`
  translation, and bad backend symbols all surface as actionable
  `ArgumentError`s at `build_function` time. Closes
  [#17](https://github.com/s-celles/Giac.jl/issues/17) Tier 3.

  Naming caveat: `Symbolics` also exports `build_function`; with both
  `using Giac` and `using Symbolics` in scope, qualify as
  `Giac.build_function(...)` (this is the standard Julia convention for
  name conflicts and is documented in the docstring and docs page).
  (067-build-function-tier3)

## [0.13.0] - 2026-05-02

### Added

- **`build_function`**: convert a `GiacExpr` into a native Julia callable
  with one named call. `f = build_function(expr, x, y)` returns a closure
  satisfying `f(a, b) == to_julia(substitute(expr, x => a, y => b))`, suitable
  as a drop-in argument to `Plots.plot`, `Plots.surface`, broadcasting
  (`f.(xs)`), and matrix comprehensions. The wrapper is intentionally thin —
  it composes the existing `substitute` + `to_julia` chain — and the
  underlying primitives remain available for cases that need a custom step
  in between. Documented in
  [`docs/src/julia_functions.md`](docs/src/julia_functions.md), with a
  comparison table to `Symbolics.build_function` and SymPy's `lambdify`, and
  showcased in the existing `examples/04_plotting.jl` Pluto notebook.
  Closes [#17](https://github.com/s-celles/Giac.jl/issues/17).
  (066-build-function)

## [0.12.0] - 2026-05-01

### Added

- **Varargs `substitute`**: `substitute(expr, x => 1, y => 2)` and the matching
  `GiacMatrix` form now accept any number of `Pair` arguments, aligned with
  `Symbolics.substitute`. Equivalent to the dict form `substitute(expr, Dict(pairs))`;
  all pairs are applied simultaneously. Calling with zero pairs returns the input
  unchanged. (065-substitute-tier1)
- **Call-syntax substitution**: a `GiacExpr` called with pair arguments now performs
  substitution. `expr(a => 15, b => 10, c => 5, d => 0)` is equivalent to
  `substitute(expr, a => 15, b => 10, c => 5, d => 0)` and inherits its simultaneous
  semantics. The existing function-evaluation call shape (`u(0)`, `f(x)`) is
  unchanged because the new method dispatches only on `Pair{<:GiacExpr}...`.
  Idea contributed by [@jverzani](https://github.com/jverzani) in
  [PR #11](https://github.com/s-celles/Giac.jl/pull/11). (065-substitute-tier1)
- **Julia `Function` arguments accepted by GIAC commands**: `_arg_to_giac_string`
  now serializes a `Function` value as `string(nameof(arg))`, so callers can pass
  a Julia function directly where the GIAC command expects a function name —
  e.g. `combine(log(x) + 2*log(x), log)` instead of `combine(..., "log")`. As a
  side effect, the same fallback also lets `substitute` accept a `Function`
  value (`substitute(f, f => log)` yields `log`). Contributed by
  [@jverzani](https://github.com/jverzani) in
  [PR #6](https://github.com/s-celles/Giac.jl/pull/6).
- **Additional math operations on `GiacExpr`** — degree-based and pi-multiple
  trig variants (`sind`, `cosd`, `sinpi`, `cospi`, `asind`, `acosd`, `atand`,
  `secd`, `cscd`, `cotd`), paired trig (`sincos`, `sincosd`, `sincospi` —
  return a 2-tuple of `GiacExpr`), angle conversion (`deg2rad`, `rad2deg`),
  exponential / logarithm extensions (`exp2`, `exp10`, `log1p`, two-argument
  `log(b, x)` for any base), `adjoint` (so postfix `'` works on `GiacExpr`),
  and `zero` / `one` (instance and `::Type{GiacExpr}` forms). Contributed by
  [@jverzani](https://github.com/jverzani) in
  [PR #9](https://github.com/s-celles/Giac.jl/pull/9).
- **`GiacMatrix` iteration and linear indexing**: `length(M)` returns
  `rows * cols`; `for e in M` and `collect(M)` walk the entries in
  column-major order (matching Julia's `Matrix` convention); `M[i]` and
  `M[CartesianIndex(i, j)]` provide linear and Cartesian indexing; and
  `LinearIndices(M)` / `CartesianIndices(M)` are available for converting
  between forms. Contributed by [@jverzani](https://github.com/jverzani) in
  [PR #10](https://github.com/s-celles/Giac.jl/pull/10).
- **Introspection helpers**: `is_constant`, `unwrap_const`, `free_symbols`,
  `hasmatch`, `iscall`, `operation`, `arguments`, `maketerm`,
  `Constants.is_giac_constant`, identity constructor `GiacExpr(::GiacExpr)`.
  These let callers query whether an expression is closed-form constant,
  enumerate its free symbols, and walk it as a syntax tree. Contributed by
  [@jverzani](https://github.com/jverzani) in
  [PR #8](https://github.com/s-celles/Giac.jl/pull/8). Resolves
  [issue #3](https://github.com/s-celles/Giac.jl/issues/3).
- **TermInterface.jl extension** (`GiacTermInterfaceExt`): when
  `TermInterface` is loaded, `GiacExpr` participates in the
  `iscall` / `operation` / `arguments` / `maketerm` / `isexpr` protocol
  used by Metatheory.jl, SymbolicUtils.jl, and other rewriters. Pure
  weak-dep — no cost to users who don't load `TermInterface`.
- **`Base.isfinite(::GiacExpr)`**: returns a Julia `Bool`. `isfinite(x)` is
  `true` for free identifiers, ordinary symbolic expressions, and finite
  numbers; `false` for `inf`, `-inf`, and `1/0` (which GIAC normalizes to
  infinity). Implemented as `!to_julia(isinf(expr))::Bool`.
- **CommonSolve.jl integration**: `Giac.Commands.solve` is now the same generic
  function as `CommonSolve.solve` (`Giac.Commands.solve === CommonSolve.solve`),
  so Giac's `solve` participates in the broader Julia "solve" verb ecosystem
  alongside `DifferentialEquations.jl`, `NLsolve.jl`, `Symbolics.jl`, etc.
  Dispatch is by argument type, so there is no conflict — `solve(::GiacExpr, …)`
  routes to GIAC, `solve(::ODEProblem, …)` routes to DifferentialEquations,
  and so on. `CommonSolve` is a tiny hard dependency (~50 LOC, compat `0.2`).
  Note that `CommonSolve` also exports `init` and `solve!` as part of an
  iterative-solver protocol; Giac is a symbolic CAS (non-iterative) so only
  `solve` is extended — `init` and `solve!` are left untouched and remain
  available for other packages to extend without conflict.
  Contributed by [@jverzani](https://github.com/jverzani) in
  [PR #7](https://github.com/s-celles/Giac.jl/pull/7).

### Changed

- **`to_julia(::GiacExpr)` now reduces free-variable-free expressions to
  numbers via `evalf`.** Previously, `to_julia(substitute(sin(x), x => 2))`
  returned `GiacExpr: sin(2)` — the symbolic form was preserved even though
  the caller asked for a Julia value. Now it returns `0.9092…` (a `Float64`).
  The layered design holds: `evalf(expr)` keeps you in Giac and returns a
  `GiacExpr` whose internal type is `DOUBLE`; `to_julia(expr)` bridges to a
  Julia number. Symbolic expressions with at least one free variable still
  pass through unchanged. **This is a behavior change for users who relied
  on `to_julia` of constant symbolic expressions returning a `GiacExpr`** —
  use `evalf(expr)` instead if you want a numeric `GiacExpr`. Resolves
  [issue #3](https://github.com/s-celles/Giac.jl/issues/3).

- **`^(::GiacExpr, ::Number)` and `^(::Number, ::GiacExpr)` widened**: powers
  on `GiacExpr` previously accepted only an `Integer` exponent; now any
  `Number` is accepted on either side via `promote`. Existing
  `^(::GiacExpr, ::Integer)` calls continue to work unchanged. Contributed by
  [@jverzani](https://github.com/jverzani) in
  [PR #9](https://github.com/s-celles/Giac.jl/pull/9).
- **`substitute(expr, dict)` no longer round-trips through the GIAC parser.** The
  dict-form `substitute` for both `GiacExpr` and `GiacMatrix` now calls the direct
  CxxWrap binding `giac_subst` with structured `Gen` vector arguments built via
  `make_vect`. Simultaneous-substitution semantics (e.g. `Dict(x => y, y => x)`
  swaps `x` and `y`) and the public API are unchanged. On a representative
  non-trivial expression with two pairs, this is roughly 1.5–2× faster than the
  prior string-round-trip implementation (machine-dependent), and floating-point
  replacement values are preserved exactly. (065-substitute-tier1)
- **`substitute(expr, pair)` single-pair method replaced** by the new varargs
  method. `substitute(expr, x => 1)` continues to work without change; the dispatch
  path simply delegates to the new varargs definition. (065-substitute-tier1)

### Fixed

- **`asind` / `acosd` / `atand`**: implementation was `asin(deg2rad(x))` etc.,
  which converted the input from degrees to radians instead of converting the
  angle output from radians to degrees (e.g. `asind(1)` returned
  `asin(π/180)` instead of `90`). Corrected to `rad2deg(asin(x))` (matches
  Julia Base). Note: GIAC keeps the result as `pi/2 * 180/pi`; calling
  `simplify` reduces it to the integer.
- **`sincos` / `sincosd` / `sincospi`**: return-type annotation was
  `::GiacExpr` but the body returned a 2-tuple, triggering a `MethodError`
  on every call. Annotation changed to `::Tuple{GiacExpr, GiacExpr}`.

### Removed

- Internal helper `_build_subst_command` (no longer needed; the substitution path
  no longer constructs subst-command strings). Not part of the public API.

## [0.11.2] - 2026-04-16

### Added

- **Symbolic comparison and logical operators on `GiacExpr`**: `<`, `>`, `<=`, `>=`,
  `&`, `|` are now defined for `GiacExpr`, allowing symbolic conditions to be
  expressed directly (e.g. `x < y`, `(x > 0) & (y < 1)`). (#4)

## [0.11.1] - 2026-04-11

### Fixed

- **`to_giac` with Symbolics v7 literal numbers**: handles symbolic literal numbers
  produced by Symbolics v7, fixing a `TypeError` when squaring or otherwise
  manipulating expressions converted from Symbolics. (#2, closes #1)

## [0.11.0] - 2026-04-06

### Added

- **JLL-based library loading**: `GIAC_jll` and `libgiac_julia_jll` are now direct
  dependencies, providing the GIAC library and C++ wrapper automatically. No manual
  compilation or environment variables needed.
- **Windows support**: Fixed POSIX `dup`/`dup2` calls in `search_commands_by_description`
  to use Windows-compatible `_dup`/`_dup2`.
- **Symbolics 7 compatibility**: `to_symbolics` now returns consistent `Num` type using
  `Symbolics.wrap()` and pairwise `Symbolics.term()` for multiplication, preserving
  symbolic forms like `sqrt(2)`.

### Removed

- **BREAKING**: Removed `is_stub_mode()` from public API. Stub mode no longer exists —
  the library is always available via JLL packages.
- **BREAKING**: Removed `TempApi` submodule. Use `Giac.Commands` instead for the same
  functions (`diff`, `integrate`, `factor`, etc.).
- Removed all stub mode infrastructure (`_stub_mode` flag, stub expressions, conditional
  branches in ~30 functions).

### Changed

- **BREAKING**: Minimum Julia version raised from 1.10 to 1.11.
- Library initialization now throws `GiacError` instead of silently falling back to
  stub mode when the wrapper library is not found.

## [0.10.0] - 2026-04-05

### Added

- **HeldCmd LaTeX rendering**: Specialized LaTeX renderers for `limit`, `sum`, `product`,
  and `sum_riemann` held commands.
- **HeldEquation tilde operator**: `~` operator support for `HeldCmd` with LaTeX rendering.
- **GiacMatrix command support**: GIAC commands now work with `GiacMatrix` arguments.
- `Base.numerator` and `Base.denominator` methods for `GiacExpr`.

## [0.9.0] - 2026-03-20

### Added

- **Symbolic Constants module (`Giac.Constants`)**: Submodule providing symbolic
  mathematical constants `pi`, `e`, and `i` as `GiacExpr` values:
  ```julia
  using Giac.Constants: pi, e, i
  expr = 2 * pi * x  # stays symbolic
  ```

- **MathJSON.jl extension**: Bidirectional conversion between `GiacExpr` and MathJSON
  expression trees via `to_mathjson` and `to_giac`.

- **Direct pointer conversion**: `to_symbolics` and `to_giac` use direct Gen pointer
  transfer instead of string serialization for better performance.

- **Direct GMP binary transfer**: `BigInt` conversion uses direct memory transfer from
  GIAC's GMP integers, avoiding string parsing.

### Changed

- `GiacSymbolicsExt` uses `GenTypes` enum instead of magic numbers.
- Factorized expressions preserved in `to_symbolics` conversion.

## [0.8.0] - 2026-03-15

### Added

- **GenTypes module**: `T` enum for GIAC expression types with C++ alignment.
- **Pluto example notebooks**: Basics and advanced usage notebooks with screenshots.

### Changed

- Tier 2 N-ary dispatch for functions with >3 parameters.

## [0.7.0] - 2026-03-10

### Added

- **UnitRange indexing**: `GiacMatrix` and `@giac_several_vars` support `UnitRange` indices.
- **Z-transform functions**: `ztrans` and `invztrans` with documentation.
- **Laplace transform functions**: `laplace` and `ilaplace` with documentation.
- **D operator**: Derivative operator for ODE initial conditions.
- **Callable GiacExpr**: `f(x)` syntax for function evaluation.
- **Extended `@giac_var` macro**: Function syntax support.

## [0.6.0] - 2026-03-05

### Added

- **Domain documentation**: Mathematics (algebra, calculus, linear algebra, ODEs,
  trigonometry) and physics (mechanics, electromagnetism) with test-verified examples.
- **Vector input support**: GIAC commands accept Julia vectors as arguments.
- **Boolean conversion**: `to_julia` handles GIAC boolean results.

### Fixed

- `to_julia` for `solve` results using CxxWrap bindings.
- Correct `GIAC_STRNG` type constant.

## [0.5.0] - 2026-02-25

### Added

- **Tables.jl compatibility**: `GiacMatrix` and command help implement Tables.jl interface.
- **Julia help system integration**: `?command` works in the REPL.
- **Variable substitution**: `substitute` function with Symbolics.jl-compatible interface.
- **Output handling**: Improved type conversion and introspection.

### Removed

- Public `help()` function (replaced by Julia help system integration).

## [0.4.0] - 2026-02-20

### Added

- **Multiple dispatch for JULIA_CONFLICTS commands**: GIAC commands that conflict with
  Julia (like `zeros`, `min`, `max`, `det`, `inv`) now work with `GiacExpr` arguments
  via multiple dispatch.

- **Equation syntax with `~` operator**: Create symbolic equations using the tilde operator:
  ```julia
  @giac_var x
  eq = x^2 - 1 ~ 0
  solve(eq, x)
  ```

### Changed

- Suppressed misleading conflict warnings for non-keyword conflicts.

## [0.3.0] - 2026-02-16

### Removed

- **BREAKING**: Removed `giac_` prefixed functions in favor of `Giac.Commands` equivalents.

### Changed

- `Giac.TempApi` delegated to `invoke_cmd` instead of removed `giac_*` functions.

## [0.2.0] - 2026-02-16

### Changed

- **BREAKING**: Renamed `@giac_several_var` to `@giac_several_vars` (plural form).

## [0.1.0] - Initial Release

### Added

- Core symbolic expression type `GiacExpr`
- Expression evaluation with `giac_eval`
- Calculus operations: `giac_diff`, `giac_integrate`, `giac_limit`, `giac_series`
- Algebraic operations: `giac_factor`, `giac_expand`, `giac_simplify`, `giac_solve`, `giac_gcd`
- Symbolic variable macros: `@giac_var`, `@giac_several_vars`
- Matrix type `GiacMatrix` with `det`, `inv`, `tr`, `transpose`
- Command discovery: `list_commands`, `search_commands`, `suggest_commands`
- Commands submodule with ~2000 GIAC commands
- Performance tier system (Tier 1/2/3)
- Thread-safe evaluation with `GiacContext`
