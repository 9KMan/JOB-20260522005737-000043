import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../constants/app_constants.dart';

class SocketClient {
  io.Socket? _socket;
  final Map<String, StreamController<dynamic>> _listeners = {};

  bool get isConnected => _socket?.connected ?? false;

  void connect(String token) {
    _socket = io.io(
      AppConstants.wsUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .enableAutoConnect()
          .enableReconnection()
          .build(),
    );

    _socket!.onConnect((_) {
      print('WebSocket connected');
    });

    _socket!.onDisconnect((_) {
      print('WebSocket disconnected');
    });

    _socket!.onError((error) {
      print('WebSocket error: $error');
    });
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  void emit(String event, dynamic data) {
    _socket?.emit(event, data);
  }

  Stream<T> on<T>(String event) {
    final controller = StreamController<dynamic>.broadcast();
    _listeners[event] = controller;

    _socket?.on(event, (data) {
      controller.add(data);
    });

    return controller.stream as Stream<T>;
  }

  // Call-specific events
  void joinRoom(String roomId) {
    emit('joinRoom', {'roomId': roomId});
  }

  void leaveRoom(String roomId) {
    emit('leaveRoom', {'roomId': roomId});
  }

  void sendOffer(String roomId, Map<String, dynamic> sdp) {
    emit('sdpOffer', {'roomId': roomId, 'sdp': sdp});
  }

  void sendAnswer(String roomId, Map<String, dynamic> sdp) {
    emit('sdpAnswer', {'roomId': roomId, 'sdp': sdp});
  }

  void sendIceCandidate(String roomId, Map<String, dynamic> candidate) {
    emit('iceCandidate', {'roomId': roomId, 'candidate': candidate});
  }

  void toggleMute(String roomId, bool muted) {
    emit('muteToggle', {'roomId': roomId, 'muted': muted});
  }

  void requestTurnCredentials(String roomId) {
    emit('requestTurnCredentials', {'roomId': roomId});
  }

  Stream<Map<String, dynamic>> onIncomingCall() {
    return on<Map<String, dynamic>>('incomingCall');
  }

  Stream<Map<String, dynamic>> onCallAnswered() {
    return on<Map<String, dynamic>>('callAnswered');
  }

  Stream<Map<String, dynamic>> onSdpOffer() {
    return on<Map<String, dynamic>>('sdpOffer');
  }

  Stream<Map<String, dynamic>> onSdpAnswer() {
    return on<Map<String, dynamic>>('sdpAnswer');
  }

  Stream<Map<String, dynamic>> onIceCandidate() {
    return on<Map<String, dynamic>>('iceCandidate');
  }

  Stream<Map<String, dynamic>> onMuteToggle() {
    return on<Map<String, dynamic>>('muteToggle');
  }

  Stream<Map<String, dynamic>> onTurnCredentials() {
    return on<Map<String, dynamic>>('turnCredentials');
  }

  Stream<Map<String, dynamic>> onCallEnded() {
    return on<Map<String, dynamic>>('callEnded');
  }

  Stream<Map<String, dynamic>> onReconnectRequest() {
    return on<Map<String, dynamic>>('reconnectRequest');
  }
}