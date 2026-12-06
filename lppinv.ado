*! version 2.1.0  05dec2026  I I Bolotov
program define lppinv, eclass byable(recall)
	version 16.0
	/*
		lppinv estimates Linear Programming via Regularized Least Squares
		(LPPinv) with the Python modules pylppinv and pyclsp (5.1.0 or later).
		The inequality rows (A_ub, b_ub, with a slack each) and the equality
		rows (A_eq, b_eq) are the constraint rows of a CLSP problem, solved in
		two steps: a pseudoinverse estimate with the bounds on x and the slack
		signs enforced exactly (BVLS), then a verified convex correction in a
		Lasso, Ridge or Elastic Net sense (alpha).

		The objective c of a linear program is not used: for feasible
		constraints, the result is a feasible point selected by its norm
		criterion, not an optimal vertex.

		Author: Ilya Bolotov, MBA, Ph.D.
		Date: 5 December 2026
	*/
	tempname vars CLSP warnings error
	// replay last result
	if replay() {
		if _by() {
			error 190
		}
		cap conf mat e(z)
		if _rc {
			di as err "results of lppinv not found"
			exit 301
		}
		_summary									   // print summary
		exit 0
	}
	// syntax
	syntax																	///
	[anything] [if] [in], [													///
		AUB(string) AEQ(string) BUB(string) BEQ(string)						///
		LOWERbound(string) UPPERbound(string)								///
		REPLACEvalue(string) KEEPestimates noSLACKSign SCALE				///
		r(int 1) Z(name) RCOND(real 0) TOLerance(real -1)					///
		ITERationlimit(int 0) noFINAL alpha(numlist max=1 >=0 <=1)			///
		SOLVer(string) CVXopt(string asis) MISSingokay						///
		CONDTOLerance(real 1e-14) *											///
	]
	// check the options and convert them to arguments of lppinv()
	if (`"`options'"' != "" & ! ustrregexm(`"`anything'"', "^estat", 1))      {
		di as err `"option `options' not allowed"'
		exit 198
	}
	// bounds as typed, at full double precision
	_fullnumlist lowerbound   `"`lowerbound'"'
	_fullnumlist upperbound   `"`upperbound'"'
	_fullnumlist replacevalue `"`replacevalue'"' 1
	if           ustrregexm( `"`anything'"',       "^estat",     1)           {
		_estat `=ustrregexrf(`"`anything'"',       "^estat", "", 1)', `options'
		exit 0
	}
	else if    ! ustrregexm( `"`anything'"',       "^(non|free)",1)           {
		di as error "invalid mode; specify {bf:nonneg} or {bf:free}"
		exit 198
	}
	if ("`aub'`aeq'"                                         == "")           {
		di as err "At least one of A_ub or A_eq must be provided."
		exit 198
	}
	if ("`aub'"                                              != "")           {
			   cap unab varlist :     `aub'
		if _rc cap conf mat           `aub'
		else       loc  aub           `varlist'
		if _rc                                                                {
			di as err                 "aub: `aub'"
			di as err                 "invalid varlist or matrix"
			exit 198
		}
		if ("`bub'"                                          == "")           {
			di as err "Both A_ub and b_ub must be provided."
			exit 198
		}
	}
	if ("`aeq'"                                              != "")           {
			   cap unab varlist :     `aeq'
		if _rc cap conf mat           `aeq'
		else       loc  aeq           `varlist'
		if _rc                                                                {
			di as err                 "aeq: `aeq'"
			di as err                 "invalid varlist or matrix"
			exit 198
		}
		if ("`beq'"                                          == "")           {
			di as err "Both A_eq and b_eq must be provided."
			exit 198
		}
	}
	if ("`bub'"                                              != "")           {
		if ("`aub'"                                          == "")           {
			di as err "Both A_ub and b_ub must be provided."
			exit 198
		}
			   cap unab varlist :     `bub',       max(1)
		loc rc =   _rc
		if _rc cap conf mat           `bub'
		else       loc  bub           `varlist'
		if _rc     &  `rc' != 103 {
			di as err                 "bub: `bub'"
			di as err                 "invalid varname or matrix"
			exit cond(`rc' == 103, 103, 198)
		}
		else       if `rc' == 103 error 103
	}
	if ("`beq'"                                              != "")           {
		if ("`aeq'"                                          == "")           {
			di as err "Both A_eq and b_eq must be provided."
			exit 198
		}
			   cap unab varlist :     `beq',       max(1)
		loc rc =   _rc
		if _rc cap conf mat           `beq'
		else       loc  beq           `varlist'
		if _rc     &  `rc' != 103 {
			di as err                 "beq: `beq'"
			di as err                 "invalid varname or matrix"
			exit cond(`rc' == 103, 103, 198)
		}
		else       if `rc' == 103 error 103
	}
	if ("`replacevalue'" != ""    &  "`keepestimates'"       != "")           {
		di as err "must specify either replacevalue() or keepestimates option"
		exit 198
	}
	if (`r' <  1 | `iterationlimit'          <  0)                            {
		di as err "r() must be at least 1 and iterationlimit() non-negative"
		exit 198
	}
	if ("`z'"                                                != "")         ///
	conf mat  `z'
	if ! (`rcond'     == -1 | (`rcond'     >= 0 & `rcond'     < 1))           {
		di as err "rcond() must be -1 or lie in [0,1)"
		exit 198
	}
	if ! (`tolerance' == -1 | (`tolerance' >  0 & `tolerance' < 1))           {
		di as err "tolerance() must be -1 or lie in (0,1)"
		exit 198
	}
	loc   nonnegative "True"
	mata: if (ustrregexm(`"`anything'"',                       "free",  1)) ///
		  st_local("nonnegative",                              "False"    );;
	sca                 `vars'    = ""				   // markout [if] [in]
	foreach name in     `aub' `aeq' `bub' `beq'                               {
		cap conf var    `name'
		if ! _rc sca    `vars'    =   `vars' +  " `name'"
	}
	tempvar              touse
	mark                `touse'  `if' `in'
	if ("`missingokay'"  == "")												///
	markout             `touse'  `=   `vars''
	loc   _a       ", selectvar='`touse'', missingval=nan), dtype=float64"
	loc   A_array1 "None"
	if  "`aub'"          != ""                                                {
		mata: if (! hasmissing( _st_varindex(tokens("`aub'"            )))) ///
			  st_local("A_array1","_(array(Data.get('`aub''        `_a'))");;
		mata: if (J(0,0,.)        !=      st_matrix("`aub'"              )) ///
			  st_local("A_array1","array(Matrix.get('`aub''            ))");;
	}
	loc   A_array2 "None"
	if  "`aeq'"          != ""                                                {
		mata: if (! hasmissing( _st_varindex(tokens("`aeq'"            )))) ///
			  st_local("A_array2","_(array(Data.get('`aeq''        `_a'))");;
		mata: if (J(0,0,.)        !=      st_matrix("`aeq'"              )) ///
			  st_local("A_array2","array(Matrix.get('`aeq''            ))");;
	}
	loc   b_array1 "None"
	if  "`bub'"          != ""                                                {
		mata: if (! hasmissing( _st_varindex(tokens("`bub'"            )))) ///
			  st_local("b_array1","_i(array(Data.get('`bub''       `_a'))");;
		mata: if (J(0,0,.)        !=      st_matrix("`bub'"              )) ///
			  st_local("b_array1","_i(Matrix.get('`bub''               ))");;
	}
	loc   b_array2 "None"
	if  "`beq'"          != ""                                                {
		mata: if (! hasmissing( _st_varindex(tokens("`beq'"            )))) ///
			  st_local("b_array2","_(array(Data.get('`beq''        `_a'))");;
		mata: if (J(0,0,.)        !=      st_matrix("`beq'"              )) ///
			  st_local("b_array2","array(Matrix.get('`beq''            ))");;
	}
	loc   lowerbound     =cond("`lowerbound'"  != "",                       ///
						  "[" + ustrregexra(ustrtrim("`lowerbound'"),		///
											"\s+", ", ") + "]",  "[None]")
	loc   upperbound     =cond("`upperbound'"  != "",                       ///
						  "[" + ustrregexra(ustrtrim("`upperbound'"),		///
											"\s+", ", ") + "]",  "[None]")
	loc   lowerbound     =ustrregexra("`lowerbound'", "\.[a-z]?(?=,|\])", "nan")
	loc   upperbound     =ustrregexra("`upperbound'", "\.[a-z]?(?=,|\])", "nan")
	loc   replacevalue   =cond("`replacevalue'"!= "","`replacevalue'",   "nan")
	loc   replacevalue   =cond(ustrregexm("`replacevalue'", "^\.[a-z]?$"),	///
												"nan",       "`replacevalue'")
	loc   replacevalue   =cond("`keepestimates'"!= "", "None", "`replacevalue'")
	loc   slacksign      =cond("`slacksign'"   != "",       "False",  "True")
	loc   scale          =cond("`scale'"       != "",        "True", "False")
	loc   r              =cond( `r',                 `r',                  1)
	loc   Z_array  "None"
	if  "`z'"            != ""                                                {
		mata: if (J(0,0,.)          !=    st_matrix("`z'"                )) ///
			  st_local("Z_array", "array(Matrix.get('`z''              ))");;
	}
	loc   rcond          =cond( `rcond'        >   0,     "`rcond'",		///
						  cond( `rcond'        <   0,        "True", "False"))
	loc   tolerance      =cond( `tolerance'    >   0, "`tolerance'",  "None")
	loc   iterationlimit =cond( `iterationlimit',"`iterationlimit'",    "50")
	loc   final          =cond("`final'"       == "",        "True", "False")
	loc   alpha          =cond("`alpha'"       != "",  "`alpha'",     "None")
	loc   solver         =cond("`solver'"      != "", "'`solver''",   "None")
	if `"`cvxopt'"'      != ""												///
	loc   cvxopt         =", " + ustrregexrf(`"`cvxopt'"',  "^\s*,",      "")
	cap python: dict(**{}  `cvxopt')			   /* keyword arguments only */
	if _rc                                                                    {
		di as err "cvxopt() must contain Python keyword arguments, e.g. "	///
				  "max_iter=1000"
		exit 198
	}
	loc   condtolerance  =cond( `condtolerance'<.,"`condtolerance'",  "None")
	// estimate with pylppinv: warnings are displayed as notes, an error
	// exits with r(7102)
	if ("`b_array1'" == "None"  &        "`b_array2'" == "None")              {
		di as err "RHS error: bub() and beq() are misspecified"
		error 7102
	}
	if ("`A_array1'" == "None"  &        "`A_array2'" == "None")              {
		di as err "LHS error: aub() and aeq() are misspecified"
		error 7102
	}
	python: `CLSP', `warnings', `error' =   _(None, False,                  ///
	                                           fun=lppinv,                  ///
	                                      **dict(c=None,                    ///
	                                          A_ub=`A_array1',              ///
	                                          A_eq=`A_array2',              ///
	                                          b_ub=`b_array1',              ///
	                                          b_eq=`b_array2',              ///
	                                  non_negative=`nonnegative',           ///
	                                        bounds=_b(`lowerbound',         ///
	                                                  `upperbound'),        ///
	                                 replace_value=`replacevalue',          ///
	                                    slack_sign=`slacksign',             ///
	                                         scale=`scale',                 ///
	                                             r=`r',                     ///
	                                             Z=`Z_array',               ///
	                                         rcond=`rcond',                 ///
	                                     tolerance=`tolerance',             ///
	                               iteration_limit=`iterationlimit',        ///
	                                         final=`final',                 ///
	                                         alpha=`alpha',                 ///
	                                        solver=`solver',                ///
	                                cond_tolerance=`condtolerance'          ///
	                                                              `cvxopt'))
	python:         `warnings' = [SFIToolkit.displayln('{txt}note: '+k    ) ///
	                              for k in dict.fromkeys(str(w.message    ) ///
	                              for w in `warnings'                     )]
	python:                       Macro.setLocal("`error'", `error'       )
	if "``error''"  != ""                                                     {
		di as err   "``error''"
		exit 7102
	}
	mata: st_eclear()                                  // store results
	eret post,         esample(`touse')
	qui  count   if    e(sample)
	eret sca N      =  r(N)
	_storeall `CLSP'
	eret loc cmdline   lppinv  `0'
	eret loc cmd       lppinv
	eret loc estat_cmd lppinv estat
	eret loc title     LPPinv estimation
	python:  del   `warnings', `error'
	mata: st_global("s(clsp)","`CLSP'" )
	_summary, noread								   // display, store r()
end

program define _storeall, eclass
	version 16.0
	args CLSP
	// scalars, macros and matrices of the fitted object in e()
	foreach  s   in    iteration_limit r r_max rcond tolerance alpha rank	///
					   rho residual kappaC kappaB kappaA rmsa rmsa_failures	///
					   r2_partial nrmse nrmse_partial nrmse_ttest_failures	///
					   slack_sign scale                                       {
		loc  code             "`CLSP'.`s'"
		_store  `s',   py(`code'       ) r(e) t(scalar)
	}
	foreach  s   in    tol_v kkt_error bound_error eq_error                   {
		loc  code             "`CLSP'.status.get('`s'')"
		_store  `s',   py(`code'       ) r(e) t(scalar)
	}
	loc  code "int(`CLSP'.fixed.sum()) if `CLSP'.fixed is not None else 0"
	_store   n_fixed,  py(`code'       ) r(e) t(scalar)
	loc  code "`CLSP'.cond_tolerance"
	loc  code "`code' if `code' is not None else 1e-14"
	_store   cond_tolerance, py(`code' ) r(e) t(scalar)
	foreach  s   in    final seed distribution                                {
		loc  code   =  cond(! inlist("`s'", "distribution"      ),			///
							  "`CLSP'.`s'",									///
							  "`CLSP'.`s'.__code__.co_names[-1]")
		_store  `s',   py(`code', True ) r(e) t(macro )
	}
	foreach  s   in    step1 rho final solver retry polish                    {
		loc  name   =  cond("`s'" == "rho",   "rho_source",					///
					   cond("`s'" == "final", "final_status", "`s'"))
		loc  code             "`CLSP'.status.get('`s'')"
		_store  `name', py(`code', True ) r(e) t(macro )
	}
	foreach  s   in    A C_idx b Z zhat0 zhat z x y sv_discarded x_lb x_ub	///
					   rmsa_i rmsa_dkappaC rmsa_dkappaB rmsa_dkappaA		///
					   rmsa_dnrmse rmsa_dzhat rmsa_dz rmsa_dx nrmse_ttest	///
					   z_lower z_upper x_lower x_upper y_lower y_upper        {
		loc  code             "_f(`CLSP'.`s')"
		_store  `s',   py(`code'       ) r(e) t(matrix)
	}
	python:  Macro.setGlobal("e(clsp)", _dump(`CLSP')) /* the fit for estat */
end

program define _estat, eclass
	version 16.0
	tempname tmp warnings error
	// require a result of lppinv in e()
	cap conf mat e(z)
	if _rc {
		di as err "results of lppinv not found"
		exit 301
	}
	// syntax
	syntax																	///
	[anything], [															///
		RESET THRESHold(real 0) BAR HBAR MATrix(name) NCOLs(int 1)			///
		SAMPLEsize(int 50) SEED(int -1) DISTribution(string) PARTial		///
		SIMulate Level(cilevel)												///
	]
	// check the options and convert them to arguments of the CLSP methods
	if ("`anything'"                                         == "")           {
		di as err "subcommand required"
		exit 321
	}
	if (`threshold'                          <  0)                            {
		di as err "threshold() must be non-negative"
		exit 198
	}
	if ("`bar'"               != "" & "`hbar'"               != "")           {
		di as err "must specify either bar or hbar option"
		exit 198
	}
	loc   reset          =cond("`reset'"       != "",        "True", "False")
	loc   matrix         =cond("`matrix'"      != "",    "`matrix'","rmsa_i")
	loc   seed           =cond( `seed'         >=  0,      "`seed'",  "None")
	loc   distribution   =cond("`distribution'"!= "",                       ///
												  "'`distribution''", "None")
	loc   partial        =cond("`partial'"     != "",        "True", "False")
	loc   simulate       =cond("`simulate'"    != "",        "True", "False")
	// row-deletion correlogram of the constraint rows (CLSP.corr())
	if  ustrregexm( `"`anything'"',                "^corr",      1)           {
		_read
		python:  `tmp', `warnings', `error' = _(None, False,                ///
		                                         fun=`s(clsp)'.corr,        ///
		                                **dict(reset=`reset',               ///
		                                   threshold=`threshold'          ))
		python:         `warnings' = [SFIToolkit.displayln('{txt}note: '+k) ///
		                              for k in dict.fromkeys(str(w.message) ///
		                              for w in `warnings'                 )]
		python:                       Macro.setLocal("`error'", `error'   )
		if "``error''"  != ""												  {
			di as err      "``error''"
			exit 7102
		}
		loc CLSP            `s(clsp)'				   // store results
		_storeall `CLSP'
		python:  del   `warnings', `error'
		mata: st_global("s(clsp)","`CLSP'" )
		_summary, noread							   // display, store r()
		if "`bar'"      != ""  |											///
		   "`hbar'"     != ""                                                 {
			loc b        = cond("`bar'" != "",    "bar", "hbar")
			tempname f
			mkf     `f'
			frame   `f':   qui svmat    e(`matrix'), n(`matrix')
			frame   `f':   qui g constraint    = _n
			frame   `f':   if `: colsof e(`matrix')' < 2 ren `matrix'* `matrix'
			loc j    = 1							   // plot result
			frame   `f':   foreach var of varl               `matrix'*        {
				graph `b' `var', over(constraint) title("`var'")			///
								 name(_lppinv`j', replace) nodraw
				loc  g "`g' _lppinv`j'"
				loc  ++j
			}
			graph combine   `g', cols(`ncols'   )							///
								 name(`matrix', replace) nodraw
			graph drop      `g'
			graph display   `matrix'
		}
		exit 0
	}
	// bootstrap or Monte Carlo t-test of the NRMSE (CLSP.ttest())
	if  ustrregexm( `"`anything'"',                "^ttest",     1)           {
		_read
		python:  `tmp', `warnings', `error' = _(None, False,                ///
		                                         fun=`s(clsp)'.ttest,       ///
		                                **dict(reset=`reset',               ///
		                                 sample_size=`samplesize',          ///
		                                        seed=`seed',                ///
		                                distribution=`distribution',        ///
		                                     partial=`partial',             ///
		                                    simulate=`simulate'           ))
		python:         `warnings' = [SFIToolkit.displayln('{txt}note: '+k) ///
		                              for k in dict.fromkeys(str(w.message) ///
		                              for w in `warnings'                 )]
		python:                       Macro.setLocal("`error'", `error'   )
		if "``error''"  != ""												  {
			di as err      "``error''"
			exit 7102
		}
		loc CLSP            `s(clsp)'				   // store results
		_storeall `CLSP'
		if "`distribution'"          != "None"								///
		mata: st_global("e(distribution)", subinstr("`distribution'","'","",.))
		tempname f
		mkf     `f'
		frame   `f':   qui svmat    e(nrmse_ttest), n(nrmse_ttest)
		frame   `f':   ren            nrmse_ttest*    nrmse_ttest
		frame   `f':   qui sum
		loc t   `r(N)' `r(mean)' `r(sd)'									///
				`=cond("`partial'" == "True",e(nrmse_partial),e(nrmse))'
		python:  del   `warnings', `error'
		mata: st_global("s(clsp)","`CLSP'" )
		_summary, noread							   // display, store r()
		if `: word 1 of `t'' > 1 & real("`: word 4 of `t''") < .			///
		ttesti  `t', l(`level')						   // print ttest
		exit 0
	}
	di as err "{bf:estat `anything'} not valid"
	exit 321
end

program define _read, sclass
	version 16.0
	tempname tmp
	// the fitted object from e(clsp)
	cap python:     `tmp'      = _load(Macro.getGlobal('e(clsp)'))
	if _rc {
		di as err "results of lppinv not found"
		exit 301
	}
	cap sret loc clsp   `tmp'						   // store object
end

program define _reorder, eclass
	version 16.0
	loc rows =  e(C_idx)[1, 1]
	loc cols =  e(C_idx)[1, 2]
	// e(): hide the internal results, label the rows and columns of the
	// matrices (C/S/M blocks)
	foreach  s   in    N iteration_limit r r_max rcond tolerance			///
					   cond_tolerance alpha rank rho residual kappaC kappaB ///
					   kappaA rmsa rmsa_failures r2_partial nrmse			///
					   nrmse_partial nrmse_ttest_failures slack_sign scale  ///
					   n_fixed tol_v kkt_error bound_error eq_error           {
		cap mata:      st_numscalar("e(`s')",      st_numscalar("e(`s')"),  ///
									anyof(("iteration_limit", "r_max",		///
										   "tol_v", "rmsa_failures",		///
										   "nrmse_ttest_failures"), "`s'")	///
									?      "hidden" :"visible"          )
	}
	foreach  s   in    distribution seed final step1 rho_source             ///
					   final_status solver retry polish clsp title			///
					   estat_cmd cmd cmdline                                  {
		cap mata:         st_global("e(`s')",         st_global("e(`s')"),  ///
									anyof(("clsp"),              "`s'" )    ///
									?      "hidden" :"visible"          )
	}
	foreach  s   in    y_upper y_lower x_upper x_lower z_upper z_lower		///
					   nrmse_ttest rmsa_dx rmsa_dz rmsa_dzhat rmsa_dnrmse	///
					   rmsa_dkappaA rmsa_dkappaB rmsa_dkappaC rmsa_i x_ub	///
					   x_lb sv_discarded y x z zhat zhat0 Z rhs C_idx A       {
		cap conf mat e(`s')
		if      _rc                   continue
		mata:             st_matrix("e(`s')",         st_matrix("e(`s')"),  ///
									anyof(("Z","rhs","C_idx","A",			///
										   "sv_discarded"),"`s'") |			///
									ustrregexm("`s'","(rmsa|ttest)",   1)   ///
									?      "hidden" :"visible"          )
		loc     x     ""
		if      inlist(  "`s'",            "x","x_lower","x_upper"      )	///
		loc     x     =   cond(colsof(e(`s')) == 1, `","`s'""', "skip")
		if               "`x'" == "skip"  continue /* skip if non-vector     */
		if      inlist(  "`s'", "sv_discarded", "x_lb", "x_ub"          )	///
		continue
		if      matmissing(e(`s')) & rowsof(e(`s')) * colsof(e(`s')) == 1	///
		continue                                   /* skip if empty          */
		mata:   tmp =           st_matrixrowstripe("e(`s')"             )
			 if inlist(  "`s'", "A","rhs"                               )	///
		mata:   tmp[.,          1] =             J( rows(tmp),    1, "M");  ///
			    if (`rows') tmp[1..`rows', 1] =  J(`rows',        1, "C");;
		else if inlist(  "`s'", "C_idx"                                 )	///
		mata:   tmp =                             ("",               "C");
		else if inlist(  "`s'", "Z","zhat","zhat0","z","z_lower",           ///
								"z_upper"                            `x')	///
		mata:   tmp[.,          1] =             J( rows(tmp),    1, "S");  ///
			    if (`cols') tmp[1..`cols', 1] =  J(`cols',        1, "C");;
		else if inlist(  "`s'", "y","y_lower","y_upper"                 )	///
		mata:   tmp[.,          1] =             J( rows(tmp),    1, "S");
		mata:                   st_matrixrowstripe("e(`s')",                ///
			                    /* row    stripes     */ tmp            )
		mata:   tmp =           st_matrixcolstripe("e(`s')"             )
			 if inlist(  "`s'", "A","Z"                                 )	///
		mata:   tmp[.,          1] =             J( rows(tmp),    1, "S");  ///
			    if (`cols') tmp[1..`cols', 1] =  J(`cols',        1, "C");;
		else if inlist(  "`s'", "C_idx"                                 )	///
		mata:   tmp =                             ("","rows")\("","cols");
		else																///
		mata:   tmp =                             ("",             "`s'");
		mata:                   st_matrixcolstripe("e(`s')",                ///
			                    /* column stripes     */ tmp            )
	}
	// r(): the summary macros and the min, max, mean and sd of the bands
	// and of the correlogram
	foreach  s   in    inverse x_bounds                                       {
		mata:             st_global("r(`s')",         st_global("r(`s')"))
	}
	foreach  s   in    y_upper y_lower x_upper x_lower z_upper z_lower		///
					   rmsa_dx rmsa_dz rmsa_dzhat rmsa_dnrmse rmsa_dkappaA	///
					   rmsa_dkappaB rmsa_dkappaC rmsa_i                       {
		mata:             st_matrix("r(`s')",         st_matrix("r(`s')"))
		cap conf mat r(`s')
		if _rc   continue
		if colsof(r(`s')) != 4 {                 /* drop if empty            */
			mata:         st_matrix("r(`s')",                       J(0,0,.))
			continue
		}
		mata:                   st_matrixrowstripe("r(`s')",  ("","`s'" ))
		mata:                   st_matrixcolstripe("r(`s')",                ///
			                                      ("","min" )\("","max" )\  ///
			                                      ("","mean")\("","sd"  ))
	}
end

program define _store, eclass
	version 16.0
	tempname tmp
	// syntax
	syntax name, PYthon(string asis) Result(string) Type(string)
	loc result =             substr(strlower("`result'"),             1, 1)
	loc type   =          strproper(strlower("`type'"                    ))
	// store a Python value as a scalar, macro or matrix in e() or r()
	mata:     st_local("_type",    ("scalar",      "local",   "matrix"   )[ ///
		               selectindex(("Scalar",      "Macro",   "Matrix"   )  ///
		                           :==                          "`type'")])
	mata:     st_local("_attr",    ("setValue",    "setLocal", "store"   )[ ///
		               selectindex(("Scalar",      "Macro",   "Matrix"   )  ///
		                           :== "`type'"                         )])
	mata:     st_local("_fun",     ("numscalar",   "global",  "matrix"   )[ ///
		               selectindex(("Scalar",      "Macro",   "Matrix"   )  ///
		                           :==                          "`type'")])
	if       "`namelist'" == "rcond"										///
	cap python:      Macro.setLocal("python",  str(-1 if         `python'   ///
		                                           is True  else `python'))
	cap python:      `type'.`_attr'('`tmp'',                  _( `python'))
	if _rc																	///
	mata:    st_`_fun'(   "`result'(`namelist')",  .                      )
	if       "`namelist'" == "b"                   loc namelist  "rhs"
	if       "`namelist'" == "C_idx"  |										///
			 "`result'"   == "r"											///
	mata:    st_matrix(   "`tmp'",                    st_matrix("`tmp'" )')
	mata:    st_`_fun'(   "`result'(`namelist')",                           ///
		     st_`=cond(   "`_fun'"!="global","`_fun'","local")'("`tmp'" ) )
end

program define _summary, sclass
	version 16.0
	tempname tmp warnings error
	if "`1'" == ""    _read
	python:  `tmp', `warnings', `error' = _(None, False,                    ///
	                                         fun=`s(clsp)'.summary,         ///
	                              **dict(display=False                    ))
	python:         `warnings' = [SFIToolkit.displayln('{txt}note: '+k)     ///
		                          for k in dict.fromkeys(str(w.message)     ///
		                          for w in `warnings'                     )]
	python:                       Macro.setLocal("`error'", `error'       )
	if "``error''"  != ""                                                     {
		di as err      "``error''"
		exit 7102
	}
	mata:    st_rclear()                               // store results
	foreach  s   in    inverse x_bounds                                       {
		loc  code      "`tmp'['`s'']"
		cap _store `s', py(`code', True ) r(r) t(macro )
	}
	foreach  s   in    rmsa_i rmsa_dkappaC rmsa_dkappaB rmsa_dkappaA		///
					   rmsa_dnrmse rmsa_dzhat rmsa_dz rmsa_dx				///
					   z_lower z_upper x_lower x_upper y_lower y_upper        {
		loc  code      "_f(`tmp'['`s''])"
		cap _store `s', py(`code'       ) r(r) t(matrix)
	}
	foreach  v   in           `s(clsp)' `tmp' `warnings' `error'              {
		cap  python:    del   `v'
	}
	cap sret loc clsp  ""
	_reorder
	loc p  "partial"
	di as  res  _n "Estimator Configuration:"		   // print results
	mata:  display(_sprint("Generalized inverse",  st_global("r(inverse)"  )))
	mata:  display(_sprint("Iterations (r)",  _int(st_numscalar("e(r)"     ))))
	mata:  display(_sprint("Tolerance",         st_numscalar("e(tolerance)")))
	mata:  display(_sprint("Final correction",     st_global("e(final)"    )))
	mata:  display(                                usubinstr(               ///
				  _sprint("Regularization (a)", st_numscalar("e(alpha)")),  ///
				  "(a)",  "(α)",  .                                         ))
	if "`e(retry)'" != "" & "`e(retry)'" != "None"							///
	mata:  display(_sprint("Step 2 retry",         st_global("e(retry)"    )))
	mata:  display(_sprint("Bounds (x)",           st_global("r(x_bounds)" )))
	mata:  display(_sprint("Slack sign (S ≥ 0)",  ("False","True")[         ///
		                                   st_numscalar("e(slack_sign)") + 1]))
	mata:  display(_sprint("Column scaling",      ("False","True")[         ///
		                                   st_numscalar("e(scale)"     ) + 1]))
	mata:  display(_sprint("Fixed variables", _int(st_numscalar("e(n_fixed)"))))
	di as  res  _n "Numerical Stability:"
	mata:  display(_sprint("kappaC",            st_numscalar("e(kappaC)"   )))
	mata:  display(_sprint("kappaB",            st_numscalar("e(kappaB)"   )))
	mata:  display(_sprint("kappaA",            st_numscalar("e(kappaA)"   )))
	mata:  display(_sprint("rank",            _int(st_numscalar("e(rank)"  ))))
	cap conf sca e(rmsa)
	loc corr = ! _rc
	if `corr' loc corr = e(rmsa) < .
	if `corr'																///
	mata:  display(_sprint("rmsa",              st_numscalar("e(rmsa)"     )))
	if `corr'																///
	foreach s in   rmsa_i rmsa_dkappaC rmsa_dkappaB rmsa_dkappaA			///
				   rmsa_dnrmse rmsa_dzhat rmsa_dz rmsa_dx                     {
		mata: display(_sprint(usubstr("`s'", 6, .), st_matrix("r(`s')"     )))
	}
	di as  res  _n "Goodness of Fit:"
	mata:  display(_sprint("r2_`p'",            st_numscalar("e(r2_`p')"   )))
	mata:  display(_sprint("nrmse",             st_numscalar("e(nrmse)"    )))
	mata:  display(_sprint("nrmse_`p'",         st_numscalar("e(nrmse_`p')")))
	cap conf mat r(z_lower)
	if ! _rc																///
	foreach s in   z_lower z_upper x_lower x_upper y_lower y_upper            {
		mata: display(_sprint("`s'",               st_matrix("r(`s')"      )))
	}
end

* Mata code ***************
version 16.0

loc RS           real scalar
loc SS           string scalar
loc TR           transmorphic rowvector

mata:
mata set matastrict on

`SS' _sprint(`SS' l,    `TR' v)
{
    `SS'  t
    t     = l + ":"                                     /* pad by characters */
    if (orgtype(v) == "scalar")
    return("  {txt}" + t + max((0, 20 - ustrlen(t))) * " "                    +
             "{res}" + sprintf( "%16s", _format(v,    10)))
    else
    return("  {txt}" + t + max((0, 16 - ustrlen(t))) * " " +  "min="          +
             "{res}" + sprintf( "%10s", _format(v[1], 10))                    +
           "  {txt}"                             +  "max="                    +
             "{res}" + sprintf( "%10s", _format(v[2], 10))                    +
           "  {txt}"                             + "mean="                    +
             "{res}" + sprintf( "%10s", _format(v[3], 10))                    +
           "  {txt}"                             +   "sd="                    +
             "{res}" + sprintf( "%10s", _format(v[4], 10)))
}
`SS' _int(`RS' x)
{
    return(x < . ? strofreal(x, "%21.0f") : ".")    /* counts as integers    */
}
`SS' _format(`TR' x, |  `RS' w)
{
    `RS'  dp, ep
    `SS'  fixed
    w     = w != . ? w : 10
    dp    = max((3, trunc(w / 2) - 1))
    ep    = max((2, dp           - 1))

    if (isstring(x)) return(sprintf("%"+strofreal(w)+"s",                   x))
    fixed =                 sprintf("%"+strofreal(w)+"."+strofreal(dp)+"f", x)
    if ( missing(x)) return(sprintf("%"+strofreal(w)+"."+strofreal(dp)+"f", .))
    if ( !  (abs(x)  >= 10^(-(dp + 1))      & abs(x)    <  10^(w - dp)      &
          strlen(fixed)    <=      w))
                     return(sprintf("%"+strofreal(w)+"."+strofreal(ep)+"e", x))
    else             return(fixed)
}
end

* Python 3 code ***********
version 16.0
python:
# Stata Function Interface
from sfi import  Data, Macro, Matrix, Scalar, SFIToolkit
# Python Modules
from   warnings  import catch_warnings, simplefilter
from   itertools import zip_longest
from   pickle    import dumps,   loads, HIGHEST_PROTOCOL
from   base64    import b64encode,      b64decode
from   bz2       import compress,       decompress
try:
    from   numpy  import nan, inf, array, ndarray, float64, random, isfinite, \
                         where, isnan
    import clsp   as _clsp
    from   clsp   import CLSP
    import lppinv as _lppinv
    from   lppinv import lppinv
    if  min(tuple(int(v) for v in m.__version__.split('.')[:2])
            for m in (_clsp, _lppinv)) < (5, 1):
        raise ImportError
except:
    SFIToolkit.errprint('pylppinv 5.1.0 or later (with pyclsp 5.1.0 or '
                        'later) not found; install from PyPI')
    SFIToolkit.error(7102)

def _(x, flag=False, fun=None, **kwargs):              # x for Stata, or fun()
                                                       # with warnings caught
    if  fun is None:
        return  (str(x)           if flag                         else
                 float('nan')     if x is None  or (isinstance(x, ndarray)
                                                and x.size  == 0) else
                 x.reshape(-1, 1) if               (isinstance(x, ndarray)
                                                and x.ndim  == 1) else
                 array([a.ravel() for  a in x],             dtype=float64)
                                  if                isinstance(x, list   )
                                  and           all(isinstance(a, ndarray)
                                  for  a in x)                    else
                 list(x.values()) if                isinstance(x, dict   )
                                                                  else  x)
    else:
        result, warnings, error = None, [], ''
        with catch_warnings(record=True) as warnings:
            simplefilter('always')
            try:
                result = fun(**kwargs)
            except Exception as e:
                error  = str(   e)
        return  result, warnings, error

def _b(l, u):                                          # (lo, hi) pairs
    f      = lambda v: None if v is None or v != v else float(v)
    n      = max(len(l), len(u))                       # a single value
    l      = l * n if len(l) == 1 else l               # applies to all
    u      = u * n if len(u) == 1 else u               # variables
    bounds = [(f(a), f(b)) for a, b in zip_longest(l, u, fillvalue=None)]
    if  bounds == [(None, None)]:
        return None
    return bounds[0] if len(bounds) == 1 else bounds

def _i(x):                                             # b_ub missing: +inf
    x = array(x, dtype=float64).ravel()
    return where(isnan(x) | (x >= 8.988465674311579e+307), inf, x)

def _f(x):                                             # ±inf, nan: missing
    if  isinstance(x, dict):
        x = list(x.values())
    if  x is None:
        return None
    x = array(x, dtype=float64)
    return where(isfinite(x), x, nan)

def _dump(m):                                          # fitted state for e()
    d = {k: v for k, v in vars(m).items()
         if not (k in ('rng',) or k.startswith('_') or callable(v))}
    return b64encode(compress(dumps(d, protocol=HIGHEST_PROTOCOL), 9)).decode()

def _load(s):                                          # ... and back
    m = CLSP()
    m.__dict__.update(loads(decompress(b64decode(s))))
    m.rng = random.default_rng(m.seed)
    return m
end

program define _fullnumlist
	version 16.0
	/*
		numlist at full double precision: syntax checks the list as before,
		but its result keeps 13 significant digits, so each number is taken
		as typed, written with 18 significant digits (%25.17e: %25.17g
		dropped a digit, e.g. 1.2345678901234567e+19 became the next double)
		and kept as typed if that does not give the same double; a token
		that numlist expands (a range such as 0/5, or 1e400, a missing
		value) is expanded alone
	*/
	args lname list max
	if (`"`list'"' == "") exit
	loc 0 `", `lname'(`list')"'
	syntax , `lname'(numlist miss `=cond("`max'" != "", "max=`max'", "")')
	loc out
	foreach t of loc list {
		if      ustrregexm("`t'", "^\.[a-z]?$") loc out `out' `t'
		else if (real("`t'") < .)                                           {
			loc v  = strtrim(string(real("`t'"), "%25.17e"))
			if (real("`v'") != real("`t'")) loc v `t'
			loc out `out' `v'
		}
		else                                                                {
			cap numlist "`t'", miss
			if _rc                                                          {
				c_local `lname' ``lname''          // as numlist expands it
				exit
			}
			loc out `out' `r(numlist)'
		}
	}
	c_local `lname' `out'
end
