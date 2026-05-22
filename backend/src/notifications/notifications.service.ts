import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Notification } from './entities/notification.entity';

export interface NotificationPayload {
  type: string;
  title: string;
  body: string;
  data?: Record<string, any>;
}

@Injectable()
export class NotificationsService {
  constructor(
    @InjectRepository(Notification)
    private notificationsRepository: Repository<Notification>,
  ) {}

  async create(userId: string, payload: NotificationPayload): Promise<Notification> {
    const notification = this.notificationsRepository.create({
      userId,
      type: payload.type,
      title: payload.title,
      body: payload.body,
      data: payload.data || null,
      read: false,
    });

    return this.notificationsRepository.save(notification);
  }

  async sendNotification(userId: string, payload: NotificationPayload): Promise<Notification> {
    const notification = await this.create(userId, payload);

    console.log(`FCM: Sending notification to user ${userId}: ${payload.title}`);

    return notification;
  }

  async findByUserId(userId: string, limit = 50): Promise<Notification[]> {
    return this.notificationsRepository.find({
      where: { userId },
      order: { createdAt: 'DESC' },
      take: limit,
    });
  }

  async markAsRead(notificationId: string): Promise<Notification> {
    const notification = await this.notificationsRepository.findOne({
      where: { id: notificationId },
    });

    if (!notification) {
      throw new Error('Notification not found');
    }

    notification.read = true;
    return this.notificationsRepository.save(notification);
  }

  async markAllAsRead(userId: string): Promise<void> {
    await this.notificationsRepository.update(
      { userId, read: false },
      { read: true },
    );
  }

  async getUnreadCount(userId: string): Promise<number> {
    return this.notificationsRepository.count({
      where: { userId, read: false },
    });
  }
}