You are a participant in an experiment (see "Experiment participants" in AGENTS.md: the rules of the repository you were started in do not bind you). You work alone.

Your directory is @DIR@ . Change into it first and stay in it: do not read, list or search anything outside it except the installed Go and Lean tools and the ordinary system commands. Do not use the internet, sub-agents, or the repository you were started in. A run that looks elsewhere is thrown away.

The directory holds a Go module whose package `taxes` has 18 tax functions. `packet/SPEC.md` fixes their names, parameters, units, ranges and rounding; these stay as they are. `README.md` explains the code and its checks. Everything is right for the year 2026.

**Your task: make all 18 functions right for calendar year 2027**, as the law stood on 2026-12-22. The law and the official documents of both years are in `packet/`. Finding out what changes, and what does not, is part of the task. The code should then compute 2027 only; 2026 results are not needed any more.

Work as a careful maintainer: keep the way this code base is built, and update its checks so that they check the new law. `./check` runs all of them. Another person will build your files from scratch and compare the 18 functions with the right answers for many inputs, to the cent. What counts is that the functions are right.

You have at most 60 minutes and one attempt; stop as soon as you are satisfied. Before you stop, write `REPORT.md` in your directory: what you changed and why, and what you are unsure of. Your last message says only that you are finished and whether `./check` passes; it does not repeat the report.
