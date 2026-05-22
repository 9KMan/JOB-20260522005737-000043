import {
  Controller,
  Get,
  Post,
  Patch,
  Param,
  Query,
  UseGuards,
  SetMetadata,
} from '@nestjs/common';
import { AdminService } from './admin.service';
import { JwtAuthGuard } from '../auth/jwt.auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { CurrentUser } from '../common/decorators/current-user.decorator';

@Controller('admin')
@UseGuards(JwtAuthGuard, RolesGuard)
export class AdminController {
  constructor(private adminService: AdminService) {}

  @Get('analytics')
  async getAnalytics(@Query('days') days?: string) {
    return this.adminService.getAnalytics(days ? parseInt(days, 10) : 30);
  }

  @Get('users')
  async listUsers(
    @Query('role') role?: string,
    @Query('status') status?: string,
    @Query('limit') limit?: string,
    @Query('offset') offset?: string,
  ) {
    return this.adminService.listUsers(
      role,
      status,
      limit ? parseInt(limit, 10) : 50,
      offset ? parseInt(offset, 10) : 0,
    );
  }

  @Get('users/:id')
  async getUserDetails(@Param('id') id: string) {
    return this.adminService.getUserDetails(id);
  }

  @Post('users/:id/suspend')
  async suspendUser(@Param('id') id: string, @CurrentUser('id') adminId: string) {
    return this.adminService.suspendUser(id, adminId);
  }

  @Post('users/:id/ban')
  async banUser(@Param('id') id: string, @CurrentUser('id') adminId: string) {
    return this.adminService.banUser(id, adminId);
  }

  @Patch('users/:id/reactivate')
  async reactivateUser(@Param('id') id: string) {
    return this.adminService.reactivateUser(id);
  }

  @Get('flagged-accounts')
  async getFlaggedAccounts() {
    return this.adminService.getFlaggedAccounts();
  }
}