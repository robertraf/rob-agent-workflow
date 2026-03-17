# Go Template

Additional CLAUDE.md sections for Go projects. Applied when `/sync-config` detects `go.mod`.

---

## Detection signals

- `go.mod` exists
- `go.sum` exists
- `cmd/` or `internal/` directory structure

## Additional sections

### [REQUIRED] Build and test

```markdown
## Build and test

- Build: `go build ./...`
- Test: `go test ./...`
- Test verbose: `go test -v ./...`
- Lint: `golangci-lint run`
- Vet: `go vet ./...`
```

### [RECOMMENDED] Go conventions

```markdown
## Go conventions

- Module path: [module name from go.mod]
- Project layout: [standard Go layout, cmd/, internal/, pkg/]
- Error handling: [wrap with fmt.Errorf, use errors.Is/As, etc.]
- Interfaces: [accept interfaces, return structs]
```
