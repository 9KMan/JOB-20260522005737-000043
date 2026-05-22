import { Injectable } from '@nestjs/common';
import Redis from 'ioredis';

@Injectable()
export class CallsGatewayService {
  private userSockets: Map<string, string> = new Map();
  private redisClient: Redis;

  constructor() {
    this.redisClient = new Redis({
      host: process.env.REDIS_HOST || 'localhost',
      port: parseInt(process.env.REDIS_PORT || '6379'),
    });
  }

  setUserSocket(userId: string, socketId: string): void {
    this.userSockets.set(userId, socketId);
    this.redisClient.set(`socket:user:${userId}`, socketId);
  }

  getUserSocket(userId: string): string | undefined {
    return this.userSockets.get(userId);
  }

  removeUserSocket(userId: string): void {
    this.userSockets.delete(userId);
    this.redisClient.del(`socket:user:${userId}`);
  }

  async isUserOnline(userId: string): Promise<boolean> {
    const socketId = await this.redisClient.get(`socket:user:${userId}`);
    return socketId !== null;
  }
}