import { Injectable, OnModuleInit, OnModuleDestroy } from '@nestjs/common';
import { Cron, CronExpression } from '@nestjs/schedule';
import { CallsService } from './calls.service';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Call, CallStatus } from './entities/call.entity';

@Injectable()
export class CallTimerService implements OnModuleInit, OnModuleDestroy {
  private activeTimers: Map<string, NodeJS.Timeout> = new Map();

  constructor(
    private callsService: CallsService,
    @InjectRepository(Call)
    private callsRepository: Repository<Call>,
  ) {}

  onModuleInit() {
    this.syncActiveCalls();
  }

  onModuleDestroy() {
    this.activeTimers.forEach((timer) => clearInterval(timer));
    this.activeTimers.clear();
  }

  private async syncActiveCalls(): Promise<void> {
    const activeCalls = await this.callsRepository.find({
      where: { status: CallStatus.ACTIVE },
    });

    for (const call of activeCalls) {
      this.startTimer(call.id);
    }
  }

  startTimer(callId: string): void {
    if (this.activeTimers.has(callId)) {
      return;
    }

    const timer = setInterval(async () => {
      try {
        await this.callsService.tickCall(callId);
      } catch (error) {
        console.error(`Error in call timer for ${callId}:`, error);
      }
    }, 10000);

    this.activeTimers.set(callId, timer);
  }

  stopTimer(callId: string): void {
    const timer = this.activeTimers.get(callId);
    if (timer) {
      clearInterval(timer);
      this.activeTimers.delete(callId);
    }
  }

  @Cron('*/10 * * * * *')
  async reconcileCallTimers(): Promise<void> {
    const activeCalls = await this.callsRepository.find({
      where: { status: CallStatus.ACTIVE },
    });

    const trackedIds = new Set(this.activeTimers.keys());
    const activeIds = new Set(activeCalls.map((c) => c.id));

    for (const id of trackedIds) {
      if (!activeIds.has(id)) {
        this.stopTimer(id);
      }
    }

    for (const call of activeCalls) {
      if (!trackedIds.has(call.id)) {
        this.startTimer(call.id);
      }
    }
  }
}