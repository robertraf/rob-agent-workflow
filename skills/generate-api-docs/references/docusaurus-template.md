# Docusaurus MDX Template

Use this template when generating API documentation for projects using Docusaurus.

---

## Page template

```mdx
---
sidebar_label: {{controllerName}}
sidebar_position: {{position}}
title: {{controllerName}} API
description: {{controllerDescription}}
tags:
  - api
  - {{controllerTag}}
---

# {{controllerName}} API

{{controllerDescription}}

**Base URL:** `{{baseRoute}}`

:::info Authentication
{{#if requiresAuth}}
All endpoints require a valid Bearer token unless marked as **Public**.
{{else}}
This controller has public endpoints. Authentication requirements are noted per endpoint.
{{/if}}
:::

---

{{#each endpoints}}
## {{httpMethod}} `{{fullRoute}}`

{{description}}

| Property | Value |
|----------|-------|
| **Method** | `{{httpMethod}}` |
| **Route** | `{{fullRoute}}` |
| **Auth** | {{#if authRequired}}{{authRole}}{{else}}Public{{/if}} |

{{#if parameters.length}}
### Parameters

| Name | In | Type | Required | Description |
|------|-----|------|----------|-------------|
{{#each parameters}}
| `{{name}}` | {{location}} | `{{type}}` | {{required}} | {{description}} |
{{/each}}
{{/if}}

{{#if requestBody}}
### Request Body

```json title="Request"
{{requestBodyExample}}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
{{#each requestBody.fields}}
| `{{name}}` | `{{type}}` | {{required}} | {{description}} |
{{/each}}
{{/if}}

### Responses

| Status | Type | Description |
|--------|------|-------------|
{{#each responses}}
| `{{statusCode}}` | `{{type}}` | {{description}} |
{{/each}}

{{#if example}}
### Example

```bash title="Request"
curl -X {{httpMethod}} {{baseUrl}}{{fullRoute}} \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json"{{#if requestBodyExample}} \
  -d '{{requestBodyExample}}'{{/if}}
```

```json title="Response ({{responses.0.statusCode}})"
{{responseExample}}
```
{{/if}}

---

{{/each}}
```

---

## File naming convention

- File: `{controller-name-kebab}.mdx` (e.g., `user-preferences.mdx`)
- Location: `docs/api/{version}/` (e.g., `docs/api/v1/`)

## Frontmatter fields

- `sidebar_label`: Controller name (short form for sidebar)
- `sidebar_position`: Numeric ordering in the sidebar
- `title`: Controller name + "API" (full page title)
- `description`: From controller XML `<summary>` comment
- `tags`: Always include `api` + domain-specific tag
