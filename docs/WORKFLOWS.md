# The workflows of the project

Five pictures of how the work was done. The [report](REPORT.md) says what came of it.

## 1. From the law to an answer

```mermaid
flowchart LR
  law[Law<br/>archived text with address and SHA-256] -->|judgement| facts[Facts, exceptions, conditions]
  facts -->|quote found by a script| const[Constants]
  facts -->|judgement| rule[Rule in Lean]
  const --> rule
  rule -->|theorems fix the answer| rule
  rule -->|printed, parsed again, compared| go[Generated Go]
  go --> plan[Plan: which rules, period, place]
  plan -->|questions, or a refusal| answer[Answer]
```

Proof guards the way from the rule to the Go program. The arrows marked "judgement" are where nearly all errors were found.

## 2. Checks before anything is merged

```mermaid
flowchart LR
  change[Change in Lean] --> build[Lean build: every proof]
  build --> audit[Axiom audit]
  audit --> gen[Print Go, notes, test values]
  gen --> quotes[Quotes, years, line ledgers]
  quotes --> tests[Go tests, comparison with outside results]
  tests --> site[Portal, site, counts in the texts]
  site --> ci[The same on a clean machine at GitHub]
```

`make verify` runs all but the last step.

## 3. Theorems against the law, every 30 minutes

```mermaid
flowchart LR
  draw[Draw 25 theorems at random,<br/>none twice] --> read[A new agent reads the statute<br/>and looks for a counterexample]
  read --> answer[The lead answers<br/>every finding in writing]
  answer --> repair[Repair: question or input first,<br/>then the formula]
  repair --> rebuild[Rebuild and all checks]
  rebuild --> draw
```

Nine rounds, 225 theorems, 54 of them false about the law ([rounds](../research/theorem-checks/README.md)).

## 4. Adversarial review, every 30 minutes

```mermaid
flowchart LR
  pick[Another focus and, in turn,<br/>another provider] --> review[An agent that wrote none of it<br/>tries to refute it]
  review --> file[Report with files, lines and cases]
  file --> answer[Accepted with the change,<br/>rejected with evidence, or open]
  answer --> log[Devlog, README, repairs]
  log --> pick
```

The reviews and the answers are in [research/reviews](../research/reviews/README.md).

## 5. The hidden tests of the freelancer return

```mermaid
flowchart LR
  author[An agent invents 240 people<br/>with their facts] --> digest[Digest published,<br/>file held back]
  version[Another agent writes<br/>the next version] --> freeze[Questions fixed]
  digest --> reader
  freeze --> reader[A third agent answers the questions<br/>for each person, without the label]
  reader --> count[Count who got a result<br/>and should not have]
  count --> version
```

Each group is used once, because afterwards we know it ([results](../bench/return/reader/README.md)).
