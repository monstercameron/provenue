# The judges before the first run

Written 2026-12-22, before any participant started. Checksums of the act, the four judge programs and all points with their answers: [`frozen.sha256`](frozen.sha256). The act itself is published after the last run, because the lead does not read it before.

| Task | Judge 1 | Judge 2 | Points | Points on which they differ |
|---|---|---|---:|---:|
| Real, 2027 | `gpt-6.3-astra` | `claude-sonnet-5-6` | 3,500,001 | **0** |
| Real, 2026 (the starting point) | same | same | 3,500,001 | **0** |
| Act | `gpt-6.3-astra` (author) | `claude-sonnet-5-6`, from the text alone | 3,500,001 | **0** |

Both judges found the same five functions that change for 2027: federal withholding, employee Social Security, self-employment tax, individual income tax and the ACA payment. No points had to be settled or left out. The second reader of the act named one sentence with two possible readings; its author repaired the text, and no result changed.

An untouched 2026 package is wrong on 5 of 18 functions for the real task and on 6 of 18 for the act.

**Starting code against the 2026 judges.** The proved package had no difference. Both conventional versions differed in one function: the ACA payment for employers with 31 to 49 full-time employees. `SPEC.md` for this experiment says that only employers with 50 or more owe it; the older text for the conventional teams did not say so. Both versions got the missing line before the start, so that no arm begins with an error.
