# RPC server

The server registers the procedures from [the API contract](../api/README.md)
and serves them under `/_fw/rpc/`. Run it from the repository root with
`mise x -- go run ./cmd/provenue -addr 127.0.0.1:8080`.

The server gives each condition from the kernel registry an ID based on its
question text. Before the kernel evaluates a rule, the server checks the
choice labels and supplied IDs. For ordinary evaluation it requires every
applicable answer to be yes. It returns the formula result with a notice
about what was checked.

The server tests post raw requests to the running routes, including the
duplicate and surplus answer examples from review 010. Run them with
`mise x -- go test ./server/...`.
