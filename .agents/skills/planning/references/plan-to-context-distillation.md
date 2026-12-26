# Plan to Context — distillation guidelines and a worked example

The distillation focus and examples for `.agents/skills/planning/references/plan-to-context.md` § _3. Distillation Strategy_.

## Distillation Guidelines

### PRD Distillation (Non-Technical)

**Focus on:**

- What users need/want
- What problem this solves
- User-facing behavior and workflows
- Success metrics from user perspective
- UX/UI requirements
- Business value and context

**Extract from plan:**

- Problem statements
- User stories and scenarios
- Feature descriptions
- UI/UX sketches or descriptions
- Success criteria (user-facing)
- Scope and boundaries

**Example distillation:**

```
Plan: "We need to add support for multiple signature colors because users
      asked for it. Blue ink is most requested. Also stylus pressure would
      make signatures look more realistic."

↓

PRD:
## Proposed Changes

### Enhanced Signature Capabilities
- Multiple ink colors (black, blue, custom RGB)
- Pressure-sensitive rendering for realistic appearance
- Color picker integration in signature toolbar

## Acceptance Criteria
- User can select blue ink from signature toolbar
- User can choose custom color via color picker
- Stylus pressure affects line thickness and opacity
- Signatures render with selected color in final PDF
```

### Changeset Distillation (Technical)

**Focus on:**

- How to implement
- Architecture and design
- Technical approach and patterns
- Component interactions
- API contracts
- Testing strategy
- Performance considerations

**Extract from plan:**

- Technical approach descriptions
- Architecture decisions
- Component/module breakdown
- API/interface designs
- Data structures
- Integration points
- Testing approach
- Performance targets

**Example distillation:**

````
Plan: "Signature engine needs to accept color parameter (RGB). Pressure
      data from stylus events (0-1 float). Render stroke with variable
      width based on pressure. Store color in signature metadata."

↓

Changeset:
## Technical Changes

### State B (Target)

#### @acme/example
**Signature API**:
```typescript
interface SignatureOptions {
  inkColor: { r: number; g: number; b: number };
  pressureSensitive: boolean;
}

interface StrokePoint {
  x: number;
  y: number;
  pressure: number; // 0-1
}
```

**Rendering**:
- Variable stroke width: `baseWidth * (0.5 + pressure * 0.5)`
- Color blending: Alpha channel based on pressure
- Metadata storage: Ink color preserved in PDF annotation

### Testing Plan
- **Unit**: Color parameter correctly applied to stroke rendering
- **Integration**: Pressure data from stylus events captured
- **E2E**: Signature with custom color renders in PDF viewer
````

## Example Workflow

### Input: Planning Document

```markdown
# Async Export Feature Plan

## Problem

Users want to export large documents but UI freezes during processing.
Need async processing with progress tracking.

## Technical Approach

- Move export to background worker
- Store export job in database
- Poll for status via endpoint
- Send webhook when complete
- Archive stored in S3

## User Flow

1. User clicks export
2. See "Export started" toast
3. Poll status every 2 seconds
4. Download when ready
```

### Output: PRD Document

```markdown
# Async Export Feature - PRD

**Date**: 2025-01-15
**PRD Type**: Enhancement

## Affected Features

- **Export Workflow**: [export-workflow.md](../export-workflow.md) - Async processing
- **User Notifications**: [notifications.md](../notifications.md) - Progress updates

## Summary

Enable asynchronous document export with progress tracking for large files.

## Background

Synchronous exports cause UI freezes for large documents (>50 pages).
Users need ability to continue working while export processes in background.

## Proposed Changes

### Asynchronous Export Workflow

- Export initiated without blocking UI
- Real-time progress tracking
- Notification when export completes
- Download link provided in notification

### User Experience

1. User initiates export → Immediate confirmation toast
2. Export processes in background → User continues working
3. Progress indicator shows status → User informed of progress
4. Completion notification → Download link available

## Acceptance Criteria

- User receives immediate feedback when export starts
- UI remains responsive during export processing
- User can track export progress
- User receives notification when export completes
- Download link available after completion

## Adopted from Plan

This PRD was distilled from planning document:

- **Original Plan**: [2025-01-15-async-export-plan.md](../../../.cursor/plans/2025-01-15-async-export-plan.md)
- **Adoption Date**: 2025-01-15
- **Planning Context**: Background export processing with progress tracking

**Note**: Original plan will be archived when this PRD is wrapped via `/wrap-context-docs`.

## Related Development Documentation

- [Changeset: Async Export Implementation](../../dev/1-WIP/2025-01-15-async-export.md)
```

### Output: Changeset Document

````markdown
# Changeset: Async Export Implementation

**Date**: 2025-01-15
**Type**: Feature

## Affected Packages

- **@acme/example-server**: [README.md](../../example/example-server/README.md)
  - [architecture.md](../../example/example-server/docs/architecture.md) - Export job architecture
  - [api-reference.md](../../example/example-server/docs/api-reference.md) - Export endpoints

- **@acme/example**: [README.md](../../example/example/README.md)
  - [api-reference.md](../../example/example/docs/api-reference.md) - Export client API

## Related Feature Documentation

- [Async Export PRD](../ft/example-editor/1-WIP/PRD-2025-01-15-async-export.md)

## Summary

Implement asynchronous export processing with job queue and status polling.

## Background

Current synchronous export blocks Node.js event loop for large documents.
Need background processing with job persistence and status tracking.

## Technical Changes

### State A (Current)

- Synchronous export processing
- Direct HTTP response with file
- No job tracking

### State B (Target)

#### Export Job Architecture

```typescript
interface ExportJob {
  id: string;
  userId: string;
  documentId: string;
  status: 'PENDING' | 'PROCESSING' | 'COMPLETED' | 'FAILED';
  progress: number; // 0-100
  resultUrl?: string;
  error?: string;
}
```

#### API Endpoints

- `POST /api/v1/exports` - Initiate export, return job ID
- `GET /api/v1/exports/{jobId}` - Poll job status
- `POST /api/v1/exports/{jobId}/webhook` - Register webhook (optional)

#### Background Processing

- Bull queue for job management
- Redis for job state storage
- S3 for archive storage
- Worker process for export execution

### Implementation Milestones

Written as TODOs under the Green row (`## Workflow`):

- [wf 3] ⬜ `/green` Green — implement until every red test passes ·
  - [ ] Create export job database schema
  - [ ] Implement export job API endpoints
  - [ ] Set up Bull queue and worker
  - [ ] Integrate S3 storage for archives
  - [ ] Add webhook notification support
  - [ ] Implement client polling logic

## Testing Plan

### Option 1: E2E Export Flow (Primary)

**Test Level**: E2E
**Description**: Full async export workflow from initiation to download

**Scope**:

- Initiate export via API
- Poll status until completion
- Verify archive creation in S3
- Download and verify archive contents

**Assertions**:

- Export job created with status PENDING
- Job progresses through PROCESSING to COMPLETED
- Archive URL returned in completed job
- Archive contains expected files with correct structure
- Archive downloadable from S3 URL

## Acceptance Tests

### @acme/example-server

- **E2E**: Export large document (100 pages) without blocking (async-export.e2e.test.ts)
- **Integration**: Export job persisted and retrieved correctly (export-job-dao.it.test.ts)
- **Integration**: S3 archive upload and retrieval (s3-storage.it.test.ts)

### @acme/example

- **E2E**: Client polls status and receives completion (export-client.e2e.test.ts)
- **Unit**: Progress calculation logic (export-progress.test.ts)

## Adopted from Plan

This changeset was distilled from planning document:

- **Original Plan**: [2025-01-15-async-export-plan.md](../../.cursor/plans/2025-01-15-async-export-plan.md)
- **Adoption Date**: 2025-01-15
- **Planning Context**: Background worker with queue-based processing
- **Related PRD**: [PRD-2025-01-15-async-export.md](../ft/example-editor/1-WIP/PRD-2025-01-15-async-export.md)

**Note**: Original plan will be archived when this changeset is wrapped via `/wrap-context-docs`.
````
