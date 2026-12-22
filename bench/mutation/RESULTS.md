<!-- Written by bench/mutation/table.py. Do not edit. -->
# Planted faults

One small fault at a time is put into the code; then the checks run. A fault is **real** if it changes at least one answer on many probe inputs. A real fault that no check rejects is **missed**.

| Code | Faults planted | Not compiled | Change no answer seen | Real | Caught | Missed | Missed, share |
|---|---:|---:|---:|---:|---:|---:|---:|
| Proved rules: checked by their theorems | 240 | 19 | 12 | 209 | 209 | 0 | 0.0% |
| Conventional version A: checked by its tests | 435 | 4 | 21 | 410 | 383 | 27 | 6.6% |
| Conventional version B: checked by its tests | 481 | 5 | 20 | 456 | 420 | 36 | 7.9% |

Of the faults in the proved rules, 0 passed the theorems of their file but failed the overflow and range check. 12 harmless changes were rejected as well: a false alarm costs work but hides nothing. 0 checks gave no verdict (time or memory) and count as missed.

## By kind of fault (missed / real)

| Fault | Proved rules | Version A | Version B |
|---|---:|---:|---:|
| wrong constant | 0 / 20 | 0 / 5 | 0 / 21 |
| wrong variable | 0 / 66 | 0 / 40 | 0 / 56 |
| plus/minus | 0 / 17 | 0 / 22 | 0 / 22 |
| min/max | 0 / 28 | 0 / 8 | 0 / 13 |
| boundary by one | 0 / 8 | 0 / 5 | 0 / 1 |
| branches swapped | 0 / 18 | 0 / 2 | 0 / 6 |
| wrong rounding | 0 / 13 | 6 / 18 | 7 / 20 |
| number off by one | 0 / 39 | 4 / 69 | 2 / 67 |
| legal constant changed | – | 17 / 241 | 27 / 250 |

## Wrong legal constants in the proved kernel

Theorems speak about constants by name, so a wrong number is caught by `tools/lawcheck.py`, which compares each one with its quote in the archived law.

| Fault | Planted | Caught | Missed |
|---|---:|---:|---:|
| off by one | 1,513 | 1,513 | 0 |
| digits swapped | 1,139 | 1,139 | 0 |
| wrong row | 1,513 | 1,487 | 26 |

The missed ones quote a table line with several numbers, where the quote alone cannot say which column is meant.

## By file

| Lean file | Planted | Real | Missed |
|---|---:|---:|---:|
| Federal/Alcohol.lean | 120 | 107 | 0 |
| Federal/Business.lean | 120 | 102 | 0 |

Limits: the faults are small and of nine kinds; at most 120 per file were tried, chosen at random. The tests of the conventional versions are what an agent wrote in about four minutes when asked for the usual tests; a team that aims for a high mutation score would do better.
