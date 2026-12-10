# Trading Backtest Methodology (AgenticTrade board tasks)

Rules for authoring and reviewing backtest task cards and results — the repo's value is honest methodology, not claims.

## Always
- Label every number BACKTEST / NOT VERIFIED in code output, docs, and reports. No performance claims, ever.
- Model real costs in the engine before interpreting results: commission per lot RT, swap (triple on Wednesdays), elevated slippage inside the news window. Pre-cost results overstate edge massively on XAUUSD intraday.
- Run the test suite (engine + analysis) as a merge gate before pushing any results artifact; keep bulk run logs as one JSONL per run in a results/ dir, schema-valid files only in gated dirs.

## Robustness gate (run before calling a variant an improvement)
1. Out-of-sample split: fit parameters on one period (e.g. a small RR grid), test untouched on another. If OOS flips sign vs IS, the edge is curve-fit — report 'parameter-sensitive, belum robust'.
2. Sensitivity sweep: shift each key parameter ±a small step (indicator period ±5, costs ±50%). A wide spread of totals across near-identical parameters = not robust. Report the range, per-year.
3. Walk-forward execution (when you run it): rolling fit->test windows with a purge gap at every IS->OOS boundary (2 days on M15 bars kills indicator-window leakage); evaluate ONLY the stitched/chained OOS segments, never the per-fold bests. Pre-register the trial budget BEFORE looking at data (~50 configs) — a per-fold grid across variants silently multiplies trials (a 4-point grid x 4 variants x 4 folds = 144), and past the budget any surviving result is statistically meaningless without a deflated-Sharpe correction; note the exceeded budget in the docs instead of hiding it.
4. Plateau/cliff check on the winning parameter: grid neighbors must not flip sign or drop >40% from the optimum, in every fold. A winner failing this, or whose stitched OOS is dominated by one fold/year, triggers the pre-agreed STOP criteria: document the verdict honestly ('tidak robust'), recommend stopping the rule-based iteration line, and redirect to forward/demo verification — do not spin a near-miss as promising.
6. Picking the best variant out of several tested IS itself multiple testing — discount any claim about the winner accordingly and write this into the results doc.
7. When the robustness gate fails (or a session pauses mid-forward-verification), sync the repo's status docs the SAME day: README phase checklist and VERIFICATION.md must state the STOP verdict and the pivot, not 'iteration in progress' — a stale 'running' line on a public repo misleads readers even when every number is honest.
6. Deviations from the agreed design (e.g. rolling 2y/1y instead of anchored 12m/3m when the data window is short) are fine if reasoned and recorded IN the results doc — a documented deviation beats a silent one.

## Reviewing worker results
- Verify the artifact (re-run the script or inspect the JSON), not the task comment.
- A single strong year driving the whole combined result is a red flag — call it out in the report, per-year table mandatory.