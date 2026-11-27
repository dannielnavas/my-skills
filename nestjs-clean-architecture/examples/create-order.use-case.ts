// Reference Example: Focused Use Case (modules/orders/application/create-order.use-case.ts)
// - Enforces domain invariants and tenant isolation
// - Depends on repository port, not concrete ORM client

import { BadRequestException, Inject, Injectable } from '@nestjs/common';
import { OrderResponseDto } from '../presentation/dto/create-order.dto';

export interface CreateOrderCommand {
  readonly organizationId: string;
  readonly userId: string;
  readonly currency: string;
  readonly items: readonly { readonly productId: string; readonly quantity: number }[];
}

export interface ProductPrice {
  readonly id: string;
  readonly priceCents: number;
}

export interface OrdersRepositoryPort {
  findProductPrices(
    organizationId: string,
    productIds: readonly string[],
  ): Promise<readonly ProductPrice[]>;
  createOrder(input: {
    organizationId: string;
    userId: string;
    currency: string;
    totalCents: number;
    items: readonly { productId: string; quantity: number; unitPriceCents: number }[];
  }): Promise<{
    id: string;
    status: 'PENDING' | 'CONFIRMED' | 'CANCELLED';
    totalCents: number;
    createdAt: Date;
  }>;
}

export const ORDERS_REPOSITORY = Symbol('ORDERS_REPOSITORY');

@Injectable()
export class CreateOrderUseCase {
  constructor(
    @Inject(ORDERS_REPOSITORY)
    private readonly ordersRepo: OrdersRepositoryPort,
  ) {}

  async execute(command: CreateOrderCommand): Promise<OrderResponseDto> {
    const productIds = [...new Set(command.items.map((item) => item.productId))];
    const products = await this.ordersRepo.findProductPrices(
      command.organizationId,
      productIds,
    );

    const priceById = new Map(products.map((p) => [p.id, p.priceCents]));
    let totalCents = 0;

    const pricedItems = command.items.map((item) => {
      const unitPriceCents = priceById.get(item.productId);
      if (unitPriceCents === undefined) {
        throw new BadRequestException(`Unknown product: ${item.productId}`);
      }
      totalCents += unitPriceCents * item.quantity;
      return { ...item, unitPriceCents };
    });

    const created = await this.ordersRepo.createOrder({
      organizationId: command.organizationId,
      userId: command.userId,
      currency: command.currency,
      totalCents,
      items: pricedItems,
    });

    return {
      id: created.id,
      status: created.status,
      totalCents: created.totalCents,
      createdAt: created.createdAt.toISOString(),
    };
  }
}
