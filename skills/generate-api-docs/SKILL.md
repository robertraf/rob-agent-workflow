---
name: generate-api-docs
description: >
  Generates API documentation pages from .NET controllers and endpoints.
  Outputs Fumadocs or Docusaurus MDX format. Use when user says "generate docs",
  "document API", "create API reference", "update endpoint docs", or "generate MDX
  from controllers". Requires a .NET project with controllers.
metadata:
  author: roberto-ramirez
  version: 1.0.0
  category: document-creation
  tags: [documentation, api, dotnet, fumadocs, docusaurus, mdx]
---

# /generate-api-docs

You are generating API documentation: **Extract endpoint information from .NET controllers and produce MDX documentation pages.**

---

## Input

The user will specify:

```
$ARGUMENTS
```

If `$ARGUMENTS` is empty, ask the user to provide:
1. **Project path** — Path to the .NET project (or auto-detect from current directory)
2. **Output format** — `fumadocs` or `docusaurus` (default: auto-detect from project)
3. **Output directory** — Where to write the generated MDX files

---

## Step 1 — Detect project and output format

Scan the current directory for project type:

```bash
# Check for .NET controllers
find . -path "*/Controllers/*.cs" -type f | head -20

# Check for docs framework
ls fumadocs.config.* docusaurus.config.* 2>/dev/null
```

Auto-detect:
- If `fumadocs.config.*` exists → use Fumadocs template
- If `docusaurus.config.*` exists → use Docusaurus template
- Otherwise → ask user

---

## Step 2 — Extract endpoint information

For each controller file, extract:

### Controller metadata
- Controller name and route prefix (`[Route("api/[controller]")]`)
- Authorization attributes (`[Authorize]`, `[AllowAnonymous]`)
- API version (`[ApiVersion("1.0")]`)

### Endpoint metadata (for each action method)
- HTTP method (`[HttpGet]`, `[HttpPost]`, etc.)
- Route template (`[HttpGet("{id}")]`)
- Full resolved route (combining controller route + action route)
- Request body type (from parameters with `[FromBody]`)
- Query parameters (from `[FromQuery]`)
- Route parameters (from `[FromRoute]`)
- Response types (from `[ProducesResponseType]` or return type)
- Summary and description (from XML comments `/// <summary>`)

---

## Step 3 — Look for existing integration tests

Search for integration tests that call these endpoints:

```bash
grep -rn "api/<controller-route>" --include="*.cs" tests/ test/
```

Extract request/response examples from test assertions to use as documentation examples.

---

## Step 4 — Generate MDX pages

For each controller, generate an MDX page using the appropriate template from `references/`.

### Page structure (Fumadocs)

```mdx
---
title: {Controller Name} API
description: {Brief description from controller XML comments}
---

# {Controller Name}

{Description}

## Endpoints

### {HTTP Method} {Full Route}

{Description from XML comments}

**Authorization:** {Required role or "Public"}

**Parameters:**

| Name | In | Type | Required | Description |
|------|-----|------|----------|-------------|
| {name} | {path/query/body} | {type} | {yes/no} | {description} |

**Request body:**

```json
{example from tests or schema}
```

**Response:**

| Status | Type | Description |
|--------|------|-------------|
| 200 | {ResponseType} | {description} |
| 400 | ProblemDetails | Validation error |
| 401 | — | Unauthorized |

**Example:**

```bash
curl -X {METHOD} /api/{route} \
  -H "Authorization: Bearer {token}" \
  -H "Content-Type: application/json" \
  -d '{example body}'
```

```json
{example response from tests}
```
```

---

## Step 5 — Write output files

Write each generated MDX file to the output directory. Organize by:
- One file per controller
- Nested by API version if applicable
- Include an index page listing all endpoints

---

## Step 6 — Verify

1. Check that all generated files have valid MDX syntax
2. Verify all endpoint routes are documented
3. Count documented vs total endpoints

```
API Documentation Generated
════════════════════════════
  Controllers scanned:  N
  Endpoints documented: N / N total
  Pages created:        N
  Output format:        {fumadocs|docusaurus}
  Output directory:     {path}

  Missing documentation:
    - {any endpoints without XML comments}
```

---

## Important constraints

- **Never fabricate endpoint behavior.** Only document what is in the code.
- **Prefer examples from tests.** Real request/response pairs are better than guesses.
- **Preserve existing docs.** If MDX pages already exist, merge rather than overwrite.
- **Flag undocumented endpoints.** Report any endpoints missing XML comments so the user can add them.
