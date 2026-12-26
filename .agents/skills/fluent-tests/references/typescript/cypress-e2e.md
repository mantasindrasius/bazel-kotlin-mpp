# Fluent Test Patterns — Cypress E2E

## Custom Commands as Fluent Steps

Register custom commands that read as actions:

```typescript
// cypress/support/commands.ts
Cypress.Commands.add('login', (email: string) => {
  cy.visit('/login');
  cy.findByLabelText('Email').type(email);
  cy.findByLabelText('Password').type('test-password');
  cy.findByRole('button', { name: 'Sign In' }).click();
  cy.url().should('include', '/dashboard');
});

Cypress.Commands.add('createOrder', (items: string[]) => {
  cy.visit('/orders/new');
  items.forEach(item => cy.findByText(item).click());
  cy.findByRole('button', { name: 'Place Order' }).click();
});
```

Tests become a readable flow:

```typescript
it('displays the new order in the order list after creation', () => {
  // Given
  cy.login('alice@example.com');

  // When
  cy.createOrder(['Widget', 'Gadget']);

  // Then
  cy.visit('/orders');
  cy.findByText('Widget').should('be.visible');
  cy.findByText('Gadget').should('be.visible');
});
```

## Page Objects for Complex Pages

```typescript
// cypress/support/pages/checkout.ts
interface ShippingAddress {
  street: string;
  city: string;
  zip: string;
}

const SHIPPING_FIELDS: (keyof ShippingAddress)[] = ['street', 'city', 'zip'];

export const checkoutPage = {
  visit: () => cy.visit('/checkout'),
  fillShipping: (address: ShippingAddress) => {
    cy.findByLabelText('Street').type(address.street);
    cy.findByLabelText('City').type(address.city);
    cy.findByLabelText('ZIP').type(address.zip);
  },
  placeOrder: () => cy.findByRole('button', { name: 'Place Order' }).click(),
  confirmationMessage: () => cy.findByTestId('order-confirmation'),
};
```

Note: `fillShipping` requires a full `ShippingAddress`, not `Partial<Address>`. Silently skipping missing fields via `if (address.street)` hides bugs — a test that forgets to provide a zip code would pass without actually filling the form. If a test needs to submit an incomplete form, make that intent explicit with a separate helper like `fillShippingPartially`.

```typescript
it('completes checkout with a valid shipping address', () => {
  // Given
  cy.login('alice@example.com');
  cy.createOrder(['Widget']);

  // When
  checkoutPage.visit();
  checkoutPage.fillShipping({ street: '123 Main St', city: 'Portland', zip: '97201' });
  checkoutPage.placeOrder();

  // Then
  checkoutPage.confirmationMessage().should('contain', 'Order confirmed');
});
```
