import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { AdminController } from './admin.controller';
import { AdminService } from './admin.service';
import { User } from '../users/entities/user.entity';
import { Expert } from '../experts/entities/expert.entity';
import { Call } from '../calls/entities/call.entity';
import { Review } from '../reviews/entities/review.entity';
import { Wallet } from '../wallet/entities/wallet.entity';
import { LedgerEntry } from '../wallet/entities/ledger-entry.entity';
import { UsersModule } from '../users/users.module';
import { ExpertsModule } from '../experts/experts.module';
import { CallsModule } from '../calls/calls.module';
import { ReviewsModule } from '../reviews/reviews.module';
import { WalletModule } from '../wallet/wallet.module';

@Module({
  imports: [
    TypeOrmModule.forFeature([User, Expert, Call, Review, Wallet, LedgerEntry]),
    UsersModule,
    ExpertsModule,
    CallsModule,
    ReviewsModule,
    WalletModule,
  ],
  controllers: [AdminController],
  providers: [AdminService],
  exports: [AdminService],
})
export class AdminModule {}