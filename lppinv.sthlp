{smcl}
{* *! version 2.1.0  05dec2026}{...}
{viewerjumpto "Syntax" "lppinv##syntax"}{...}
{viewerjumpto "Description" "lppinv##description"}{...}
{viewerjumpto "Methods" "lppinv##methods"}{...}
{viewerjumpto "Postestimation" "lppinv##postestimation"}{...}
{viewerjumpto "Remarks" "lppinv##remarks"}{...}
{viewerjumpto "Examples" "lppinv##examples"}{...}
{viewerjumpto "Stored results" "lppinv##results"}{...}
{viewerjumpto "Warnings and troubleshooting" "lppinv##warnings"}{...}
{viewerjumpto "Limitations" "lppinv##limitations"}{...}
{viewerjumpto "What's new" "lppinv##whatsnew"}{...}

{title:Title}
{phang}
{cmd:lppinv} {hline 2} Linear Programming via Regularized Least Squares
(LPPinv), a two-step estimator for underdetermined, ill-posed or infeasible
systems of linear inequality, equality and bound constraints using least
squares and convex optimization

{title:Requirements}

{phang}
Stata has no native convex optimization tools, so the estimation is performed
by the Python 3 module {bf:pylppinv} (version {bf:5.1.0} or later, with
{bf:pyclsp} 5.1.0 or later) through Stata's Python integration. The module
can be installed from the system shell:

{phang}
{cmd:. shell pip {space 1} install {space 18}pylppinv}{p_end}
{phang}
{cmd:. shell conda install -c ilyabolotov -y pylppinv}{p_end}

{pstd}
Install it into the Python that Stata uses ({cmd:python query}), e.g. with
that Python's {cmd:-m pip install pylppinv}, or in its conda environment.

{marker syntax}{...}
{title:Syntax}

{p 8 17 2}
{cmdab:lppinv}
{help strings:{it:string}}
{ifin}
[{cmd:,} {it:options}]

{synoptset 35 tabbed}{...}
{synopthdr}
{synoptline}

{syntab:Problem definition}
{synopt :{it:string}}Mode, starting with {bf:non} or {bf:free}
        (case-insensitive): {bf:nonneg} {hline 1} a lower bound of {bf:0} on
        every variable without a lower bound, the standard setting of linear
        and quadratic programming; {bf:free} {hline 1} no default
        bounds.{p_end}

{syntab:Right-hand side}
{synopt :{opth bub:(strings:string)}}Right-hand side {bf:b}ᵤ of the
        inequality rows, a {help varname:{it:varname}} or the name of an
        existing matrix. A missing value ({bf:+∞}) imposes no restriction,
        and its row is dropped.{p_end}
{synopt :{opth beq:(strings:string)}}Right-hand side {bf:b}ₑ of the
        equality rows, a {help varname:{it:varname}} or the name of an
        existing matrix.{p_end}

{syntab:Left-hand side}
{synopt :{opth aub:(strings:string)}}Matrix {bf:A}ᵤ of the inequality rows
        {bf:A}ᵤ{bf:x} ≤ {bf:b}ᵤ, a {help varlist:{it:varlist}} or the name of
        an existing matrix.{p_end}
{synopt :{opth aeq:(strings:string)}}Matrix {bf:A}ₑ of the equality rows
        {bf:A}ₑ{bf:x} = {bf:b}ₑ, a {help varlist:{it:varlist}} or the name of
        an existing matrix.{p_end}

{p 4 6 2}
At least one of {bf:aub()} and {bf:aeq()} must be provided, each with its
right-hand side {bf:bub()} or {bf:beq()}.{p_end}

{syntab:Prior information}
{synopt :{opth lower:bound(numlist)}}Lower bounds on {bf:x}: a single value
        for all variables or one value per variable. A missing value
        ({bf:.} or {bf:.a}{hline 1}{bf:.z}) denotes an unbounded side
        ({bf:−∞}, or {bf:0} under {bf:nonneg}). The bounds are enforced
        exactly in both steps. Under {bf:nonneg}, a negative bound is an
        error. A number too large for a double (e.g. {bf:1e400}) is read by
        Stata as a missing value, i.e. an unbounded side.{p_end}
{synopt :{opth upper:bound(numlist)}}Upper bounds on {bf:x}, specified as
        in {bf:lowerbound()} (a missing value denotes {bf:+∞}). Under
        {bf:nonneg}, a negative bound is an error.{p_end}
{synopt :{opth replace:value(numlist)}}Replacement value (a number or a
        missing value) for every element of {cmd:e(x)} that violates its
        bounds by more than {bf:tolerance()}, a safeguard, since the bounds
        are enforced exactly (default {bf:.}). Mutually exclusive with
        {bf:keepestimates}.{p_end}
{synopt :{opt keep:estimates}}Do not replace any element of
        {cmd:e(x)}.{p_end}
{synopt :{opt noslacks:ign}}Do not require the slacks of the inequality rows
        to be non-negative. By default, they are, so that
        {bf:A}ᵤ{bf:x} ≤ {bf:b}ᵤ is free on its feasible side and a
        least-squares row on its infeasible side; with {bf:noslacksign}, the
        inequality rows impose no sign restriction.{p_end}
{synopt :{opt scale}}Equilibrate the columns of {bf:A}{bf:Z} to unit L2
        norms and solve both steps in the scaled variables.{p_end}

{syntab:Estimation (first step)}
{synopt :{opth r:(#)}}Number of iterations of the residual-sign refinement
        of Step 1 (default {bf:1}; no effect, since LPPinv has no model
        rows).{p_end}
{synopt :{opth z:(name)}}Diagonal (0/1) projector {bf:Z} on ({bf:x},
        {bf:s}) for the Bott-Duffin inverse. By default, {bf:Z} = {bf:I},
        i.e. the Moore-Penrose inverse.{p_end}
{synopt :{opth rcond:(real)}}Relative cutoff on the singular values of
        {bf:A}{bf:Z}: {bf:0} {hline 1} the default
        √(max(rows, columns)·{it:ε}); {bf:-1} {hline 1} the value of
        {bf:tolerance()}; a number in (0, 1) {hline 1} the cutoff itself
        (default {bf:0}).{p_end}
{synopt :{opth tol:erance(real)}}Tolerance of the KKT check of Step 1, of
        the verification of Step 2 (both in the terms of each row and the
        size of each variable) and of the bound check of
        {bf:replacevalue()}: {bf:-1} {hline 1} the square root of the
        machine epsilon; a number in (0, 1) {hline 1} the tolerance itself
        (default {bf:-1}).{p_end}
{synopt :{opth iter:ationlimit(#)}}Maximum number of active-set passes in
        Step 1; {bf:0} {hline 1} {bf:50} (default {bf:0}).{p_end}

{syntab:Estimation (second step)}
{synopt :{opt nofinal}}Skip Step 2, the convex correction, and return
        {bf:z} = {bf:ẑ}.{p_end}
{synopt :{opth alpha:(real)}}Weight {it:α} ∈ [0, 1] of the Step 2
        objective: {bf:0} {hline 1} Lasso (L1); {bf:1} {hline 1} Ridge (L2);
        in between {hline 1} Elastic Net (default {bf:1}). For {it:α} = 1,
        the result is the minimum-norm point ({bf:x}, {bf:s}) among the
        bounded least-squares solutions.{p_end}
{synopt :{opth solv:er(string)}}Name of the CVXPY solver of Step 2,
        e.g. {bf:clarabel}, {bf:osqp} or {bf:scs}. By default, OSQP is used
        for {it:α} = 1 and CLARABEL otherwise. A failed OSQP solve is
        retried with CLARABEL, a failed CLARABEL solve (also a named one)
        with a smaller regularization and a failed solve of a named SCS with
        scaled bounds; other named solvers are not retried.{p_end}
{synopt :{opth cvx:opt(string asis)}}Python keyword arguments for the
        CVXPY solver, e.g. {cmd:cvxopt(max_iter=1000)}. Together with
        {bf:solver()}, they are reused by the refits of
        {cmd:estat}.{p_end}

{syntab:Other}
{synopt :{opt miss:ingokay}}Keep the observations with missing values in
        the variables of {bf:aub()}, {bf:aeq()}, {bf:bub()} and {bf:beq()}
        and pass these values as {cmd:numpy.nan}. A missing value of
        {bf:bub()} is {bf:+∞}, so that its row is dropped; any other missing
        value in a retained row stops {bf:pyclsp} with an error.{p_end}
{synopt :{opth condtol:erance(real)}}Relative singular-value cutoff of the
        condition numbers (default {bf:1e-14}; a missing value also gives
        {bf:1e-14}). It is independent of {bf:rcond()} and is reused by the
        refits of {cmd:estat}.{p_end}

{synoptline}
{p2colreset}{...}
{p 4 6 2}
{help varname} and {help varlist} in {bf:bub({help strings:{it:string}})},
{bf:beq({help strings:{it:string}})},
{bf:aub({help strings:{it:string}})} and
{bf:aeq({help strings:{it:string}})} may not contain time-series operators
or factor variables. They are filtered by {ifin}, and observations with
missing values are excluded unless {bf:missingokay} is specified; see
{help tsvarlist} and {help fvvarlist}.{p_end}
{p 4 6 2}
{opt by}, {opt collect}, {opt fp}, {opt rolling}, {opt statsby} and {cmd:xi}
are allowed; see {help prefix}.{p_end}
{marker weight}{...}
{p 4 6 2}
{cmd:weight}s are not allowed; see {help weight}.
{p_end}
{p 4 6 2}
See {ul:{bf:Postestimation}} for features available after estimation.{p_end}

{marker description}{...}
{title:Description}

{pstd}
{cmd:lppinv} implements Linear Programming via Regularized Least Squares
(LPPinv), an application of the Convex Least Squares Programming (CLSP)
estimator (Bolotov 2025) to systems of linear inequality, equality and bound
constraints. The estimation follows the CLSP 5.1 methodology and is
performed by the Python modules {bf:pylppinv} and {bf:pyclsp};
{helpb lppinvl2} is a pure Mata implementation of the special case
{it:α} = 1.

{pstd}
LPPinv is intended for underdetermined, ill-posed and infeasible systems. If
the constraints are feasible within the numerical rank of {bf:A}, it returns
a feasible point (for {it:α} = 1, the one of minimum norm); if they are
not, it returns the least-squares compromise between the rows. An objective
function is not optimized: an LP solver optimizes the objective {bf:c} over
the feasible set, whereas LPPinv has no {bf:c} and returns a feasible point,
not an LP-optimal one (see {help lppinv##limitations:Limitations}).

{marker methods}{...}
{title:Methods}

{pstd}
{bf:Canonical form.} Each inequality row receives a slack variable
{bf:s} ≥ 0, and the constraints are written as one linear system in the
canonical form of CLSP:

{p 8 8 2}
[{bf:A}ᵤ, {bf:I} \ {bf:A}ₑ, {bf:0}]·({bf:x}ᵀ, {bf:s}ᵀ)ᵀ = ({bf:b}ᵤᵀ,
{bf:b}ₑᵀ)ᵀ,{space 3}{bf:l} ≤ {bf:x} ≤ {bf:u},{space 3}{bf:s} ≥ 0,{p_end}

{pstd}
where {bf:A}ᵤ{bf:x} ≤ {bf:b}ᵤ are the inequality rows ({cmd:aub()},
{cmd:bub()}) and {bf:A}ₑ{bf:x} = {bf:b}ₑ the equality rows ({cmd:aeq()},
{cmd:beq()}). In the notation of {helpb clsp}, this is a general problem with
{bf:C} = [{bf:A}ᵤ \ {bf:A}ₑ], {bf:S} = [{bf:I} \ {bf:0}] and no model rows
{bf:M}; {bf:x} is returned in {cmd:e(x)} and {bf:s} in {cmd:e(y)}.

{phang2}{c -} Rows with a missing value ({bf:+∞}) in {cmd:bub()} impose no
restriction and are dropped with their slacks.{p_end}
{phang2}{c -} The slacks are non-negative unless {cmd:noslacksign} is
specified; {bf:x} ≥ 0 by default under {bf:nonneg}.{p_end}

{pstd}
{bf:The estimator.} CLSP solves the canonical system in two steps:

{p 8 11 2}
1. {bf:Step 1} finds the best least-squares fit of the rows: the
minimum-norm pseudoinverse solution {bf:ẑ}₀ or, with bounds on
{bf:x} or signed slacks (the default), a bounded least-squares solution
{bf:ẑ} ({cmd:e(zhat)}) by bounded-variable least squares (BVLS) on the
retained system {bf:A}ₖ, i.e. {bf:A}{bf:Z} with the singular values below
the cutoff {cmd:rcond()} set to zero.{p_end}
{p 8 11 2}
2. {bf:Step 2} (unless {cmd:nofinal}) keeps this fit and selects, among all
points ({bf:x}, {bf:s}) that attain it, the one closest to the unbounded
pseudoinverse estimate {bf:ẑ}₀ = {bf:A}ₖ⁺{bf:b} ({cmd:e(zhat0)}) in a
Lasso, Ridge or Elastic Net sense ({it:α}), subject to the bounds:{p_end}

{p 12 12 2}
{bf:z}* = argmin (1 − {it:α})‖{bf:z} − {bf:ẑ}₀‖₁ + {it:α}‖{bf:z} −
{bf:ẑ}₀‖₂²{space 3}subject to{space 3}{bf:A}ₖ{bf:z} = {bf:A}ₖ{bf:ẑ},
{bf:l} ≤ {bf:x} ≤ {bf:u}, {bf:s} ≥ 0.{p_end}

{pstd}
The properties that matter most in practice:

{phang2}{c -} {bf:Soft rows, exact bounds.} The inequality and equality
rows are least-squares rows. Feasible constraints are met up to the
numerical tolerance; infeasible constraints are traded off against each
other, although an individual row may still be met exactly. An inequality
row is free on its feasible side and a least-squares row on its infeasible
side. Only the bounds on {bf:x} and the signs of the slacks are exact; a
hard-constraint mode is not implemented.{p_end}
{phang2}{c -} {bf:ρ and residual.} {it:ρ} ({cmd:e(rho)}) is the smallest
residual of the retained system {bf:A}ₖ under the bounds; {it:ρ} = 0 means
feasibility within this numerical rank, not that the rows hold exactly.
{cmd:e(residual)} is the residual of the returned {bf:z} on the original
rows; it equals {it:ρ} up to solver accuracy unless singular values were
discarded.{p_end}
{phang2}{c -} {bf:α.} All values of {it:α} attain the same {it:ρ} and only
select among the equally well-fitting points; the default {it:α} = 1
(Ridge) gives the minimum-norm point, i.e. the smallest
‖{bf:x}‖₂² + ‖{bf:s}‖₂², for {bf:Z} = {bf:I}.{p_end}
{phang2}{c -} {bf:Working set.} {cmd:e(n_fixed)} counts the components of
{bf:z} in the final working set of Step 1, not the components at a bound:
with {bf:A}ₑ = {bf:I}₂, {bf:b}ₑ = (2, 1)ᵀ and bounds (0, 2), the fit is
{bf:x} = (2, 1)ᵀ with no component fixed, although {it:x}₁ is at its upper
bound.{p_end}
{phang2}{c -} {bf:Componentwise tolerances.} Every row and variable is
judged in its own terms, so that small variables next to large ones are not
set to their bounds and every row of the result of Step 2 is checked in its
own terms. Blocks of rows with no variable in common are solved apart when
their scales differ by more than 10⁶, and a note reports a connected block
whose rows differ in scale by more than 10¹², the supported range.{p_end}
{phang2}{c -} {bf:Defaults.} {cmd:rcond(0)} is the cutoff
√(max(rows, columns)·{it:ε}); the condition numbers use
{cmd:condtolerance()}, not {cmd:rcond()}.{p_end}

{pstd}
{bf:After the fit.} Unless {cmd:keepestimates} is specified, every element of
{cmd:e(x)} outside its bounds by more than {cmd:tolerance()} is replaced by
{cmd:replacevalue()} (a safeguard, since the bounds are enforced exactly).

{pstd}
The solvers, the verification and the polishes of Step 2, the fallbacks,
the connected blocks and the diagnostics (condition numbers, RMSA, NRMSE,
t-tests and sensitivity bands) are those of {helpb clsp}; see
{help clsp##methods:Methods} in {helpb clsp}. The refits of
{cmd:estat corr} and {cmd:estat ttest, simulate} use the settings of the
fit, {cmd:condtolerance()}, {cmd:solver()} and {cmd:cvxopt()} included.

{marker postestimation}{...}
{title:Postestimation}

{pstd}
Row-deletion correlogram: the total RMSA of the constraint rows and the
effect of deleting each of them:
{break}
{cmdab:. lppinv estat corr}
[{cmd:,} {it:options}]

{synoptset 35 tabbed}{...}
{synopthdr}
{synoptline}

{synopt :{opt reset:}}Recompute the diagnostics instead of replaying the
        stored results.{p_end}
{synopt :{opth thresh:old(real)}}If positive, limit the output to the
        constraint rows with {bf:e(rmsa_i)} ≥
        {bf:threshold({help real:{it:real}})}.{p_end}
{synopt :{opt bar}}Display a vertical bar chart of {bf:e(rmsa_i)} or of the
        stored result named in {bf:matrix({help strings:{it:string}})}. For
        a matrix, a panel of bar charts is produced, with the number of
        columns set by {bf:ncols({help #:{it:#}})}. Mutually exclusive with
        {bf:hbar}.{p_end}
{synopt :{opt hbar}}Display a horizontal bar chart, as {bf:bar}. Mutually
        exclusive with {bf:bar}.{p_end}
{synopt :{opth mat:rix(string)}}Stored result in e() to graph (default
        {bf:rmsa_i}). Requires {bf:bar} or {bf:hbar}.{p_end}
{synopt :{opth ncol:s(#)}}Number of columns of the graph panel for a
        matrix (default {bf:1}). Requires {bf:bar} or {bf:hbar}.{p_end}

{synoptline}
{p2colreset}{...}

{pstd}
Bootstrap or Monte Carlo t-test for the mean of the NRMSE:
{break}
{cmdab:. lppinv estat ttest}
[{cmd:,} {it:options}]

{synoptset 35 tabbed}{...}
{synopthdr}
{synoptline}

{synopt :{opt reset:}}Draw a new sample instead of replaying the stored
        results.{p_end}
{synopt :{opth sample:size(#)}}Size of the sample of NRMSE values under
        H₀ (default {bf:50}).{p_end}
{synopt :{opth seed:(#)}}Random seed (default {cmd:e(seed)}, initially
        {bf:123456789}).{p_end}
{synopt :{opth dist:ribution(string)}}Distribution of the simulated
        {bf:b}: {bf:normal} (standard), {bf:uniform} (on [−1, 1)) or
        {bf:laplace} (scale 1) (default {bf:normal}). Used with
        {bf:simulate}.{p_end}
{synopt :{opt part:ial}}Test the partial NRMSE: in the simulation, the
        entries of {bf:b}_C are kept and those of {bf:b}_M are
        simulated.{p_end}
{synopt :{opt sim:ulate}}Monte Carlo test: refit the model with simulated
        right-hand sides {bf:b}. Otherwise, the fitted residuals are
        resampled (bootstrap) without re-estimation.{p_end}
{synopt:{opth l:evel(#)}}Confidence level (default {bf:95}).{p_end}

{synoptline}
{p2colreset}{...}

{pstd}
The results of the test are those of {helpb ttesti} and are stored in
{cmd:r()}.

{marker remarks}{...}
{title:Remarks}

{pstd}
{cmd:lppinv} requires a Python 3 installation (Python 3.11 or later) set
with {cmd:python set exec}; see {helpb python}. A pure Stata alternative,
which solves Step 2 for {it:α} = 1 without a convex-programming solver, is
{helpb lppinvl2}.

{pstd}
For reproducibility across platforms, all CLSP implementations compute the
condition numbers from the singular values above the relative cutoff
{cmd:condtolerance()}·{it:σ}ₘₐₓ.

{pstd}
Stata reads a number too large for a double (e.g. {bf:1e400}) in
{cmd:lowerbound()} or {cmd:upperbound()} as a missing value, so that such a
bound is an unbounded side; {bf:pylppinv} 5.1.0 rejects a Python integer
without a float value ({cmd:10**400}) with an error ("bounds must be numbers
within the float range."), which has no counterpart in {cmd:lppinv}.

{pstd}
The same estimator is available in Python
({browse "https://pypi.org/project/pylppinv/":pylppinv}), R
({browse "https://cran.r-project.org/package=rlppinv":rlppinv}), Julia
({browse "https://github.com/econcz/LPPinv.jl":LPPinv.jl}, a port of rlppinv)
and MATLAB ({browse "https://github.com/econcz/mlppinv":mlppinv}, which needs
the Optimization Toolbox only for {it:α} < 1). The MATLAB package is also on
{browse "https://www.mathworks.com/matlabcentral/fileexchange/185408-mlppinv":MATLAB Central File Exchange}
and, as {cmd:matlab-mlppinv}, in the conda channel {cmd:ilyabolotov}. Like this
command, the Julia and MATLAB ports follow the CLSP 5.1 methodology; their
READMEs contain similar examples with their output (examples with random data
differ by the random-number generator).

{marker examples}{...}
{title:Examples}

        * LPRLS/QPRLS, based on an underdetermined problem with x >= 0
        {cmd:. clear}
        {cmd:. local seed = 123456789}
        {cmd:. set   seed  `seed'}

        * sample (dataset)
        {cmd:. mata: A_ub = rnormal(50, 500, 0, 1)}
        {cmd:. mata: st_matrix("A_ub", A_ub)}
        {cmd:. mata: A_eq = rnormal(25, 500, 0, 1)}
        {cmd:. mata: st_matrix("A_eq", A_eq)}
        {cmd:. mata: b_ub = rnormal(50,   1, 0, 1)}
        {cmd:. mata: st_matrix("b_ub", b_ub)}
        {cmd:. mata: b_eq = rnormal(25,   1, 0, 1)}
        {cmd:. mata: st_matrix("b_eq", b_eq)}
        {cmd:. quiet lppinv nonneg, aub(A_ub) aeq(A_eq) bub(b_ub) }{...}
{cmd:beq(b_eq) r(1) alpha(1.0)}

        * results
        {cmd:. display "x hat:"}
        {cmd:. matlist e(x), format(%9.4f)}
        {cmd:. estat ttest, samplesize(30) seed(`seed')}

        * LPPinv vs. an LP solver: maximize x1 + 2 x2 subject to x1 + x2 <= 4,
        * x1 - x2 <= 1, x1 + 3 x2 <= 9, x >= 0 (the LP optimum is the vertex
        * x = (1.5, 2.5) with c'x = -6.5)
        {cmd:. clear}
        {cmd:. matrix A_ub = (1, 1 \ 1, -1 \ 1, 3)}
        {cmd:. matrix b_ub = (4 \ 1 \ 9)}
        {cmd:. matrix c    = (-1, -2)}
        {cmd:. quiet lppinv nonneg, aub(A_ub) bub(b_ub)}
        {cmd:. matlist e(x)', format(%9.4f)}
        {cmd:. matrix cx   = c * e(x)}
        {cmd:. display "c'x = " %6.4f el(cx, 1, 1)}
        {cmd:. matlist e(y)', format(%9.4f)}
        {cmd:. display "rho = " %8.1e e(rho) ", final: " e(final_status)}

        * Infeasible constraints: x1 + x2 <= 1 and x1 + x2 = 3, x >= 0
        {cmd:. matrix A_ub = (1, 1)}
        {cmd:. matrix b_ub = (1)}
        {cmd:. matrix A_eq = (1, 1)}
        {cmd:. matrix b_eq = (3)}
        {cmd:. quiet lppinv nonneg, aub(A_ub) bub(b_ub) aeq(A_eq) beq(b_eq)}
        {cmd:. matlist e(x)', format(%9.4f)}
        {cmd:. display "rho = " %6.4f e(rho) ", residual = " %6.4f }{...}
{cmd:e(residual) ", kappaA = " %6.1f e(kappaA)}
        {cmd:. matrix A_eq = 1000 * (1, 1)}
        {cmd:. matrix b_eq = (3000)}
        {cmd:. quiet lppinv nonneg, aub(A_ub) bub(b_ub) aeq(A_eq) beq(b_eq)}
        {cmd:. matlist e(x)', format(%9.4f)}
        {cmd:. display "rho = " %6.4f e(rho) ", residual = " %6.4f }{...}
{cmd:e(residual) ", kappaA = " %6.1f e(kappaA)}

        * Bounds and slack signs: x1 + x2 + x3 <= 2, x1 - x3 = 0.5, x2 = 2.5
        {cmd:. matrix A_ub = (1, 1, 1)}
        {cmd:. matrix b_ub = (2)}
        {cmd:. matrix A_eq = (1, 0, -1 \ 0, 1, 0)}
        {cmd:. matrix b_eq = (0.5 \ 2.5)}
        {cmd:. quiet lppinv nonneg, aub(A_ub) bub(b_ub) aeq(A_eq) beq(b_eq)}
        {cmd:. matlist (e(x)', e(y)'), format(%9.4f)}
        {cmd:. display "rho = " %6.4f e(rho)}
        {cmd:. quiet lppinv nonneg, aub(A_ub) bub(b_ub) aeq(A_eq) }{...}
{cmd:beq(b_eq) lower(0 0 0.25) upper(. 2 0.25)}
        {cmd:. matlist (e(x)', e(y)'), format(%9.4f)}
        {cmd:. display "rho = " %6.4f e(rho)}
        {cmd:. quiet lppinv nonneg, aub(A_ub) bub(b_ub) aeq(A_eq) }{...}
{cmd:beq(b_eq) noslacksign}
        {cmd:. matlist (e(x)', e(y)'), format(%9.4f)}
        {cmd:. display "rho = " %6.4f e(rho)}
        {cmd:. quiet lppinv free, aub(A_ub) bub(b_ub) aeq(A_eq) beq(b_eq)}
        {cmd:. matlist (e(x)', e(y)'), format(%9.4f)}
        {cmd:. display "rho = " %6.4f e(rho)}

        * Step 2 and alpha: x = vec(X') (row by row), X 3 x 3 with row sums
        * (1, 10, 10) and column sums (1, 10, 11) (21 vs. 22) and trace(X) <= 5;
        * every alpha attains the same rho, and for alpha = 0, many tables
        * have the same, smallest L1 distance to e(zhat0) (15.3889, also
        * attained by the tables of alpha = 0.5 and 1): the printed Lasso
        * table is one of them and can differ between versions, solvers and
        * platforms
        {cmd:. mata: st_matrix("A_eq", (I(3) # J(1, 3, 1)) \ (J(1, 3, 1) }{...}
{cmd:# I(3)))}
        {cmd:. matrix b_eq = (1 \ 10 \ 10 \ 1 \ 10 \ 11)}
        {cmd:. matrix A_ub = (1, 0, 0, 0, 1, 0, 0, 0, 1)}
        {cmd:. matrix b_ub = (5)}
        {cmd:. foreach a in 0 0.5 1 {c -(}}
        {cmd:.     quiet lppinv nonneg, aub(A_ub) bub(b_ub) aeq(A_eq) }{...}
{cmd:beq(b_eq) alpha(`a')}
        {cmd:.     display "alpha = `a': rho = " %6.4f e(rho) ", solver = }{...}
{cmd:" e(solver) ", final = " e(final_status)}
        {cmd:.     mata: rowshape(st_matrix("e(x)")', 3)}
        {cmd:.     mata: printf("L1 distance: %7.4f\n", }{...}
{cmd:sum(abs(st_matrix("e(z)") - st_matrix("e(zhat0)"))))}
        {cmd:. {c )-}}

        * Reading the results: status, Step 1 vs. Step 2 and a bootstrap t-test
        {cmd:. clear}
        {cmd:. set seed 123456789}
        {cmd:. mata: A_ub = abs(rnormal(10, 40, 0, 1)); st_matrix("A_ub", A_ub)}
        {cmd:. mata: b_ub = runiform(10, 1) :+ 1; b_ub[1] = -1; }{...}
{cmd:st_matrix("b_ub", b_ub)}
        {cmd:. mata: A_eq = rnormal(5, 40, 0, 1); st_matrix("A_eq", A_eq)}
        {cmd:. mata: st_matrix("b_eq", A_eq * runiform(40, 1))}
        {cmd:. quiet lppinv nonneg, aub(A_ub) bub(b_ub) aeq(A_eq) beq(b_eq)}
        {cmd:. display "step1: " e(step1) ", final: " e(final_status) ", }{...}
{cmd:solver: " e(solver) ", polish: " e(polish)}
        {cmd:. display "rho = " %9.6f e(rho) ", residual = " %9.6f e(residual)}
        {cmd:. mata: printf("||zhat|| = %9.6f, ||z|| = %9.6f\n", }{...}
{cmd:norm(st_matrix("e(zhat)")), norm(st_matrix("e(z)")))}
        {cmd:. mata: printf("violation of the first row: %9.6f\n", }{...}
{cmd:st_matrix("A_ub")[1, .] * st_matrix("e(x)") - st_matrix("b_ub")[1])}
        {cmd:. lppinv}
        {cmd:. estat ttest, samplesize(30) seed(123456789)}

{marker results}{...}
{title:Stored results}

{pstd}
{cmd:lppinv} stores the following in {cmd:e()}:

{synoptset 23 tabbed}{...}
{p2col 5 23 26 2: Scalars}{p_end}
{synopt:{cmd:e(N)}}number of observations in {cmd:e(sample)}{p_end}
{synopt:{cmd:e(r)}}number of refinement iterations performed in Step 1{p_end}
{synopt:{cmd:e(rcond)}}relative cutoff on the singular values ({bf:0}
       {hline 1} the default cutoff, {bf:-1} {hline 1} the
       tolerance){p_end}
{synopt:{cmd:e(tolerance)}}tolerance of the estimator{p_end}
{synopt:{cmd:e(cond_tolerance)}}relative cutoff of the condition numbers
       ({cmd:condtolerance()}){p_end}
{synopt:{cmd:e(alpha)}}weight {it:α} of the Step 2 objective{p_end}
{synopt:{cmd:e(rank)}}effective rank of {bf:A}{bf:Z}, i.e. the rank of
       {bf:A}ₖ (of a model split into blocks, the sum over the
       blocks){p_end}
{synopt:{cmd:e(rho)}}{it:ρ} = ‖{bf:b} − {bf:w}*‖₂, the smallest residual
       norm of the retained system {bf:A}ₖ under the bounds (missing with
       {bf:nofinal}){p_end}
{synopt:{cmd:e(residual)}}residual norm ‖{bf:b} − {bf:A}{bf:z}‖₂ on the
       original rows; it equals {it:ρ} up to solver accuracy unless singular
       values were discarded{p_end}
{synopt:{cmd:e(kappaC)}}condition number of [{bf:C}, {bf:S}, {bf:0}]{p_end}
{synopt:{cmd:e(kappaB)}}condition number of {bf:A}[{bf:C}, {bf:S},
       {bf:0}]⁺{p_end}
{synopt:{cmd:e(kappaA)}}condition number of {bf:A}{p_end}
{synopt:{cmd:e(rmsa)}}total RMSA of the constraint rows (after
       {cmd:estat corr}){p_end}
{synopt:{cmd:e(r2_partial)}}R² of the model rows {bf:M} (missing: LPPinv
       has no model rows){p_end}
{synopt:{cmd:e(nrmse)}}NRMSE of all rows of {bf:A}{p_end}
{synopt:{cmd:e(nrmse_partial)}}NRMSE of the model rows {bf:M} (missing:
       LPPinv has no model rows){p_end}
{synopt:{cmd:e(slack_sign)}}{bf:1} if the slacks of the inequality rows
       are non-negative, {bf:0} otherwise{p_end}
{synopt:{cmd:e(scale)}}{bf:1} if the columns of {bf:A}{bf:Z} are
       equilibrated, {bf:0} otherwise{p_end}
{synopt:{cmd:e(n_fixed)}}number of components of {bf:z} in the final
       working set of Step 1, i.e. fixed at a bound; it is not the number
       of binding bounds, since a free component can also end at a
       bound{p_end}
{synopt:{cmd:e(kkt_error)}}largest KKT violation of Step 1; on
       convergence, each violation is at most its own tolerance (without
       bounds, of {bf:ẑ}₀, unweighted){p_end}
{synopt:{cmd:e(bound_error)}}largest bound violation of {bf:z}{p_end}
{synopt:{cmd:e(eq_error)}}equality error ‖{bf:A}ₖ{bf:z} − {bf:w}*‖₂ of
       Step 2, whose rows are verified in their own terms (missing with
       {bf:nofinal}){p_end}

{p2col 5 23 26 2: Macros}{p_end}
{synopt:{cmd:e(cmdline)}}command as typed{p_end}
{synopt:{cmd:e(cmd)}}{cmd:lppinv}{p_end}
{synopt:{cmd:e(estat_cmd)}}program used to implement {cmd:estat}{p_end}
{synopt:{cmd:e(title)}}title of the estimation{p_end}
{synopt:{cmd:e(final)}}{bf:True} if Step 2 was requested, {bf:False}
       otherwise{p_end}
{synopt:{cmd:e(step1)}}status of Step 1: {bf:converged},
       {bf:bvls fallback} or {bf:not converged: }{it:reason}{p_end}
{synopt:{cmd:e(rho_source)}}source of {bf:w}*: {bf:pinv}, {bf:bvls} or
       {bf:skipped} (with {bf:nofinal}){p_end}
{synopt:{cmd:e(final_status)}}status of Step 2: {bf:optimal},
       {bf:optimal_inaccurate}, {bf:skipped} or
       {bf:fallback: }{it:reason}{p_end}
{synopt:{cmd:e(solver)}}solver of Step 2, e.g. {bf:OSQP}, {bf:CLARABEL} or
       {bf:none (anchor feasible)} (of a model split into blocks, the
       solvers that ran, separated by ", "), or {bf:None} with
       {cmd:nofinal}{p_end}
{synopt:{cmd:e(retry)}}reasons of the retries of Step 2, separated by
       "; ", or {bf:None}{p_end}
{synopt:{cmd:e(polish)}}whether the Step 2 solution was polished,
       i.e. passed the checks of the exact solution, every row in its own terms
       ({it:α} = 1: on its active set; with a diagonal {bf:Z}, every
       {it:α}: by the exact polish): {bf:True}, {bf:False} or
       {bf:None}{p_end}
{synopt:{cmd:e(seed)}}random seed of {cmd:estat ttest}{p_end}
{synopt:{cmd:e(distribution)}}distribution of the simulated {bf:b} in
       {cmd:estat ttest, simulate}{p_end}

{p2col 5 23 26 2: Matrices}{p_end}
{synopt:{cmd:e(zhat0)}}unbounded Step 1 estimate {bf:ẑ}₀ =
       {bf:A}ₖ⁺{bf:b}, the anchor of Step 2{p_end}
{synopt:{cmd:e(zhat)}}Step 1 estimate {bf:ẑ}{p_end}
{synopt:{cmd:e(z)}}final solution {bf:z}; equals {bf:ẑ} if Step 2 is
       skipped or falls back{p_end}
{synopt:{cmd:e(x)}}variable component {bf:x} of {bf:z} (after
       {cmd:replacevalue()}){p_end}
{synopt:{cmd:e(y)}}slacks {bf:s} of the inequality rows{p_end}
{synopt:{cmd:e(x_lb)}}lower bounds on {bf:x} (missing if
       unbounded){p_end}
{synopt:{cmd:e(x_ub)}}upper bounds on {bf:x} (missing if
       unbounded){p_end}
{synopt:{cmd:e(z_lower)}}lower sensitivity band of {bf:z}, based on
       {it:κ}({bf:A}){p_end}
{synopt:{cmd:e(z_upper)}}upper sensitivity band of {bf:z}, based on
       {it:κ}({bf:A}){p_end}
{synopt:{cmd:e(x_lower)}}lower sensitivity band of {bf:x}{p_end}
{synopt:{cmd:e(x_upper)}}upper sensitivity band of {bf:x}{p_end}
{synopt:{cmd:e(y_lower)}}lower sensitivity band of {bf:y}{p_end}
{synopt:{cmd:e(y_upper)}}upper sensitivity band of {bf:y}{p_end}

{p2col 5 23 26 2: Functions}{p_end}
{synopt:{cmd:e(sample)}}marks estimation sample{p_end}
{p2colreset}{...}

{pstd}
Hidden results, listed by {cmd:ereturn list, all}, hold the internal state:
{cmd:e(iteration_limit)}, {cmd:e(r_max)}, {cmd:e(tol_v)},
{cmd:e(rmsa_failures)} and {cmd:e(nrmse_ttest_failures)}; the matrices
{cmd:e(A)}, {cmd:e(rhs)}, {cmd:e(Z)}, {cmd:e(C_idx)}, {cmd:e(sv_discarded)},
{cmd:e(rmsa_i)}, {cmd:e(rmsa_d*)} and {cmd:e(nrmse_ttest)}; the fitted
model {cmd:e(clsp)}, from which {cmd:estat} reproduces the fit.

{pstd}
In addition, the following is stored in {cmd:r()}:

{synoptset 23 tabbed}{...}
{p2col 5 23 26 2: Macros}{p_end}
{synopt:{cmd:r(inverse)}}type of the generalized inverse
       ({bf:Moore-Penrose} or {bf:Bott-Duffin}){p_end}
{synopt:{cmd:r(x_bounds)}}bounds on {bf:x} as displayed in the
       summary{p_end}

{p2col 5 23 26 2: Matrices}{p_end}
{synopt:{cmd:r(rmsa_i)}}summary statistics (min, max, mean, sd) of the
       RMSAᵢ after deleting each constraint row{p_end}
{synopt:{cmd:r(rmsa_dkappaC)}}summary statistics of the changes of
       {cmd:e(kappaC)} after deleting each constraint row{p_end}
{synopt:{cmd:r(rmsa_dkappaB)}}summary statistics of the changes of
       {cmd:e(kappaB)} after deleting each constraint row{p_end}
{synopt:{cmd:r(rmsa_dkappaA)}}summary statistics of the changes of
       {cmd:e(kappaA)} after deleting each constraint row{p_end}
{synopt:{cmd:r(rmsa_dnrmse)}}summary statistics of the changes of
       {cmd:e(nrmse)} after deleting each constraint row{p_end}
{synopt:{cmd:r(rmsa_dzhat)}}summary statistics of the changes of
       {cmd:e(zhat)} (L2 norm) after deleting each constraint row{p_end}
{synopt:{cmd:r(rmsa_dz)}}summary statistics of the changes of {cmd:e(z)}
       (L2 norm) after deleting each constraint row{p_end}
{synopt:{cmd:r(rmsa_dx)}}summary statistics of the changes of {cmd:e(x)}
       (L2 norm) after deleting each constraint row{p_end}
{synopt:{cmd:r(z_lower)}}summary statistics of the lower sensitivity band
       of {bf:z}{p_end}
{synopt:{cmd:r(z_upper)}}summary statistics of the upper sensitivity band
       of {bf:z}{p_end}
{synopt:{cmd:r(x_lower)}}summary statistics of the lower sensitivity band
       of {bf:x}{p_end}
{synopt:{cmd:r(x_upper)}}summary statistics of the upper sensitivity band
       of {bf:x}{p_end}
{synopt:{cmd:r(y_lower)}}summary statistics of the lower sensitivity band
       of {bf:y}{p_end}
{synopt:{cmd:r(y_upper)}}summary statistics of the upper sensitivity band
       of {bf:y}{p_end}
{p2colreset}{...}

{pstd}
The results in {cmd:r()} are updated when the command is replayed and are
replaced by any later r-class command, including {cmd:estat corr} and
{cmd:estat ttest}.

{marker warnings}{...}
{title:Warnings and troubleshooting}

{pstd}
{cmd:lppinv} displays the warnings of {bf:pylppinv} and {bf:pyclsp} (Python
{it:RuntimeWarning}s) as notes ({cmd:note: ...}) and their input errors as
error messages. The estimates are still returned after a note. The outcome
is recorded in {cmd:e(step1)} (Step 1: {it:converged}, {it:bvls fallback}
or {it:not converged: <reason>}) and {cmd:e(final_status)} (Step 2:
{it:optimal}, {it:optimal_inaccurate}, {it:fallback: <reason>} or
{it:skipped}), together with the achieved errors {cmd:e(kkt_error)},
{cmd:e(bound_error)} and {cmd:e(eq_error)}.

{pstd}
A fit is usable as intended if {cmd:e(step1)} is {it:converged} or
{it:bvls fallback} and {cmd:e(final_status)} does not start with
{it:fallback}.

{pstd}
{cmd:lppinv} issues no notes of its own: they come from {bf:pyclsp},
i.e. from

{phang2}{c -} a bounded first step that did not converge
({cmd:e(step1)} is then {it:bvls fallback} or
{it:not converged: <reason>}),{p_end}
{phang2}{c -} a second step that fell back to {cmd:e(zhat)}
({cmd:e(final_status)} is {it:fallback: <reason>}) or{p_end}
{phang2}{c -} rows of a connected block of {bf:A} that differ in scale by
more than 10¹² (the supported range of {bf:pyclsp} 5.1.0): the small rows
are met only to the rounding of the large ones, also when
{cmd:e(final_status)} is {it:optimal} (check them,
e.g. {bf:A}ₑ{bf:x} − {bf:b}ₑ, or measure the large and the small quantities
in units closer to each other).{p_end}

{pstd}
See
{help clsp##warnings:Warnings and troubleshooting} in {helpb clsp} for their
meaning and remedies, e.g. {cmd:scale} for columns of very different
magnitude, another {cmd:solver()}, a larger {cmd:iterationlimit()} or a
larger {cmd:rcond()}.

{marker limitations}{...}
{title:Limitations}

{phang}{c -} {bf:The objective is not optimized.} An LP solver optimizes the
objective {bf:c} over the feasible set; LPPinv has no objective. For
feasible constraints, it returns the minimum-norm feasible point
({it:α} = 1) or the feasible point closest to the unbounded estimate
{cmd:e(zhat0)} in the L1/L2 sense ({it:α} < 1), not an optimal vertex of a
linear program. For the optimum of a linear program, use an LP
solver.{p_end}
{phang}{c -} {bf:Soft constraint rows.} The inequality and equality rows are
least-squares rows: for infeasible constraints, they are traded off against
each other and are in general not met exactly, although an individual row
may still be met exactly. A hard-constraint mode is not implemented. Only
the bounds on {bf:x} and the signs of the slacks are enforced exactly. A
large row weight approximates a hard row at the cost of a larger
{it:κ}({bf:A}).{p_end}
{phang}{c -} {bf:The norm includes the slacks.} The minimum-norm selection
of Step 2 ({it:α} = 1) minimizes ‖{bf:x}‖₂² + ‖{bf:s}‖₂², not ‖{bf:x}‖₂²
alone, so that the result depends on how the inequality rows are scaled
(with {cmd:scale}, the selection is made in the scaled variables).{p_end}
{phang}{c -} {bf:Numerical range.} All steps use {bf:A}ₖ, so that a
singular value below the cutoff {cmd:rcond()} is treated as an exact zero,
and {it:ρ} is the smallest residual only within the numerical range of
{bf:A}. A feasible but ill-conditioned system can thus be returned with
{it:ρ} > 0.{p_end}
{phang}{c -} {bf:Accuracy of Step 2.} The second step is verified to the
tolerance √{cmd:tolerance()}, every row in its own terms and every variable
in its own size (feasibility, not optimality); values near an active bound
may differ from the exact minimizer of Step 2 by a small multiple of the
solver tolerance. A polished solution ({cmd:e(polish)} = {it:True}; with a
diagonal {bf:Z}, such as the default {bf:Z} = {bf:I}, for every {it:α}) is
exact up to rounding within the supported range of row scales (see
{help clsp##limitations:Limitations} in {helpb clsp}).{p_end}
{phang}{c -} {bf:No model rows.} LPPinv has no model rows, so that
{cmd:r()} > 1, the partial NRMSE and R² and {cmd:estat ttest, partial} have
no effect or are not informative.{p_end}
{phang}{c -} {bf:Dense linear algebra.} All matrices are dense, and every
solve computes a singular value decomposition of the canonical matrix and
passes it to CVXPY, so that time and memory grow quickly with the number of
variables (see {help clsp##limitations:Limitations} in {helpb clsp} for
indicative timings).{p_end}

{marker whatsnew}{...}
{title:What's new in version 2.1.0}

{pstd}
Version 2.1.0 follows the CLSP 5.1 methodology of {bf:pylppinv} 5.1.0 and
{bf:pyclsp} 5.1.0, which it requires:

{p 8 10 2}
- componentwise tolerances: every row and variable is judged in its own
terms, so that small variables next to large ones are no longer set to their
bounds, and Step 2 checks every row of its result;{p_end}
{p 8 10 2}
- blocks of the canonical matrix with no variable in common are solved apart
when their scales differ by more than 10⁶, and a new note reports a connected
block whose rows differ in scale by more than 10¹², the supported
range;{p_end}
{p 8 10 2}
- with a diagonal {bf:Z}, the Step 2 solution is polished to the exact
minimizer for every {it:α} ({cmd:e(polish)} is now also {bf:True} for
{it:α} < 1); a failed CLARABEL solve is retried with a smaller
regularization, and a failed solve of a named SCS with scaled bounds;{p_end}
{p 8 10 2}
- the refits of {cmd:estat corr} and {cmd:estat ttest, simulate} reuse
{bf:condtolerance()}, {bf:solver()} and {bf:cvxopt()} of the fit;{p_end}
{p 8 10 2}
- {it:ρ}, {cmd:e(residual)}, {cmd:e(eq_error)}, the NRMSE and the sensitivity
bands are computed without overflow or underflow;{p_end}
{p 8 10 2}
- new stored result {cmd:e(cond_tolerance)}; {cmd:e(retry)} lists the reasons
of all retries, separated by "; ";{p_end}
{p 8 10 2}
- the example of Step 2 and {it:α} says that the Lasso table ({it:α} = 0) is
one of many tables with the same, smallest L1 distance to {cmd:e(zhat0)}
(also attained by the tables of {it:α} = 0.5 and 1), and that the solver
returns one of them;{p_end}
{p 8 10 2}
- {cmd:lowerbound()}, {cmd:upperbound()} and {cmd:replacevalue()} keep the
numbers as typed,
at full double precision; read as a {it:numlist}, they were rounded to 13
significant digits (a fixed bound of 1866501084.0716588 became
1866501084.072, and another unknown of the same fit moved by 10⁻³);
ranges such as {bf:0/5} are expanded as before;{p_end}
{p 8 10 2}
- a bound too large for a double (e.g. {bf:1e400}), which {bf:pylppinv} 5.1.0
rejects as a Python integer, is read by Stata as a missing value, i.e. an
unbounded side; the help says so.{p_end}

{title:What's new in version 2.0.0}

{pstd}
Version 2.0.0 follows the CLSP 5.0 methodology of {bf:pylppinv} 5.0.0 and
{bf:pyclsp} 5.0.0, which it requires:

{p 8 10 2}
- the bounds on {bf:x} (including the default non-negativity of {bf:nonneg})
and non-negative slacks of the inequality rows are enforced exactly in both
steps (bounded-variable least squares in Step 1) instead of being repaired
afterwards; {bf:replacevalue()} is a safeguard, and the new
{bf:keepestimates} disables it;{p_end}
{p 8 10 2}
- a single value of {bf:lowerbound()} or {bf:upperbound()} applies to all
variables also when the other bound is given per variable (it bounded only the
first variable);{p_end}
{p 8 10 2}
- rows of {bf:bub()} with a missing value ({bf:+∞}) are dropped;{p_end}
{p 8 10 2}
- new options {bf:noslacksign}, {bf:scale} and {bf:solver()};
{bf:alpha()} takes a single value (the selection of {it:α} by NRMSE was
removed);{p_end}
{p 8 10 2}
- new stored results: {cmd:e(rank)}, {cmd:e(rho)}, {cmd:e(residual)},
{cmd:e(zhat0)}, {cmd:e(x_lb)}, {cmd:e(x_ub)}, the statuses of both steps and
the achieved errors;{p_end}
{p 8 10 2}
- the fitted model is stored in {cmd:e()}, so that {cmd:estat} reproduces it
exactly;{p_end}
{p 8 10 2}
- {bf:if}, {bf:in} and {cmd:by} were not applied to the data passed to
{bf:pylppinv} (the whole dataset was used), and {bf:bub()} given as a variable
produced a Python error; both are fixed;{p_end}
{p 8 10 2}
- an unknown option produces an error instead of being ignored, an invalid
{bf:cvxopt()} a Stata error instead of a Python traceback, and
{cmd:estat ttest} without a finite NRMSE sample (e.g. {bf:sd(b)} = 0) only the
note of {bf:pyclsp} instead of the error "no observations".{p_end}

{title:Author}

{pstd}
{bf:Ilya Bolotov}
{break}Prague University of Economics and Business
{break}Prague, Czech Republic
{break}{browse "mailto:ilya.bolotov@vse.cz":ilya.bolotov@vse.cz}

{pstd}
    Thanks for citing this software and my works on the topic:

{p 8 8 2}
Bolotov, I. (2026). LPPINV: Stata module providing Linear Programming via
    Regularized Least Squares (LPPinv) is a modular two-step estimator for
    solving underdetermined, ill-posed, or structurally constrained linear and
    quadratic programming problems using least-squares and convex
    optimization. Available from
    {browse "https://ideas.repec.org/c/boc/bocode/s459045.html"}.

{p 8 8 2}
    Bolotov, I. (2025). CLSP: Linear Algebra Foundations of a Modular Two-Step
    Convex Optimization-Based Estimator for Ill-Posed Problems. Mathematics,
    13(21), 3476. Available from
    {browse "https://doi.org/10.3390/math13213476"}.
