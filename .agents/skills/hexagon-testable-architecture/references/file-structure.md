# File Structure

```
@packages/[package-name]/
├── src/
│   ├── domain/                      # Business logic (backend)
│   │   ├── entities/
│   │   └── value-objects/
│   │
│   ├── ports/                       # Interfaces
│   │   ├── primary/
│   │   │   └── IMyService.ts
│   │   └── secondary/
│   │       ├── IRepository.ts
│   │       ├── IStorageAdapter.ts
│   │       ├── IEventPublisher.ts      # Greyhound producer port
│   │       ├── IServiceClient.ts       # Service client port
│   │       ├── IHttpClient.ts          # Fetch port
│   │       └── IJobCoordinator.ts      # Internal async coordinator
│   │
│   ├── services/                    # Service implementations (hexagon core)
│   │   └── my-service.ts
│   │
│   ├── adapters/                    # Infrastructure
│   │   ├── repositories/
│   │   │   └── ambassador-repository.ts
│   │   ├── storage/
│   │   │   └── media-platform-adapter.ts
│   │   ├── events/
│   │   │   └── greyhound-event-publisher.ts  # Greyhound producer
│   │   ├── clients/
│   │   │   ├── icon-service-client.ts        # gRPC service client
│   │   │   └── fetch-http-client.ts          # Fetch wrapper
│   │   └── coordinators/
│   │       ├── greyhound-job-coordinator.ts  # Production (internal Greyhound)
│   │       └── in-memory-job-coordinator.ts  # Test (synchronous)
│   │
│   ├── consumers/                   # External Greyhound (outside hexagon)
│   │   └── events-consumer.ts
│   │
│   └── exported-components/         # React components (frontend hexagon core)
│       └── stage/
│           └── index.tsx
│
├── test/
│   └── doubles/                     # Test doubles
│       ├── in-memory-repository.ts
│       ├── mock-storage.ts
│       ├── stub-logger.ts
│       ├── mock-event-publisher.ts
│       ├── mock-service-client.ts
│       ├── stub-http-client.ts
│       └── in-memory-job-coordinator.ts
│
└── cypress/                         # Component tests
    └── component/
        └── Stage.cy.tsx
```
