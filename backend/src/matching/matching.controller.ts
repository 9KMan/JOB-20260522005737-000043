import { Controller, Post, Param, UseGuards } from '@nestjs/common';
import { MatchingService } from './matching.service';
import { JwtAuthGuard } from '../auth/jwt.auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@Controller('matching')
@UseGuards(JwtAuthGuard)
export class MatchingController {
  constructor(private matchingService: MatchingService) {}

  @Post('random')
  async startRandomMatch(@CurrentUser('id') userId: string) {
    return this.matchingService.startRandomMatch(userId);
  }

  @Post('expert/:id')
  async connectToExpert(
    @CurrentUser('id') userId: string,
    @Param('id') expertId: string,
  ) {
    return this.matchingService.connectToExpert(userId, expertId);
  }
}