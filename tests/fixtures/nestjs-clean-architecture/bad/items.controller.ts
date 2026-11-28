import { Body, Controller, Post } from '@nestjs/common';

@Controller('items')
export class BadItemsController {
  constructor(private readonly prisma: PrismaService) {}

  @Post()
  create(@Body() body: any) {
    console.log(process.env.SECRET_KEY);
    return this.prisma;
  }
}
