import { IsString, IsNumber, Min } from 'class-validator';

export class RegisterExpertDto {
  @IsString()
  voiceNoteUrl: string;

  @IsNumber()
  @Min(0)
  perMinuteRate: number;

  @IsString()
  category: string;
}