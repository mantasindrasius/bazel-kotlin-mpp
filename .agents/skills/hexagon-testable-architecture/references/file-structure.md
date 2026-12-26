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
│   │       ├── IEventPublisher.ts      # Kafka producer port
│   │       ├── IServiceClient.ts       # Service client port
│   │       ├── IHttpClient.ts          # Fetch port
│   │       └── IJobCoordinator.ts      # Internal async coordinator
│   │
│   ├── services/                    # Service implementations (hexagon core)
│   │   └── my-service.ts
│   │
│   ├── adapters/                    # Infrastructure
│   │   ├── repositories/
│   │   │   └── data-store-repository.ts
│   │   ├── storage/
│   │   │   └── media-platform-adapter.ts
│   │   ├── events/
│   │   │   └── kafka-event-publisher.ts  # Kafka producer
│   │   ├── clients/
│   │   │   ├── icon-service-client.ts        # gRPC service client
│   │   │   └── fetch-http-client.ts          # Fetch wrapper
│   │   └── coordinators/
│   │       ├── kafka-job-coordinator.ts  # Production (internal Kafka)
│   │       └── in-memory-job-coordinator.ts  # Test (synchronous)
│   │
│   ├── consumers/                   # External Kafka (outside hexagon)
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
