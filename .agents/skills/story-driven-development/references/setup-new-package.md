# Story-driven development — setting up the pattern for a new package

The steps to adopt the pattern in a package.

## Setting Up the Pattern for a New Package

### 1. Name the files after the feature

Choose a `{FeatureName}` that matches the package's product name in PascalCase:

- `feature-viewer` → `FeatureViewer`
- `icons` → `Icons`
- `parser` → `Parser`

### 2. Create `{FeatureName}Roadmap.mdx`

```mdx
import { Meta } from '@storybook/blocks';
import { FeatureDemo } from './components/FeatureDemo.js';
import { ProgressTable } from './components/ProgressTable.js';

<Meta title="{Package}/{FeatureName}" />

# {FeatureName}

---

## Progress at a glance

<ProgressTable
  rows={[{ id: 'I-1', status: 'planned', href: '#i-1--...', feature: 'Infrastructure scaffold' }]}
/>
```

### 3. Create `Guidelines.mdx`

Start from the package planning doc. Required sections:

- Overview and architecture
- Test contract (CT + IT + semantic layers)
- Feature specifications (`#### {ID}` sections with operator lists, test requirements, spec refs)
- "Keeping `{FeatureName}Roadmap.mdx` honest" instructions (two sync rules)

### 4. Copy Storybook components

Copy `FeatureDemo.js`, `ProgressTable.js`, and related components from the reference package's `src/stories/components/`, or write them fresh when no reference package exists.

### 5. Update `AGENTS.md`

```markdown
## Story-based development

Feature delivery follows the story preset of the changeset's `## Workflow` (`/story-red` first).

- **Spec**: `src/stories/Guidelines.mdx`
- **Tracker**: `src/stories/{FeatureName}Roadmap.mdx`
- **Usage**: `/story-red src/stories/{FeatureName}Roadmap.mdx {ID}`
```

### 6. Add E2E smoke test

```ts
// cypress/e2e/stories.e2e.cy.ts
const MDX_PAGES = [
  { id: '{package-kebab}-{feature-name-kebab}--docs', name: '{FeatureName} MDX' },
  { id: '{package-kebab}-guidelines--docs', name: 'Guidelines MDX' },
] as const;
```

Storybook generates the ID from the `<Meta title>` by kebab-casing and replacing `/` with `-`.
