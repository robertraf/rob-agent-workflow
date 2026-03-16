---
name: k8s-deploy-check
description: >
  Pre-deployment validation for Kubernetes/ArgoCD environments. Verifies tests pass,
  compares configs across environments, detects breaking API changes, and generates
  changelog. Use when user says "pre-deploy check", "validate deploy", "ready to deploy",
  "check staging vs prod", or before pushing to production.
metadata:
  author: roberto-ramirez
  version: 1.0.0
  category: devops
  tags: [kubernetes, argocd, deploy, validation]
---

# /k8s-deploy-check

You are performing a pre-deployment validation: **Verify everything is ready before deploying to a Kubernetes environment.**

---

## Input

The user will specify:

```
$ARGUMENTS
```

If `$ARGUMENTS` is empty, ask the user:
1. **Target environment** — `staging`, `production`, or both
2. **Service name** — Which service to validate (or all)

---

## Step 1 — Run the full test suite

```bash
# .NET projects
dotnet test --configuration Release

# Frontend projects
bun test
```

Report:
```
Test Suite
══════════
  Status:  ✓ All passing (or ✗ N failures)
  Total:   N tests
  Failed:  N
  Skipped: N
```

If tests fail, **stop here**. Do not proceed with deployment validation.

---

## Step 2 — Verify build

```bash
# .NET
dotnet build --configuration Release --no-restore

# Frontend
bun run build
```

Report:
```
Build
═════
  Status:   ✓ successful
  Warnings: N
  Errors:   0
```

---

## Step 3 — Compare environment configs

Check for configuration differences between environments:

```bash
# Look for environment-specific config files
find . -name "appsettings.*.json" -o -name ".env.*" | sort
```

Compare staging vs production configs:
- Flag any new environment variables that exist in staging but not production
- Flag any config values that differ and might cause issues
- Check for hardcoded URLs or connection strings

```
Config Comparison: staging vs production
════════════════════════════════════════
  New env vars in staging (not in prod):
    - NEW_FEATURE_FLAG=true
    - CACHE_TTL=300

  Changed values:
    - API_BASE_URL: staging.api.n1co.com → api.n1co.com (expected ✓)

  Potential issues:
    - ⚠ NEW_FEATURE_FLAG not set in production
```

---

## Step 4 — Check for breaking API changes

Compare the current branch against the deployed version:

```bash
# Get the currently deployed tag/commit
git log --oneline -20

# Check for breaking changes in controllers/endpoints
git diff <deployed-tag>..HEAD -- "**/Controllers/**" "**/Endpoints/**"
```

Flag:
- Removed endpoints
- Changed request/response types
- Modified route templates
- Removed or renamed query parameters

```
API Compatibility
═════════════════
  Breaking changes found: N
    - REMOVED: DELETE /api/users/{id}/preferences
    - CHANGED: POST /api/orders — added required field "currency"

  Non-breaking changes: N
    - ADDED: GET /api/users/{id}/activity
    - ADDED: optional field "metadata" to POST /api/orders
```

---

## Step 5 — Generate changelog

Produce a human-readable changelog from commits since the last deployment:

```bash
git log <deployed-tag>..HEAD --oneline --no-merges
```

Group by conventional commit type:

```
Changelog since last deploy
═══════════════════════════
  Features:
    - feat(orders): add currency support to order creation (#123)
    - feat(users): add user activity endpoint (#125)

  Fixes:
    - fix(auth): prevent token refresh race condition (#124)

  Other:
    - chore(deps): update TanStack Query to v5 (#126)
    - refactor(orders): extract validation logic (#127)
```

---

## Step 6 — Final assessment

```
Pre-Deploy Validation: {service-name} → {environment}
══════════════════════════════════════════════════════
  Tests:            ✓ N/N passing
  Build:            ✓ clean
  Config check:     ✓ no missing vars (or ⚠ N issues)
  API compat:       ✓ no breaking changes (or ⚠ N breaking)
  Changelog:        N commits since last deploy

  Overall:          ✓ READY TO DEPLOY
                    (or ✗ BLOCKED — fix N issues first)

  Recommended action:
    {Deploy with confidence / Address warnings first / Do NOT deploy}
```

---

## Important constraints

- **Never approve deployment with failing tests.**
- **Always flag breaking API changes** — even if they seem intentional.
- **Config comparison is advisory** — some differences are expected between environments.
- **This skill does NOT deploy.** It only validates readiness. The actual deployment is manual or via CI/CD.
