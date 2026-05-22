import {
  Controller,
  Get,
  Post,
  Patch,
  Body,
  Param,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ExpertsService } from './experts.service';
import { JwtAuthGuard } from '../auth/jwt.auth.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';
import { RolesGuard } from '../common/guards/roles.guard';
import { RegisterExpertDto } from './dto/register-expert.dto';

@Controller('experts')
export class ExpertsController {
  constructor(private expertsService: ExpertsService) {}

  @Get()
  async listExperts(
    @Query('category') category?: string,
    @Query('language') language?: string,
    @Query('minPrice') minPrice?: string,
    @Query('maxPrice') maxPrice?: string,
    @Query('minRating') minRating?: string,
  ) {
    return this.expertsService.findAll({
      category,
      language,
      minPrice: minPrice ? Number(minPrice) : undefined,
      maxPrice: maxPrice ? Number(maxPrice) : undefined,
      minRating: minRating ? Number(minRating) : undefined,
    });
  }

  @Post('register')
  @UseGuards(JwtAuthGuard)
  async register(
    @CurrentUser('id') userId: string,
    @Body() dto: RegisterExpertDto,
  ) {
    return this.expertsService.register(
      userId,
      dto.voiceNoteUrl,
      dto.perMinuteRate,
      dto.category,
    );
  }

  @Patch(':id/approve')
  @UseGuards(JwtAuthGuard, RolesGuard)
  async approve(
    @Param('id') id: string,
    @CurrentUser('id') adminId: string,
  ) {
    return this.expertsService.approve(id, adminId);
  }

  @Get(':id/availability')
  @UseGuards(JwtAuthGuard)
  async checkAvailability(@Param('id') id: string) {
    const available = await this.expertsService.isAvailable(id);
    return { available };
  }
}