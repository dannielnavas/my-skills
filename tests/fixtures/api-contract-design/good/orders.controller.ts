// Good fixture: mentions success: false only in comments
import { Controller, Get } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';

@ApiTags('orders')
@Controller('orders')
export class GoodOrdersController {
  @Get('recent-items')
  list(): readonly string[] {
    return [];
  }
}
