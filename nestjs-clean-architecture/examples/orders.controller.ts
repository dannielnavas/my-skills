// Reference Example: Thin NestJS Controller (modules/orders/presentation/orders.controller.ts)
// - Zero business logic, zero direct ORM access
// - Strict DTOs, explicit HTTP status codes, and OpenAPI decorators

import { Body, Controller, HttpCode, HttpStatus, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiCreatedResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUser, AuthenticatedUser } from '../../../core/auth/current-user.decorator';
import { JwtAuthGuard } from '../../../core/guards/jwt-auth.guard';
import { CreateOrderUseCase } from '../application/create-order.use-case';
import { CreateOrderDto, OrderResponseDto } from './dto/create-order.dto';

@ApiTags('orders')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller({ path: 'orders', version: '1' })
export class OrdersController {
  constructor(private readonly createOrderUseCase: CreateOrderUseCase) {}

  @Post()
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({ summary: 'Create a new order for the authenticated tenant' })
  @ApiCreatedResponse({ type: OrderResponseDto })
  async create(
    @Body() dto: CreateOrderDto,
    @CurrentUser() user: AuthenticatedUser,
  ): Promise<OrderResponseDto> {
    return this.createOrderUseCase.execute({
      organizationId: user.organizationId,
      userId: user.id,
      currency: dto.currency,
      items: dto.items,
    });
  }
}
