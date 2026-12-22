.PHONY: proofs generate lawcheck notes test compare verify
LAKE = cd proofs && lake
proofs:            ## check every proof
	$(LAKE) build
generate: proofs   ## print the Go kernel from the proved rules
	$(LAKE) exe emit ../kernel
	gofmt -w kernel/*_gen.go
lawcheck:          ## compare every constant with the archived law
	python3 tools/lawcheck.py
audit: proofs      ## fail on sorry, axioms or native_decide
	! grep -rnE '\b(sorry|native_decide|unsafe|axiom)\b' proofs/TaxKernel proofs/TaxKernel.lean
	$(LAKE) env lean Audit.lean
test:              ## Go tests, including the printer check
	go vet ./...
	go test ./...
notes: generate     ## write proofs/PROOF_NOTES.md and fail if a rule or theorem is unexplained
	python3 tools/proofnotes.py
	python3 tools/coverage.py
compare:            ## run 27,071 outside cases (IRS tables, official examples, two open-source calculators)
	go run ./bench/compare -write
verify: generate audit lawcheck notes test compare   ## everything
