# Story-driven development — the Guidelines file

The implementation spec and its update rules.

## `Guidelines.mdx` — Implementation Spec

**Purpose**: The authoritative spec for _what each feature should implement_. Written once during package planning; updated with ✅ markers and PR links as features ship. Never deleted.

**Visible in Storybook as**: `{Package} / Guidelines`

**Extension**: `.mdx`. Visible in Storybook. Ensure no bare `<<` or unescaped `<` in prose — use Unicode `≪` for "much less than" and keep angle-bracket content in code spans.

### Structure

```mdx
import { Meta } from '@storybook/blocks';

<Meta title="{Package}/Guidelines" />

# Guidelines

**Date**: YYYY-MM-DD
**Status**: 🚧 In Progress — {ID} ✅ · {ID} ✅ · remaining PRs planned

---

## 1. Overview

{Architecture and purpose.}

## 2. Architecture

{Module layout, build commands.}

## 3. Test Contract

{CT + IT + semantic layer requirement.}

...

## {N}. Feature Specifications

#### {ID} — {Feature Name} _(✅ once shipped)_

**Operators:** `op1`, `op2` **Spec:** {ref} **PR:** [#NNN](url) _(added on ship)_

**Cypress (`{filename}.cy.tsx`):** {CT assertion; pixel-diff budget}
**Semantic:** {QR / pixel sample / OCR requirement}
**Vitest:** {IT assertion}

---

#### {Next ID} — {Feature Name}

...
```

### Update rules

The Guidelines file is **not updated when features ship**. It is updated only when the specification itself changes:

- Architecture decision that affects how a feature should be built
- Spec correction (wrong operator, wrong test requirement)
- Scope constraint that must be communicated to future implementors (e.g. "include `w` in F-3 because the fixture requires it")

Completion tracking (done flags, PR links, shipped markers) belongs entirely in `{FeatureName}Roadmap.mdx` and the changeset.
