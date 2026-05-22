import { Module, forwardRef } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { CallsController } from './calls.controller';
import { CallsService } from './calls.service';
import { CallTimerService } from './call-timer.service';
import { CallsGateway } from './calls.gateway';
import { Call } from './entities/call.entity';
import { UsersModule } from '../users/users.module';
import { WalletModule } from '../wallet/wallet.module';
import { BillingModule } from '../billing/billing.module';
import { ExpertsModule } from '../experts/experts.module';
import { NotificationsModule } from '../notifications/notifications.module';

@Module({
  imports: [
    TypeOrmModule.forFeature([Call]),
    UsersModule,
    WalletModule,
    forwardRef(() => BillingModule),
    ExpertsModule,
    NotificationsModule,
  ],
  controllers: [CallsController],
  providers: [CallsService, CallTimerService, CallsGateway],
  exports: [CallsService, CallTimerService],
})
export class CallsModule {}