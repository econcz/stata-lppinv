* CERTIFICATION FILE for lppinv 2.0.0
* (reference values computed with pylppinv 5.0.0 at alpha = 1)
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
matrix x_ref = (0.0 \ 0.0 \ 0.0 \ 0.8929245923043385 \ 0.0)
assert mreldif(e(x), x_ref) < 1e-7
matrix z_ref = (0.0 \ 0.0 \ 0.0 \ 0.8929245923043385 \ 0.0 \  ///
    1.9187758970882336 \ 1.1576009931362643 \ 0.9194135673953046)
assert mreldif(e(z), z_ref) < 1e-7
assert e(rank) == 5

* free_bounded: the same rows, -1 <= x <= 2
quietly lppinv free, aub(Aub) bub(bub) aeq(Aeq) beq(beq) lowerbound(-1) ///
    upperbound(2)
matrix x_ref = (-0.012217085521187825 \ 0.04999467405900994 \  ///
    0.7570143519360623 \ 0.37417327062791217 \ -0.7674012591611853)
assert mreldif(e(x), x_ref) < 1e-7
matrix z_ref = (-0.012217085521187825 \ 0.04999467405900994 \  ///
    0.7570143519360623 \ 0.37417327062791217 \ -0.7674012591611853 \  ///
    0.4306974158023046 \ 0.13492472055037277 \ 0.06655238432169287)
assert mreldif(e(z), z_ref) < 1e-7
assert e(rank) == 5

* infinite_row: a missing b_ub (+inf) drops its row and its slack
quietly lppinv nonneg, aub(Aub) bub(bub2) aeq(Aeq) beq(beq)
matrix x_ref = (0.0 \ 0.0 \ 0.0 \ 0.8929245923043392 \ 0.0)
assert mreldif(e(x), x_ref) < 1e-7
matrix z_ref = (0.0 \ 0.0 \ 0.0 \ 0.8929245923043392 \ 0.0 \  ///
    1.9187758970882334 \ 0.9194135673953046)
assert mreldif(e(z), z_ref) < 1e-7
assert e(rank) == 4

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
di as res _n "lppinv: all certification checks passed"
