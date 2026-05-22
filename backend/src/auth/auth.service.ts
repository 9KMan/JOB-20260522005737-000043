import { Injectable, UnauthorizedException, BadRequestException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { UsersService } from '../users/users.service';
import { OtpService } from './otp.service';
import { User } from '../users/entities/user.entity';

@Injectable()
export class AuthService {
  private refreshTokens: Map<string, { userId: string; expiresAt: Date }> = new Map();

  constructor(
    private usersService: UsersService,
    private jwtService: JwtService,
    private otpService: OtpService,
  ) {}

  async sendOtp(phone: string): Promise<{ success: boolean; message: string }> {
    const rateLimitKey = `otp_rate:${phone}`;
    const attemptCount = await this.otpService.getRateLimitAttempt(rateLimitKey);

    if (attemptCount >= 5) {
      throw new BadRequestException('Too many OTP requests. Please try again later.');
    }

    const otp = await this.otpService.generateOtp(phone);
    console.log(`OTP for ${phone}: ${otp}`);

    await this.otpService.incrementRateLimit(rateLimitKey);

    return { success: true, message: 'OTP sent successfully' };
  }

  async verifyOtp(phone: string, otp: string): Promise<{ accessToken: string; refreshToken: string; user: Partial<User> }> {
    const isValid = await this.otpService.verifyOtp(phone, otp);

    if (!isValid) {
      const lockoutKey = `otp_lockout:${phone}`;
      const failedAttempts = await this.otpService.incrementLockout(lockoutKey);

      if (failedAttempts >= 3) {
        await this.otpService.setLockout(lockoutKey, 900);
        throw new BadRequestException('Too many failed attempts. Account locked for 15 minutes.');
      }

      throw new UnauthorizedException('Invalid OTP');
    }

    await this.otpService.clearLockout(phone);
    await this.otpService.clearRateLimit(phone);

    let user = await this.usersService.findByPhone(phone);

    if (!user) {
      user = await this.usersService.create({
        phone,
        name: '',
        role: 'user' as any,
        status: 'active' as any,
      });
    }

    const payload = { id: user.id, phone: user.phone, role: user.role };

    const accessToken = this.jwtService.sign(payload);
    const refreshToken = this.jwtService.sign(payload, { expiresIn: '30d' });

    this.refreshTokens.set(refreshToken, {
      userId: user.id,
      expiresAt: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
    });

    return {
      accessToken,
      refreshToken,
      user: {
        id: user.id,
        phone: user.phone,
        name: user.name,
        role: user.role,
      },
    };
  }

  async refreshToken(refreshToken: string): Promise<{ accessToken: string }> {
    const stored = this.refreshTokens.get(refreshToken);

    if (!stored || stored.expiresAt < new Date()) {
      this.refreshTokens.delete(refreshToken);
      throw new UnauthorizedException('Invalid or expired refresh token');
    }

    const user = await this.usersService.findById(stored.userId);
    const payload = { id: user.id, phone: user.phone, role: user.role };
    const accessToken = this.jwtService.sign(payload);

    return { accessToken };
  }

  async validateUser(payload: any): Promise<User> {
    return this.usersService.findById(payload.id);
  }
}