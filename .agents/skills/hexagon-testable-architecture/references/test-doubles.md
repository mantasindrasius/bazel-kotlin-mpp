# Test Doubles (Stubs, Mocks, Fakes)

Create test implementations of port interfaces:

**In-Memory Repository (Fake)** - Full behavior in memory:

```typescript
export class InMemoryPdfRepository implements IPdfRepository {
  private assets = new Map<string, PdfAsset>();

  async save(asset: PdfAsset): Promise<void> {
    this.assets.set(asset.id, asset);
  }

  async findById(id: string): Promise<PdfAsset | null> {
    return this.assets.get(id) || null;
  }

  clear() {
    this.assets.clear();
  }
  count(): number {
    return this.assets.size;
  }
}
```

**Mock (Spy)** - Tracks interactions:

```typescript
export class MockStorageAdapter implements IStorageAdapter {
  storeCallCount = 0;
  private response: StoredFile | null = null;

  async store(file: File): Promise<StoredFile> {
    this.storeCallCount++;
    if (!this.response) throw new Error('No response configured');
    return this.response;
  }

  setResponse(response: StoredFile) {
    this.response = response;
  }
}
```

**Stub (Simple)** - Predefined responses:

```typescript
export class StubLogger implements ILogger {
  infoCallCount = 0;
  messages: string[] = [];

  info(message: string, context?: object): void {
    this.infoCallCount++;
    this.messages.push(message);
  }
}
```

For additional test double patterns, read `.agents/skills/hexagon-testable-architecture/references/complex-example.md` and `.agents/skills/hexagon-testable-architecture/references/anti-patterns.md`.
