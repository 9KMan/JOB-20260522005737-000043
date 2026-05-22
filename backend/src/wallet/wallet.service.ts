import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, DataSource } from 'typeorm';
import { Wallet, LedgerEntryType } from './entities/wallet.entity';
import { LedgerEntry } from './entities/ledger-entry.entity';
import { UsersService } from '../users/users.service';

@Injectable()
export class WalletService {
  constructor(
    @InjectRepository(Wallet)
    private walletRepository: Repository<Wallet>,
    @InjectRepository(LedgerEntry)
    private ledgerRepository: Repository<LedgerEntry>,
    private usersService: UsersService,
    private dataSource: DataSource,
  ) {}

  async createWallet(userId: string): Promise<Wallet> {
    const wallet = this.walletRepository.create({
      userId,
      balance: 0,
      updatedAt: new Date(),
    });
    return this.walletRepository.save(wallet);
  }

  async findByUserId(userId: string): Promise<Wallet> {
    const wallet = await this.walletRepository.findOne({
      where: { userId },
    });
    if (!wallet) {
      throw new NotFoundException('Wallet not found');
    }
    return wallet;
  }

  async getBalance(userId: string): Promise<number> {
    const wallet = await this.findByUserId(userId);
    return Number(wallet.balance);
  }

  async getWalletWithLedger(userId: string, limit = 50): Promise<{ wallet: Wallet; entries: LedgerEntry[] }> {
    const wallet = await this.findByUserId(userId);
    const entries = await this.ledgerRepository.find({
      where: { walletId: wallet.id },
      order: { createdAt: 'DESC' },
      take: limit,
    });
    return { wallet, entries };
  }

  async credit(
    userId: string,
    amount: number,
    reason: string,
    callId?: string,
  ): Promise<LedgerEntry> {
    const queryRunner = this.dataSource.createQueryRunner();
    await queryRunner.connect();
    await queryRunner.startTransaction();

    try {
      const wallet = await queryRunner.manager.findOne(Wallet, {
        where: { userId },
        lock: { mode: 'pessimistic_write' },
      });

      if (!wallet) {
        throw new NotFoundException('Wallet not found');
      }

      const balanceAfter = Number(wallet.balance) + amount;
      wallet.balance = balanceAfter;
      wallet.updatedAt = new Date();

      await queryRunner.manager.save(wallet);

      const entry = queryRunner.manager.create(LedgerEntry, {
        walletId: wallet.id,
        type: LedgerEntryType.CREDIT,
        amount,
        balanceAfter,
        reason,
        callId: callId || null,
      });

      await queryRunner.manager.save(entry);
      await queryRunner.commitTransaction();

      return entry;
    } catch (error) {
      await queryRunner.rollbackTransaction();
      throw error;
    } finally {
      await queryRunner.release();
    }
  }

  async debit(
    userId: string,
    amount: number,
    reason: string,
    callId?: string,
  ): Promise<LedgerEntry> {
    const queryRunner = this.dataSource.createQueryRunner();
    await queryRunner.connect();
    await queryRunner.startTransaction();

    try {
      const wallet = await queryRunner.manager.findOne(Wallet, {
        where: { userId },
        lock: { mode: 'pessimistic_write' },
      });

      if (!wallet) {
        throw new NotFoundException('Wallet not found');
      }

      const currentBalance = Number(wallet.balance);
      if (currentBalance < amount) {
        throw new BadRequestException('Insufficient balance');
      }

      const balanceAfter = currentBalance - amount;
      wallet.balance = balanceAfter;
      wallet.updatedAt = new Date();

      await queryRunner.manager.save(wallet);

      const entry = queryRunner.manager.create(LedgerEntry, {
        walletId: wallet.id,
        type: LedgerEntryType.DEBIT,
        amount,
        balanceAfter,
        reason,
        callId: callId || null,
      });

      await queryRunner.manager.save(entry);
      await queryRunner.commitTransaction();

      return entry;
    } catch (error) {
      await queryRunner.rollbackTransaction();
      throw error;
    } finally {
      await queryRunner.release();
    }
  }

  async recharge(userId: string, amount: number): Promise<{ success: boolean; entry?: LedgerEntry; cashback?: number }> {
    const failedAttempts = (await this.usersService.findById(userId)).failedRechargeAttempts;

    if (failedAttempts > 3) {
      throw new BadRequestException('Account flagged for fraud. Please contact support.');
    }

    let cashback = 0;
    if (amount >= 500) {
      cashback = Math.floor(amount * 0.10);
      amount += cashback;
    }

    const entry = await this.credit(userId, amount, 'Recharge' + (cashback > 0 ? ` (${cashback} cashback)` : ''));

    await this.usersService.resetFailedRecharge(userId);

    return { success: true, entry, cashback: cashback > 0 ? cashback : undefined };
  }

  async reconcileBalance(userId: string): Promise<number> {
    const wallet = await this.findByUserId(userId);
    const result = await this.ledgerRepository
      .createQueryBuilder('entry')
      .select('SUM(CASE WHEN entry.type = :credit THEN entry.amount ELSE -entry.amount END)', 'net')
      .where('entry.walletId = :walletId', { walletId: wallet.id, credit: LedgerEntryType.CREDIT })
      .getRawOne();

    const calculatedBalance = Number(result?.net || 0);

    if (Math.abs(Number(wallet.balance) - calculatedBalance) > 0.01) {
      wallet.balance = calculatedBalance;
      wallet.updatedAt = new Date();
      await this.walletRepository.save(wallet);
    }

    return calculatedBalance;
  }
}