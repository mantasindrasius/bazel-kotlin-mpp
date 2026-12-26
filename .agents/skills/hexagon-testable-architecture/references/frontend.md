# Frontend Hexagons (React Components)

### Boundaries

**Hexagons start at the React component level** through isolation of:

- **Props**: Inject dependencies via props (functions, data)
- **Imports**: Stub/mock imports during testing

### Ports (Driven - Outbound)

Frontend ports are **interfaces** to external systems:

1. **DOM Events**: `onClick`, `onSubmit`, `onChange`
2. **External Events**: Custom events, message bus
3. **API Calls**: Data fetching, mutations
4. **Browser APIs**: localStorage, sessionStorage, navigator

### Adapters (Frontend)

Implementations of ports:

- **API Services**: Ambassador client, gRPC-web clients
- **Storage**: localStorage, IndexedDB wrappers
- **Authentication**: Auth providers
- **Analytics**: Tracking services

### Example: Testable React Component

**Component (Hexagon Core):**

```typescript
interface StageProps {
  onSave: (data: StageData) => Promise<void>;  // Port
  onUndo: () => void;                          // Port
  initialData: StageData;
  analytics?: AnalyticsAdapter;
}

export const Stage = ({ onSave, onUndo, initialData, analytics }: StageProps) => {
  const [data, setData] = useState(initialData);

  const handleSave = async () => {
    analytics?.track('stage.save');
    await onSave(data);
  };

  return (
    <div>
      <Canvas data={data} onChange={setData} />
      <Button onClick={handleSave}>Save</Button>
      <Button onClick={onUndo}>Undo</Button>
    </div>
  );
};
```

**Cypress Component Test:**

```typescript
it('saves data when save button clicked', () => {
  const mockSave = cy.stub().resolves();
  const mockAnalytics = { track: cy.stub() };

  cy.mount(<Stage onSave={mockSave} analytics={mockAnalytics} {...otherProps} />);

  cy.get('button').contains('Save').click();
  cy.wrap(mockSave).should('have.been.calledOnce');
  cy.wrap(mockAnalytics.track).should('have.been.calledWith', 'stage.save');
});
```

### Frontend Testing Strategy

1. **Unit Tests**: Test component logic with stubbed props
2. **Component Tests**: Mount with real DOM, stubbed external dependencies
3. **Integration Tests**: Real adapters (API calls stubbed at network level)

**Key Rule**: Never import production adapters directly in components. Always inject via props.

```typescript
// ❌ BAD: Direct import
import { ambassadorClient } from '@wix/server-common';
export const MyComponent = () => {
  const save = () => ambassadorClient.save(data); // Untestable
};

// ✅ GOOD: Inject via props
interface MyComponentProps {
  apiAdapter: ApiAdapter;
}
export const MyComponent = ({ apiAdapter }: MyComponentProps) => {
  const save = () => apiAdapter.save(data); // Testable
};
```
