// Reference Example: Vitest Unit Test for a NestJS Use Case
import { BadRequestException } from '@nestjs/common';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import {
  CreateOrderUseCase,
  OrdersRepositoryPort,
} from '../../nestjs-clean-architecture/examples/create-order.use-case';

describe('CreateOrderUseCase', () => {
  let repo: {
    findProductPrices: ReturnType<typeof vi.fn>;
    createOrder: ReturnType<typeof vi.fn>;
  };
  let useCase: CreateOrderUseCase;

  beforeEach(() => {
    repo = {
      findProductPrices: vi.fn(),
      createOrder: vi.fn(),
    };
    useCase = new CreateOrderUseCase(repo as unknown as OrdersRepositoryPort);
  });

  it('calculates totalCents from authoritative product prices and creates the order', async () => {
    // Arrange
    repo.findProductPrices.mockResolvedValue([
      { id: 'prod-1', priceCents: 1500 },
      { id: 'prod-2', priceCents: 500 },
    ]);
    repo.createOrder.mockResolvedValue({
      id: 'ord-1',
      status: 'PENDING',
      totalCents: 3500,
      createdAt: new Date('2026-11-27T12:00:00.000Z'),
    });

    // Act
    const result = await useCase.execute({
      organizationId: 'org-1',
      userId: 'usr-1',
      currency: 'USD',
      items: [
        { productId: 'prod-1', quantity: 2 },
        { productId: 'prod-2', quantity: 1 },
      ],
    });

    // Assert
    expect(repo.createOrder).toHaveBeenCalledWith(
      expect.objectContaining({ organizationId: 'org-1', totalCents: 3500 }),
    );
    expect(result).toEqual({
      id: 'ord-1',
      status: 'PENDING',
      totalCents: 3500,
      createdAt: '2026-11-27T12:00:00.000Z',
    });
  });

  it('throws BadRequestException when any product does not exist for the tenant', async () => {
    // Arrange
    repo.findProductPrices.mockResolvedValue([]);

    // Act & Assert
    await expect(
      useCase.execute({
        organizationId: 'org-1',
        userId: 'usr-1',
        currency: 'USD',
        items: [{ productId: 'missing-prod', quantity: 1 }],
      }),
    ).rejects.toBeInstanceOf(BadRequestException);
    expect(repo.createOrder).not.toHaveBeenCalled();
  });
});
