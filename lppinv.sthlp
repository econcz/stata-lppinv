{smcl}
{* *! version 2.0.0  27nov2026}{...}
{viewerjumpto "Syntax" "lppinv##syntax"}{...}
{viewerjumpto "Description" "lppinv##description"}{...}
{viewerjumpto "Postestimation" "lppinv##postestimation"}{...}
{viewerjumpto "Remarks" "lppinv##remarks"}{...}
{viewerjumpto "Examples" "lppinv##examples"}{...}
{viewerjumpto "Stored results" "lppinv##results"}{...}
{viewerjumpto "Warnings and troubleshooting" "lppinv##warnings"}{...}
{viewerjumpto "Limitations" "lppinv##limitations"}{...}
{viewerjumpto "What's new" "lppinv##whatsnew"}{...}

{title:Title}
{phang}
{cmd:lppinv} {hline 2} Linear Programming via Regularized Least Squares (LPPinv), a two-step estimator for
underdetermined, ill-posed or infeasible systems of linear inequality, equality and
bound constraints using least squares and convex optimization

{title:Requirements}

{phang}
Because Stata does not provide native convex optimization tools, estimation is
performed using the Python 3 module {bf:pylppinv} (version {bf:5.0.0} or
later, with {bf:pyclsp} 5.0.0 or later), which must be installed and available
to Stata's Python integration. Installation can be performed from the system
shell:

{phang}
{cmd:. shell pip {space 1} install {space 18}pylppinv}{p_end}
{phang}
{cmd:. shell conda install -c ilyabolotov -y pylppinv}{p_end}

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
{synopt :{it:string}}One of: {bf:nonneg} - enforce nonnegativity constraints
        (a lower bound of {bf:0} on every variable without a lower bound), the
        standard setting in real-world linear and quadratic programming
        problems, or {bf:free} - enforce no default constraints.{p_end}

{syntab:Right-hand side}
{synopt :{opth bub:(strings:string)}}Right-hand side vector for inequality
        constraints, {help varname:{it:varname}} or
        {it:name of an existing matrix}. A missing value ({bf:+∞}) imposes no
        restriction, and its row is dropped. Please note that at least one of
        {bf:bub({help strings:{it:string}})} or
        {bf:beq({help strings:{it:string}})} must be provided, matched by
        a corresponding {bf:aub({help strings:{it:string}})} or
        {bf:aeq({help strings:{it:string}})}.{p_end}
{synopt :{opth beq:(strings:string)}}Right-hand side vector for equality
        constraints, {help varname:{it:varname}} or
        {it:name of an existing matrix}. Please note that at least one of
        {bf:bub({help strings:{it:string}})} or
        {bf:beq({help strings:{it:string}})} must be provided, matched by
        a corresponding {bf:aub({help strings:{it:string}})} or
        {bf:aeq({help strings:{it:string}})}.{p_end}

{syntab:Left-hand side}
{synopt :{opth aub:(strings:string)}}Matrix for inequality constraints
        {bf:aub({help strings:{it:string}})} ⋅ {bf:x} ≤
        {bf:bub({help strings:{it:string}})}, {help varlist:{it:varlist}}
        or {it:name of an existing matrix}. Please note that at least one of
        {bf:aub({help strings:{it:string}})} or
        {bf:aeq({help strings:{it:string}})} must be provided, matched by
        a corresponding {bf:bub({help strings:{it:string}})} or
        {bf:beq({help strings:{it:string}})}.{p_end}
{synopt :{opth aeq:(strings:string)}}Matrix for equality constraints
        {bf:aeq({help strings:{it:string}})} ⋅ {bf:x} =
        {bf:beq({help strings:{it:string}})}, {help varlist:{it:varlist}}
        or {it:name of an existing matrix}. Please note that at least one of
        {bf:aub({help strings:{it:string}})} or
        {bf:aeq({help strings:{it:string}})} must be provided, matched by
        a corresponding {bf:bub({help strings:{it:string}})} or
        {bf:beq({help strings:{it:string}})}.{p_end}

{syntab:Prior information}
{synopt :{opth lower:bound(numlist)}}Lower bounds on the variables. If a single
        value is given, it is applied to all variables; otherwise, one value
        per variable is expected. A missing value ({bf:.} or {bf:.a-z})
        denotes an unbounded side ({bf:-∞}, or {bf:0} under {bf:nonneg}). The
        bounds are enforced exactly in both steps. Under {bf:nonneg}, negative
        values in {bf:lowerbound({help numlist:{it:numlist}})} will produce an
        error.{p_end}
{synopt :{opth upper:bound(numlist)}}Upper bounds on the variables, specified
        as in {bf:lowerbound()} (a missing value denotes {bf:∞}). Under
        {bf:nonneg}, negative values in
        {bf:upperbound({help numlist:{it:numlist}})} will produce an
        error.{p_end}
{synopt :{opth replace:value(numlist)}}Final replacement value (real or missing
        {bf:.} or {bf:.a-z}) for any variable in the solution that violates
        its bounds by more than {bf:tolerance({help real:{it:real}})} (a
        safeguard; the bounds are enforced exactly by CLSP) (default {bf:.}).
        Mutually exclusive with {bf:keepestimates}.{p_end}
{synopt :{opt keep:estimates}}Do not replace any variable in {cmd:e(x)}.{p_end}
{synopt :{opt noslacks:ign}}Do not require the slacks of the inequality rows to
        be non-negative. By default, they are, so that
        {bf:aub()}⋅{bf:x} ≤ {bf:bub()} is free on its feasible side and a
        least-squares row on its infeasible side; with {bf:noslacksign}, the
        inequality rows impose no sign restriction.{p_end}
{synopt :{opt scale}}Equilibrate the columns of {bf:A}{bf:Z} (unit L2 norms)
        and solve both steps in the scaled variables.{p_end}

{syntab:Estimation (first step)}
{synopt :{opth r:(#)}}Number of refinement iterations for the
        pseudoinverse-based estimator {bf:ẑ} (default {bf:1}; no effect
        without rows of {bf:M}).{p_end}
{synopt :{opth z:(name)}}A diagonal (0/1) projector on [{bf:x}; {bf:s}] for the
        Bott-Duffin pseudoinversion. By default, the identity matrix is used,
        reducing the Bott-Duffin inverse to the Moore-Penrose case.{p_end}
{synopt :{opth rcond:(real)}}Relative cutoff on the singular values of
        {bf:A}{bf:Z}: the singular values {it:σ} ≤ {cmd:rcond()}·{it:σ}ₘₐₓ are set to zero in
        {bf:A}ₖ, which is used in Step 1, for the right-hand side {bf:w}* of
        Step 2, and in Step 2. If {bf:0}, the default cutoff
        √(max(rows, columns)·{it:ε}) is applied; if {bf:-1}, the cutoff equals
        {bf:tolerance({help real:{it:real}})}; a number in (0, 1)
        is the cutoff itself (default {bf:0}).{p_end}
{synopt :{opth tol:erance(real)}}Tolerance of the estimator: the bounded least
        squares of Step 1, the verification of Step 2, and the bound check of
        {bf:replacevalue()}. If {bf:-1}, the {it:square root of machine
        epsilon} is applied; otherwise, a number in (0, 1) (default
        {bf:-1}).{p_end}
{synopt :{opth iter:ationlimit(#)}}Maximum number of active-set passes in the
        bounded Step 1. If {bf:0}, the default of {bf:50} is applied (default
        {bf:0}).{p_end}

{syntab:Estimation (second step)}
{synopt :{opt nofinal}}Suppress the second step, a convex programming problem
        solved to refine {bf:ẑ}. The resulting solution {bf:z}* minimizes
        a weighted L1/L2 norm around the unbounded estimate {bf:ẑ}₀ =
        {bf:A}ₖ⁺{bf:b} subject to {bf:A}ₖ{bf:z} = {bf:w}* =
        {bf:A}ₖ{bf:ẑ}, the bounds, and the slack signs. The solution is
        verified; if the verification fails, {bf:z} = {bf:ẑ} is returned
        with a note.{p_end}
{synopt :{opth alpha:(real)}}Regularization parameter (weight) in the final
        convex program, a single value in [0, 1]: {it:α} = 0 -
        Lasso (L1 norm), {it:α} = 1 - Ridge, i.e. Tikhonov regularization (L2
        norm), or 0 < {it:α} < 1 - Elastic Net (default {bf:1}). For
        {it:α} = 1, the result is the minimum-norm point ({bf:x},
        {bf:s}) among the bounded least-squares solutions.{p_end}
{synopt :{opth solv:er(string)}}Name of the CVXPY solver for Step 2, e.g.
        {bf:clarabel}, {bf:osqp}, or {bf:scs} (default: OSQP for {it:α} =
        {bf:1}, CLARABEL otherwise; a failed OSQP solve is retried with
        CLARABEL).{p_end}
{synopt :{opth cvx:opt(string asis)}}Python keyword arguments passed to the
        CVXPY solver in {bf:pylppinv}.{p_end}

{syntab:Other}
{synopt :{opt miss:ingokay}}Treat Stata missing values {bf:.} and {bf:.a-z} as
        observations and forward them to {bf:pylppinv} as {cmd:numpy.nan}. For
        example, when at least two of {bf:bub({help strings:{it:string}})},
        {bf:beq({help strings:{it:string}})},
        {bf:aub({help strings:{it:string}})}, and
        {bf:aeq({help strings:{it:string}})} are sourced from the dataset
        and do not share the same number of rows.{p_end}
{synopt :{opth condtol:erance(real)}}Singular-value cutoff for the custom
        condition number function. If set to a {bf:missing value}, the
        implementation uses an internal relative cutoff of {bf:1e-14}.{p_end}

{synoptline}
{p2colreset}{...}
{p 4 6 2}
{help varname} and {help varlist} in {bf:bub({help strings:{it:string}})},
{bf:beq({help strings:{it:string}})},
{bf:aub({help strings:{it:string}})}, and
{bf:aeq({help strings:{it:string}})} may not contain time-series operators
or factor variables and are filtered by {ifin} with missing values being
excluded by default; see {help tsvarlist} and {help fvvarlist}.{p_end}
{p 4 6 2}
{opt by}, {opt collect}, {opt fp}, {opt rolling}, {opt statsby}, and {cmd:xi}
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
{cmd:lppinv} implements
{bf:Linear Programming via Regularized Least Squares (LPPinv)}, an application
of
the Convex Least Squares Programming (CLSP) estimator (Bolotov 2025) to systems
of linear inequality,
equality and bound constraints. LPPinv is intended for underdetermined, ill-posed and infeasible
systems: if the constraints are feasible (within the numerical rank of {bf:A}), it returns a feasible point (for {it:α} = 1, the one of
minimum norm); if they are not, it returns the least-squares compromise between the constraint rows.
An objective function is not optimized (see {help lppinv##limitations:Limitations}). The estimation
follows the CLSP 5.0 methodology and is performed by the Python modules
{bf:pylppinv} and {bf:pyclsp};
{helpb lppinvl2} is a pure Mata implementation of the special case {it:α} = 1.

{pstd}
{bf:Canonical form.} A problem is written as one linear system

{p 8 8 2}
{bf:A}{bf:z} = {bf:b},{space 4}{bf:A} = [{bf:C}, {bf:S}, {bf:0} \ {bf:M},
{bf:0}, {bf:Q}],{space 4}{bf:z} = ({bf:x}ᵀ, {bf:y}ᵀ, {bf:y}ᵣᵀ)ᵀ,{p_end}

{pstd}
where {bf:x} ∈ ℝⁿ are the unknowns of interest; {bf:C} ({it:k} × {it:n}) are the
constraint rows, such as known totals or linear restrictions on {bf:x}; {bf:S}
({it:k} × {it:s}) holds
the coefficients of the slack variables {bf:y} of the constraint rows ({it:S}ᵢᵢ
= +1 for a "≤" row and
{it:S}ᵢᵢ = −1 for a "≥" row); {bf:M} ({it:l} × {it:n}) are the model rows, such
as a regression design
matrix or the selection of known cells; and {bf:Q} ({it:l} × {it:l}) holds the coefficients of the
residual slacks {bf:y}ᵣ of the model rows (it has no columns unless {cmd:r()} > 1). The right-hand
side {bf:b} stacks the right-hand sides of the constraint rows and of the model rows. All rows of
{bf:A}, the constraint rows included, are fitted in the least-squares sense: in
an inconsistent system,
the fit of the constraint rows is traded off against that of the model rows. Only the bounds on
{bf:x} and the signs of the slacks are enforced exactly.

{pstd}
{bf:Canonical form of LPPinv.} The constraints are written as

{p 8 8 2}
[{bf:A}ᵤ, {bf:I} \ {bf:A}ₑ, {bf:0}]·({bf:x}ᵀ, {bf:s}ᵀ)ᵀ = ({bf:b}ᵤᵀ,
{bf:b}ₑᵀ)ᵀ,{space 3}{bf:s} ≥ 0,{p_end}

{pstd}
where {bf:A}ᵤ{bf:x} ≤ {bf:b}ᵤ are the inequality rows ({cmd:aub()}, {cmd:bub()}),
{bf:A}ₑ{bf:x} = {bf:b}ₑ the equality rows ({cmd:aeq()}, {cmd:beq()}), and {bf:s} the slacks of the
inequality rows (non-negative unless {cmd:noslacksign} is specified). These are the constraint rows
{bf:C} and {bf:S} of CLSP; there are no model rows. The rows are fitted in the least-squares sense,
i.e. exactly if the constraints are feasible; for {it:α} = 1, the result is the
point ({bf:x}, {bf:s})
of minimum norm among the bounded least-squares solutions.

{pstd}
{bf:Step 1: pseudoinverse estimate.} Let {bf:A}ₖ = {bf:U}ₖ{bf:Σ}ₖ{bf:V}ₖᵀ denote {bf:A}{bf:Z} with
the singular values {it:σ} ≤ {it:c}·{it:σ}ₘₐₓ set to zero, where {bf:Z} is a symmetric idempotent
matrix (a projector; by default, {bf:Z} = {bf:I}) and {it:c} is the relative cutoff of {cmd:rcond()}
(by default, √(max(rows, columns)·{it:ε}) with the machine epsilon {it:ε}). The
unbounded estimate is

{p 8 8 2}
{bf:ẑ}₀ = {bf:A}ₖ⁺{bf:b},{p_end}

{pstd}
i.e. the minimum-norm least-squares solution of {bf:A}ₖ{bf:z} = {bf:b}, which is the Moore-Penrose
solution of {bf:A}{bf:z} = {bf:b} when {bf:Z} = {bf:I} and no singular value is discarded. For
{bf:Z} ≠ {bf:I}, it equals the Bott-Duffin solution ({bf:Z}{bf:A}ᵀ{bf:A}{bf:Z})⁺{bf:Z}{bf:A}ᵀ{bf:b}
(with the cutoff squared on its eigenvalues), which restricts the estimate to the range of {bf:Z}, but it is computed
without squaring the condition number of {bf:A}{bf:Z}. The cutoff applies to all steps, and a
discarded singular value is treated as an exact zero; the effective rank is stored in {cmd:e(rank)}.
With bounds on {bf:x} or signed slacks, Step 1 solves the bounded least-squares problem

{p 8 8 2}
{bf:ẑ} ∈ argmin ‖{bf:b} − {bf:A}ₖ{bf:z}‖₂{space 3}subject to{space 3}{bf:l} ≤ {bf:z} ≤ {bf:u}{p_end}

{pstd}
by bounded-variable least squares (the Lawson-Hanson active-set method in the bounded form of Stark
and Parker), whose iterates are always feasible, and verifies the result by the Karush-Kuhn-Tucker
(KKT) conditions (if the active-set method does not converge, the same problem
is solved by {cmd:scipy.optimize.lsq_linear} and verified in the same way). The
estimate {bf:ẑ} satisfies the bounds exactly; without bounds,
{bf:ẑ} = {bf:ẑ}₀. If {cmd:r()} > 1, Step 1 is repeated with {bf:Q} = diag(−sign({bf:e})), where
{bf:e} are the residuals of the model rows, until the NRMSE changes by less
than {cmd:tolerance()}; the misfit of the model rows is thus moved into {bf:y}ᵣ, and the constraint
rows can be met exactly at the cost of a Ridge-type compromise in {bf:x}.

{pstd}
{bf:Step 2: convex correction.} The fitted vector {bf:w}* = {bf:A}ₖ{bf:ẑ} is unique, and
{it:ρ} = ‖{bf:b} − {bf:w}*‖₂ ({cmd:e(rho)}) is the smallest residual norm within
the numerical range of
{bf:A} under the bounds. Unless {cmd:nofinal} is specified, Step 2 selects among all solutions that
attain this fit:

{p 8 8 2}
{bf:z}* = argmin (1 − {it:α})‖{bf:z} − {bf:ẑ}₀‖₁ + {it:α}‖{bf:z} −
{bf:ẑ}₀‖₂²{space 3}subject to{space 3}{bf:A}ₖ{bf:z} = {bf:w}*, {bf:l} ≤ {bf:z} ≤
{bf:u},{p_end}

{pstd}
where {it:α} ∈ [0, 1] ({cmd:alpha()}) weighs the L1 (Lasso, {it:α} = 0) and the squared L2 (Ridge,
{it:α} = 1) distances to the unbounded estimate {bf:ẑ}₀ (Elastic Net, 0 < {it:α} < 1). The residual
‖{bf:b} − {bf:A}ₖ{bf:z}*‖₂ = {it:ρ} is the same for every {it:α}, which only selects among equally
well-fitting solutions. For {it:α} > 0, {bf:z}* is unique; for {it:α} = 1 (the default) and
{bf:Z} = {bf:I}, it is the minimum-norm (bounded) least-squares solution. Without active bounds or
signed slacks and with a diagonal {bf:Z}, {bf:ẑ} already solves the program, so that
{bf:z}* = {bf:ẑ} for every {it:α}. The program is solved by CVXPY (by default, OSQP for {it:α} = 1
and CLARABEL otherwise), its solution is verified (bounds, the equality rows, and an objective not
larger than that of {bf:ẑ}), and a solution for {it:α} = 1 is polished on its active set; if the
verification fails, {bf:z}* = {bf:ẑ} is returned with a note.

{pstd}
{bf:Numerical stability.} The condition numbers {it:κ}(·) = {it:σ}ₘₐₓ/{it:σ}ₘᵢₙ
are computed over the
singular values {it:σ} > {cmd:condtolerance()}·{it:σ}ₘₐₓ, which keeps the
results reproducible across
platforms: {cmd:e(kappaC)} = {it:κ}([{bf:C}, {bf:S}, {bf:0}]) of the constraint rows of {bf:A},
{cmd:e(kappaB)} = {it:κ}({bf:B}) with {bf:B} = {bf:A}[{bf:C}, {bf:S}, {bf:0}]⁺, and
{cmd:e(kappaA)} = {it:κ}({bf:A}). The angular alignment of the {it:k} constraint rows {bf:c}ᵢ is
measured by the root mean square alignment

{p 8 8 2}
RMSA = √(2/({it:k}({it:k} − 1))·∑ cos²({bf:c}ᵢ, {bf:c}ⱼ)),{space 3}RMSAᵢ =
√(1/({it:k} − 1)·∑ cos²({bf:c}ᵢ, {bf:c}ⱼ)),{p_end}

{pstd}
where the first sum runs over all pairs {it:i} < {it:j} and the second over all
{it:j} ≠ {it:i}. RMSA
lies in [0, 1]: values close to 1 indicate near-collinear rows and potential ill-conditioning,
values close to 0 near-orthogonal rows. {cmd:estat corr} deletes each constraint row in turn, refits
the model, and reports the RMSAᵢ together with the changes of the condition
numbers, of the NRMSE and
of the norms of {bf:ẑ}, {bf:z} and {bf:x} (a correlogram of the constraint rows).

{pstd}
{bf:Goodness of fit.} The statistics remain defined for underdetermined
problems. The normalized root
mean square error is NRMSE = ‖{bf:b} − {bf:A}{bf:z}‖₂ / (√{it:N}·sd({bf:b})), where {it:N} is the
number of rows of {bf:A} and sd(·) is the population standard deviation; the partial NRMSE and the
partial R² use the residuals of the model rows only (R² = 1 − ‖{bf:e}‖₂²/TSS, where TSS is the total
sum of squares of their right-hand side).
{cmd:estat ttest} tests H₀: the mean of a sample of NRMSE values equals the
observed NRMSE, where the
sample is obtained by resampling the fitted residuals with replacement (bootstrap, the default; the
null mean is then close to the observed NRMSE by construction, so that the test
checks the resampling
variability rather than the fit) or by re-estimating the model with a right-hand side of pure noise
({cmd:simulate}; Monte Carlo). The p-values are descriptive: the denominator of {it:t} is the
Monte Carlo standard error of the sample mean, which shrinks with {bf:samplesize()}, so that a
larger sample makes any nonzero difference significant. The sensitivity bands {bf:z} ∓ |{bf:z}|·{it:κ}({bf:A})·‖{bf:b} −
{bf:A}{bf:z}‖₂/‖{bf:b}‖₂ (and the corresponding parts for {bf:x} and {bf:y}) are a heuristic,
condition-weighted measure of sensitivity derived from the perturbation bound of
the condition number;
they imply no statistical coverage.

{marker postestimation}{...}
{title:Postestimation}

{pstd}
For total RMSA and sensitivity of [{bf:C}, {bf:S}] to dropping one row:
{break}
{cmdab:. lppinv estat corr}
[{cmd:,} {it:options}]

{synoptset 35 tabbed}{...}
{synopthdr}
{synoptline}

{synopt :{opt reset:}}Force recomputation of all diagnostic values instead of
        replaying previously stored results.{p_end}
{synopt :{opth thresh:old(real)}}If positive, limits the output to constraints
        with {bf:e(rmsa_i)} ≥ {bf:threshold({help real:{it:real}})}.{p_end}
{synopt :{opt bar}}Display a vertical bar chart for {bf:e(rmsa_i)} or for the
        stored result named in {bf:matrix({help strings:{it:string}})}. If the
        stored result is a matrix, a panel of bar charts is produced, with the
        number of columns controlled by {bf:ncols({help #:{it:#}})}. Mutually
        exclusive with {bf:hbar}.{p_end}
{synopt :{opt hbar}}Display a horizontal bar chart for {bf:e(rmsa_i)} or for
        the stored result named in {bf:matrix({help strings:{it:string}})}. If
        the stored result is a matrix, a panel of horizontal bar charts is
        produced, with the number of columns controlled by
        {bf:ncols({help #:{it:#}})}. Mutually exclusive with {bf:bar}.{p_end}
{synopt :{opth mat:rix(string)}}Stored result in e() to graph
        (default {bf:rmsa_i}). Requires {bf:bar} or {bf:hbar}.{p_end}
{synopt :{opth ncol:s(#)}}Number of columns in the graph panel when plotting
        a matrix (default {bf:1}). Requires {bf:bar} or {bf:hbar}.{p_end}

{synoptline}
{p2colreset}{...}

{pstd}
For the bootstrap or Monte Carlo t-test for the mean of the NRMSE:
{break}
{cmdab:. lppinv estat ttest}
[{cmd:,} {it:options}]

{synoptset 35 tabbed}{...}
{synopthdr}
{synoptline}

{synopt :{opt reset:}}Force a new generation of the t-test sample instead of
        replaying previously stored results.{p_end}
{synopt :{opth sample:size(#)}}Size of the sample of NRMSE values under
        H₀ (default {bf:50}).{p_end}
{synopt :{opth seed:(#)}}Optional random seed to override the default
        (default {bf:123456789}).{p_end}
{synopt :{opth dist:ribution(string)}}Distribution for generating synthetic
        {bf:b} vectors. One of: {bf:normal}, {bf:uniform}, or {bf:laplace}
        (default {bf:normal}). Requires {bf:simulate}.{p_end}
{synopt :{opt part:ial}}Run the t-test on the partial NRMSE: during
        simulation, the entries in {bf:C} are preserved and the entries in
        {bf:M} are simulated.{p_end}
{synopt :{opt sim:ulate}}Perform a parametric Monte Carlo simulation by
        generating synthetic right-hand side vectors {bf:b}. Otherwise, execute
        a nonparametric bootstrap procedure on residuals without
        re-estimation.{p_end}
{synopt:{opth l:evel(#)}}Set confidence level (default {bf:95}){p_end}

{synoptline}
{p2colreset}{...}

{marker remarks}{...}
{title:Remarks}

{pstd}
{cmd:lppinv} requires an executable of a Python 3 installation
(Python 3.11 or higher) set with the help of {cmd:python set exec} command!
{break}For Python users, there is a standalone Python implementation
{browse "https://pypi.org/project/pylppinv/"} with the same functionality.
{break}Likewise, for R users, there is an R equivalent
{browse "https://cran.r-project.org/web/packages/rlppinv/"}.
{break}For a pure Stata alternative, which solves the second step at
{it:α} = 1 without a convex-programming solver, consult {helpb lppinvl2}.

{pstd}
For detailed information on {cmd:python set exec}, consult {helpb python}.

{pstd}
To ensure cross-platform reproducibility, all CLSP implementations use a
{bf:modified condition number function} based on singular values, with a
relative cutoff equal to {bf:condtolerance * the largest singular value}.

{pstd}
The same estimator is available in Python
({browse "https://pypi.org/project/pylppinv/":pylppinv}), R
({browse "https://cran.r-project.org/package=rlppinv":rlppinv}), Julia
({browse "https://github.com/econcz/LPPinv.jl":LPPinv.jl}, a port of rlppinv)
and MATLAB ({browse "https://github.com/econcz/mlppinv":mlppinv}); their READMEs
contain the same examples with their output.

{marker examples}{...}
{title:Examples}

        * LPRLS/QPRLS, based on an underdetermined and potentially infeasible
        * problem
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
        {cmd:. quiet lppinv free, aub(A_ub) aeq(A_eq) bub(b_ub) beq(b_eq) r(1) alpha(1.0)}

        * results
        {cmd:. display "x hat (x_M hat):"}
        {cmd:. matlist e(x), format(%9.4f)}
        {cmd:. estat ttest, samplesize(30) seed(`seed') distribution(normal)}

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

{cmd:. display "rho = " %6.4f e(rho) ", residual = " %6.4f e(residual) ", kappaA = " %6.1f e(kappaA)}
        {cmd:. matrix A_eq = 1000 * (1, 1)}
        {cmd:. matrix b_eq = (3000)}
        {cmd:. quiet lppinv nonneg, aub(A_ub) bub(b_ub) aeq(A_eq) beq(b_eq)}
        {cmd:. matlist e(x)', format(%9.4f)}

{cmd:. display "rho = " %6.4f e(rho) ", residual = " %6.4f e(residual) ", kappaA = " %6.1f e(kappaA)}

        * Bounds and slack signs: x1 + x2 + x3 <= 2, x1 - x3 = 0.5, x2 = 2.5
        {cmd:. matrix A_ub = (1, 1, 1)}
        {cmd:. matrix b_ub = (2)}
        {cmd:. matrix A_eq = (1, 0, -1 \ 0, 1, 0)}
        {cmd:. matrix b_eq = (0.5 \ 2.5)}
        {cmd:. quiet lppinv nonneg, aub(A_ub) bub(b_ub) aeq(A_eq) beq(b_eq)}
        {cmd:. matlist (e(x)', e(y)'), format(%9.4f)}
        {cmd:. display "rho = " %6.4f e(rho)}

{cmd:. quiet lppinv nonneg, aub(A_ub) bub(b_ub) aeq(A_eq) beq(b_eq) lower(0 0 0.25) upper(. 2 0.25)}
        {cmd:. matlist (e(x)', e(y)'), format(%9.4f)}
        {cmd:. display "rho = " %6.4f e(rho)}
        {cmd:. quiet lppinv nonneg, aub(A_ub) bub(b_ub) aeq(A_eq) beq(b_eq) noslacksign}
        {cmd:. matlist (e(x)', e(y)'), format(%9.4f)}
        {cmd:. display "rho = " %6.4f e(rho)}
        {cmd:. quiet lppinv free, aub(A_ub) bub(b_ub) aeq(A_eq) beq(b_eq)}
        {cmd:. matlist (e(x)', e(y)'), format(%9.4f)}
        {cmd:. display "rho = " %6.4f e(rho)}

        * Step 2 and alpha: x = vec(X') (row by row), X 3 x 3 with row sums
        * (1, 10, 10) and column sums (1, 10, 11) (21 vs 22) and trace(X) <= 5
        {cmd:. mata: st_matrix("A_eq", (I(3) # J(1, 3, 1)) \ (J(1, 3, 1) # I(3)))}
        {cmd:. matrix b_eq = (1 \ 10 \ 10 \ 1 \ 10 \ 11)}
        {cmd:. matrix A_ub = (1, 0, 0, 0, 1, 0, 0, 0, 1)}
        {cmd:. matrix b_ub = (5)}
        {cmd:. foreach a in 0 0.5 1 {c -(}}
        {cmd:.     quiet lppinv nonneg, aub(A_ub) bub(b_ub) aeq(A_eq) beq(b_eq) alpha(`a')}

{cmd:.     display "alpha = `a': rho = " %6.4f e(rho) ", solver = " e(solver) ", final = " e(final_status)}
        {cmd:.     mata: rowshape(st_matrix("e(x)")', 3)}
        {cmd:. {c )-}}

        * Reading the results: status, Step 1 vs Step 2 and a bootstrap t-test
        {cmd:. clear}
        {cmd:. set seed 123456789}
        {cmd:. mata: A_ub = abs(rnormal(10, 40, 0, 1)); st_matrix("A_ub", A_ub)}
        {cmd:. mata: b_ub = runiform(10, 1) :+ 1; b_ub[1] = -1; st_matrix("b_ub", b_ub)}
        {cmd:. mata: A_eq = rnormal(5, 40, 0, 1); st_matrix("A_eq", A_eq)}
        {cmd:. mata: st_matrix("b_eq", A_eq * runiform(40, 1))}
        {cmd:. quiet lppinv nonneg, aub(A_ub) bub(b_ub) aeq(A_eq) beq(b_eq)}

{cmd:. display "step1: " e(step1) ", final: " e(final_status) ", solver: " e(solver) ", polish: " e(polish)}
        {cmd:. display "rho = " %9.6f e(rho) ", residual = " %9.6f e(residual)}

{cmd:. mata: printf("||zhat|| = %9.6f, ||z|| = %9.6f\n", norm(st_matrix("e(zhat)")), norm(st_matrix("e(z)")))}

{cmd:. mata: printf("violation of the first row: %9.6f\n", st_matrix("A_ub")[1, .] * st_matrix("e(x)") - st_matrix("b_ub")[1])}
        {cmd:. lppinv}
        {cmd:. estat ttest, samplesize(30) seed(123456789)}

{marker results}{...}
{title:Stored results}

{pstd}
{cmd:lppinv} stores the following in {cmd:e()}:
{break}(developers may be interested in {cmd:. ereturn list, all})

{synoptset 23 tabbed}{...}
{p2col 5 23 26 2: Scalars}{p_end}
{synopt:{cmd:e(N)}}number of observations{p_end}
{synopt:{cmd:e(r)}}number of refinement iterations performed in the first step
       {p_end}
{synopt:{cmd:e(rcond)}}relative cutoff on the singular values ({bf:0} - the
       default cutoff, {bf:-1} - the tolerance){p_end}
{synopt:{cmd:e(tolerance)}}tolerance of the estimator{p_end}
{synopt:{cmd:e(alpha)}}regularization parameter (weight) in the final convex
       program{p_end}
{synopt:{cmd:e(rank)}}effective rank of {bf:A}{bf:Z} (the rank of
       {bf:A}ₖ){p_end}
{synopt:{cmd:e(rho)}}smallest residual norm ‖{bf:b} − {bf:w}*‖₂ within the
       numerical range of {bf:A} under the bounds (missing with
       {bf:nofinal}){p_end}
{synopt:{cmd:e(residual)}}residual norm ‖{bf:b} − {bf:A}{bf:z}‖₂ (zero if
       the constraints are feasible){p_end}
{synopt:{cmd:e(kappaC)}}spectral condition number of [{bf:C}, {bf:S}]{p_end}
{synopt:{cmd:e(kappaB)}}spectral condition number of {bf:B} = {bf:A}[{bf:C},
       {bf:S}, {bf:0}]⁺{p_end}
{synopt:{cmd:e(kappaA)}}spectral condition number of {bf:A}{p_end}
{synopt:{cmd:e(rmsa)}}total RMSA of [{bf:C}, {bf:S}] (after
       {cmd:estat corr}){p_end}
{synopt:{cmd:e(r2_partial)}}R² for {bf:M} in {bf:A}{p_end}
{synopt:{cmd:e(nrmse)}}root mean square error calculated from {bf:A} and
       normalized by standard deviation (NRMSE){p_end}
{synopt:{cmd:e(nrmse_partial)}}root mean square error calculated from {bf:M} in
       {bf:A} and normalized by standard deviation (NRMSE){p_end}
{synopt:{cmd:e(slack_sign)}}{bf:1} if the slacks of the inequality rows are
       non-negative, {bf:0} otherwise{p_end}
{synopt:{cmd:e(scale)}}{bf:1} if the columns of {bf:A}{bf:Z} are equilibrated,
       {bf:0} otherwise{p_end}
{synopt:{cmd:e(n_fixed)}}number of components of {bf:z} in the final working set of
       Step 1 (fixed at a bound; a free component can also end at a bound){p_end}
{synopt:{cmd:e(kkt_error)}}KKT error of the bounded Step 1{p_end}
{synopt:{cmd:e(bound_error)}}largest bound violation of {bf:z}{p_end}
{synopt:{cmd:e(eq_error)}}equality error ‖{bf:A}ₖ{bf:z} − {bf:w}*‖₂ of
       Step 2 (missing with {bf:nofinal}){p_end}

{p2col 5 23 26 2: Macros}{p_end}
{synopt:{cmd:e(cmdline)}}command as typed{p_end}
{synopt:{cmd:e(cmd)}}{cmd:lppinv}{p_end}
{synopt:{cmd:e(estat_cmd)}}program used to implement {cmd:estat}{p_end}
{synopt:{cmd:e(title)}}estimator title{p_end}
{synopt:{cmd:e(final)}}presence of the second step in estimation, {bf:True} or
       {bf:False}{p_end}
{synopt:{cmd:e(step1)}}status of Step 1 (e.g. {bf:converged}){p_end}
{synopt:{cmd:e(rho_source)}}source of {bf:w}* (e.g. {bf:pinv} or
       {bf:bvls}){p_end}
{synopt:{cmd:e(final_status)}}status of Step 2 (e.g. {bf:optimal},
       {bf:skipped}, or {bf:fallback: }{it:reason}){p_end}
{synopt:{cmd:e(solver)}}solver of Step 2 (e.g. {bf:OSQP} or
       {bf:none (anchor feasible)}){p_end}
{synopt:{cmd:e(retry)}}reason of a CLARABEL retry or {bf:None}{p_end}
{synopt:{cmd:e(polish)}}polish of the {it:α} = 1 solution on its active
       set{p_end}
{synopt:{cmd:e(seed)}}random seed in the Monte Carlo-based t-test{p_end}
{synopt:{cmd:e(distribution)}}distribution for generating simulated {bf:b}
            vectors in the Monte Carlo-based t-test{p_end}

{p2col 5 23 26 2: Matrices}{p_end}
{synopt:{cmd:e(zhat0)}}vector of the unbounded first-step estimate
       {bf:A}ₖ⁺{bf:b}, the anchor of Step 2{p_end}
{synopt:{cmd:e(zhat)}}vector of the first-step estimate{p_end}
{synopt:{cmd:e(z)}}vector of the final solution. If the second step is
       disabled, it equals {bf:ẑ}{p_end}
{synopt:{cmd:e(x)}}vector containing the variable component of {bf:z}{p_end}
{synopt:{cmd:e(y)}}vector containing the slack component of {bf:z}{p_end}
{synopt:{cmd:e(x_lb)}}vector of the lower bounds on {bf:x} (missing if
       unbounded){p_end}
{synopt:{cmd:e(x_ub)}}vector of the upper bounds on {bf:x} (missing if
       unbounded){p_end}
{synopt:{cmd:e(z_lower)}}lower bound of the diagnostic interval (confidence
       band) based on {it:κ}({bf:A}) for {bf:z}{p_end}
{synopt:{cmd:e(z_upper)}}upper bound of the diagnostic interval (confidence
       band) based on {it:κ}({bf:A}) for {bf:z}{p_end}
{synopt:{cmd:e(x_lower)}}lower bound of the diagnostic interval (confidence
       band) based on {it:κ}({bf:A}) for {bf:x}{p_end}
{synopt:{cmd:e(x_upper)}}upper bound of the diagnostic interval (confidence
       band) based on {it:κ}({bf:A}) for {bf:x}{p_end}
{synopt:{cmd:e(y_lower)}}lower bound of the diagnostic interval (confidence
       band) based on {it:κ}({bf:A}) for {bf:y}{p_end}
{synopt:{cmd:e(y_upper)}}upper bound of the diagnostic interval (confidence
       band) based on {it:κ}({bf:A}) for {bf:y}{p_end}

{p2col 5 23 26 2: Functions}{p_end}
{synopt:{cmd:e(sample)}}marks estimation sample{p_end}
{p2colreset}{...}

{pstd}
In addition to the above, the following is stored in {cmd:r()}:

{synoptset 23 tabbed}{...}
{p2col 5 23 26 2: Macros}{p_end}
{synopt:{cmd:r(inverse)}}type of the generalized inverse ({bf:Moore-Penrose} or
       {bf:Bott-Duffin}){p_end}
{synopt:{cmd:r(x_bounds)}}bounds on {bf:x} as displayed in the summary{p_end}

{p2col 5 23 26 2: Matrices}{p_end}
{synopt:{cmd:r(rmsa_i)}}summary statistics for RMSA after dropping one row in
       [{bf:C}, {bf:S}] ({bf:i} indicates each row){p_end}
{synopt:{cmd:r(rmsa_dkappaC)}}summary statistics for changes in {bf:e(kappaC)}
       after dropping one row in [{bf:C}, {bf:S}]{p_end}
{synopt:{cmd:r(rmsa_dkappaB)}}summary statistics for changes in {bf:e(kappaB)}
       after dropping one row in [{bf:C}, {bf:S}]{p_end}
{synopt:{cmd:r(rmsa_dkappaA)}}summary statistics for changes in {bf:e(kappaA)}
       after dropping one row in [{bf:C}, {bf:S}]{p_end}
{synopt:{cmd:r(rmsa_dnrmse)}}summary statistics for changes in {bf:e(nrmse)}
       after dropping one row in [{bf:C}, {bf:S}]{p_end}
{synopt:{cmd:r(rmsa_dzhat)}}summary statistics for changes in {bf:e(zhat)}
       (L2 norm) after dropping one row in [{bf:C}, {bf:S}]{p_end}
{synopt:{cmd:r(rmsa_dz)}}summary statistics for changes in {bf:e(z)}
       (L2 norm) after dropping one row in [{bf:C}, {bf:S}]{p_end}
{synopt:{cmd:r(rmsa_dx)}}summary statistics for changes in {bf:e(x)}
       (L2 norm) after dropping one row in [{bf:C}, {bf:S}]{p_end}
{synopt:{cmd:r(z_lower)}}summary statistics for the lower bound of the
       diagnostic interval (confidence band) based on {it:κ}({bf:A}) for
       {bf:z}{p_end}
{synopt:{cmd:r(z_upper)}}summary statistics for the upper bound of the
       diagnostic interval (confidence band) based on {it:κ}({bf:A}) for
       {bf:z}{p_end}
{synopt:{cmd:r(x_lower)}}summary statistics for the lower bound of the
       diagnostic interval (confidence band) based on {it:κ}({bf:A}) for
       {bf:x}{p_end}
{synopt:{cmd:r(x_upper)}}summary statistics for the upper bound of the
       diagnostic interval (confidence band) based on {it:κ}({bf:A}) for
       {bf:x}{p_end}
{synopt:{cmd:r(y_lower)}}summary statistics for the lower bound of the
       diagnostic interval (confidence band) based on {it:κ}({bf:A}) for
       {bf:y}{p_end}
{synopt:{cmd:r(y_upper)}}summary statistics for the upper bound of the
       diagnostic interval (confidence band) based on {it:κ}({bf:A}) for
       {bf:y}{p_end}
{p2colreset}{...}

{pstd}
Note that results stored in r() are updated when the command is replayed and
will be replaced when any r-class command is run after the estimation command,
including {cmd:estat corr} and {cmd:estat ttest}.

{marker warnings}{...}
{title:Warnings and troubleshooting}

{pstd}
{cmd:lppinv} reports the warnings of {bf:pylppinv (pyclsp)} (Python
{it:RuntimeWarning}s) as notes ({cmd:note: ...}) and its input errors as error
messages. The estimates are still returned after a note, and the outcome is
recorded in {cmd:e(step1)} (Step 1: {it:converged}, {it:bvls fallback} or
{it:not converged: <reason>}) and {cmd:e(final_status)} (Step 2: {it:optimal},
{it:optimal_inaccurate}, {it:fallback: <reason>} or {it:skipped}), together with
the achieved errors {cmd:e(kkt_error)}, {cmd:e(bound_error)} and
{cmd:e(eq_error)}. A fit is usable as intended if {cmd:e(step1)} is
{it:converged} or {it:bvls fallback} and {cmd:e(final_status)} does not start
with {it:fallback}.

{pstd}
{cmd:lppinv} issues no notes of its own: they come from the Python module
{bf:pyclsp}, i.e. from a bounded first step that did not converge or from a
second step that fell back to {cmd:e(zhat)}; see
{help clsp##warnings:Warnings and troubleshooting} in {helpb clsp} for their
meaning and remedies (e.g. {cmd:scale} for columns of very different magnitude,
another {cmd:solver()}, a larger {cmd:iterationlimit()} or {cmd:rcond()}).

{marker limitations}{...}
{title:Limitations}

{phang}{c -} {bf:The objective is not optimized.} LPPinv has no objective
function: for feasible constraints, it returns the minimum-norm feasible point
({it:α} = 1) or the feasible point closest to the unbounded estimate
{cmd:e(zhat0)} in the L1/L2 sense ({it:α} < 1), not an optimal vertex of a
linear program. For the optimum of a linear program, use an LP solver.{p_end}
{phang}{c -} {bf:Soft constraint rows.} The inequality and equality rows are
least-squares rows: for infeasible constraints, they are traded off against each
other and are not met exactly; a hard-constraint mode is not implemented. Only
the bounds on {bf:x} and the signs of the slacks are enforced exactly. A large
row weight approximates a hard row at the cost of a larger
{it:κ}({bf:A}).{p_end}
{phang}{c -} {bf:The norm includes the slacks.} The minimum-norm selection of
Step 2 ({it:α} = 1) minimizes ‖{bf:x}‖₂² + ‖{bf:s}‖₂², not ‖{bf:x}‖₂² alone, so
that the result depends on how the inequality rows are scaled (with {cmd:scale},
the selection is made in the scaled variables).{p_end}
{phang}{c -} {bf:Numerical range.} All steps use {bf:A}ₖ, so that a singular
value below the cutoff {cmd:rcond()} is treated as an exact zero, and {it:ρ} is
the smallest residual only within the numerical range of {bf:A}.{p_end}
{phang}{c -} {bf:Accuracy of Step 2.} The second step is verified to the
tolerance √{cmd:tolerance()} relative to the scale of the unknowns (feasibility,
not optimality); values near an active bound may differ from the exact minimizer
of Step 2 by a small multiple of the solver tolerance.{p_end}
{phang}{c -} {bf:No model rows.} LPPinv has no model rows, so that {cmd:r()} >
1, the partial NRMSE and R² and {cmd:estat ttest, partial} have no effect or are
not informative.{p_end}
{phang}{c -} {bf:Dense linear algebra.} All matrices are dense, and every solve
computes a singular value decomposition of the canonical matrix and passes it to
CVXPY, so that time and memory grow quickly with the number of variables (see
{help clsp##limitations:clsp} for indicative timings).{p_end}

{marker whatsnew}{...}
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
- new options {bf:noslacksign}, {bf:scale}, and {bf:solver()};
{bf:alpha()} takes a single value (the selection of {it:α} by NRMSE was
removed);{p_end}
{p 8 10 2}
- new stored results: {cmd:e(rank)}, {cmd:e(rho)}, {cmd:e(residual)},
{cmd:e(zhat0)}, {cmd:e(x_lb)}, {cmd:e(x_ub)}, the statuses of both steps, and
the achieved errors;{p_end}
{p 8 10 2}
- the fitted model is stored in {cmd:e()}, so that {cmd:estat} reproduces it
exactly;{p_end}
{p 8 10 2}
- {bf:if}, {bf:in}, and {cmd:by} were not applied to the data passed to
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
    quadratic programming problems using least-squares and convex optimization
    {browse "https://ideas.repec.org/c/boc/bocode/s459045.html"}.

{p 8 8 2}
    Bolotov, I. (2025). CLSP: Linear Algebra Foundations of a Modular Two-Step
    Convex Optimization-Based Estimator for Ill-Posed Problems. Mathematics,
    13, 3476. Available from {browse "https://doi.org/10.3390/math13213476"}.
