# Fluent Test Patterns — Sled3 (Wix Playwright)

Sled3 tests follow the same fluent principles but use Playwright's async API with Wix-specific conventions.

## Driver-Backed Specs

Tests never use raw selectors — everything goes through drivers:

```typescript
// drivers/event-list.driver.ts
export function anEventListDashboardFor(page: Page) {
  const table = () => page.getByTestId(DATAHOOKS.EventListTable);

  return {
    table,
    rowByName: (name: string) => table().getByRole('row', { name }),
    eventCount: () => table().getByRole('row').count(),
    searchByName: async (name: string) => {
      await page.getByTestId(DATAHOOKS.EventSearchInput).fill(name);
    },
  };
}
```

Tests read as a spec:

```typescript
describe('Event Dashboard', () => {
  test('displays all scheduled events in the list', async ({ page, auth }) => {
    // Given
    await auth.login(testUser);
    const eventsDashboard = anEventListDashboardFor(page);
    await page.goto(routes.eventDashboard(testMsid));

    // When — page loads with pre-existing events

    // Then
    await expect(eventsDashboard.table()).toBeVisible();
    await expect(await eventsDashboard.eventCount()).toBeGreaterThan(0);
  });

  test('filters events by name search', async ({ page, auth }) => {
    // Given
    await auth.login(testUser);
    const eventsDashboard = anEventListDashboardFor(page);
    await page.goto(routes.eventDashboard(testMsid));

    // When
    await eventsDashboard.searchByName('Annual Meetup');

    // Then
    await expect(eventsDashboard.rowByName('Annual Meetup')).toBeVisible();
    await expect(await eventsDashboard.eventCount()).toBe(1);
  });
});
```

## Key Sled3 Conventions

- Use `data-hook` attributes for selectors, not `data-testid`
- Use Playwright auto-retrying assertions (`toBeVisible`, `toHaveText`) — never `waitForTimeout`
- Drivers expose methods named after user actions and observable outcomes, not DOM structure
- Bootstrap handles auth, navigation, experiments — tests don't repeat this boilerplate
