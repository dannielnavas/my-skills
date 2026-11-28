import { Controller, Get } from '@nestjs/common';

@Controller('orders')
export class BadOrdersController {
  @Get('RecentItems')
  list() {
    return { success: false };
  }
}
