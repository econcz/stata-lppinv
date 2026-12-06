* CERTIFICATION FILE for lppinv 2.1.0
* (reference values computed with pylppinv 5.1.0 at alpha = 1)
version 16.0
clear all
set more off

matrix Aub = ( ///
    0.03419276725318417, 1.3597475403099617, 1.2247210785859324, ///
    -0.5103070767876675, -0.2979695111064471 \  ///
    -0.5273841930334252, 0.5697263575719601, -0.056064439045617594, ///
    0.7468856162565439, -1.8473247989741095 \  ///
    1.5665487746995206, -0.09643216015562055, 0.6803784532741461, ///
    -0.13656633397682774, -0.3790985670748533)
matrix bub = (1.4631101585975868 \ 1.824513527530113 \ 0.7974701293065485)
matrix Aeq = ( ///
    -0.15278617857019708, 0.685698610809258, -0.8703406419471712, ///
    -1.5143835037313955, 0.39498186274953 \  ///
    -0.6705658236878794, -1.9203405901180286, -0.8140536639453595, ///
    -0.467597558892747, -1.1932024774322612)
matrix beq = (-1.4924638840630338 \ 0.03663782694480509)
matrix bub2 = (1.4631101585975868 \ . \ 0.7974701293065485)

* nonneg: 3 inequality and 2 equality rows, x >= 0
quietly lppinv nonneg, aub(Aub) bub(bub) aeq(Aeq) beq(beq)
matrix x_ref = (0.0 \ 0.0 \ 0.0 \ 0.8929245923043384 \ 0.0)
assert mreldif(e(x), x_ref) < 1e-7
matrix z_ref = (0.0 \ 0.0 \ 0.0 \ 0.8929245923043384 \ 0.0 \  ///
    1.9187758970882338 \ 1.1576009931362639 \ 0.9194135673953056)
assert mreldif(e(z), z_ref) < 1e-7
assert e(rank) == 5

* free_bounded: the same rows, -1 <= x <= 2
quietly lppinv free, aub(Aub) bub(bub) aeq(Aeq) beq(beq) lowerbound(-1) ///
    upperbound(2)
matrix x_ref = (-0.012217085521187537 \ 0.04999467405901002 \  ///
    0.7570143519360617 \ 0.37417327062791184 \ -0.7674012591611845)
assert mreldif(e(x), x_ref) < 1e-7
matrix z_ref = (-0.012217085521187537 \ 0.04999467405901002 \  ///
    0.7570143519360617 \ 0.37417327062791184 \ -0.7674012591611845 \  ///
    0.43069741580230414 \ 0.13492472055037266 \ 0.06655238432169297)
assert mreldif(e(z), z_ref) < 1e-7
assert e(rank) == 5

* infinite_row: a missing b_ub (+inf) drops its row and its slack
quietly lppinv nonneg, aub(Aub) bub(bub2) aeq(Aeq) beq(beq)
matrix x_ref = (0.0 \ 0.0 \ 0.0 \ 0.8929245923043384 \ 0.0)
assert mreldif(e(x), x_ref) < 1e-7
matrix z_ref = (0.0 \ 0.0 \ 0.0 \ 0.8929245923043384 \ 0.0 \  ///
    1.9187758970882338 \ 0.9194135673953053)
assert mreldif(e(z), z_ref) < 1e-7
assert e(rank) == 4
assert e(cond_tolerance) == 1e-14

* row_check (5.1.0): x + y = 0, y + z = 1, t = 1e8 with x >= 0; the clipped
* anchor (0, 1/3, 2/3, 1e8) misses the first row by 100% and is no longer
* returned (pylppinv 5.0.1), for every alpha
matrix A7 = (1, 1, 0, 0 \ 0, 1, 1, 0 \ 0, 0, 0, 1)
matrix b7 = (0 \ 1 \ 1e8)
matrix x_ref = (0 \ 0 \ 1 \ 1e8)
foreach a in 0 0.5 1 {
    quietly lppinv nonneg, aeq(A7) beq(b7) alpha(`a')
    assert mreldif(e(x), x_ref) < 1e-9 & "`e(final_status)'" == "optimal"
}

* range (5.1.0): a note for rows of one connected block that differ in
* scale by 1e15 (> 1e12); a bound of 1e400 is read as missing (unbounded)
matrix A8 = (1, 1 \ 0, 1)
matrix b8 = (1e15 + 1 \ 1)
tempfile log8
set linesize 255
log using `log8', text name(range) replace
lppinv nonneg, aeq(A8) beq(b8) upperbound(1e400)
log close range
mata: assert(any(strpos(cat(st_local("log8")), "differ in scale by") :> 0))
matrix x_ref = (1e15 \ 1)
assert mreldif(e(x), x_ref) < 1e-12 & e(x_ub)[1, 1] == .

* sample (in and missing values select the rows passed to pylppinv)
clear
quietly set obs 4
generate double a4 = 1
generate double b4 = cond(_n <= 2, 1, 100)
quietly lppinv free in 1/2, aeq(a4) beq(b4)
assert e(N) == 2 & abs(el(e(x), 1, 1) - 1) < 1e-12
quietly replace b4 = . in 3/4
quietly lppinv free, aeq(a4) beq(b4)
assert e(N) == 2 & abs(el(e(x), 1, 1) - 1) < 1e-12
clear

* bub_variable (b_ub as a variable gives the fit of b_ub as a matrix)
quietly set obs 2
generate double a5 = 1
generate double b5 = 1
quietly lppinv nonneg, aub(a5) bub(b5)
matrix x_var = e(x)
matrix A5 = (1 \ 1)
quietly lppinv nonneg, aub(A5) bub(A5)
assert mreldif(e(x), x_var) < 1e-12
clear

* errors (an unknown option, an invalid cvxopt())
matrix A5 = (1, 2)
matrix b5 = (5)
capture lppinv free, aeq(A5) beq(b5) auditbogus
assert _rc == 198
capture lppinv free, aeq(A5) beq(b5) alpha(0.5) cvxopt(max_iter=)
assert _rc == 198
* 2.1.0: lowerbound() and upperbound() keep the numbers as typed (numlist
* kept 13 significant digits: 1866501084.0716588 was 1866501084.072)
matrix An = (1, 1)
matrix bn = (1866501090)
quietly lppinv free, aeq(An) beq(bn) lowerbound(1866501084.0716588 0) ///
    upperbound(1866501084.0716588 .)
assert reldif(el(e(x_lb), 1, 1), 1866501084.0716588) == 0
assert reldif(el(e(x), 1, 1), 1866501084.0716588) < 1e-15

* 2.1.0: bounds of 1e19 at full precision (%25.17g gave the next double)
quietly lppinv free, aeq(An) beq(bn) lowerbound(1.2345678901234567e+19 0) ///
    upperbound(1.2345678901234567e+19 .)
assert el(e(x_lb), 1, 1) == 1.2345678901234567e+19
assert el(e(x), 1, 1) == 1.2345678901234567e+19

di as res _n "lppinv: all certification checks passed"
* an extra line to even the total number
