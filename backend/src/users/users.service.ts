import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User, UserStatus } from './entities/user.entity';
import { WalletService } from '../wallet/wallet.service';

@Injectable()
export class UsersService {
  constructor(
    @InjectRepository(User)
    private usersRepository: Repository<User>,
    private walletService: WalletService,
  ) {}

  async findById(id: string): Promise<User> {
    const user = await this.usersRepository.findOne({ where: { id } });
    if (!user) {
      throw new NotFoundException('User not found');
    }
    return user;
  }

  async findByPhone(phone: string): Promise<User | null> {
    return this.usersRepository.findOne({ where: { phone } });
  }

  async create(data: Partial<User>): Promise<User> {
    const user = this.usersRepository.create(data);
    const savedUser = await this.usersRepository.save(user);
    await this.walletService.createWallet(savedUser.id);
    return savedUser;
  }

  async updateProfile(userId: string, data: Partial<User>): Promise<User> {
    const user = await this.findById(userId);
    Object.assign(user, data);
    return this.usersRepository.save(user);
  }

  async updateLastSeen(userId: string): Promise<void> {
    await this.usersRepository.update(userId, { lastSeenAt: new Date() });
  }

  async setOnlineStatus(userId: string, isOnline: boolean): Promise<void> {
    await this.usersRepository.update(userId, {
      isOnline,
      lastSeenAt: new Date(),
    });
  }

  async updateStatus(userId: string, status: UserStatus): Promise<User> {
    const user = await this.findById(userId);
    user.status = status;
    return this.usersRepository.save(user);
  }

  async incrementFailedRecharge(userId: string): Promise<number> {
    const user = await this.findById(userId);
    user.failedRechargeAttempts += 1;
    await this.usersRepository.save(user);
    return user.failedRechargeAttempts;
  }

  async resetFailedRecharge(userId: string): Promise<void> {
    await this.usersRepository.update(userId, { failedRechargeAttempts: 0 });
  }

  async findAll(): Promise<User[]> {
    return this.usersRepository.find();
  }

  async findAdmins(): Promise<User[]> {
    return this.usersRepository.find({
      where: { role: 'admin' as any },
    });
  }
}