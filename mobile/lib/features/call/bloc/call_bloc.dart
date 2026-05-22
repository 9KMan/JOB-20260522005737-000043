import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/webrtc/webrtc_service.dart';
import 'call_event.dart';
import 'call_state.dart';

class CallBloc extends Bloc<CallEvent, CallState> {
  final WebRTCService _webrtcService;
  Timer? _callTimer;
  int _callDuration = 0;
  double _callCost = 0;
  bool _isMuted = false;
  String? _currentRoomId;

  CallBloc({
    required WebRTCService webrtcService,
  }) : _webrtcService = webrtcService,
        super(const CallIdle()) {
    on<InitiateCallEvent>(_onInitiateCall);
    on<IncomingCallEvent>(_onIncomingCall);
    on<AnswerCallEvent>(_onAnswerCall);
    on<IceCandidateEvent>(_onIceCandidate);
    on<MuteToggleEvent>(_onMuteToggle);
    on<EndCallEvent>(_onEndCall);
    on<ReconnectAttemptEvent>(_onReconnectAttempt);
    on<TimerTickEvent>(_onTimerTick);
    on<CallAcceptedEvent>(_onCallAccepted);
    on<CallRejectedEvent>(_onCallRejected);
    on<RemoteMuteToggleEvent>(_onRemoteMuteToggle);
    on<TurnCredentialsReceivedEvent>(_onTurnCredentialsReceived);
  }

  @override
  Future<void> close() {
    _callTimer?.cancel();
    _webrtcService.dispose();
    return super.close();
  }

  Future<void> _onInitiateCall(InitiateCallEvent event, Emitter<CallState> emit) async {
    emit(CallConnecting(event.expertId));

    try {
      _currentRoomId = await _webrtcService.createRoom(event.expertId);
      _callDuration = 0;
      _callCost = 0;
      _isMuted = false;

      emit(CallRinging(
        roomId: _currentRoomId!,
        expertId: event.expertId,
        expertName: 'Expert',
      ));
    } catch (e) {
      emit(CallError(e.toString()));
    }
  }

  Future<void> _onIncomingCall(IncomingCallEvent event, Emitter<CallState> emit) async {
    emit(IncomingCall(
      callerId: event.callerId,
      roomId: event.roomId,
      callerName: event.callerName,
    ));

    try {
      await _webrtcService.handleIncomingOffer(event.sdpOffer);
    } catch (e) {
      emit(CallError(e.toString()));
    }
  }

  Future<void> _onAnswerCall(AnswerCallEvent event, Emitter<CallState> emit) async {
    emit(CallConnecting(''));

    try {
      await _webrtcService.answerCall(event.sdpAnswer);
      _currentRoomId = event.roomId;
      _callDuration = 0;
      _callCost = 0;
      _isMuted = false;

      emit(CallConnected(
        roomId: event.roomId,
        duration: 0,
        cost: 0,
      ));

      _startCallTimer();
    } catch (e) {
      emit(CallError(e.toString()));
    }
  }

  Future<void> _onIceCandidate(IceCandidateEvent event, Emitter<CallState> emit) async {
    try {
      await _webrtcService.addIceCandidate(event.candidate);
    } catch (_) {}
  }

  void _onMuteToggle(MuteToggleEvent event, Emitter<CallState> emit) {
    if (state is CallConnected) {
      _isMuted = !_isMuted;
      _webrtcService.toggleMute(_isMuted);

      emit((state as CallConnected).copyWith(isMuted: _isMuted));
    }
  }

  Future<void> _onEndCall(EndCallEvent event, Emitter<CallState> emit) async {
    _callTimer?.cancel();

    try {
      await _webrtcService.endCall();
    } catch (_) {}

    emit(CallEnded(
      duration: _callDuration,
      cost: _callCost,
      reason: event.reason,
    ));

    _currentRoomId = null;
    _callDuration = 0;
    _callCost = 0;
    _isMuted = false;
  }

  Future<void> _onReconnectAttempt(ReconnectAttemptEvent event, Emitter<CallState> emit) async {
    if (_currentRoomId == null) {
      emit(const CallError('No active call to reconnect'));
      return;
    }

    emit(CallReconnecting(attempt: event.attemptNumber, roomId: _currentRoomId!));

    try {
      await _webrtcService.reconnect();

      if (state is CallReconnecting) {
        emit(CallConnected(
          roomId: _currentRoomId!,
          duration: _callDuration,
          cost: _callCost,
          isMuted: _isMuted,
        ));
      }
    } catch (e) {
      if (event.attemptNumber < AppConstants.callReconnectMaxRetries) {
        add(ReconnectAttemptEvent(event.attemptNumber + 1));
      } else {
        emit(CallEnded(
          duration: _callDuration,
          cost: _callCost,
          reason: 'Connection lost',
        ));
      }
    }
  }

  void _onTimerTick(TimerTickEvent event, Emitter<CallState> emit) {
    if (state is CallConnected) {
      _callDuration++;

      // Calculate cost: expert price per minute / 60 * duration in seconds
      // For now using a fixed calculation
      _callCost = (_callDuration / 60) * 1.0; // Placeholder rate

      emit((state as CallConnected).copyWith(
        duration: _callDuration,
        cost: _callCost,
      ));
    }
  }

  void _onCallAccepted(CallAcceptedEvent event, Emitter<CallState> emit) {
    _currentRoomId = event.roomId;
    _callDuration = 0;
    _callCost = 0;

    emit(CallConnected(
      roomId: event.roomId,
      duration: 0,
      cost: 0,
    ));

    _startCallTimer();
  }

  void _onCallRejected(CallRejectedEvent event, Emitter<CallState> emit) {
    emit(const CallEnded(
      duration: 0,
      cost: 0,
      reason: 'Call rejected',
    ));
  }

  void _onRemoteMuteToggle(RemoteMuteToggleEvent event, Emitter<CallState> emit) {
    if (state is CallConnected) {
      emit((state as CallConnected).copyWith(remoteMuted: event.muted));
    }
  }

  void _onTurnCredentialsReceived(TurnCredentialsReceivedEvent event, Emitter<CallState> emit) {
    _webrtcService.updateTurnCredentials(event.credentials);
  }

  void _startCallTimer() {
    _callTimer?.cancel();
    _callTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => add(const TimerTickEvent()),
    );
  }
}