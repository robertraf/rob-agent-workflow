# Known Migration Patterns

Reference guide for common migration transformations. Use this to understand the source and target patterns for each migration type.

---

## CSS Modules → Tailwind CSS

**Source pattern**: `import styles from './Component.module.css'` + `className={styles.container}`
**Target pattern**: `className="flex items-center ..."` (utility classes inline)

### Transformation rules
1. Replace `import styles from '*.module.css'` → remove import
2. Replace `className={styles.xyz}` → `className="tailwind-classes"`
3. Map CSS properties to Tailwind utilities (e.g., `display: flex` → `flex`)
4. Handle conditional classes: `clsx(styles.a, condition && styles.b)` → `cn("class-a", condition && "class-b")`
5. Delete the `.module.css` file after migration

### Common pitfalls
- CSS animations need `@keyframes` in `tailwind.config.ts`
- Media queries → use responsive prefixes (`md:`, `lg:`)
- CSS variables → may need to stay in global CSS or map to Tailwind theme

---

## HeroUI → shadcn/ui

**Source pattern**: `import { Button } from '@heroui/react'`
**Target pattern**: `import { Button } from '@/components/ui/button'`

### Transformation rules
1. Replace `@heroui/react` imports with `@/components/ui/{component}`
2. Map prop names (HeroUI → shadcn/ui equivalents)
3. Update variant names (e.g., `color="primary"` → `variant="default"`)
4. Replace HeroUI-specific components with shadcn equivalents
5. Update `className` props for Tailwind compatibility

### Component mapping
| HeroUI | shadcn/ui | Notes |
|--------|-----------|-------|
| `Button` | `Button` | Props differ: `color` → `variant` |
| `Input` | `Input` | Props differ: `label` is separate |
| `Modal` | `Dialog` | Structure differs significantly |
| `Table` | `Table` | API is completely different |
| `Tabs` | `Tabs` | Similar API |
| `Card` | `Card` | Similar structure |
| `Dropdown` | `DropdownMenu` | Different component tree |

---

## useFormCompat → TanStack Form

**Source pattern**: `import { useFormCompat } from '@/hooks/useFormCompat'`
**Target pattern**: `import { useForm } from '@tanstack/react-form'`

### Transformation rules
1. Replace `useFormCompat` import with `useForm` from `@tanstack/react-form`
2. Replace form initialization: `useFormCompat({ defaultValues })` → `useForm({ defaultValues })`
3. Replace field registration: `register('fieldName')` → `form.Field({ name: 'fieldName' })`
4. Replace validation: custom validators → TanStack Form validators
5. Replace submission: `handleSubmit(onSubmit)` → `form.handleSubmit()`
6. Update form state access: `formState.errors` → field-level `state.meta.errors`

### Key differences
- TanStack Form uses render props for fields instead of `register()`
- Validation is field-level, not form-level
- Error display is per-field via `field.state.meta.errors`
- Submission handler is on the form, not passed to handleSubmit

---

## Generic pattern migration template

For any new migration type, document:

1. **Source import pattern** — The import statement to search for
2. **Target import pattern** — The replacement import
3. **API mapping** — How function/component calls change
4. **Prop mapping** — How props/parameters change
5. **State access** — How state/data access patterns change
6. **Validation** — How to verify the migration is correct
7. **Known edge cases** — Patterns that need special handling
