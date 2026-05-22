import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Review } from './entities/review.entity';
import { CallsService } from '../calls/calls.service';
import { ExpertsService } from '../experts/experts.service';

@Injectable()
export class ReviewsService {
  constructor(
    @InjectRepository(Review)
    private reviewsRepository: Repository<Review>,
    private callsService: CallsService,
    private expertsService: ExpertsService,
  ) {}

  async create(
    callId: string,
    reviewerId: string,
    rating: number,
    text?: string,
  ): Promise<Review> {
    const call = await this.callsService.findById(callId);

    if (call.status !== 'completed') {
      throw new BadRequestException('Can only review completed calls');
    }

    if (call.callerId !== reviewerId && call.calleeId !== reviewerId) {
      throw new BadRequestException('You were not part of this call');
    }

    const existing = await this.reviewsRepository.findOne({ where: { callId } });
    if (existing) {
      throw new BadRequestException('Review already submitted for this call');
    }

    const revieweeId = call.callerId === reviewerId ? call.calleeId : call.callerId;

    const review = this.reviewsRepository.create({
      callId,
      reviewerId,
      revieweeId,
      rating,
      text,
    });

    const savedReview = await this.reviewsRepository.save(review);

    await this.updateExpertRating(revieweeId);

    return savedReview;
  }

  async findByCallId(callId: string): Promise<Review | null> {
    return this.reviewsRepository.findOne({ where: { callId } });
  }

  async findByUserId(userId: string): Promise<Review[]> {
    return this.reviewsRepository.find({
      where: { revieweeId: userId },
      order: { createdAt: 'DESC' },
    });
  }

  private async updateExpertRating(userId: string): Promise<void> {
    const reviews = await this.reviewsRepository.find({
      where: { revieweeId: userId },
    });

    if (reviews.length === 0) return;

    const avgRating = reviews.reduce((sum, r) => sum + r.rating, 0) / reviews.length;

    try {
      await this.expertsService.updateRating(userId, avgRating, reviews.length);
    } catch {
      // User might not be an expert, ignore
    }
  }

  async getUserReputation(userId: string): Promise<{ avgRating: number; count: number }> {
    const reviews = await this.reviewsRepository.find({
      where: { revieweeId: userId },
    });

    if (reviews.length === 0) {
      return { avgRating: 0, count: 0 };
    }

    return {
      avgRating: reviews.reduce((sum, r) => sum + r.rating, 0) / reviews.length,
      count: reviews.length,
    };
  }
}