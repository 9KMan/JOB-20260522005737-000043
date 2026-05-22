import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ReviewsController } from './reviews.controller';
import { ReviewsService } from './reviews.service';
import { Review } from './entities/review.entity';
import { UsersModule } from '../users/users.module';
import { CallsModule } from '../calls/calls.module';
import { ExpertsModule } from '../experts/experts.module';

@Module({
  imports: [TypeOrmModule.forFeature([Review]), UsersModule, CallsModule, ExpertsModule],
  controllers: [ReviewsController],
  providers: [ReviewsService],
  exports: [ReviewsService],
})
export class ReviewsModule {}