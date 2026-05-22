import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { MatchingController } from './matching.controller';
import { MatchingService } from './matching.service';
import { MatchingGateway } from './matching.gateway';
import { CallsModule } from '../calls/calls.module';
import { ExpertsModule } from '../experts/experts.module';
import { UsersModule } from '../users/users.module';

@Module({
  imports: [CallsModule, ExpertsModule, UsersModule],
  controllers: [MatchingController],
  providers: [MatchingService, MatchingGateway],
  exports: [MatchingService],
})
export class MatchingModule {}