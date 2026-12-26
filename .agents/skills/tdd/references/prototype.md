# `/prototype` — Create a Prototype

## Overview

This command guides rapid prototype creation for experimentation and validation.

**For technology decisions, read `.agents/profile/tooling.md` § _Tech stack_.**

## Three Prototype Types

### 1. Whole App Prototype

- **Location**: `packages/` directory
- **Naming**: `<app-name>-prototype` (e.g., `todo-app-prototype`)
- **Purpose**: Complete application from start to end
- **Style Library**: Any preferred library for rapid development

### 2. New Component Prototype

- **Location**: Inside designated app directory
- **Naming**: `MyComponentPrototype.tsx` (Prototype suffix)
- **Export Name**: `MyComponentPrototype` (Prototype suffix)
- **Purpose**: New components within existing apps
- **Style Library**: Use app's existing style library

### 3. Replacement Component Prototype

- **Location**: Next to original component
- **Naming**: `MyComponentPrototype.tsx` (Prototype.tsx suffix)
- **Export Name**: `MyComponentPrototype` (Prototype suffix)
- **Purpose**: Replacement for existing components
- **Style Library**: Use app's existing style library

## Prototype Characteristics

✅ **Focus on:**

- Minimal styling effort (behavior over visuals)
- Rapid development
- Clickable, navigable functionality
- Independent operation

❌ **Don't invest in:**

- Visual polish
- Code quality/cleanliness
- Complex dependencies
- Production readiness

## Critical Annotation

**ALL prototype code MUST have:**

```typescript
// HOLD: PROTOTYPE, DO NOT MERGE
```

This prevents accidental merging to production.

## Workflow

### Step 1 — Create Plan and Diagram

**Create mermaid diagram** showing user interaction flow:

```mermaid
graph TD
    A[User lands on page] --> B[Sees options]
    B --> C{User clicks}
    C --> D[Action 1]
    C --> E[Action 2]
```

### Step 2 — Present Plan to User

Show plan and diagram to User.
Ask if they want modifications before implementation.

### Step 3 — Implement Working Prototype

After user approval:

- Focus on clickable, navigable functionality
- Minimal styling (behavior over form)
- Quick iteration over perfection

### Step 4 — Add to Storybook

Create stories in storybook package (not inline):

```typescript
// stories/MyPrototype.stories.tsx
export default {
  title: 'Prototypes/MyComponent',
  component: MyComponentPrototype,
};

export const Default = () => <MyComponentPrototype />;
```

### Step 5 — Include Documentation

Storybook should contain:

- Description of prototype
- Attached interaction diagram
- Usage examples

## Requirements

### Isolation

- Each prototype built with fresh thinking
- Ignore existing prototypes
- No cross-prototype dependencies

### No Cross-Dependencies

- Other prototypes unchanged by new requests
- Keep prototypes independent

### Storybook Display

- Prototypes displayed in Storybook only
- No independent tooling needed

### Simple Naming

- Clear, descriptive names
- Avoid unclear abbreviations

### Latest Dependencies

- When adding dependencies
- Use latest versions available in workspace

## Verification Steps

### 1. Build Verification

```bash
the profile's build command (`.agents/profile/commands.md` § *Build a package*)
```

Ensure prototype builds successfully.

### 2. Error Resolution

Fix any build errors immediately.

### 3. Storybook Integration

Verify prototype displays correctly in Storybook:

```bash
yarn storybook
```

### 4. Annotation Check

Ensure all files have "HOLD: PROTOTYPE, DO NOT MERGE" comment.

## Output Format

````markdown
## 🎨 Prototype Created

### Type

[Whole App | New Component | Replacement Component]

### Location

- **Package/Directory**: `path/to/prototype`
- **Files**: [list key files]

### Interaction Flow

```mermaid
[interaction diagram]
```

### Implementation

- [x] Plan created with diagram
- [x] User approval obtained
- [x] Prototype implemented
- [x] Storybook stories added
- [x] Documentation included

### Features

- Feature 1: [description]
- Feature 2: [description]

### Storybook

**Location**: `stories/MyPrototype.stories.tsx`
**Title**: Prototypes/MyComponent

**Stories:**

- Default
- [Other variations]

### Build Status

```bash
the profile's build command (`.agents/profile/commands.md` § *Build a package*)
```

**Status**: ✅ Passing

### Storybook Display

```bash
yarn storybook
```

**URL**: http://localhost:6006/?path=/story/prototypes-mycomponent--default

### Annotations

- ✅ All files annotated with "HOLD: PROTOTYPE, DO NOT MERGE"

### Next Steps

1. View in Storybook: `yarn storybook`
2. Test interactions
3. Provide feedback for iteration
4. When approved, use for production implementation planning
````

## Best Practices

✅ **Do:**

- Create plan with diagram first
- Get user approval before implementing
- Focus on functionality over form
- Add "HOLD" annotation to all files
- Create Storybook stories
- Keep prototypes isolated
- Use latest dependencies

❌ **Don't:**

- Don't invest in styling
- Don't focus on code quality yet
- Don't create cross-prototype dependencies
- Don't forget HOLD annotation
- Don't skip Storybook integration
- Don't skip build verification

## Related

**Rules**: `.agents/profile/tooling.md` § _Tech stack_
**Commands**: None (prototypes are standalone experiments)
