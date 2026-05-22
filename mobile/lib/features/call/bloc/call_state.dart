import 'package:equatable/equatable.dart';

abstract class CallState extends Equatable {
  const CallState();

  @override
  List<Object?> get props => [];
}

class CallIdle extends CallState {
  const CallIdle();
}

class CallConnecting extends CallState {
  final String expertId;

  const CallConnecting(this.expertId);

  @override
  List<Object?> get props => [expertId];
}

class CallRinging extends CallState {
  final String roomId;
  final String expertId;
  final String expertName;

  const CallRinging({
    required this.roomId,
    required this.expertId,
    required this.expertName,
  });

  @override
  List<Object?> get props => [roomId, expertId, expertName];
}

class CallConnected extends CallState {
  final String roomId;
  final int duration; // in seconds
  final double cost;
  final bool isMuted;
  final bool remoteMuted;

  const CallConnected({
    required this.roomId,
    required this.duration,
    required this.cost,
    this.isMuted = false,
    this.remoteMuted = false,
  });

  @override
  List<Object?> get props => [roomId, duration, cost, isMuted, remoteMuted];

  CallConnected copyWith({
    String? roomId,
    int? duration,
    double? cost,
    bool? isMuted,
    bool? remoteMuted,
  }) {
    return CallConnected(
      roomId: roomId ?? this.roomId,
      duration: duration ?? this.duration,
      cost: cost ?? this.cost,
      isMuted: isMuted ?? this.isMuted,
      remoteMuted: remoteMuted ?? this.remoteMuted,
    );
  }
}

class CallReconnecting extends CallState {
  final int attempt;
  final String roomId;

  const CallReconnecting({
    required this.attempt,
    required this.roomId,
  });

  @override
  List<Object?> get props => [attempt, roomId];
}

class CallEnded extends CallState {
  final int duration; // in seconds
  final double cost;
  final String? reason;

  const CallEnded({
    required this.duration,
    required this.cost,
    this.reason,
  });

  @override
  List<Object?> get props => [duration, cost, reason];
}

class CallError extends CallState {
  final String message;

  const CallError(this.message);

  @override
  List<Object?> get props => [message];
}

class IncomingCall extends CallState {
  final String callerId;
  final String roomId;
  final String callerName;

  const IncomingCall({
    required this.callerId,
    required this.roomId,
    required this.callerName,
  });

  @override
  List<Object?> get props => [callerId, roomId, callerName];
}