// Reference Example: Anti-Flaky Cypress E2E Spec
describe('Order cancellation flow', () => {
  it('cancels a pending order using network alias waiting (no arbitrary waits)', () => {
    cy.intercept('POST', '/api/v1/orders/ord-123/cancel', {
      statusCode: 200,
      body: {
        id: 'ord-123',
        status: 'CANCELLED',
        cancellationReason: 'Customer changed mind',
        cancelledAt: '2026-11-27T12:00:00.000Z',
      },
    }).as('cancelOrder');

    cy.visit('/orders/ord-123');

    cy.contains('button', 'Cancel order').click();
    cy.get('[data-testid="cancel-reason-input"]').type('Customer changed mind');
    cy.contains('button', 'Confirm cancellation').click();

    cy.wait('@cancelOrder').its('response.statusCode').should('eq', 200);
    cy.get('[data-testid="order-status-badge"]').should('have.text', 'CANCELLED');
  });
});
