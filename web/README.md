# The web portal

The portal is written in Go: `ui/` draws every page, both on the server and in the browser; `client/` is the browser program (WebAssembly); and
`../cmd/provenue` is the server. It contains no tax formula. The pages send whole cents to the typed procedures of package `api` and show what comes back.
The only arithmetic in `ui/` is in `units.go`, which turns "1,250.50" into 125050 and back, on the digits alone.

This is a research project, not tax advice. Every page says so.

## Build and run

Run these from the root of the repository. `fw` is the build tool of GoWebFrameWerks; its version must match `go.mod`.

```sh
mise x -- go run ./web/gensources                 # links from quotations to public sources; run it when explain.json or law/MANIFEST.tsv changes
rm -f web/dist/*.wasm* web/dist/*.js* web/dist/fw-manifest.json
mise x -- go run github.com/monstercameron/GoWebFrameWerks/cmd/fw@v1.20.0 build --config web/fw.json --profile release --out web/dist
mise x -- go build -tags production -trimpath -o bin/provenue ./cmd/provenue
bin/provenue -addr 127.0.0.1:8080
```

The built files go into the server's binary, so build the browser program first. A server built without it still sends readable pages, but the forms do
not work, and it logs a warning. Built files are not committed.

`fw build --profile dev` has a problem with this portal: in GoWebFrameWerks v1.20.0 a click on a link inside the page fails with
`FW-APP-BLOCKING-HANDLER` when the next page loads its data over RPC. The release profile does not have this problem.

## Pages

| Address | What it does |
|---|---|
| `/` | What the project is, with one worked number |
| `/year` | A guided form for one business and one year |
| `/year/example/cafe`, `/year/example/consultant` | Invented businesses with their results |
| `/paycheck`, `/sale`, `/property` | One paycheck, one sale, one purchase of property |
| `/rules` | Every rule in the kernel, with a search field |
| `/rules/{name}` | One rule: a calculator made from its description, the words of the law, what is proved and what is not |

A rule page submits answers by the question IDs in the [API](../api/README.md).
It asks the questions that apply to the selected inputs. The form says when
the rule has no recorded conditions. A successful result on a rule with
conditions says that all applicable recorded conditions were satisfied.

"Why this number?" is beside every tax. It asks the kernel again with the same arguments and shows the arguments, the result, the law and the theorems. If
the program in the browser has not started, it is an ordinary link to the page of the rule.

## Tests

`mise x -- go test ./web/... ./cmd/...` renders every page and the page of every rule on the server, checks the reading and writing of numbers, and checks that
no label describes a number in the form the kernel stores it (for example "per 100,000") where the page shows a percentage.

The screenshots in `screenshots/` show invented examples.
