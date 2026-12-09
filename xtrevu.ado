*! version 1.2.0  09dec2026  I I Bolotov
program define xtrevu, rclass
	version 16.0
	/*
		Reverses the order of the values of time series and panel data
		variables within every panel, replacing the original variables or
		creating new ones with a prefix. A colon command is estimated on the
		reversed variables, and its predictions, residuals and standard errors
		of the prediction are kept as variables; optionally, the outputs are
		reversed back to the original time order. It corresponds to panelrev()
		of the R package rpanelrev 1.1.0.

		Author: Ilya Bolotov, MBA, Ph.D.
		Date: 9 December 2026
	*/
	// syntax
	if  trim(`"`0'"') == "" {
		di as err "something required"
		exit 100
	}
	// the : command starts after the first colon outside quotes, so that
	// it may contain colons itself (e.g. by person: or quietly:)
	loc cmd
	cap _on_colon_parse `0'
	if ! _rc {
		loc 0       `"`s(before)'"'
		loc cmd     `"`s(after)'"'
	}
	syntax																	///
	varlist [if] [in] [,													///
		replace PREFix(string)												///
		Type(string) Xb(string) Residuals(string) Stdp(string) force		///
		PREestimation(string asis) POSTestimation(string asis)				///
		RESTore																///
	]
	loc vars        `varlist'             // the variables, before prefix()
	// adjust and preprocess options
	if `"`replace'`prefix'"' == ""    & trim(`"`cmd'"') == "" {
		di as err "must specify either replace/prefix option or a : command"
		exit 198
	}
	if `"`replace'"' != "" & `"`prefix'"' != "" {
		di as err "options replace and prefix() may not be combined"
		exit 198
	}
	if `"`xb'`residuals'`stdp'"' != ""  & trim(`"`cmd'"') == "" {
		di as err "xb(), residuals() and stdp() require a : command"
		exit 198
	}
	// the original order of the rows and the selection are recorded before
	// xtset, which sorts the data, so that in refers to the rows as they are;
	// the data are preserved first, so that an error leaves them unchanged
	tempvar          obs touse sel
	loc sortedby     : sortedby            // declared again at the end
	qui g double    `obs'   = _n
	qui g byte      `touse' = 0           // not missing: Mata selects nonzero
	qui replace     `touse' = 1 `if' `in'
	preserve
	qui xtset
	loc panelvar    `r(panelvar)'
	loc xtpanel     `r(panelvar)'
	loc timevar     `r(timevar)'
	// the variables of xtset are not reversed, as in R's panelrev()
	loc dims        `panelvar' `timevar'
	loc dims        : list vars & dims
	if "`dims'"         != "" {
		di as err "the panel and time variables of xtset may not be "		///
				  "reversed:`dims'"
		exit 198
	}
	// the names of the outputs: the reversed variables and the predictions
	loc stored      `=cond(`"`replace'"' != "", "`varlist'", "")'
	loc exists
	if `"`prefix'"'     != "" {
		foreach var  of varl       `varlist'  {
			qui conf name          `prefix'`var'
			loc stored  `stored'   `prefix'`var'
			cap conf var           `prefix'`var', exact
			if ! _rc loc exists    `exists' `prefix'`var'
		}
	}
	if "`exists'"       != "" {
		di as err "the following output variables already exist:`exists';"	///
				  _n "specify option replace or another prefix()"
		exit 110
	}
	loc preds
	loc predict
	foreach opt in "xb" "residuals" "stdp" {
		if "``opt''"    != "" {
			qui conf name ``opt''
			loc preds   `preds'    ``opt''
			loc predict `predict'  `opt'=``opt''
			cap conf var ``opt'',   exact
			if  ! _rc &   `"`force'"' == "" {
				di as err "option {bf:force} required for xb(), "		///
					  "residuals() and stdp() to overwrite existing variables"
				exit 198
			}
		}
	}
	// a prediction may overwrite a reversed variable only with force, as
	// R's overwrite = TRUE
	loc both        : list stored & preds
	if "`both'" != "" & `"`force'"' == "" {
		di as err "option {bf:force} required for xb(), "				///
				  "residuals() and stdp() to overwrite existing variables"
		exit 198
	}
	loc names       `preds' `panelvar' `timevar'
	loc dups        : list dups names
	if "`dups'"         != "" {
		di as err "the names of the outputs must be distinct and differ "	///
				  "from the panel and time variables:`dups'"
		exit 198
	}
	// the panel and time variables of xtset may not be missing
	cap assert ! mi(`timevar') `=cond("`panelvar'"!="","& ! mi(`panelvar')","")'
	if _rc {
		di as err "the panel or time variable of xtset has missing values"
		exit 459
	}
	tempfile         tmpf
	tempname         rcmd
	if "`panelvar'" == "" {
		tempvar      panelvar
		qui g byte  `panelvar' = 1
	}
	// reverse the order of the values of xtset data
	qui ds
	loc orig        `r(varlist)'			 // variables before reversal
	sort            `panelvar' `timevar'
	qui levelsof    `panelvar',    l(values)
	// the selection is marked once, before any value is reversed, so that
	// an if condition on a reversed variable cannot move values between
	// panels
	qui count  if   `touse'
	loc N_rev       = r(N)
	loc N_g         : word count `values'
	loc N           = _N
	// with prefix(), copies are reversed and the original variables are
	// kept for the command, as in R's panelrev()
	if `"`prefix'"'     != "" {
		foreach var  of varl       `varlist'  {
			qui clonevar `prefix'`var' = `var'
		}
		loc          varlist       `stored'
	}
	qui g byte      `sel'    = 0
	foreach i    in `values' {
		qui replace `sel'          =   (`panelvar'==`i') & `touse'
		// the reversal runs in a Mata function, whose objects are local, so
		// no global Mata object of the user is created, replaced or dropped
		mata: _xtrevu_reverse("`varlist'", "`sel'")
	}
	// touse and sel are kept for restore and leave with the preserved copy
	// run : command (if specified)
	// preestimation() and postestimation() also run without a : command, as
	// in R's panelrev(), and must keep the observations and the variables
	// of xtset
	mata: st_rclear()
	`preestimation'
	_xtrevu_check `obs' `panelvar' `timevar' `touse' `sel', n(`N')
	// with predictions, earlier estimates are held, so that the predictions
	// come from the estimates of the : command (restored on error)
	if "`preds'"        != "" {
		tempname     prev
		_estimates hold `prev', nullok restore
	}
	if trim(`"`cmd'"')  != "" {
		di as txt _n "  all {bf:lags} should be interpreted as {bf:leads}"	///
				  _n
		`cmd'
	}
	// run postestimation() (a command or a program)
	`postestimation'
	_return hold `rcmd'                   // r() of the command is returned
	_xtrevu_check `obs' `panelvar' `timevar' `touse' `sel', n(`N')
	if "`preds'"        != "" {
		cap conf mat e(b)
		if _rc {
			di as err "xb(), residuals() and stdp() require estimates e(b)"
			exit 301
		}
		_estimates drop `prev'
		// every prediction is computed before any is written, as in R, so
		// that xb() may overwrite a variable of the model
		foreach newvar in "xb" "residuals" "stdp" {
			if  "``newvar''"    != "" {
				tempvar   p_`newvar'
				qui predict `type' `p_`newvar'', `newvar'
			}
		}
		foreach newvar in "xb" "residuals" "stdp" {
			if  "``newvar''"    != "" {
				cap conf var ``newvar'',   exact
				if  ! _rc {
					qui replace ``newvar'' = `p_`newvar''
					drop        `p_`newvar''
				}
				else rename     `p_`newvar''       ``newvar''
			}
		}
	}
	// outputs: the reversed variables, the predictions and every variable
	// added by preestimation(), the command or postestimation()
	qui ds
	loc added       `r(varlist)'
	loc added       : list added - orig
	loc added       : list added - varlist
	loc temps       `touse' `sel' `panelvar' `obs'
	loc added       : list added - temps
	loc outputs     `stored' `preds' `added'
	loc outputs     : list uniq outputs
	// restore: reverse the outputs back to the original time order, within
	// the same panels and selection
	loc restored
	if `"`restore'"'    != "" & trim("`outputs'") != "" {
		foreach i    in `values' {
			qui replace `sel'      =   (`panelvar'==`i') & `touse'
			mata: _xtrevu_reverse("`outputs'", "`sel'")
		}
		loc restored    `outputs'
	}
	// replace/generate new variables
	qui keep        `obs' `outputs'
	qui save        `tmpf', replace
	restore
	// drop the variables being written first: merge, update replace keeps
	// the old value wherever the new one is missing
	qui ds
	loc order       `r(varlist)'
	foreach var  in `outputs' {
		// exact name: a bare drop would abbreviate r_y to an existing r_year
		cap conf var `var', exact
		if !_rc drop `var'
	}
	cap merge   1:1 `obs' using `tmpf', update replace force nogen
	if _rc {
		di as err    "reversal of `varlist' failed"
		error _rc
	}
	sort            `obs'                 // the original order of the rows
	// the sort order is declared again only if its variables are unchanged
	loc chg         : list sortedby & outputs
	if "`sortedby'" != "" & "`chg'" == "" sort `sortedby', stable
	loc order       : list order - obs
	qui order       `order'
	// display and return the results
	loc nv          : word count `vars'
	di as txt _n "xtrevu: `nv' variable(s) reversed along {bf:`timevar'} "	///
				 "in `N_g' panel(s); `N_rev' of `N' observations reversed"
	if "`prefix'"   != "" di as txt "  stored as:   `stored'"
	if "`predict'"  != "" di as txt "  predictions: `predict'"
	if "`restored'" != "" di as txt "  restored to the original time order"
	_return restore `rcmd'
	return add
	return scalar N          = `N'
	return scalar N_g        = `N_g'
	return scalar N_reversed = `N_rev'
	return local  varlist      `"`vars'"'
	return local  stored       `"`stored'"'
	return local  predictions  `"`predict'"'
	return local  outputs      `"`outputs'"'
	return local  restored     `"`restored'"'
	return local  timevar      `"`timevar'"'
	return local  panelvar     `"`xtpanel'"'
	return local  cmd          "xtrevu"
end

// preestimation() and postestimation() must keep the observations, their
// order and the variables of xtset and of xtrevu
program define _xtrevu_check
	version 16.0
	syntax namelist, n(integer)
	foreach var  of local namelist {
		cap conf var `var', exact
		if _rc | _N != `n' {
			di as err "preestimation() and postestimation() must keep the "	///
					  "observations and the panel and time variables"
			exit 459
		}
	}
	gettoken obs   namelist : namelist
	gettoken panel namelist : namelist
	gettoken time           : namelist
	sort `obs'
	cap assert `obs' == _n
	if _rc {
		di as err "preestimation() and postestimation() must keep the "		///
				  "observations and the panel and time variables"
		exit 459
	}
	sort `panel' `time'                   // the order of the reversal
end

version 16.0
mata:
// reverse each variable of vars within the observations marked by sel,
// through a copy: assigning a view to its own permutation overwrites rows
// that are still to be read
void _xtrevu_reverse(string scalar vars, string scalar sel)
{
	real scalar         i
	string rowvector    v
	transmorphic matrix x, y

	v = tokens(vars)
	for (i = 1; i <= cols(v); i++) {
		if (st_isnumvar(v[i])) {
			x = J(0, 0, .)
			st_view(x, ., v[i], sel)
		}
		else {
			x = J(0, 0, "")
			st_sview(x, ., v[i], sel)
		}
		if (rows(x) > 1) {
			y      = x[rows(x)..1, .]
			x[., .] = y
		}
	}
}
end
