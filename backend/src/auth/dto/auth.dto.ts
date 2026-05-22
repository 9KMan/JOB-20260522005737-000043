import { IsString, Length } from 'class-validator';

export class SendOtpDto {
  @IsString()
  @Length(10, 20)
  phone: string;
}

export class VerifyOtpDto {
  @IsString()
  @Length(10, 20)
  phone: string;

  @IsString()
  @Length(6, 6)
  otp: string;
}