# .NET Backend — CLAUDE.md Template

Standard sections for CLAUDE.md in .NET backend projects. Project-specific sections should be added after these standard sections.

---

## Template

```markdown
# {project-name} — Claude Context

## What this project is

{Brief description of the API/service, its domain, and consumers.}

## Tech stack

- .NET 8 with C# 12
- ASP.NET Core Web API
- Entity Framework Core (SQL Server / PostgreSQL)
- MediatR for CQRS
- FluentValidation for request validation
- NUnit + FluentAssertions for testing

## Architecture

- **Clean Architecture**: Domain → Application → Infrastructure → API
- **CQRS**: Commands and Queries separated via MediatR
- **Multi-tenant**: {tenant strategy — header-based, subdomain, etc.}

## Project structure

| Project | Purpose |
|---------|---------|
| `{name}.Domain` | Entities, value objects, domain events |
| `{name}.Application` | Commands, queries, handlers, interfaces |
| `{name}.Infrastructure` | EF Core, external services, repositories |
| `{name}.Api` | Controllers, middleware, DI configuration |
| `{name}.Tests` | Unit and integration tests |

## Development commands

| Command | Purpose |
|---------|---------|
| `dotnet build` | Build the solution |
| `dotnet test` | Run all tests |
| `dotnet run --project src/{name}.Api` | Start the API |
| `dotnet ef migrations add {Name}` | Create a migration |
| `dotnet ef database update` | Apply migrations |

## Code conventions

- **Naming**: PascalCase for public members, `_camelCase` for private fields
- **Controllers**: Thin — delegate to MediatR handlers
- **Handlers**: One class per command/query, single responsibility
- **Validation**: FluentValidation validators auto-registered via DI
- **DTOs**: Request/Response records in the Application layer
- **Entities**: Rich domain models with behavior, no anemic entities
- **Repositories**: Interface in Application, implementation in Infrastructure

## Testing

- Framework: NUnit with FluentAssertions
- Unit tests: Test handlers, validators, domain logic in isolation
- Integration tests: TestContainers for database, WebApplicationFactory for API
- No mocking the database — use real database in integration tests
- Test naming: `{Method}_Should{Expected}_When{Condition}`

## Git conventions

- Branch: `feat/{issue-number}-{short-name}`
- Commits: Conventional Commits format
- PR: Imperative title, link to issue with `Closes #N`

## Important patterns

{Project-specific patterns — multi-tenancy, event sourcing, background jobs, etc.}
```

---

## Notes

- Sections above "Important patterns" are standard and should be synced
- "Important patterns" and anything below are project-specific — do not overwrite
- Adjust architecture section if the project uses a different pattern (e.g., vertical slices)
- Adjust testing section if using xUnit instead of NUnit
