import { Injectable } from '@nestjs/common';
import { WalletService } from '../wallet/wallet.service';
import { ExpertsService } from '../experts/experts.service';

@Injectable()
export class BillingService {
  private readonly COMMISSION_RATE = 0.20;
  private readonly CALLABLE_MIN_RATE = 1;

  constructor(
    private walletService: WalletService,
    private expertsService: ExpertsService,
  ) {}

  async calculateCost(callerId: string, durationSec: number): Promise<number> {
    const expert = await this.expertsService.findByUserId(callerId);

    if (!expert) {
      return 0;
    }

    const perMinuteRate = Number(expert.perMinuteRate);
    if (perMinuteRate <= 0) {
      return 0;
    }

    const minutes = Math.ceil(durationSec / 60);
    return minutes * perMinuteRate;
  }

  async chargeCall(callerId: string, callId: string, durationSec: number): Promise<void> {
    const cost = await this.calculateCost(callerId, durationSec);

    if (cost > 0) {
      await this.walletService.debit(
        callerId,
        cost,
        `Call charge (${durationSec}s)`,
        callId,
      );
    }
  }

  async calculateExpertEarnings(cost: number): Promise<number> {
    return cost * (1 - this.COMMISSION_RATE);
  }

  async canAffordCall(callerId: string, perMinuteRate: number): Promise<boolean> {
    if (perMinuteRate < this.CALLABLE_MIN_RATE) {
      return false;
    }

    const balance = await this.walletService.getBalance(callerId);
    return balance >= perMinuteRate;
  }

  async getCallCostPreview(callerId: string, estimatedMinutes: number): Promise<{ costPerMinute: number; estimatedCost: number; balance: number; canAfford: boolean }> {
    const expert = await this.expertsService.findByUserId(callerId);
    const perMinuteRate = expert ? Number(expert.perMinuteRate) : 0;
    const balance = await this.walletService.getBalance(callerId);

    const estimatedCost = estimatedMinutes * perMinuteRate;

    return {
      costPerMinute: perMinuteRate,
      estimatedCost,
      balance,
      canAfford: balance >= estimatedCost,
    };
  }
}