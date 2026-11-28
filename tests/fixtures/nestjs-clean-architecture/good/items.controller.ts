// Good fixture: mentions process.env, forwardRef(), PrismaService, console.log only in comments
import { Body, Controller, Post } from '@nestjs/common';

class CreateItemDto {
  readonly name!: string;
}

@Controller('items')
export class GoodItemsController {
  @Post()
  create(@Body() dto: CreateItemDto): { ok: boolean; name: string } {
    return { ok: true, name: dto.name };
  }
}
