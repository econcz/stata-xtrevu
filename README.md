# xtrevu

Reversal of the order of the values of time series and panel data variables, with estimation and prediction on the reversed data.

[SSC](https://ideas.repec.org/c/boc/bocode/s459296.html) · [Conda](https://anaconda.org/ilyabolotov/stata-xtrevu) · [Releases](https://github.com/econcz/stata-xtrevu/releases) · [License](#license)

This page is the help file of the command (`help xtrevu` in Stata). Underlined letters in the names of options are the shortest abbreviation.

## Contents

[Installation](#installation) · [Requirements](#requirements) · [Syntax](#syntax) · [Description](#description) · [Methods](#methods) · [Postestimation](#postestimation) · [Remarks](#remarks) · [Examples](#examples) · [Stored results](#stored-results) · [Warnings and troubleshooting](#warnings-and-troubleshooting) · [Limitations](#limitations) · [What's new in version 1.2.0](#whats-new-in-version-120) · [Author](#author) · [References](#references) · [License](#license)

## Installation

From SSC, in Stata:

```stata
ssc install xtrevu, replace
```

From Conda, in a terminal:

```sh
conda install -c ilyabolotov stata-xtrevu
```

Then add the folder of the package to the search path of Stata, with the path of the Conda environment in place of `prefix`:

```stata
adopath ++ "prefix/share/stata/ado"
```

Or copy the files of the [latest release](https://github.com/econcz/stata-xtrevu/releases/latest) into a folder on the `adopath`, e.g., the PERSONAL folder. The version on SSC can be older than the one here.

## Requirements

Stata 16 or later. No other packages are needed.

## Syntax

<pre><b>xtrevu</b> <i>varlist</i> [<i>if</i>] [<i>in</i>] [<b>,</b> <i>options</i>] [<b>:</b> <i>stata_cmd</i>]</pre>

| Option | Description |
|:---|:---|
| **Order of the values** | |
| `replace` | Replace the variables of *varlist* by their reversed values. |
| <code><ins>pref</ins>ix(<i>string</i>)</code> | Keep the variables of *varlist* and store their reversed values in new variables named *prefixvarname*. |
| **Postestimation** | |
| <code><ins>x</ins>b(<i>newvar</i>)</code> | Store the linear prediction of *stata_cmd*, computed on the reversed data, in *newvar*. |
| <code><ins>r</ins>esiduals(<i>newvar</i>)</code> | Store the residuals of *stata_cmd*. |
| <code><ins>s</ins>tdp(<i>newvar</i>)</code> | Store the standard errors of the linear prediction of *stata_cmd*. |
| <code><ins>t</ins>ype(<i>type</i>)</code> | Storage type of the new variables of `xb()`, `residuals()` and `stdp()` (default `float`). |
| `force` | Overwrite the variables of `xb()`, `residuals()` and `stdp()` if they exist. |
| <code><ins>rest</ins>ore</code> | Reverse the outputs (reversed variables, predictions and variables created by the wrapped commands) back to the original time order. |
| **Wrapper** | |
| <code><ins>pre</ins>estimation(<i>string</i>)</code> | Command or program (defined with `program define`, possibly running several commands) run on the reversed data before *stata_cmd*. |
| <code><ins>post</ins>estimation(<i>string</i>)</code> | Command or program run on the reversed data after *stata_cmd*. |

You must `tsset` or `xtset` your data before using `xtrevu`; see `tsset` and `xtset`.

At least one of `replace`, `prefix()` and *stata_cmd* must be specified; `replace` and `prefix()` may not be combined; `xb()`, `residuals()` and `stdp()` require *stata_cmd*.

*stata_cmd* is any Stata command, e.g. an estimation command that supports `predict` (`regress`, `arima`, `xtreg`) or a test (`pperron`); it begins after the first colon outside quotes and may contain colons itself, e.g. `by person:` or `quietly:`.

See [**Postestimation**](#postestimation) for the results available after `xtrevu`.

## Description

`xtrevu` reverses the order of the values of the variables of *varlist* within every panel (or within the time series, if the data are not a panel): the first observation of a panel takes the value of the last one, the second that of the last but one, and so on. With `replace`, the variables are overwritten; with `prefix()`, the reversed values are stored in new variables.

With a colon command, `xtrevu` runs *stata_cmd* on the reversed data and stores its linear prediction, residuals and standard errors of the prediction (`xb()`, `residuals()`, `stdp()`). Commands of `preestimation()` and `postestimation()` run before and after it, and every variable they create is kept. With `restore`, all these outputs are reversed back, so that they line up with the original time order. Without `replace` and `prefix()`, the data are reversed only for *stata_cmd*, in a preserved copy, and the variables of *varlist* keep their values. `xtrevu` then displays a summary of the reversal and stores it in `r()`, as `print()` of R's `panelrev()`.

In a reversed series, time runs backward: a lag of a reversed variable is a lead of the original one, and a forecast of the reversed series is a backcast of the original one. `xtrevu` thus estimates models backward in time, e.g. to backcast observations before the sample or to compute tests on the reversed series. It corresponds to `panelrev()` of the R package **rpanelrev** 1.1.0 and to the Python and Julia packages listed in [**Remarks**](#remarks). The options `reverse` of [`xtarimau`](https://github.com/econcz/stata-xtarimau) and [`xtetsu`](https://github.com/econcz/stata-xtetsu) use the same reversal.

## Methods

**Reversal.** Let *x*(*i*,*t*), *t* = 1, ..., *T_i*, be the selected observations of panel *i* in the time order of `xtset`. The reversed variable is

> *x\~*(*i*,*t*) = *x*(*i*,*T_i* + 1 − *t*).

Reversing twice gives the original values.

**Procedure.** `xtrevu` works as follows:

- the data are preserved, so that an error leaves them as they were, also in their order;
- the options are checked: the panel and time variables may not be in *varlist*, the outputs must not exist (with `force`, the predictions may replace existing or reversed variables), the predictions must have distinct names that differ from the panel and time variables, and the panel and time variables must not be missing;
- the order of the observations and the observations selected by `[if] [in]` are recorded once, before `xtset` sorts the data and before any value is reversed, so that `in` refers to the observations as they are and a condition on a reversed variable cannot move values between panels;
- with `prefix()`, copies named *prefixvarname* are created, so that the original variables remain available to the commands, as in R; the variables (or their copies) are reversed within every panel (in Mata, by a function whose objects are local, so that no Mata object of the user is created or dropped); observations outside `[if] [in]` and panels with a single selected observation keep their values;
- `preestimation()`, *stata_cmd* (with the note that lags are to be read as leads) and `postestimation()` run on the reversed data; they must keep the observations and the panel and time variables (they may sort the data); with predictions, earlier estimates are held, so that the predictions come from *stata_cmd*;
- if *stata_cmd* leaves `e(b)`, `predict` gives the variables of `xb()`, `residuals()` and `stdp()`, all computed before any is written, so that `xb()` with `force` may replace a variable of the model, also a reversed one;
- with `restore`, the outputs are reversed back within the same panels and selection;
- the preserved data are restored, the outputs are merged into them observation by observation, and the original order of the observations is kept; the sort order of the data is declared again unless its variables were changed;
- a summary is displayed and stored in `r()`.

**Predictions.** After a linear model *y\~* = *x\~*'*b* + *e* estimated on the reversed data, `xb()` gives *x\~*'*b*, `residuals()` *y\~* − *x\~*'*b* and `stdp()` sqrt(*x\~*'*Vx\~*), where *V* is the variance matrix of *b*. For other commands, they are those of `predict` after the command. With `restore`, they are reversed with the same permutation as the data, so that the value of an observation is the prediction for that observation.

**Comparison with R.** The options correspond to the arguments of `panelrev()` of **rpanelrev**:

| *xtrevu* | *R's rpanelrev* |
|:---|:---|
| *varlist* | `vars` |
| `xtset` *panelvar timevar* | `dimensions` |
| `replace`, `prefix()` | `replace`, `prefix` |
| `[if] [in]` | `rows` |
| *stata_cmd* | `estimate`, `formula` |
| `preestimation()` | `preestimation` |
| `postestimation()` | `postestimation` |
| `xb()`, `residuals()`, `stdp()` | `predict` |
| `force` | `overwrite` |
| `restore` | `restore` |
| `r()` | `attr(x, "panelrev")`, `print(x)` |

## Postestimation

The results of *stata_cmd* (`e()` or `r()`) remain after `xtrevu` (its `r()` together with those of `xtrevu`, which take precedence where the names coincide, e.g. `r(N)`), so that `estimates`, `estat` and the tests of the command can be used. The data, however, are restored to the original order (and the reversed variables of `prefix()` are kept), so that `predict` after `xtrevu` applies the estimates to the variables named in `e()` as they are then; to obtain the predictions on the reversed data, use `xb()`, `residuals()` and `stdp()`.

## Remarks

**Backcasting.** To backcast a series before its sample, add the observations to be backcast with missing values (`expand` or `tsappend` after reversing), estimate a model of the reversed series on its own lags, which are leads of the original series, and store its prediction with `xb()` and `restore` (see example 5). The options `reverse` of [`xtarimau`](https://github.com/econcz/stata-xtarimau) and [`xtetsu`](https://github.com/econcz/stata-xtetsu) give backcasts of ARIMA and exponential smoothing models directly, in `r(forecasts)`.

**Commands that do not accept panels.** Some commands, e.g. `arima`, do not accept data with several panels (*sample may not include multiple panels*). The condition of `xtrevu` only selects the observations that are reversed; to estimate such a command in one panel, give the condition to *stata_cmd* as well, or `tsset` the single series.

**Existing variables.** With `force`, the variables of `xb()`, `residuals()` and `stdp()` are replaced, also when they are reversed variables or variables of `prefix()` (as R's `overwrite = TRUE`), and keep their storage type (a `double` variable receives a `float` prediction unless `type(double)` is given); `type()` sets the precision of the predictions. The variables of `prefix()` must not exist; `xtrevu` lists those that do, as `panelrev()` of R. Several group variables (e.g. country and sector) can be combined into one panel variable with egen group() before `xtset`.

**Agreement with R.** The reversed variables, the estimates and the predictions of the certification file `xtrevu_certification.do` agree with `panelrev()` of **rpanelrev** 1.1.0 to every printed digit (with a relative tolerance of 1e-6, the precision of `float` variables).

**Equivalents in other languages.** The same procedure is available in R ([rpanelrev](https://github.com/econcz/rpanelrev); version 1.1.0 or later), Python ([pypanelrev](https://github.com/econcz/pypanelrev)) and Julia ([PanelRev.jl](https://github.com/econcz/PanelRev.jl), a port of rpanelrev). They give the same reversed variables, coefficients and predictions, e.g. for Example 4 (the first three firms of the Grunfeld data):

> R: `panelrev(d, c("invest", "mvalue"), c("company", "year"), estimate = lm, formula = rev_invest ~ rev_mvalue, predict = c(xb = "yhat", residuals = "e", stdp = "se"), restore = TRUE)`<br>Python: `pr.panelrev(d, ["invest", "mvalue"], ["company", "year"], estimate=smf.ols, formula="rev_invest ~ rev_mvalue", predict={"xb": "yhat", "residuals": "e", "stdp": "se"}, restore=True)`<br>Julia: `panelrev(d, ["invest", "mvalue"], ["company", "year"]; estimate = lm, formula = @formula(rev_invest ~ rev_mvalue), predict = ["xb" => "yhat", "residuals" => "e", "stdp" => "se"], restore = true)`

Their READMEs contain similar examples with their output. The ARIMA and exponential smoothing panels of [`xtarimau`](https://github.com/econcz/stata-xtarimau) and [`xtetsu`](https://github.com/econcz/stata-xtetsu) have their equivalents in the packages **rpanelauto**, **pypanelauto** and **PanelAuto.jl**.

## Examples

Examples 1 to 3 show the use of `xtrevu` with Stata data. Examples 4 and 5 reproduce `panelrev()` of R; the lines `* in R:` show the call of `panelrev()` that gives the same results, and the comments below them the results of R (**rpanelrev** 1.1.0) and of `xtrevu`.

```stata
* Example 1: reversing a time series
* sample (life expectancy in the U.S., 1900-1999)
sysuse uslifeexp, clear
tsset year

* new variable r_le with the reversed values of le
xtrevu le, prefix(r_)
list year le r_le if inlist(year, 1900, 1999)
* r_le: 76.7 in 1900 (the value of 1999), 47.3 in 1999

* reversing twice gives the original values
xtrevu r_le, replace
assert r_le == le

* only the years from 1950 are reversed; earlier years keep their
* values
xtrevu le if year >= 1950, prefix(r50_)
list year le r50_le if inlist(year, 1949, 1950, 1999)
* r50_le: 76.7 in 1950 (the value of 1999), 68.2 in 1999
```

```stata
* Example 2: a test on the reversed series
* sample (U.S. GNP, quarterly, 1967-2002)
sysuse gnp96, clear

* Phillips-Perron test on the original and on the reversed series
pperron gnp96
* Z(t) = 2.657
xtrevu gnp96: pperron gnp96
* Z(t) = -3.123: lags of the reversed series are leads of gnp96
```

```stata
* Example 3: panel data, wrapped commands and predictions
* sample (calories consumed by three people, 2002)
sysuse xtline1, clear

* random-effects regression on the reversed calories, after a
* summary of the reversed variable; fitted values kept in fit
xtrevu calories, prefix(r_) preestimation(summarize r_calories) xb(fit): xtreg r_calories day
* coefficient of day -0.2992; fit has mean 3858.819

* a variable created by preestimation() is kept: with restore, lead
* holds the leads of calories, created as lags of the reversed series
xtrevu calories, preestimation(generate double lead = L.calories) restore: regress calories lead
* coefficient of lead 0.9680
assert lead == F.calories if !missing(lead)

* an existing variable of xb() is replaced only with force
capture noisily xtrevu calories, xb(fit): regress calories day
* option force required ... (r(198))
xtrevu calories, xb(fit) force: regress calories day

* a subsample: the years from 1940 of every firm (Grunfeld data)
webuse grunfeld, clear
xtrevu invest if year >= 1940, prefix(r40_)
list company year invest r40_invest if company == 1 & inrange(year, 1939, 1941)
* company 1: 330.8 in 1939 (kept), 1486.7 in 1940, 1304.4 in 1941
```

```stata
* Example 4: regression on the reversed data, as panelrev() in R
* sample (Grunfeld data, the first three firms)
webuse grunfeld, clear
keep if company <= 3

* in R: panelrev(d, c("invest", "mvalue"), c("company", "year"),
*   estimate = lm, formula = rev_invest ~ rev_mvalue,
*   predict = c(xb = "yhat", residuals = "e", stdp = "se"),
*   restore = TRUE)
xtrevu invest mvalue, prefix(rev_) xb(yhat) residuals(e) stdp(se) restore: regress rev_invest rev_mvalue
* R and xtrevu: coefficients -65.2923 (constant) and 0.1597
list company year rev_invest yhat e se in 1/3
* company 1, 1935: yhat 426.2011, e -108.6011, se 26.6778
* (with restore, rev_invest is invest again)
```

```stata
* Example 5: backcasting the year before the sample
* sample (Grunfeld data, the first three firms, with 1934 added)
webuse grunfeld, clear
keep if company <= 3
expand 2 if year == 1935, generate(new)
replace year = 1934 if new
replace invest = . if new
drop new
xtset company year

* in R: panelrev(d, "invest", c("company", "year"),
*   preestimation = <lag of rev_invest>, estimate = lm,
*   formula = rev_invest ~ lag_rev, predict = c(xb = "backcast"),
*   restore = TRUE)
xtrevu invest, prefix(r_) xb(backcast) restore: regress r_invest L.r_invest
* R and xtrevu: coefficients 42.4501 (constant) and 0.8172
list company year invest backcast if year <= 1935
* backcasts for 1934: 301.9995, 213.9848 and 69.5001

* the summary of the reversal and the results of the regression
return list
estimates replay
```

## Stored results

`xtrevu` stores the following in `r()`, in addition to the `r()` of *stata_cmd* and `postestimation()`; the `e()` of *stata_cmd* remain as well:

**Scalars**

| Result | Description |
|:---|:---|
| `r(N)` | number of observations |
| `r(N_g)` | number of panels |
| `r(N_reversed)` | number of observations selected by `[if] [in]` and reversed |

**Macros**

| Result | Description |
|:---|:---|
| `r(cmd)` | `xtrevu` |
| `r(varlist)` | the variables of *varlist* |
| `r(stored)` | the variables holding the reversed values (with `replace` or `prefix()`) |
| `r(predictions)` | the predictions, e.g. `xb=yhat` |
| `r(outputs)` | all variables written to the data |
| `r(restored)` | the outputs reversed back, with `restore` |
| `r(panelvar)` | the panel variable (empty for a time series) |
| `r(timevar)` | the time variable |

It creates or changes the following variables:

**Variables**

| Result | Description |
|:---|:---|
| *varlist* | reversed values, with `replace` |
| *prefixvarname* | reversed values, with `prefix()` |
| *xb*, *residuals*, *stdp* | predictions of *stata_cmd* on the reversed data |
| *other* | variables created by `preestimation()`, *stata_cmd* or `postestimation()` |

With `restore`, all of them are in the original time order.

## Warnings and troubleshooting

`xtrevu` checks its options before it changes the data. It stops with an error message in the following cases:

- *something required* (r(100)): no variable is given;
- *must specify either replace/prefix option or a : command* (r(198)): add `replace`, `prefix()` or a colon command;
- *xb(), residuals() and stdp() require a : command* (r(198)): the predictions need *stata_cmd*;
- *option force required for xb(), residuals() and stdp() to overwrite existing variables* (r(198)): a prediction names an existing variable or a reversed one; add `force` or choose new names;
- *options replace and prefix() may not be combined* (r(198)): choose one of them;
- *the following output variables already exist: ...* (r(110)): variables of `prefix()` exist; drop them or choose another prefix;
- *the names of the outputs must be distinct and differ from the panel and time variables* (r(198)): e.g. `xb()` and `residuals()` name the same variable, or a prediction names the panel or time variable;
- *the panel and time variables of xtset may not be reversed* (r(198)): remove them from *varlist*;
- *the panel or time variable of xtset has missing values* (r(459)): drop or fill those observations;
- *preestimation() and postestimation() must keep the observations and the panel and time variables* (r(459)): do not drop or add observations, nor change those variables, in the wrapped commands;
- *xb(), residuals() and stdp() require estimates e(b)* (r(301)): *stata_cmd* posted no estimates; the earlier estimates are restored;
- the errors of `xtset` (e.g. r(459)): the data are not `tsset` or `xtset`;
- the errors of *stata_cmd*, `preestimation()` and `postestimation()`, e.g. *sample may not include multiple panels* (r(459)) of `arima` with panel data (see [**Remarks**](#remarks)); the data are then restored unchanged;
- *reversal of varlist failed*: the outputs could not be merged into the data.

Before *stata_cmd*, `xtrevu` prints the note *all lags should be interpreted as leads*.

## Limitations

- **Gaps.** The values are reversed by observation, in the time order of each panel: with gaps in the time variable, the reversed series mirrors the observations, not the calendar. Fill the gaps first (`tsfill`) if the calendar matters.
- **Predictions.** `xb()`, `residuals()` and `stdp()` are computed by `predict` and therefore need a command that leaves `e(b)`; they are those of `predict` for the command, e.g. of the differenced series for `arima` with *d* &gt; 0.
- **Interpretation.** Models of the reversed data are estimated backward in time; their lags are leads, and their dynamics need not equal those of the original series, except for models that are reversible, e.g. Gaussian ARMA models.

## What's new in version 1.2.0

Version 1.2.0 aligns `xtrevu` with `panelrev()` of R and documents it in detail:

- new option `restore`, which reverses the outputs back to the original time order;
- every variable created by `preestimation()`, *stata_cmd* or `postestimation()` is kept, and `preestimation()` and `postestimation()` also run without a colon command;
- `[if] [in]` is evaluated once, before any value is reversed, and the reversal no longer creates or drops the Mata objects `i`, `v` and `x` of the user;
- as in R, with `prefix()` the original variables remain available to the wrapped commands, the order of the observations is kept, and a summary of the reversal is displayed and stored in `r()` (the `r()` of *stata_cmd* are kept);
- the options are checked before the data change: existing outputs, duplicate names, `replace` with `prefix()`, the panel or time variable in *varlist* and missing panel or time values stop with an error, and so do wrapped commands that drop observations; predictions require estimates of *stata_cmd*; an error leaves the data and their order unchanged;
- *stata_cmd* starts after the first colon outside quotes, so that it may contain colons itself (e.g. `by person:` or `quietly:`); all predictions are computed before any is written, and with `force` they may replace reversed variables, as R's `overwrite = TRUE`;
- the help describes the methods, the correspondence with R, Python and Julia and the stored results, with detailed examples and the calls of `panelrev()` in R;
- a certification file, `xtrevu_certification.do`, compares the results with R.

## Author

**Ilya Bolotov**<br>Prague University of Economics and Business<br>Prague, Czech Republic<br>[ilya.bolotov@vse.cz](mailto:ilya.bolotov@vse.cz)

Version 1.2.0 (the correspondence with R, Python and Julia) was prepared with the assistance of Claude (Anthropic), an AI assistant.

Thanks for citing this software and my works on the topic:

> Bolotov, I. (2024). XTREVU: Stata module to reverse the order of values of time series and panel data variables. Available from <https://ideas.repec.org/c/boc/bocode/s459296.html>.

## References

Hyndman, R. J., and G. Athanasopoulos. 2021. *Forecasting: Principles and Practice*. 3rd ed. Melbourne: OTexts. <https://otexts.com/fpp3/>.

## License

GNU General Public License, version 3 (GPL-3.0-only). See [LICENSE](LICENSE).
