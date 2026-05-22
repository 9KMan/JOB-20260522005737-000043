import 'package:equatable/equatable.dart';

abstract class CallEvent extends Equatable {
  const CallEvent();

  @override
  List<Object?> get props => [];
}

class InitiateCallEvent extends CallEvent {
  final String expertId;

  const InitiateCallEvent(this.expertId);

  @override
  List<Object?> get props => [expertId];
}

class IncomingCallEvent extends CallEvent {
  final String callerId;
  final String roomId;
  final String callerName;
  final Map<String, dynamic> sdpOffer;

  const IncomingCallEvent({
    required this.callerId,
    required this.roomId,
    required this.callerName,
    required this.sdpOffer,
  });

  @override
  List<Object?> get props => [callerId, roomId, callerName, sdpOffer];
}

class AnswerCallEvent extends CallEvent {
  final String roomId;
  final Map<String, dynamic> sdpAnswer;

  const AnswerCallEvent({
    required this.roomId,
    required this.sdpAnswer,
  });

  @override
  List<Object?> get props => [roomId, sdpAnswer];
}

class IceCandidateEvent extends CallEvent {
  final Map<String, dynamic> candidate;

  const IceCandidateEvent(this.candidate);

  @override
  List<Object?> get props => [candidate];
}

class MuteToggleEvent extends CallEvent {
  const MuteToggleEvent();
}

class EndCallEvent extends CallEvent {
  final String? reason;

  const EndCallEvent({this.reason});

  @override
  List<Object?> get props => [reason];
}

class ReconnectAttemptEvent extends CallEvent {
  final int attemptNumber;

  const ReconnectAttemptEvent(this.attemptNumber);

  @override
  List<Object?> get props => [attemptNumber];
}

class TimerTickEvent extends CallEvent {
  const TimerTickEvent();
}

class CallAcceptedEvent extends CallEvent {
  final String roomId;

  const CallAcceptedEvent(this.roomId);

  @override
  List<Object?> get props => [roomId];
}

class CallRejectedEvent extends CallEvent {
  final String roomId;

  const CallRejectedEvent(this.roomId);

  @override
  List<Object?> get props => [roomId];
}

class RemoteMuteToggleEvent extends CallEvent {
  final bool muted;

  const RemoteMuteToggleEvent(this.muted);

  @override
  List<Object?> get props => [muted];
}

class TurnCredentialsReceivedEvent extends CallEvent {
  final Map<String, dynamic> credentials;

  const TurnCredentialsReceivedEvent(this.credentials);

  @override
  List<Object?> get props => [credentials];
}