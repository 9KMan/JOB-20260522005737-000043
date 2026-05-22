import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Expert } from './entities/expert.entity';
import { User, UserRole } from '../users/entities/user.entity';
import { UsersService } from '../users/users.service';

export interface ExpertFilters {
  category?: string;
  language?: string;
  minPrice?: number;
  maxPrice?: number;
  minRating?: number;
  verified?: boolean;
}

@Injectable()
export class ExpertsService {
  constructor(
    @InjectRepository(Expert)
    private expertsRepository: Repository<Expert>,
    private usersService: UsersService,
  ) {}

  async findById(id: string): Promise<Expert> {
    const expert = await this.expertsRepository.findOne({
      where: { id },
      relations: ['user'],
    });
    if (!expert) {
      throw new NotFoundException('Expert not found');
    }
    return expert;
  }

  async findByUserId(userId: string): Promise<Expert | null> {
    return this.expertsRepository.findOne({
      where: { userId },
      relations: ['user'],
    });
  }

  async register(
    userId: string,
    voiceNoteUrl: string,
    perMinuteRate: number,
    category: string,
  ): Promise<Expert> {
    const existing = await this.findByUserId(userId);
    if (existing) {
      throw new BadRequestException('Already registered as expert');
    }

    const user = await this.usersService.findById(userId);
    user.role = UserRole.EXPERT;
    await this.usersService.updateProfile(userId, { role: UserRole.EXPERT });

    const expert = this.expertsRepository.create({
      userId,
      voiceNoteUrl,
      perMinuteRate,
      category,
      verified: false,
      ratingAvg: 0,
      ratingCount: 0,
      totalEarnings: 0,
    });

    return this.expertsRepository.save(expert);
  }

  async approve(expertId: string, adminId: string): Promise<Expert> {
    const expert = await this.findById(expertId);
    expert.verified = true;
    expert.approvedAt = new Date();
    expert.approvedBy = adminId;
    return this.expertsRepository.save(expert);
  }

  async reject(expertId: string): Promise<Expert> {
    const expert = await this.findById(expertId);
    expert.verified = false;
    return this.expertsRepository.save(expert);
  }

  async findAll(filters: ExpertFilters): Promise<Expert[]> {
    const query = this.expertsRepository
      .createQueryBuilder('expert')
      .leftJoinAndSelect('expert.user', 'user');

    if (filters.category) {
      query.andWhere('expert.category = :category', { category: filters.category });
    }
    if (filters.minPrice !== undefined) {
      query.andWhere('expert.perMinuteRate >= :minPrice', { minPrice: filters.minPrice });
    }
    if (filters.maxPrice !== undefined) {
      query.andWhere('expert.perMinuteRate <= :maxPrice', { maxPrice: filters.maxPrice });
    }
    if (filters.minRating !== undefined) {
      query.andWhere('expert.ratingAvg >= :minRating', { minRating: filters.minRating });
    }
    if (filters.verified !== undefined) {
      query.andWhere('expert.verified = :verified', { verified: filters.verified });
    }

    return query.orderBy('expert.ratingAvg', 'DESC').getMany();
  }

  async isAvailable(expertId: string): Promise<boolean> {
    const expert = await this.findById(expertId);
    return expert.verified && expert.user.status === 'active';
  }

  async updateRating(userId: string, avgRating: number, count: number): Promise<void> {
    const expert = await this.findByUserId(userId);
    if (expert) {
      expert.ratingAvg = avgRating;
      expert.ratingCount = count;
      await this.expertsRepository.save(expert);
    }
  }

  async addEarnings(userId: string, amount: number): Promise<void> {
    const expert = await this.findByUserId(userId);
    if (expert) {
      expert.totalEarnings = Number(expert.totalEarnings) + amount;
      await this.expertsRepository.save(expert);
    }
  }
}