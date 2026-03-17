# .NET Template

Additional CLAUDE.md sections for .NET projects. Applied when `/sync-config` detects `*.sln`, `*.slnx`, or `*.csproj` files.

---

## Detection signals

- `*.sln` or `*.slnx` solution file exists
- `*.csproj` project files exist
- `global.json` exists
- `Directory.Build.props` exists

## Additional sections

### [REQUIRED] Solution structure

```markdown
## Solution structure

- Solution: `[solution file path]`
- Main project: `[project path]`
- Test project: `[test project path]`
- Shared: `[shared project paths if any]`
```

### [REQUIRED] Build and test

```markdown
## Build and test

- Build: `dotnet build`
- Test: `dotnet test`
- Single test: `dotnet test --filter "FullyQualifiedName~[TestName]"`
- Watch: `dotnet watch test --project [test project]`
```

### [RECOMMENDED] .NET conventions

```markdown
## .NET conventions

- Target framework: [net8.0, net9.0, etc.]
- Nullable reference types: [enabled/disabled]
- Central Package Management: [yes/no — check Directory.Packages.props]
- Code style: [editorconfig, StyleCop, etc.]
```

### [RECOMMENDED] Project patterns

```markdown
## Patterns

- DI registration: [extension methods, module pattern, etc.]
- Configuration: [Options pattern, IConfiguration, etc.]
- Testing: [xUnit/NUnit/MSTest, Verify, TestContainers, etc.]
```
