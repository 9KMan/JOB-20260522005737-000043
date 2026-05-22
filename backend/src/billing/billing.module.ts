import { Module, forwardRef } from '@nestjs/common';
import { BillingService } from './billing.service';
import { WalletModule } from '../wallet/wallet.module';
import { ExpertsModule } from '../experts/experts.module';

@Module({
  imports: [WalletModule, forwardRef(() => ExpertsModule)],
  providers: [BillingService],
  exports: [BillingService],
})
export class BillingModule {}