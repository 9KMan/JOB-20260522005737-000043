import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  ManyToOne,
  JoinColumn,
} from 'typeorm';
import { User } from '../../users/entities/user.entity';
import { Call } from '../../calls/entities/call.entity';

export enum ReviewRating {
  ONE = 1,
  TWO = 2,
  THREE = 3,
  FOUR = 4,
  FIVE = 5,
}

@Entity('reviews')
export class Review {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ type: 'uuid', unique: true })
  callId: string;

  @Column({ type: 'uuid' })
  reviewerId: string;

  @Column({ type: 'uuid' })
  revieweeId: string;

  @Column({ type: 'int' })
  rating: number;

  @Column({ type: 'varchar', length: 200, nullable: true })
  text: string;

  @CreateDateColumn()
  createdAt: Date;

  @ManyToOne(() => User, (user) => user.reviewsGiven)
  @JoinColumn({ name: 'reviewerId' })
  reviewer: User;

  @ManyToOne(() => User, (user) => user.reviewsReceived)
  @JoinColumn({ name: 'revieweeId' })
  reviewee: User;

  @ManyToOne(() => Call, (call) => call.review)
  @JoinColumn({ name: 'callId' })
  call: Call;
}