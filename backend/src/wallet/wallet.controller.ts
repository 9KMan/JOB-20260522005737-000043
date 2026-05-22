import { Controller, Get, Post, Body } from '@nestjs/common';
import { WalletService } from './wallet.service';
import { JwtAuthGuard } from '../auth/jwt.auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { RechargeDto } from './dto/recharge.dto';

@Controller('wallet')
@UseGuards(JwtAuthGuard)
export class WalletController {
  constructor(private walletService: WalletService) {}

  @Get()
  async getWallet(@CurrentUser('id') userId: string) {
    return this.walletService.getWalletWithLedger(userId);
  }

  @Post('recharge')
  async recharge(
    @CurrentUser('id') userId: string,
    @Body() dto: RechargeDto,
  ) {
    return this.walletService.recharge(userId, dto.amount);
  }
}