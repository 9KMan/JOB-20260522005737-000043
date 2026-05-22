import 'dart:async';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../../../../core/constants/app_constants.dart';

class TurnCredentials {
  final String username;
  final String credential;
  final String url;

  TurnCredentials({
    required this.username,
    required this.credential,
    required this.url,
  });

  factory TurnCredentials.fromJson(Map<String, dynamic> json) {
    return TurnCredentials(
      username: json['username'] ?? '',
      credential: json['credential'] ?? '',
      url: json['url'] ?? 'turn:coturn.sama-audio.social:3478',
    );
  }

  RTCIceServer toRTCIceServer() {
    return RTCIceServer(
      urls: url,
      username: username,
      credential: credential,
    );
  }
}

class WebRTCService {
  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  RTCDataChannel? _dataChannel;
  
  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();
  
  bool _isMuted = false;
  bool _isInitialized = false;

  Function(MediaStream stream)? onLocalStream;
  Function(MediaStream stream)? onRemoteStream;
  Function(RTCIceCandidate candidate)? onIceCandidate;
  Function(RTCSessionDescription sdp)? onSdpOffer;
  Function(RTCSessionDescription sdp)? onSdpAnswer;
  Function(bool muted)? onMuteToggle;
  Function()? onConnectionStateChange;

  RTCVideoRenderer get localRenderer => _localRenderer;
  RTCVideoRenderer get remoteRenderer => _remoteRenderer;

  bool get isMuted => _isMuted;

  Future<void> initialize() async {
    if (_isInitialized) return;

    await _localRenderer.initialize();
    await _remoteRenderer.initialize();

    _isInitialized = true;
  }

  Future<void> configure({
    required String roomId,
    TurnCredentials? turnCredentials,
  }) async {
    await initialize();

    final config = RTCConfiguration();
    config.iceServers = [
      RTCIceServer(
        urls: AppConstants.stunServer,
      ),
      if (turnCredentials != null) turnCredentials.toRTCIceServer(),
    ];
    config.sdpSemantics = RtpSdpSemantics.UnifiedPlan;
    config.continualGatheringPolicy = ContinualGatheringPolicy.GatherContinually;

    _peerConnection = RTCPeerConnection(config);

    _peerConnection!.onIceCandidate = (candidate) {
      onIceCandidate?.call(candidate);
    };

    _peerConnection!.onTrack = (event) {
      if (event.streams.isNotEmpty) {
        _remoteRenderer.srcObject = event.streams[0];
        onRemoteStream?.call(event.streams[0]);
      }
    };

    _peerConnection!.onConnectionState = (state) {
      if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
          state == RTCPeerConnectionState.RTCPeerConnectionStateDisconnected) {
        onConnectionStateChange?.call();
      }
    };

    // Get local audio stream
    _localStream = await navigator.mediaDevices.getUserMedia({
      'audio': true,
      'video': false,
    });

    _localRenderer.srcObject = _localStream;
    onLocalStream?.call(_localStream!);

    // Add audio tracks to peer connection
    for (final track in _localStream!.getAudioTracks()) {
      _peerConnection!.addTrack(track, _localStream!.getAudioTracks());
    }
  }

  Future<String> createRoom(String expertId) async {
    await configure(roomId: expertId);

    final offer = await _peerConnection!.createOffer();
    await _peerConnection!.setLocalDescription(offer);

    return expertId; // Room ID returned for signaling
  }

  Future<void> handleIncomingOffer(Map<String, dynamic> sdpOffer) async {
    await configure(roomId: '');

    final offer = RTCSessionDescription(
      sdpOffer['sdp'] as String,
      sdpOffer['type'] as String,
    );

    await _peerConnection!.setRemoteDescription(offer);
  }

  Future<Map<String, dynamic>> answerCall(Map<String, dynamic> sdpAnswer) async {
    final answer = RTCSessionDescription(
      sdpAnswer['sdp'] as String,
      sdpAnswer['type'] as String,
    );

    await _peerConnection!.setLocalDescription(answer);

    return {
      'type': answer.type,
      'sdp': answer.sdp,
    };
  }

  Future<void> addIceCandidate(Map<String, dynamic> candidate) async {
    final iceCandidate = RTCIceCandidate(
      candidate['candidate'] as String,
      candidate['sdpMid'] as String?,
      candidate['sdpMLineIndex'] as int?,
    );

    await _peerConnection?.addIceCandidate(iceCandidate);
  }

  void toggleMute(bool muted) {
    _isMuted = muted;
    _localStream?.getAudioTracks().forEach((track) {
      track.enabled = !muted;
    });
    onMuteToggle?.call(muted);
  }

  void mute() => toggleMute(true);
  void unmute() => toggleMute(false);

  Future<void> reconnect() async {
    _peerConnection?.close();
    _peerConnection = null;

    // Reinitialize peer connection
    await configure(roomId: _localStream?.getAudioTracks().first.label ?? '');
  }

  Future<void> endCall() async {
    _localStream?.dispose();
    _remoteRenderer.srcObject = null;
    _localRenderer.srcObject = null;
    
    _peerConnection?.close();
    _dataChannel?.close();
    
    _peerConnection = null;
    _localStream = null;
    _dataChannel = null;
  }

  void updateTurnCredentials(Map<String, dynamic> credentials) {
    final turnCredentials = TurnCredentials.fromJson(credentials);
    // Update existing peer connection with new TURN credentials
    _peerConnection?.restartIce();
  }

  void dispose() {
    _localStream?.dispose();
    _remoteRenderer.srcObject = null;
    _localRenderer.srcObject = null;
    _peerConnection?.close();
    _dataChannel?.close();
    _localRenderer.dispose();
    _remoteRenderer.dispose();
  }
}