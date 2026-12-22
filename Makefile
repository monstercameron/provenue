.PHONY: proofs generate committed agreement lawcheck notes test compare compare-write portal demo freelancer site verify
LAKE = cd proofs && lake
proofs:            ## check every proof
	$(LAKE) build
generate: proofs   ## print the Go kernel from the proved rules
	$(LAKE) exe emit ../kernel
	gofmt -w kernel/*_gen.go
lawcheck:          ## compare every constant, and every quote in the blind fact lists, with the archived law
	python3 tools/lawcheck.py
	python3 tools/textcheck.py
	python3 tools/ledger.py
	python3 bench/mutation/ledger.py
	python3 tools/factcheck.py
	python3 tools/choicecheck.py
audit: proofs      ## fail on sorry, axioms or native_decide
	! grep -rnE '\b(sorry|native_decide|unsafe|axiom)\b' proofs/TaxKernel proofs/TaxKernel.lean
	$(LAKE) env lean Audit.lean
agreement: generate ## fail if a theorem that fixes an answer leans on the rule itself, and write explain/status.json
	! grep -rnE '\b(sorry|native_decide|unsafe|axiom)\b' proofs/Spec proofs/Spec.lean proofs/Agreement proofs/Agreement.lean --include='*.lean' --exclude=Audit.lean
	$(LAKE) env lean AuditTest.lean
	$(LAKE) env lean Status.lean
test:              ## Go tests, including the printer check
	go vet ./...
	go test ./...
committed:         ## the committed kernel is exactly what the proofs print (run after generate)
	git diff --exit-code -- kernel
notes: generate     ## write proofs/PROOF_NOTES.md and fail if a rule or theorem is unexplained
	python3 tools/proofnotes.py
	python3 tools/coverage.py
	go run ./web/gensources
compare:            ## check outside cases against the committed report
	go run ./bench/compare
compare-write:      ## update the outside comparison and evidence files
	go run ./bench/compare -write
	python3 tools/evidence.py
	go run ./tools/reviewpack
portal:             ## build the browser program and the server into bin/provenue
	rm -f web/dist/*.wasm* web/dist/*.js* web/dist/fw-manifest.json
	go run github.com/monstercameron/GoWebFrameWerks/cmd/fw@v1.20.0 build --config web/fw.json --profile release --out web/dist
	go build -tags production -trimpath -o bin/provenue ./cmd/provenue
site:               ## write the public site into site/dist, with demo/dist and freelancer/dist if they exist
	go run ./site
demo:               ## build the business demo as static files into demo/dist, for any folder of a site
	go run ./demo/gen
	rm -rf demo/build demo/dist
	go run github.com/monstercameron/GoWebFrameWerks/cmd/fw@v1.20.0 build --config demo/fw.json --profile release --out demo/build
	go run github.com/monstercameron/GoWebFrameWerks/cmd/fw@v1.20.0 export --config demo/fw.json --target static --ssr --out demo/dist
	go run ./demo/pack -dir demo/dist
freelancer:         ## build the page for a freelancer's 2026 return into freelancer/dist
	go run ./freelancer/gen
	rm -rf freelancer/build freelancer/dist
	go run github.com/monstercameron/GoWebFrameWerks/cmd/fw@v1.20.0 build --config freelancer/fw.json --profile release --out freelancer/build
	go run github.com/monstercameron/GoWebFrameWerks/cmd/fw@v1.20.0 export --config freelancer/fw.json --target static --ssr --out freelancer/dist
	go run ./demo/pack -dir freelancer/dist
verify: generate audit agreement lawcheck notes test compare portal   ## everything
