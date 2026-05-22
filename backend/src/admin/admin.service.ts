import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, MoreThan } from 'typeorm';
import { User, UserStatus } from '../users/entities/user.entity';
import { Expert } from '../experts/entities/expert.entity';
import { Call, CallStatus } from '../calls/entities/call.entity';
import { Review } from '../reviews/entities/review.entity';
import { Wallet } from '../wallet/entities/wallet.entity';
import { LedgerEntry, LedgerEntryType } from '../wallet/entities/ledger-entry.entity';

export interface AnalyticsData {
  totalUsers: number;
  totalExperts: number;
  verifiedExperts: number;
  totalCalls: number;
  activeCalls: number;
  totalRevenue: number;
  avgCallDuration: number;
  totalReviews: number;
  avgRating: number;
  topCategories: { category: string; count: number }[];
}

@Injectable()
export class AdminService {
  constructor(
    @InjectRepository(User)
    private usersRepository: Repository<User>,
    @InjectRepository(Expert)
    private expertsRepository: Repository<Expert>,
    @InjectRepository(Call)
    private callsRepository: Repository<Call>,
    @InjectRepository(Review)
    private reviewsRepository: Repository<Review>,
    @InjectRepository(Wallet)
    private walletsRepository: Repository<Wallet>,
    @InjectRepository(LedgerEntry)
    private ledgerRepository: Repository<LedgerEntry>,
  ) {}

  async suspendUser(userId: string, adminId: string): Promise<User> {
    const user = await this.usersRepository.findOne({ where: { id: userId } });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    user.status = UserStatus.SUSPENDED;
    await this.usersRepository.save(user);

    return user;
  }

  async banUser(userId: string, adminId: string): Promise<User> {
    const user = await this.usersRepository.findOne({ where: { id: userId } });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    user.status = UserStatus.BANNED;
    await this.usersRepository.save(user);

    return user;
  }

  async reactivateUser(userId: string): Promise<User> {
    const user = await this.usersRepository.findOne({ where: { id: userId } });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    user.status = UserStatus.ACTIVE;
    return this.usersRepository.save(user);
  }

  async getAnalytics(days = 30): Promise<AnalyticsData> {
    const startDate = new Date();
    startDate.setDate(startDate.getDate() - days);

    const totalUsers = await this.usersRepository.count();
    const totalExperts = await this.expertsRepository.count();
    const verifiedExperts = await this.expertsRepository.count({ where: { verified: true } });

    const totalCalls = await this.callsRepository.count({
      where: { startedAt: MoreThan(startDate) },
    });

    const activeCalls = await this.callsRepository.count({
      where: { status: CallStatus.ACTIVE },
    });

    const revenueResult = await this.ledgerRepository
      .createQueryBuilder('entry')
      .select('SUM(entry.amount)', 'total')
      .where('entry.type = :type', { type: LedgerEntryType.CREDIT })
      .andWhere('entry.createdAt > :startDate', { startDate })
      .getRawOne();

    const totalRevenue = Number(revenueResult?.total || 0);

    const calls = await this.callsRepository.find({
      where: { startedAt: MoreThan(startDate) },
    });

    const avgCallDuration = calls.length > 0
      ? calls.reduce((sum, c) => sum + c.durationSec, 0) / calls.length
      : 0;

    const reviews = await this.reviewsRepository.find({
      where: { createdAt: MoreThan(startDate) },
    });

    const avgRating = reviews.length > 0
      ? reviews.reduce((sum, r) => sum + r.rating, 0) / reviews.length
      : 0;

    const categoryResult = await this.expertsRepository
      .createQueryBuilder('expert')
      .select('expert.category', 'category')
      .addSelect('COUNT(*)', 'count')
      .groupBy('expert.category')
      .orderBy('count', 'DESC')
      .limit(5)
      .getRawMany();

    return {
      totalUsers,
      totalExperts,
      verifiedExperts,
      totalCalls,
      activeCalls,
      totalRevenue,
      avgCallDuration,
      totalReviews: reviews.length,
      avgRating,
      topCategories: categoryResult.map((r) => ({
        category: r.category || 'Uncategorized',
        count: parseInt(r.count, 10),
      })),
    };
  }

  async getFlaggedAccounts(): Promise<User[]> {
    return this.usersRepository.find({
      where: { failedRechargeAttempts: MoreThan(3) as any },
    });
  }

  async moderateReview(reviewId: string, action: 'approve' | 'reject'): Promise<Review> {
    const review = await this.reviewsRepository.findOne({ where: { id: reviewId } });

    if (!review) {
      throw new NotFoundException('Review not found');
    }

    if (action === 'reject') {
      await this.reviewsRepository.remove(review);
    }

    return review;
  }

  async getUserDetails(userId: string): Promise<any> {
    const user = await this.usersRepository.findOne({
      where: { id: userId },
      relations: ['expert'],
    });

    if (!user) {
      throw new NotFoundException('User not found');
    }

    const wallet = await this.walletsRepository.findOne({
      where: { userId },
    });

    const callsAsCaller = await this.callsRepository.count({
      where: { callerId: userId },
    });

    const callsAsCallee = await this.callsRepository.count({
      where: { calleeId: userId },
    });

    return {
      ...user,
      wallet,
      stats: {
        callsAsCaller,
        callsAsCallee,
        totalCalls: callsAsCaller + callsAsCallee,
      },
    };
  }

  async listUsers(role?: string, status?: string, limit = 50, offset = 0): Promise<User[]> {
    const query = this.usersRepository.createQueryBuilder('user');

    if (role) {
      query.andWhere('user.role = :role', { role });
    }

    if (status) {
      query.andWhere('user.status = :status', { status });
    }

    return query.skip(offset).take(limit).orderBy('user.createdAt', 'DESC').getMany();
  }
}