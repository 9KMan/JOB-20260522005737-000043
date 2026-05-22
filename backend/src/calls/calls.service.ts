import { Injectable, NotFoundException, BadRequestException, Inject, forwardRef } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Call, CallStatus } from './entities/call.entity';
import { UsersService } from '../users/users.service';
import { WalletService } from '../wallet/wallet.service';
import { BillingService } from '../billing/billing.service';
import { ExpertsService } from '../experts/experts.service';
import { NotificationsService } from '../notifications/notifications.service';
import { v4 as uuidv4 } from 'uuid';

@Injectable()
export class CallsService {
  private activeTimers: Map<string, NodeJS.Timeout> = new Map();

  constructor(
    @InjectRepository(Call)
    private callsRepository: Repository<Call>,
    private usersService: UsersService,
    private walletService: WalletService,
    @Inject(forwardRef(() => BillingService))
    private billingService: BillingService,
    private expertsService: ExpertsService,
    private notificationsService: NotificationsService,
  ) {}

  async create(callerId: string, calleeId: string): Promise<Call> {
    const roomId = uuidv4();

    const call = this.callsRepository.create({
      callerId,
      calleeId,
      startedAt: new Date(),
      status: CallStatus.ACTIVE,
      roomId,
      durationSec: 0,
      cost: 0,
    });

    return this.callsRepository.save(call);
  }

  async findById(id: string): Promise<Call> {
    const call = await this.callsRepository.findOne({
      where: { id },
      relations: ['caller', 'callee'],
    });
    if (!call) {
      throw new NotFoundException('Call not found');
    }
    return call;
  }

  async findByRoomId(roomId: string): Promise<Call | null> {
    return this.callsRepository.findOne({
      where: { roomId },
      relations: ['caller', 'callee'],
    });
  }

  async endCall(callId: string, reason?: string): Promise<Call> {
    const call = await this.findById(callId);

    if (call.status !== CallStatus.ACTIVE) {
      throw new BadRequestException('Call is not active');
    }

    const endedAt = new Date();
    const durationSec = Math.floor((endedAt.getTime() - call.startedAt.getTime()) / 1000);

    call.endedAt = endedAt;
    call.durationSec = durationSec;
    call.status = CallStatus.COMPLETED;
    call.disconnectReason = reason || null;

    const cost = await this.billingService.calculateCost(call.callerId, durationSec);
    call.cost = cost;

    const savedCall = await this.callsRepository.save(call);

    await this.billingService.chargeCall(call.callerId, savedCall.id, durationSec);

    const expert = await this.expertsService.findByUserId(call.calleeId);
    if (expert) {
      const expertEarnings = cost * 0.8;
      await this.expertsService.addEarnings(call.calleeId, expertEarnings);
    }

    return savedCall;
  }

  async markMissed(callId: string): Promise<Call> {
    const call = await this.findById(callId);
    call.status = CallStatus.MISSED;
    return this.callsRepository.save(call);
  }

  async markRejected(callId: string): Promise<Call> {
    const call = await this.findById(callId);
    call.status = CallStatus.REJECTED;
    return this.callsRepository.save(call);
  }

  async getActiveCall(userId: string): Promise<Call | null> {
    return this.callsRepository.findOne({
      where: {
        status: CallStatus.ACTIVE,
        callerId: userId,
      },
    });
  }

  async getCallHistory(userId: string, limit = 20): Promise<Call[]> {
    return this.callsRepository.find({
      where: [{ callerId: userId }, { calleeId: userId }],
      order: { startedAt: 'DESC' },
      take: limit,
    });
  }

  async tickCall(callId: string): Promise<void> {
    const call = await this.findById(callId);
    if (call.status !== CallStatus.ACTIVE) {
      return;
    }

    const now = new Date();
    const elapsedSec = Math.floor((now.getTime() - call.startedAt.getTime()) / 1000);

    const expert = await this.expertsService.findByUserId(call.calleeId);
    const perMinuteRate = expert ? Number(expert.perMinuteRate) : 0;

    if (perMinuteRate > 0) {
      const balance = await this.walletService.getBalance(call.callerId);
      const remainingMinutes = balance / perMinuteRate;

      if (remainingMinutes <= 1 && remainingMinutes > 0) {
        await this.notificationsService.sendNotification(call.callerId, {
          type: 'low_balance',
          title: 'Low Balance Warning',
          body: 'Your balance is running low. The call will disconnect soon.',
        });
      }

      if (remainingMinutes <= 0) {
        await this.endCall(callId, 'Insufficient balance');
      }
    }
  }

  async startTimer(callId: string): Promise<void> {
    if (this.activeTimers.has(callId)) {
      return;
    }

    const timer = setInterval(async () => {
      try {
        await this.tickCall(callId);
      } catch (error) {
        console.error(`Error ticking call ${callId}:`, error);
      }
    }, 10000);

    this.activeTimers.set(callId, timer);
  }

  async stopTimer(callId: string): Promise<void> {
    const timer = this.activeTimers.get(callId);
    if (timer) {
      clearInterval(timer);
      this.activeTimers.delete(callId);
    }
  }
}