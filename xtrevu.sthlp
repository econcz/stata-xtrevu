{smcl}
{* *! version 1.2.0  09dec2026}{...}
{vieweralsosee "[TS] tsset" "help tsset"}{...}
{vieweralsosee "[XT] xtset" "help xtset"}{...}
{vieweralsosee "" "--"}{...}
{vieweralsosee "xtarimau" "help xtarimau"}{...}
{vieweralsosee "xtetsu" "help xtetsu"}{...}
{viewerjumpto "Syntax" "xtrevu##syntax"}{...}
{viewerjumpto "Description" "xtrevu##description"}{...}
{viewerjumpto "Methods" "xtrevu##methods"}{...}
{viewerjumpto "Postestimation" "xtrevu##postestimation"}{...}
{viewerjumpto "Remarks" "xtrevu##remarks"}{...}
{viewerjumpto "Examples" "xtrevu##examples"}{...}
{viewerjumpto "Stored results" "xtrevu##results"}{...}
{viewerjumpto "Warnings and troubleshooting" "xtrevu##warnings"}{...}
{viewerjumpto "Limitations" "xtrevu##limitations"}{...}
{viewerjumpto "What's new" "xtrevu##whatsnew"}{...}
{viewerjumpto "References" "xtrevu##references"}{...}

{title:Title}

{phang}
{cmd:xtrevu} {hline 2} Reversal of the order of the values of time series
and panel data variables, with estimation and prediction on the reversed
data

{title:Requirements}

{phang}
Stata 16 or later. No other packages are needed.

{marker syntax}{...}
{title:Syntax}

{p 8 17 2}
{cmdab:xtrevu}
{varlist}
{ifin}
[{cmd:,} {it:options}]
[{cmd::} {it:stata_cmd}]

{synoptset 35 tabbed}{...}
{synopthdr}
{synoptline}

{syntab:Order of the values}
{synopt :{opt replace}}Replace the variables of {it:varlist} by their
        reversed values.{p_end}
{synopt :{opt pref:ix(string)}}Keep the variables of {it:varlist} and store
        their reversed values in new variables named
        {it:prefix}{it:varname}.{p_end}

{syntab:Postestimation}
{synopt :{opt x:b(newvar)}}Store the linear prediction of {it:stata_cmd},
        computed on the reversed data, in {it:newvar}.{p_end}
{synopt :{opt r:esiduals(newvar)}}Store the residuals of
        {it:stata_cmd}.{p_end}
{synopt :{opt s:tdp(newvar)}}Store the standard errors of the linear
        prediction of {it:stata_cmd}.{p_end}
{synopt :{opt t:ype(type)}}Storage type of the new variables of {opt xb()},
        {opt residuals()} and {opt stdp()} (default {cmd:float}).{p_end}
{synopt :{opt force}}Overwrite the variables of {opt xb()},
        {opt residuals()} and {opt stdp()} if they exist.{p_end}
{synopt :{opt rest:ore}}Reverse the outputs (reversed variables,
        predictions and variables created by the wrapped commands) back to
        the original time order.{p_end}

{syntab:Wrapper}
{synopt :{opt pre:estimation(string)}}Command or program (defined with
        {cmd:program define}, possibly running several commands) run on the
        reversed data before {it:stata_cmd}.{p_end}
{synopt :{opt post:estimation(string)}}Command or program run on the
        reversed data after {it:stata_cmd}.{p_end}
{synoptline}
{p2colreset}{...}
{p 4 6 2}
You must {cmd:tsset} or {cmd:xtset} your data before using {cmd:xtrevu};
see {helpb tsset} and {helpb xtset}.{p_end}
{p 4 6 2}
At least one of {opt replace}, {opt prefix()} and {it:stata_cmd} must be
specified; {opt replace} and {opt prefix()} may not be combined;
{opt xb()}, {opt residuals()} and {opt stdp()} require {it:stata_cmd}.{p_end}
{p 4 6 2}
{it:stata_cmd} is any Stata command, e.g. an estimation command that
supports {cmd:predict} ({helpb regress}, {helpb arima}, {helpb xtreg}) or a
test ({helpb pperron}); it begins after the first colon outside quotes and
may contain colons itself, e.g. {cmd:by person:} or {cmd:quietly:}.{p_end}
{p 4 6 2}
See {ul:{bf:Postestimation}} for the results available after
{cmd:xtrevu}.{p_end}

{marker description}{...}
{title:Description}

{pstd}
{cmd:xtrevu} reverses the order of the values of the variables of
{it:varlist} within every panel (or within the time series, if the data are
not a panel): the first observation of a panel takes the value of the last
one, the second that of the last but one, and so on. With {opt replace},
the variables are overwritten; with {opt prefix()}, the reversed values are
stored in new variables.

{pstd}
With a colon command, {cmd:xtrevu} runs {it:stata_cmd} on the reversed data
and stores its linear prediction, residuals and standard errors of the
prediction ({opt xb()}, {opt residuals()}, {opt stdp()}). Commands of
{opt preestimation()} and {opt postestimation()} run before and after it,
and every variable they create is kept. With {opt restore}, all these
outputs are reversed back, so that they line up with the original time
order. Without {opt replace} and {opt prefix()}, the data are reversed only
for {it:stata_cmd}, in a preserved copy, and the variables of {it:varlist}
keep their values. {cmd:xtrevu} then displays a summary of the reversal
and stores it in {cmd:r()}, as {cmd:print()} of R's {cmd:panelrev()}.

{pstd}
In a reversed series, time runs backward: a lag of a reversed variable is a
lead of the original one, and a forecast of the reversed series is a
backcast of the original one. {cmd:xtrevu} thus estimates models backward
in time, e.g. to backcast observations before the sample or to compute
tests on the reversed series. It corresponds to {cmd:panelrev()} of the R
package {bf:rpanelrev} 1.1.0 and to the Python and Julia packages listed in
{ul:{bf:Remarks}}. The options {opt reverse} of {helpb xtarimau} and
{helpb xtetsu} use the same reversal.

{marker methods}{...}
{title:Methods}

{pstd}
{bf:Reversal.} Let {it:x}({it:i},{it:t}), {it:t} = 1, ..., {it:T_i}, be the
selected observations of panel {it:i} in the time order of {cmd:xtset}.
The reversed variable is

{p 8 8 2}
{it:x~}({it:i},{it:t}) = {it:x}({it:i},{it:T_i} + 1 {c -} {it:t}).

{pstd}
Reversing twice gives the original values.

{pstd}
{bf:Procedure.} {cmd:xtrevu} works as follows:

{phang2}{c -} the data are preserved, so that an error leaves them as
they were, also in their order;{p_end}
{phang2}{c -} the options are checked: the panel and time variables may not
be in {it:varlist}, the outputs must not exist (with {opt force}, the
predictions may replace existing or reversed variables), the predictions
must have distinct names that differ from the panel and time variables,
and the panel and time variables must not be missing;{p_end}
{phang2}{c -} the order of the observations and the observations selected
by {ifin} are recorded once, before {cmd:xtset} sorts the data and before
any value is reversed, so that {cmd:in} refers to the observations as they
are and a condition on a reversed variable cannot move values between
panels;{p_end}
{phang2}{c -} with {opt prefix()}, copies named
{it:prefix}{it:varname} are created, so that the original variables remain
available to the commands, as in R; the variables (or their copies) are
reversed within every panel (in Mata, by a function whose objects are
local, so that no Mata object of the user is created or dropped);
observations outside {ifin} and panels with a single selected observation
keep their values;{p_end}
{phang2}{c -} {opt preestimation()}, {it:stata_cmd} (with the note that
lags are to be read as leads) and {opt postestimation()} run on the
reversed data; they must keep the observations and the panel and time
variables (they may sort the data); with predictions, earlier estimates
are held, so that the predictions come from {it:stata_cmd};{p_end}
{phang2}{c -} if {it:stata_cmd} leaves {cmd:e(b)}, {cmd:predict} gives the
variables of {opt xb()}, {opt residuals()} and {opt stdp()}, all computed
before any is written, so that {opt xb()} with {opt force} may replace a
variable of the model, also a reversed one;{p_end}
{phang2}{c -} with {opt restore}, the outputs are reversed back within the
same panels and selection;{p_end}
{phang2}{c -} the preserved data are restored, the outputs are merged into
them observation by observation, and the original order of the
observations is kept; the sort order of the data is declared again unless
its variables were changed;{p_end}
{phang2}{c -} a summary is displayed and stored in {cmd:r()}.{p_end}

{pstd}
{bf:Predictions.} After a linear model {it:y~} = {it:x~}'{it:b} +
{it:e} estimated on the reversed data, {opt xb()} gives {it:x~}'{it:b},
{opt residuals()} {it:y~} {c -} {it:x~}'{it:b} and {opt stdp()}
sqrt({it:x~}'{it:V}{it:x~}), where {it:V} is the variance matrix of
{it:b}. For other commands, they are those of {cmd:predict} after the
command. With {opt restore}, they are reversed with the same permutation as
the data, so that the value of an observation is the prediction for that
observation.

{pstd}
{bf:Comparison with R.} The options correspond to the arguments of
{cmd:panelrev()} of {bf:rpanelrev}:

{p2colset 9 32 34 2}{...}
{p2col:{it:xtrevu}}{it:R's rpanelrev}{p_end}
{p2line}
{p2col:{it:varlist}}{cmd:vars}{p_end}
{p2col:{cmd:xtset} {it:panelvar timevar}}{cmd:dimensions}{p_end}
{p2col:{opt replace}, {opt prefix()}}{cmd:replace}, {cmd:prefix}{p_end}
{p2col:{ifin}}{cmd:rows}{p_end}
{p2col:{it:stata_cmd}}{cmd:estimate}, {cmd:formula}{p_end}
{p2col:{opt preestimation()}}{cmd:preestimation}{p_end}
{p2col:{opt postestimation()}}{cmd:postestimation}{p_end}
{p2col:{opt xb()}, {opt residuals()}, {opt stdp()}}{cmd:predict}{p_end}
{p2col:{opt force}}{cmd:overwrite}{p_end}
{p2col:{opt restore}}{cmd:restore}{p_end}
{p2col:{cmd:r()}}{cmd:attr(x, "panelrev")}, {cmd:print(x)}{p_end}
{p2line}
{p2colreset}{...}

{marker postestimation}{...}
{title:Postestimation}

{pstd}
The results of {it:stata_cmd} ({cmd:e()} or {cmd:r()}) remain after
{cmd:xtrevu} (its {cmd:r()} together with those of {cmd:xtrevu}, which
take precedence where the names coincide, e.g. {cmd:r(N)}), so
that {helpb estimates}, {cmd:estat} and the tests of the
command can be used. The data, however, are restored to the original order
(and the reversed variables of {opt prefix()} are kept), so that
{cmd:predict} after {cmd:xtrevu} applies the estimates to the variables
named in {cmd:e()} as they are then; to obtain the predictions on the
reversed data, use {opt xb()}, {opt residuals()} and {opt stdp()}.

{marker remarks}{...}
{title:Remarks}

{pstd}
{bf:Backcasting.} To backcast a series before its sample, add the
observations to be backcast with missing values ({helpb expand} or
{helpb tsappend} after reversing), estimate a model of the reversed series
on its own lags, which are leads of the original series, and store its
prediction with {opt xb()} and {opt restore} (see example 5). The options
{opt reverse} of {helpb xtarimau} and {helpb xtetsu} give backcasts of
ARIMA and exponential smoothing models directly, in {cmd:r(forecasts)}.

{pstd}
{bf:Commands that do not accept panels.} Some commands, e.g.
{helpb arima}, do not accept data with several panels ({it:sample may not}
{it:include multiple panels}). The condition of {cmd:xtrevu} only selects
the observations that are reversed; to estimate such a command in one
panel, give the condition to {it:stata_cmd} as well, or {cmd:tsset} the
single series.

{pstd}
{bf:Existing variables.} With {opt force}, the variables of {opt xb()},
{opt residuals()} and {opt stdp()} are replaced, also when they are
reversed variables or variables of {opt prefix()} (as R's
{cmd:overwrite = TRUE}), and keep their storage
type (a {cmd:double} variable receives a {cmd:float} prediction unless
{cmd:type(double)} is given); {opt type()} sets the precision of the
predictions. The variables of
{opt prefix()} must not exist; {cmd:xtrevu} lists those that do, as
{cmd:panelrev()} of R. Several group variables (e.g. country and sector)
can be combined into one panel variable with {helpb egen:egen group()}
before {cmd:xtset}.

{pstd}
{bf:Agreement with R.} The reversed variables, the estimates and the
predictions of the certification file {cmd:xtrevu_certification.do} agree
with {cmd:panelrev()} of {bf:rpanelrev} 1.1.0 to every printed digit (with
a relative tolerance of 1e-6, the precision of {cmd:float}
variables).

{pstd}
{bf:Equivalents in other languages.} The same procedure is available in R
({browse "https://github.com/econcz/rpanelrev":rpanelrev}; version 1.1.0
is needed, which is on GitHub while CRAN has 1.0.0), Python
({browse "https://github.com/econcz/pypanelrev":pypanelrev}) and Julia
({browse "https://github.com/econcz/PanelRev.jl":PanelRev.jl}, a port of
rpanelrev). They give the same reversed variables, coefficients and
predictions, e.g. for Example 4 (the first three firms of the Grunfeld
data):

{p 8 8 2}
R: {cmd:panelrev(d, c("invest", "mvalue"), c("company", "year"),}
{cmd:estimate = lm, formula = rev_invest ~ rev_mvalue, predict = c(xb =}
{cmd:"yhat", residuals = "e", stdp = "se"), restore = TRUE)}
{break}Python: {cmd:pr.panelrev(d, ["invest", "mvalue"], ["company",}
{cmd:"year"], estimate=smf.ols, formula="rev_invest ~ rev_mvalue",}
{cmd:predict={"xb": "yhat", "residuals": "e", "stdp": "se"},}
{cmd:restore=True)}
{break}Julia: {cmd:panelrev(d, ["invest", "mvalue"], ["company", "year"];}
{cmd:estimate = lm, formula = @formula(rev_invest ~ rev_mvalue), predict =}
{cmd:["xb" => "yhat", "residuals" => "e", "stdp" => "se"], restore =}
{cmd:true)}

{pstd}
Their READMEs contain similar examples with their output. The ARIMA and
exponential smoothing panels of {helpb xtarimau} and {helpb xtetsu} have
their equivalents in the packages {bf:rpanelauto}, {bf:pypanelauto} and
{bf:PanelAuto.jl}.

{marker examples}{...}
{title:Examples}

{pstd}
Examples 1 to 3 show the use of {cmd:xtrevu} with Stata data. Examples 4
and 5 reproduce {cmd:panelrev()} of R; the lines {cmd:* in R:} show the
call of {cmd:panelrev()} that gives the same results, and the comments
below them the results of R ({bf:rpanelrev} 1.1.0) and of
{cmd:xtrevu}.

        * Example 1: reversing a time series
        * sample (life expectancy in the U.S., 1900-1999)
        {cmd:. sysuse uslifeexp, clear}
        {cmd:. tsset year}

        * new variable r_le with the reversed values of le
        {cmd:. xtrevu le, prefix(r_)}
        {cmd:. list year le r_le if inlist(year, 1900, 1999)}
        * r_le: 76.7 in 1900 (the value of 1999), 47.3 in 1999

        * reversing twice gives the original values
        {cmd:. xtrevu r_le, replace}
        {cmd:. assert r_le == le}

        * only the years from 1950 are reversed; earlier years keep their
        * values
        {cmd:. xtrevu le if year >= 1950, prefix(r50_)}
        {cmd:. list year le r50_le if inlist(year, 1949, 1950, 1999)}
        * r50_le: 76.7 in 1950 (the value of 1999), 68.2 in 1999

        * Example 2: a test on the reversed series
        * sample (U.S. GNP, quarterly, 1967-2002)
        {cmd:. sysuse gnp96, clear}

        * Phillips-Perron test on the original and on the reversed series
        {cmd:. pperron gnp96}
        * Z(t) = 2.657
        {cmd:. xtrevu gnp96: pperron gnp96}
        * Z(t) = -3.123: lags of the reversed series are leads of gnp96

        * Example 3: panel data, wrapped commands and predictions
        * sample (calories consumed by three people, 2002)
        {cmd:. sysuse xtline1, clear}

        * random-effects regression on the reversed calories, after a
        * summary of the reversed variable; fitted values kept in fit
        {cmd:. xtrevu calories, prefix(r_) }{...}
{cmd:preestimation(summarize r_calories) xb(fit): xtreg r_calories day}
        * coefficient of day -0.2992; fit has mean 3858.819

        * a variable created by preestimation() is kept: with restore, lead
        * holds the leads of calories, created as lags of the reversed series
        {cmd:. xtrevu calories, }{...}
{cmd:preestimation(generate double lead = L.calories) restore: }{...}
{cmd:regress calories lead}
        * coefficient of lead 0.9680
        {cmd:. assert lead == F.calories if !missing(lead)}

        * an existing variable of xb() is replaced only with force
        {cmd:. capture noisily xtrevu calories, xb(fit): regress calories day}
        * option force required ... (r(198))
        {cmd:. xtrevu calories, xb(fit) force: regress calories day}

        * a subsample: the years from 1940 of every firm (Grunfeld data)
        {cmd:. webuse grunfeld, clear}
        {cmd:. xtrevu invest if year >= 1940, prefix(r40_)}
        {cmd:. list company year invest r40_invest if company == 1 & }{...}
{cmd:inrange(year, 1939, 1941)}
        * company 1: 330.8 in 1939 (kept), 1486.7 in 1940, 1304.4 in 1941

        * Example 4: regression on the reversed data, as panelrev() in R
        * sample (Grunfeld data, the first three firms)
        {cmd:. webuse grunfeld, clear}
        {cmd:. keep if company <= 3}

        * in R: panelrev(d, c("invest", "mvalue"), c("company", "year"),
        *   estimate = lm, formula = rev_invest ~ rev_mvalue,
        *   predict = c(xb = "yhat", residuals = "e", stdp = "se"),
        *   restore = TRUE)
        {cmd:. xtrevu invest mvalue, prefix(rev_) xb(yhat) residuals(e) }{...}
{cmd:stdp(se) restore: regress rev_invest rev_mvalue}
        * R and xtrevu: coefficients -65.2923 (constant) and 0.1597
        {cmd:. list company year rev_invest yhat e se in 1/3}
        * company 1, 1935: yhat 426.2011, e -108.6011, se 26.6778
        * (with restore, rev_invest is invest again)

        * Example 5: backcasting the year before the sample
        * sample (Grunfeld data, the first three firms, with 1934 added)
        {cmd:. webuse grunfeld, clear}
        {cmd:. keep if company <= 3}
        {cmd:. expand 2 if year == 1935, generate(new)}
        {cmd:. replace year = 1934 if new}
        {cmd:. replace invest = . if new}
        {cmd:. drop new}
        {cmd:. xtset company year}

        * in R: panelrev(d, "invest", c("company", "year"),
        *   preestimation = <lag of rev_invest>, estimate = lm,
        *   formula = rev_invest ~ lag_rev, predict = c(xb = "backcast"),
        *   restore = TRUE)
        {cmd:. xtrevu invest, prefix(r_) xb(backcast) restore: }{...}
{cmd:regress r_invest L.r_invest}
        * R and xtrevu: coefficients 42.4501 (constant) and 0.8172
        {cmd:. list company year invest backcast if year <= 1935}
        * backcasts for 1934: 301.9995, 213.9848 and 69.5001

        * the summary of the reversal and the results of the regression
        {cmd:. return list}
        {cmd:. estimates replay}

{marker results}{...}
{title:Stored results}

{pstd}
{cmd:xtrevu} stores the following in {cmd:r()}, in addition to the
{cmd:r()} of {it:stata_cmd} and {opt postestimation()}; the {cmd:e()} of
{it:stata_cmd} remain as well:

{synoptset 23 tabbed}{...}
{p2col 5 23 26 2: Scalars}{p_end}
{synopt:{cmd:r(N)}}number of observations{p_end}
{synopt:{cmd:r(N_g)}}number of panels{p_end}
{synopt:{cmd:r(N_reversed)}}number of observations selected by {ifin} and
        reversed{p_end}

{p2col 5 23 26 2: Macros}{p_end}
{synopt:{cmd:r(cmd)}}{cmd:xtrevu}{p_end}
{synopt:{cmd:r(varlist)}}the variables of {it:varlist}{p_end}
{synopt:{cmd:r(stored)}}the variables holding the reversed values (with
        {opt replace} or {opt prefix()}){p_end}
{synopt:{cmd:r(predictions)}}the predictions, e.g. {cmd:xb=yhat}{p_end}
{synopt:{cmd:r(outputs)}}all variables written to the data{p_end}
{synopt:{cmd:r(restored)}}the outputs reversed back, with
        {opt restore}{p_end}
{synopt:{cmd:r(panelvar)}}the panel variable (empty for a time
        series){p_end}
{synopt:{cmd:r(timevar)}}the time variable{p_end}
{p2colreset}{...}

{pstd}
It creates or changes the following variables:

{synoptset 23 tabbed}{...}
{p2col 5 23 26 2: Variables}{p_end}
{synopt:{it:varlist}}reversed values, with {opt replace}{p_end}
{synopt:{it:prefix}{it:varname}}reversed values, with {opt prefix()}{p_end}
{synopt:{it:xb}, {it:residuals}, {it:stdp}}predictions of {it:stata_cmd}
        on the reversed data{p_end}
{synopt:{it:other}}variables created by {opt preestimation()},
        {it:stata_cmd} or {opt postestimation()}{p_end}
{p2colreset}{...}

{pstd}
With {opt restore}, all of them are in the original time order.

{marker warnings}{...}
{title:Warnings and troubleshooting}

{pstd}
{cmd:xtrevu} checks its options before it changes the data. It stops with
an error message in the following cases:

{phang2}{c -} {it:something required} (r(100)): no variable is
given;{p_end}
{phang2}{c -} {it:must specify either replace/prefix option or a :}
{it:command} (r(198)): add {opt replace}, {opt prefix()} or a colon
command;{p_end}
{phang2}{c -} {it:xb(), residuals() and stdp() require a : command}
(r(198)): the predictions need {it:stata_cmd};{p_end}
{phang2}{c -} {it:option force required for xb(), residuals() and stdp()}
{it:to overwrite existing variables} (r(198)): a prediction names an
existing variable or a reversed one; add {opt force} or choose new
names;{p_end}
{phang2}{c -} {it:options replace and prefix() may not be combined}
(r(198)): choose one of them;{p_end}
{phang2}{c -} {it:the following output variables already exist: ...}
(r(110)): variables of {opt prefix()} exist; drop them or choose another
prefix;{p_end}
{phang2}{c -} {it:the names of the outputs must be distinct and differ}
{it:from the panel and time variables} (r(198)): e.g. {opt xb()} and
{opt residuals()} name the same variable, or a prediction names the panel
or time variable;{p_end}
{phang2}{c -} {it:the panel and time variables of xtset may not be}
{it:reversed} (r(198)): remove them from {it:varlist};{p_end}
{phang2}{c -} {it:the panel or time variable of xtset has missing values}
(r(459)): drop or fill those observations;{p_end}
{phang2}{c -} {it:preestimation() and postestimation() must keep the}
{it:observations and the panel and time variables} (r(459)): do not drop
or add observations, nor change those variables, in the wrapped
commands;{p_end}
{phang2}{c -} {it:xb(), residuals() and stdp() require estimates e(b)}
(r(301)): {it:stata_cmd} posted no estimates; the earlier estimates are
restored;{p_end}
{phang2}{c -} the errors of {cmd:xtset} (e.g. r(459)): the data are not
{cmd:tsset} or {cmd:xtset};{p_end}
{phang2}{c -} the errors of {it:stata_cmd}, {opt preestimation()} and
{opt postestimation()}, e.g. {it:sample may not include multiple panels}
(r(459)) of {helpb arima} with panel data (see {ul:{bf:Remarks}}); the
data are then restored unchanged;{p_end}
{phang2}{c -} {it:reversal of varlist failed}: the outputs could not be
merged into the data.{p_end}

{pstd}
Before {it:stata_cmd}, {cmd:xtrevu} prints the note
{it:all lags should be interpreted as leads}.

{marker limitations}{...}
{title:Limitations}

{phang}{c -} {bf:Gaps.} The values are reversed by observation, in the time
order of each panel: with gaps in the time variable, the reversed series
mirrors the observations, not the calendar. Fill the gaps first
({helpb tsfill}) if the calendar matters.{p_end}

{phang}{c -} {bf:Predictions.} {opt xb()}, {opt residuals()} and
{opt stdp()} are computed by {cmd:predict} and therefore need a command
that leaves {cmd:e(b)}; they are those of {cmd:predict} for the command,
e.g. of the differenced series for {helpb arima} with {it:d} > 0.{p_end}

{phang}{c -} {bf:Interpretation.} Models of the reversed data are
estimated backward in time; their lags are leads, and their dynamics need
not equal those of the original series, except for models that are
reversible, e.g. Gaussian ARMA models.{p_end}

{marker whatsnew}{...}
{title:What's new in version 1.2.0}

{pstd}
Version 1.2.0 aligns {cmd:xtrevu} with {cmd:panelrev()} of R and documents
it in detail:

{p 8 10 2}
- new option {opt restore}, which reverses the outputs back to the original
time order;{p_end}
{p 8 10 2}
- every variable created by {opt preestimation()}, {it:stata_cmd} or
{opt postestimation()} is kept, and {opt preestimation()} and
{opt postestimation()} also run without a colon command;{p_end}
{p 8 10 2}
- {ifin} is evaluated once, before any value is reversed, and the reversal
no longer creates or drops the Mata objects {cmd:i}, {cmd:v} and {cmd:x}
of the user;{p_end}
{p 8 10 2}
- as in R, with {opt prefix()} the original variables remain available to
the wrapped commands, the order of the observations is kept, and a
summary of the reversal is displayed and stored in {cmd:r()} (the
{cmd:r()} of {it:stata_cmd} are kept);{p_end}
{p 8 10 2}
- the options are checked before the data change: existing outputs,
duplicate names, {opt replace} with {opt prefix()}, the panel or time
variable in {it:varlist} and missing panel or time values stop with an
error, and so do wrapped commands that drop observations; predictions
require estimates of {it:stata_cmd}; an error leaves the data and their
order unchanged;{p_end}
{p 8 10 2}
- {it:stata_cmd} starts after the first colon outside quotes, so that it
may contain colons itself (e.g. {cmd:by person:} or {cmd:quietly:}); all
predictions are computed before any is written, and with {opt force} they
may replace reversed variables, as R's {cmd:overwrite = TRUE};{p_end}
{p 8 10 2}
- the help describes the methods, the correspondence with R, Python and
Julia and the stored results, with detailed examples and the calls of
{cmd:panelrev()} in R;{p_end}
{p 8 10 2}
- a certification file, {cmd:xtrevu_certification.do}, compares the
results with R.{p_end}

{title:Author}

{pstd}
{bf:Ilya Bolotov}
{break}Prague University of Economics and Business
{break}Prague, Czech Republic
{break}{browse "mailto:ilya.bolotov@vse.cz":ilya.bolotov@vse.cz}

{pstd}
Version 1.2.0 (the correspondence with R, Python and Julia) was prepared
with the assistance of Claude (Anthropic), an AI assistant.

{pstd}
    Thanks for citing this software and my works on the topic:

{p 8 8 2}
    Bolotov, I. (2024). XTREVU: Stata module to reverse the order of values
    of time series and panel data variables. Available from
    {browse "https://ideas.repec.org/c/boc/bocode/s459296.html"}.

{marker references}{...}
{title:References}

{phang}
Hyndman, R. J., and G. Athanasopoulos. 2021. {it:Forecasting: Principles}
{it:and Practice}. 3rd ed. Melbourne: OTexts.
{browse "https://otexts.com/fpp3/"}.
