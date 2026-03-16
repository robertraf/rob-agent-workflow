# Migration Quality Criteria

Checklist for validating the quality of a completed batch migration.

---

## Universal Criteria (all migration types)

### Must Pass
- [ ] **Zero residual old patterns** — `grep -r "OLD_PATTERN" src/` returns 0 matches
- [ ] **All tests passing** — `bun test` or `dotnet test` exits 0
- [ ] **Build succeeds** — `bun run build` or `dotnet build` exits 0
- [ ] **No TypeScript errors** — `bun run typecheck` or `tsc --noEmit` exits 0 (frontend)
- [ ] **No new lint warnings** — `bun run lint` produces no new warnings related to migration

### Should Pass
- [ ] **Consistent naming** — New imports/usage follow project conventions
- [ ] **No TODO/FIXME left behind** — No migration-related TODOs remain
- [ ] **No commented-out old code** — Old pattern code is deleted, not commented
- [ ] **No unnecessary type assertions** — `as any` or `as unknown` not added to bypass type issues
- [ ] **Tests cover new patterns** — Existing test coverage maintained or improved

### Nice to Have
- [ ] **Visual regression check** — UI looks the same before and after
- [ ] **Bundle size stable** — No significant increase in bundle size
- [ ] **Performance stable** — No regression in key metrics

---

## CSS Modules → Tailwind Criteria

- [ ] All `.module.css` files referenced by migrated components are deleted
- [ ] No `styles.xyz` references remain
- [ ] Responsive behavior preserved (media queries → Tailwind breakpoints)
- [ ] Dark mode behavior preserved (if applicable)
- [ ] Animations still work (custom keyframes in tailwind.config)
- [ ] `cn()` or `clsx()` used for conditional classes

---

## HeroUI → shadcn/ui Criteria

- [ ] No `@heroui/react` imports remain
- [ ] All shadcn/ui components are installed (`npx shadcn@latest add ...`)
- [ ] Variant props correctly mapped
- [ ] Accessibility attributes preserved
- [ ] Form integration still works (if component is in a form)
- [ ] Modal/Dialog focus trap works correctly

---

## useFormCompat → TanStack Form Criteria

- [ ] No `useFormCompat` imports remain
- [ ] Form submission works correctly
- [ ] Field validation fires on the expected events (blur, change, submit)
- [ ] Error messages display correctly
- [ ] Form reset works
- [ ] Nested/array fields work (if applicable)
- [ ] Form state (dirty, touched, submitting) still accessible where needed
