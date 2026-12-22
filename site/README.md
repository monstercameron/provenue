# The public site

This folder builds <https://monstercameron.github.io/provenue/>: a small static site about the project. The pages can be read without JavaScript. They load nothing from other servers and count no visitors.

```sh
make site                                  # writes site/dist/ (not in git)
go run ./site -out /tmp/x -base /          # another folder, another path
go test ./site/...                         # builds the site and checks every link inside it
```

To look at it, serve it under the same path as GitHub does:

```sh
mkdir -p /tmp/serve && ln -sfn "$PWD/site/dist" /tmp/serve/provenue
python3 -m http.server 8765 --bind 127.0.0.1 -d /tmp/serve      # http://127.0.0.1:8765/provenue/
```

## Structure

| Path | What it does |
|---|---|
| `main.go` | Renders each page, collects the styles, copies pictures and the demo, checks the links, and writes only if everything is in order |
| `source/` | Reads results from the files of the repository. Each reader records a problem if something is missing |
| `ui/` | The pages, made with GoWebFrameWerks and GoWebFrameWidgets. Text only, no numbers |
| `linkcheck/` | Finds broken links, repeated ids, and files loaded from elsewhere |
| `assets/` | The style sheet, the icon and one small script: light or dark, search, the filter of the diary |

The colours and fonts are those of the portal. `ui/theme.go` is a copy of the theme in `web/ui/theme.go`, and a test compares the two.

## No number is typed by hand

Every result comes from `source/`, which reads tables and sentences from files such as `bench/compare/REPORT.md`. `TestNoTypedNumbers` looks for digits in the texts of `ui/`. It does not see numbers written as words, so take care with those.

A text can go stale even if its numbers do not. So a page can also rest on a sentence:

```go
r.Rests(source.Mutation, "The rows do not compare proofs with tests.")
```

**If the build says that a file "no longer says" something**, a result or a claim has changed. Do not only repair the words in the code. Read the new text, decide whether the page is still true, change the page, and then name the new sentence. The same holds for a missing table, column or devlog entry.

`go test ./...` builds the site too, so `make verify` fails when the site no longer fits the results.

## How to add the report

Write `docs/REPORT.md`, starting with one `#` heading. The next build shows it on the page "Report". Links and pictures are relative to `docs/`, as on GitHub; pictures are published with the site. Nothing else has to change.

**Results of the law-change experiment:** put them into `bench/update2027/` in a Markdown file whose name starts with `RESULT` or `REPORT`. The page "Evidence" then shows it and the words "not run yet" disappear. The first page rests on the sentence "Benefit: not shown yet for the main question." in the main README. When that sentence changes, the build stops and `ui/home.go` has to be written again. The same holds for sentences of the experiment's design.

## The demo

Another part of the repository builds it into `demo/dist/`. If `demo/dist/index.html` exists, `make site` copies the folder to `/demo/` and the page "Demo" links to it. If not, the page says so. The files of the demo must work under `/provenue/demo/`; the site does not check links inside the demo.

## Publishing

`.github/workflows/pages.yml` builds and publishes on each push to `main`. In the settings of the repository, under Pages, the source must be "GitHub Actions". The workflow does not run Lean.
