import {
  WebSocketGateway,
  WebSocketServer,
  SubscribeMessage,
  OnGatewayInit,
  OnGatewayConnection,
  OnGatewayDisconnect,
  MessageBody,
  ConnectedSocket,
} from '@nestjs/websockets';
import { Server, Socket } from 'socket.io';
import { JwtService } from '@nestjs/jwt';
import { CallsService } from './calls.service';
import { CallsGatewayService } from './calls-gateway.service';
import Redis from 'ioredis';

interface CallSession {
  callerId: string;
  calleeId: string;
  roomId: string;
  callId: string;
  reconnectAttempts: Map<string, number>;
}

@WebSocketGateway({
  namespace: '/api/calls',
  cors: { origin: '*' },
})
export class CallsGateway implements OnGatewayInit, OnGatewayConnection, OnGatewayDisconnect {
  @WebSocketServer()
  server: Server;

  private sessions: Map<string, CallSession> = new Map();
  private redisPub: Redis;
  private redisSub: Redis;

  constructor(
    private callsService: CallsService,
    private jwtService: JwtService,
    private callsGatewayService: CallsGatewayService,
  ) {
    this.redisPub = new Redis({ host: process.env.REDIS_HOST || 'localhost', port: parseInt(process.env.REDIS_PORT || '6379') });
    this.redisSub = new Redis({ host: process.env.REDIS_HOST || 'localhost', port: parseInt(process.env.REDIS_PORT || '6379') });
  }

  afterInit() {
    this.redisSub.subscribe('call:events', (err) => {
      if (err) console.error('Redis subscription error:', err);
    });

    this.redisSub.on('message', (channel, message) => {
      if (channel === 'call:events') {
        const event = JSON.parse(message);
        this.handleRedisEvent(event);
      }
    });

    console.log('Calls WebSocket Gateway initialized');
  }

  private handleRedisEvent(event: any) {
    const { type, roomId, data } = event;

    switch (type) {
      case 'call:incoming':
        this.server.to(roomId).emit('call:incoming', data);
        break;
      case 'call:answered':
        this.server.to(roomId).emit('call:answered', data);
        break;
      case 'call:ended':
        this.server.to(roomId).emit('call:ended', data);
        break;
      case 'ICE:candidate':
        this.server.to(roomId).emit('ICE:candidate', data);
        break;
    }
  }

  async handleConnection(client: Socket) {
    try {
      const token = client.handshake.auth.token || client.handshake.headers.authorization?.split(' ')[1];
      if (!token) {
        client.disconnect();
        return;
      }

      const payload = this.jwtService.verify(token);
      client.data.userId = payload.id;

      this.callsGatewayService.setUserSocket(payload.id, client.id);

      console.log(`Client connected: ${client.id} (user: ${payload.id})`);
    } catch {
      client.disconnect();
    }
  }

  async handleDisconnect(client: Socket) {
    const userId = client.data.userId;
    if (userId) {
      this.callsGatewayService.removeUserSocket(userId);
    }
    console.log(`Client disconnected: ${client.id}`);
  }

  @SubscribeMessage('call:initiate')
  async initiateCall(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { calleeId: string },
  ) {
    const callerId = client.data.userId;
    const { calleeId } = data;

    const call = await this.callsService.create(callerId, calleeId);

    const session: CallSession = {
      callerId,
      calleeId,
      roomId: call.roomId!,
      callId: call.id,
      reconnectAttempts: new Map(),
    };
    this.sessions.set(call.roomId!, session);

    this.redisPub.publish('call:events', JSON.stringify({
      type: 'call:incoming',
      roomId: call.roomId,
      data: { calleeId, roomId: call.roomId, sdpOffer: null },
    }));

    client.join(call.roomId!);
    this.callsService.startTimer(call.id);

    return { callId: call.id, roomId: call.roomId };
  }

  @SubscribeMessage('call:answer')
  async answerCall(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { roomId: string; sdpAnswer: any },
  ) {
    const session = this.sessions.get(data.roomId);
    if (!session) return { error: 'Session not found' };

    session.reconnectAttempts.forEach((_, userId) => {
      session.reconnectAttempts.set(userId, 0);
    });

    this.redisPub.publish('call:events', JSON.stringify({
      type: 'call:answered',
      roomId: data.roomId,
      data: { callerId: session.callerId, sdpAnswer: data.sdpAnswer },
    }));

    client.join(data.roomId);

    return { success: true };
  }

  @SubscribeMessage('ICE:candidate')
  async handleIceCandidate(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { roomId: string; candidate: any },
  ) {
    this.redisPub.publish('call:events', JSON.stringify({
      type: 'ICE:candidate',
      roomId: data.roomId,
      data: { candidate: data.candidate },
    }));
  }

  @SubscribeMessage('call:reconnect')
  async handleReconnect(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { roomId: string },
  ) {
    const userId = client.data.userId;
    const session = this.sessions.get(data.roomId);

    if (!session) {
      return { error: 'Session not found', canRetry: false };
    }

    const attempts = session.reconnectAttempts.get(userId) || 0;
    if (attempts >= 3) {
      return { error: 'Max reconnect attempts reached', canRetry: false };
    }

    const delay = Math.pow(2, attempts) * 1000;
    session.reconnectAttempts.set(userId, attempts + 1);

    setTimeout(() => {
      client.emit('call:reconnecting', { attempt: attempts + 1 });
    }, delay);

    return { success: true, attempt: attempts + 1 };
  }

  @SubscribeMessage('call:end')
  async endCall(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { roomId: string },
  ) {
    const session = this.sessions.get(data.roomId);
    if (!session) return { error: 'Session not found' };

    const call = await this.callsService.endCall(session.callId);

    this.redisPub.publish('call:events', JSON.stringify({
      type: 'call:ended',
      roomId: data.roomId,
      data: { duration: call.durationSec, cost: call.cost },
    }));

    this.sessions.delete(data.roomId);
    this.callsService.stopTimer(session.callId);

    return { success: true };
  }
}