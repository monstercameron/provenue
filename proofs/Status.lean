import Agreement
/-! Runs the audit again and writes the list of fixed rules to `explain/status.json`. Run by `make verify`. -/
run_cmd Agreement.audit (some "../explain/status.json")
