# Advanced patterns: service-to-service communication

## 6. Service-to-Service Communication

**Port Definition:**

```typescript
interface IIconGenerationService {
  generateIcon(request: GenerateIconRequest): Promise<GeneratedIcon>;
  getGenerationStatus(jobId: string): Promise<GenerationStatus>;
}

interface GenerateIconRequest {
  prompt: string;
  style: IconStyle;
  size: IconSize;
}
```

**Production Adapter (gRPC Client):**

```typescript
import { IconsService } from '@acme/example-icons-api';

export class GrpcIconGenerationService implements IIconGenerationService {
  constructor(private client: IconsService) {}

  async generateIcon(request: GenerateIconRequest): Promise<GeneratedIcon> {
    const response = await this.client.generateIcon({
      prompt: request.prompt,
      style: request.style,
      size: request.size,
    });

    return {
      iconId: response.iconId,
      url: response.url,
      status: response.status,
    };
  }

  async getGenerationStatus(jobId: string): Promise<GenerationStatus> {
    const response = await this.client.getGenerationStatus({ jobId });

    return {
      status: response.status,
      progress: response.progress,
      error: response.error,
    };
  }
}
```

**Test Adapter (Mock):**

```typescript
export class MockIconGenerationService implements IIconGenerationService {
  private responses = new Map<string, GeneratedIcon>();
  generateCallCount = 0;

  async generateIcon(request: GenerateIconRequest): Promise<GeneratedIcon> {
    this.generateCallCount++;

    const iconId = `icon-${this.generateCallCount}`;
    const icon: GeneratedIcon = {
      iconId,
      url: `https://test.com/icons/${iconId}.svg`,
      status: 'completed',
    };

    this.responses.set(iconId, icon);
    return icon;
  }

  async getGenerationStatus(jobId: string): Promise<GenerationStatus> {
    return {
      status: 'completed',
      progress: 100,
      error: undefined,
    };
  }

  // Test configuration
  setFailure(shouldFail: boolean) {
    if (shouldFail) {
      this.generateIcon = async () => {
        throw new Error('Icon generation failed');
      };
    }
  }
}
```
