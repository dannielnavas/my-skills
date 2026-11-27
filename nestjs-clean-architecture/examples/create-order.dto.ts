// Reference Example: Request & Response DTOs (modules/orders/presentation/dto/create-order.dto.ts)

import { ApiProperty } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  ArrayMinSize,
  IsArray,
  IsInt,
  IsPositive,
  IsString,
  IsUUID,
  Max,
  ValidateNested,
} from 'class-validator';

export class CreateOrderItemDto {
  @ApiProperty({ format: 'uuid' })
  @IsUUID()
  readonly productId!: string;

  @ApiProperty({ minimum: 1, maximum: 100 })
  @IsInt()
  @IsPositive()
  @Max(100)
  readonly quantity!: number;
}

export class CreateOrderDto {
  @ApiProperty({ type: [CreateOrderItemDto], minItems: 1 })
  @IsArray()
  @ArrayMinSize(1)
  @ValidateNested({ each: true })
  @Type(() => CreateOrderItemDto)
  readonly items!: CreateOrderItemDto[];

  @ApiProperty({ example: 'USD' })
  @IsString()
  readonly currency!: string;
}

export class OrderResponseDto {
  @ApiProperty({ format: 'uuid' })
  readonly id!: string;

  @ApiProperty({ enum: ['PENDING', 'CONFIRMED', 'CANCELLED'] })
  readonly status!: 'PENDING' | 'CONFIRMED' | 'CANCELLED';

  @ApiProperty({ example: 4990, description: 'Total amount in minor currency units (cents)' })
  readonly totalCents!: number;

  @ApiProperty({ format: 'date-time' })
  readonly createdAt!: string;
}
