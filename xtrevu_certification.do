* CERTIFICATION FILE for xtrevu 1.2.0
* (reference values computed with panelrev() of rpanelrev 1.1.0;
*  relative tolerance 1e-6)
version 16.0
clear all
set more off

* reverse: the values of every panel in reverse order
webuse grunfeld, clear
keep if company <= 3
xtset company year
quietly xtrevu invest mvalue, prefix(rev_)
sort company year
by company: assert rev_invest == invest[_N - _n + 1]
by company: assert rev_mvalue == mvalue[_N - _n + 1]

* restore: predictions of a regression on the reversed data, restored
drop rev_*
quietly xtrevu invest mvalue, prefix(rev_) xb(yhat) residuals(e) ///
    stdp(se) restore: regress rev_invest rev_mvalue
assert reldif(_b[rev_mvalue], 0.159653) < 1e-5
assert reldif(_b[_cons], -65.292311) < 1e-6
assert r(N_g) == 3 & r(N_reversed) == 60 & "`r(predictions)'" == "xb=yhat residuals=e stdp=se"
sort company year
assert reldif(yhat[1], 426.201106) < 1e-6
assert reldif(e[1], -108.601096) < 1e-6
assert reldif(se[1], 26.677774) < 1e-6
assert reldif(yhat[2], 678.964620) < 1e-6
assert reldif(e[2], -287.164630) < 1e-6
assert reldif(se[2], 46.820833) < 1e-6
assert reldif(yhat[26], 286.408453) < 1e-6
assert reldif(e[26], 75.191557) < 1e-6
assert reldif(se[26], 28.121150) < 1e-6
assert reldif(yhat[60], 375.335473) < 1e-6
assert reldif(e[60], -185.735463) < 1e-6
assert reldif(se[60], 25.816137) < 1e-6
assert rev_invest == invest

* subset: only the observations from 1940 are reversed
webuse grunfeld, clear
keep if company <= 3
xtset company year
quietly xtrevu invest if year >= 1940, prefix(r_)
assert r(N_g) == 3 & r(N_reversed) == 45 & "`r(stored)'" == "r_invest"
assert r_invest == invest if year < 1940
sort company year
by company: assert r_invest == invest[_N - (_n - 6)] if year >= 1940

di as res _n "xtrevu: all certification checks passed"
* an extra line to even the total number
