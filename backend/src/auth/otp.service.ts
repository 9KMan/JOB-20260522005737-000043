import { Injectable } from '@nestjs/common';
import Redis from 'ioredis';
import { v4 as uuidv4 } from 'uuid';

@Injectable()
export class OtpService {
  private redis: Redis;

  constructor() {
    this.redis = new Redis({
      host: process.env.REDIS_HOST || 'localhost',
      port: parseInt(process.env.REDIS_PORT || '6379'),
    });
  }

  async generateOtp(phone: string): Promise<string> {
    const otp = Math.floor(100000 + Math.random() * 900000).toString();
    const key = `otp:${phone}`;

    await this.redis.set(key, otp, 'EX', 300);

    return otp;
  }

  async verifyOtp(phone: string, otp: string): Promise<boolean> {
    const key = `otp:${phone}`;
    const stored = await this.redis.get(key);

    if (!stored) {
      return false;
    }

    if (stored === otp) {
      await this.redis.del(key);
      return true;
    }

    return false;
  }

  async getRateLimitAttempt(key: string): Promise<number> {
    const count = await this.redis.get(key);
    return count ? parseInt(count, 10) : 0;
  }

  async incrementRateLimit(key: string): Promise<number> {
    const current = await this.getRateLimitAttempt(key);
    const next = current + 1;
    await this.redis.set(key, next.toString(), 'EX', 60);
    return next;
  }

  async clearRateLimit(phone: string): Promise<void> {
    await this.redis.del(`otp_rate:${phone}`);
  }

  async incrementLockout(phone: string): Promise<number> {
    const key = `otp_lockout:${phone}`;
    const current = await this.redis.get(key);
    const count = current ? parseInt(current, 10) + 1 : 1;
    await this.redis.set(key, count.toString());
    return count;
  }

  async setLockout(key: string, seconds: number): Promise<void> {
    await this.redis.set(key, 'locked', 'EX', seconds);
  }

  async clearLockout(phone: string): Promise<void> {
    await this.redis.del(`otp_lockout:${phone}`);
  }

  async isLocked(phone: string): Promise<boolean> {
    const locked = await this.redis.get(`otp_lockout:${phone}`);
    return locked === 'locked';
  }
}