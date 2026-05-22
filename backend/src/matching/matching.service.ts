import { Injectable, BadRequestException } from '@nestjs/common';
import { CallsService } from '../calls/calls.service';
import { ExpertsService } from '../experts/experts.service';
import { UsersService } from '../users/users.service';
import { WalletService } from '../wallet/wallet.service';
import { Expert } from '../experts/entities/expert.entity';
import Redis from 'ioredis';

@Injectable()
export class MatchingService {
  private redis: Redis;
  private readonly MATCH_QUEUE_KEY = 'matching:queue';

  constructor(
    private callsService: CallsService,
    private expertsService: ExpertsService,
    private usersService: UsersService,
    private walletService: WalletService,
  ) {
    this.redis = new Redis({
      host: process.env.REDIS_HOST || 'localhost',
      port: parseInt(process.env.REDIS_PORT || '6379'),
    });
  }

  async startRandomMatch(userId: string): Promise<{ status: string; position?: number; estimatedWait?: number }> {
    const user = await this.usersService.findById(userId);

    if (user.status !== 'active') {
      throw new BadRequestException('User account is not active');
    }

    const balance = await this.walletService.getBalance(userId);
    if (balance <= 0) {
      throw new BadRequestException('Insufficient balance to start a call');
    }

    const expert = await this.findRandomExpert();

    if (expert) {
      const call = await this.callsService.create(userId, expert.userId);

      return {
        status: 'matched',
        position: 0,
        estimatedWait: 0,
      };
    }

    const position = await this.addToQueue(userId);

    return {
      status: 'queued',
      position,
      estimatedWait: position * 30,
    };
  }

  async connectToExpert(userId: string, expertId: string): Promise<{ callId: string; roomId: string }> {
    const user = await this.usersService.findById(userId);

    if (user.status !== 'active') {
      throw new BadRequestException('User account is not active');
    }

    const expert = await this.expertsService.findById(expertId);

    if (!expert.verified) {
      throw new BadRequestException('Expert is not available');
    }

    const balance = await this.walletService.getBalance(userId);
    const perMinuteRate = Number(expert.perMinuteRate);

    if (balance < perMinuteRate) {
      throw new BadRequestException('Insufficient balance for this call');
    }

    const call = await this.callsService.create(userId, expert.userId);

    return {
      callId: call.id,
      roomId: call.roomId!,
    };
  }

  private async findRandomExpert(): Promise<Expert | null> {
    const experts = await this.expertsService.findAll({
      verified: true,
    });

    const onlineExperts: Expert[] = [];

    for (const expert of experts) {
      const socketId = await this.redis.get(`socket:user:${expert.userId}`);
      if (socketId) {
        onlineExperts.push(expert);
      }
    }

    if (onlineExperts.length === 0) {
      return null;
    }

    const sorted = onlineExperts.sort((a, b) => Number(b.ratingAvg) - Number(a.ratingAvg));

    return sorted[0];
  }

  private async addToQueue(userId: string): Promise<number> {
    const queueLength = await this.redis.lpush(this.MATCH_QUEUE_KEY, userId);
    return queueLength;
  }

  async processQueue(): Promise<void> {
    while (true) {
      const userId = await this.redis.rpop(this.MATCH_QUEUE_KEY);
      if (!userId) break;

      try {
        const user = await this.usersService.findById(userId);
        if (user.status !== 'active') continue;

        const expert = await this.findRandomExpert();
        if (expert) {
          await this.callsService.create(userId, expert.userId);
        } else {
          await this.redis.lpush(this.MATCH_QUEUE_KEY, userId);
          break;
        }
      } catch (error) {
        console.error(`Error processing queue for user ${userId}:`, error);
        await this.redis.lpush(this.MATCH_QUEUE_KEY, userId);
        break;
      }
    }
  }

  async removeFromQueue(userId: string): Promise<void> {
    await this.redis.lrem(this.MATCH_QUEUE_KEY, 0, userId);
  }

  async getQueuePosition(userId: string): Promise<number> {
    const queue = await this.redis.lrange(this.MATCH_QUEUE_KEY, 0, -1);
    return queue.indexOf(userId) + 1;
  }
}