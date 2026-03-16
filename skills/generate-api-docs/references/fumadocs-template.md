# Fumadocs MDX Template

Use this template when generating API documentation for projects using Fumadocs.

---

## Page template

```mdx
---
title: {{controllerName}} API
description: {{controllerDescription}}
---

import { Callout } from 'fumadocs-ui/components/callout';
import { Tab, Tabs } from 'fumadocs-ui/components/tabs';

# {{controllerName}}

{{controllerDescription}}

**Base URL:** `{{baseRoute}}`

{{#if requiresAuth}}
<Callout type="info">
  All endpoints in this controller require authentication unless marked as public.
</Callout>
{{/if}}

---

{{#each endpoints}}
## {{httpMethod}} `{{fullRoute}}`

{{description}}

{{#if authRequired}}
**Authorization:** {{authRole}}
{{else}}
**Authorization:** Public
{{/if}}

{{#if parameters.length}}
### Parameters

| Name | Location | Type | Required | Description |
|------|----------|------|----------|-------------|
{{#each parameters}}
| `{{name}}` | {{location}} | `{{type}}` | {{required}} | {{description}} |
{{/each}}
{{/if}}

{{#if requestBody}}
### Request Body

```json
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
| {{statusCode}} | `{{type}}` | {{description}} |
{{/each}}

{{#if example}}
### Example

<Tabs items={['Request', 'Response']}>
  <Tab value="Request">
```bash
curl -X {{httpMethod}} {{baseUrl}}{{fullRoute}} \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json"{{#if requestBodyExample}} \
  -d '{{requestBodyExample}}'{{/if}}
```
  </Tab>
  <Tab value="Response">
```json
{{responseExample}}
```
  </Tab>
</Tabs>
{{/if}}

---

{{/each}}
```

---

## File naming convention

- File: `{controller-name-kebab}.mdx` (e.g., `user-preferences.mdx`)
- Location: `content/docs/api/{version}/` (e.g., `content/docs/api/v1/`)

## Frontmatter fields

- `title`: Controller name + "API"
- `description`: From controller XML `<summary>` comment
- `icon`: Optional Lucide icon name relevant to the domain
