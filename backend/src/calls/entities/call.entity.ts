import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  ManyToOne,
  JoinColumn,
} from 'typeorm';
import { User } from '../../users/entities/user.entity';

export enum CallStatus {
  ACTIVE = 'active',
  COMPLETED = 'completed',
  MISSED = 'missed',
  REJECTED = 'rejected',
}

@Entity('calls')
export class Call {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ type: 'uuid' })
  callerId: string;

  @Column({ type: 'uuid' })
  calleeId: string;

  @Column({ type: 'timestamp' })
  startedAt: Date;

  @Column({ type: 'timestamp', nullable: true })
  endedAt: Date | null;

  @Column({ type: 'int', default: 0 })
  durationSec: number;

  @Column({ type: 'decimal', precision: 10, scale: 2, default: 0 })
  cost: number;

  @Column({
    type: 'enum',
    enum: CallStatus,
    default: CallStatus.ACTIVE,
  })
  status: CallStatus;

  @Column({ type: 'varchar', length: 50, nullable: true })
  disconnectReason: string | null;

  @Column({ type: 'varchar', length: 100, nullable: true })
  roomId: string | null;

  @CreateDateColumn()
  createdAt: Date;

  @ManyToOne(() => User, (user) => user.callsAsCaller)
  @JoinColumn({ name: 'callerId' })
  caller: User;

  @ManyToOne(() => User, (user) => user.callsAsCallee)
  @JoinColumn({ name: 'calleeId' })
  callee: User;
}