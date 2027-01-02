# Independent Verification

Verification supports a reading note; it does not replace a proof or a careful derivation. The goal is to catch misread equations, normalization slips, and claims that only look true in the paper's notation.

## When to write a check script

Write a script when the paper contains a central identity or equation, a worked numerical example, a threshold or boundary claim, a probabilistic or asymptotic statement, or an algorithm with reproducible output. Store the script in the vault's designated temporary directory as required by the vault's agent instructions, and name it after the paper, for example `<paper-slug>-check.py`.

Skip the script only when the paper has nothing quantitative to check. In that case, say so plainly in the note instead of manufacturing a verification section.

## Script rules

- Use the runtime already available in the repository; prefer the standard library or minimal dependencies, avoid network access, and fix random seeds.
- State the conventions and normalization in the script matching the note, and check that the script reproduces the paper's exact worked example.
- Print a clear summary with each check name, status, and maximum absolute or relative error; exit non-zero on failure so reruns are trustworthy.
- Test more than one route to the same quantity, plus invariants such as trace, normalization, positivity, or conservation laws, and limiting cases.
- Random sampling can falsify a universal claim but cannot prove it. Report the sample size and worst violation, and never write that a random test "proves" the general statement.
- Include the script path and a short results table in the note's verification section so a reader can rerun it.

## Checks to consider

| Check | What it catches |
| --- | --- |
| Symbol and dimension bookkeeping | Wrong factors of dimension, missing traces, transposes, or normalization factors |
| Key identity on generic random inputs | Misread equations and algebra slips inherited from the source or introduced in the note |
| Exact worked example | Arithmetic errors in the note or the paper |
| Threshold and boundary scan | Sign errors, wrong regime, off-by-factor thresholds, or misplaced separability boundaries |
| Random adversarial ensemble | False "always" or "never" claims, missing soundness conditions, or a counterexample candidate |
| Limiting cases | Conventions that only work in one regime, missing assumptions, or a formula that disagrees with a known limit |
| Second independent route | Hidden circularity or a derivation that only appears to work |
| Comparison with supplementary or follow-up | Convention differences, parameter mapping errors, or normalization mismatches between papers |

## Reporting failures

When a check fails, decide which case applies and write it down:

- An algebra error in the note: fix the note and rerun.
- A typo or normalization inconsistency in the paper: add a row to the errata table with the corrected expression and check whether any conclusion changes.
- An ambiguous definition or convention: add it to the doubts section and state the convention the note uses.
- A tolerance issue: do not silently loosen the tolerance; explain why the observed error is acceptable or switch to exact arithmetic or a better-conditioned formulation.

Report the actual maximum error or residual rather than a vague "matches"; the reader should be able to judge whether the check is meaningful.
