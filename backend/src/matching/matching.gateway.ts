import {
  WebSocketGateway,
  WebSocketServer,
  SubscribeMessage,
  OnGatewayInit,
  OnGatewayDisconnect,
  MessageBody,
  ConnectedSocket,
} from '@nestjs/websockets';
import { Server, Socket } from 'socket.io';
import { JwtService } from '@nestjs/jwt';
import { MatchingService } from './matching.service';

@WebSocketGateway({
  namespace: '/api/matching',
  cors: { origin: '*' },
})
export class MatchingGateway implements OnGatewayInit, OnGatewayDisconnect {
  @WebSocketServer()
  server: Server;

  constructor(
    private matchingService: MatchingService,
    private jwtService: JwtService,
  ) {}

  afterInit() {
    console.log('Matching WebSocket Gateway initialized');
  }

  async handleDisconnect(client: Socket) {
    const userId = client.data.userId;
    if (userId) {
      await this.matchingService.removeFromQueue(userId);
    }
  }

  @SubscribeMessage('matching:start')
  async startMatching(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { token: string },
  ) {
    try {
      const payload = this.jwtService.verify(data.token);
      client.data.userId = payload.id;

      const result = await this.matchingService.startRandomMatch(payload.id);

      if (result.status === 'matched') {
        client.emit('matching:matched', result);
      } else {
        client.emit('matching:queued', result);
      }

      return result;
    } catch (error) {
      return { error: 'Matching failed' };
    }
  }

  @SubscribeMessage('matching:cancel')
  async cancelMatching(@ConnectedSocket() client: Socket) {
    const userId = client.data.userId;
    if (userId) {
      await this.matchingService.removeFromQueue(userId);
    }
    return { success: true };
  }
}