import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../bloc/call_bloc.dart';
import '../../bloc/call_event.dart';
import '../../bloc/call_state.dart';
import '../widgets/call_timer.dart';
import '../widgets/mute_button.dart';
import '../widgets/audio_visualizer.dart';

class CallScreen extends StatefulWidget {
  final String roomId;
  final String expertId;
  final bool isIncoming;

  const CallScreen({
    super.key,
    required this.roomId,
    required this.expertId,
    this.isIncoming = false,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  @override
  void initState() {
    super.initState();
    if (!widget.isIncoming) {
      context.read<CallBloc>().add(InitiateCallEvent(widget.expertId));
    }
  }

  void _endCall() {
    context.read<CallBloc>().add(const EndCallEvent());
  }

  void _muteToggle() {
    context.read<CallBloc>().add(const MuteToggleEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: BlocConsumer<CallBloc, CallState>(
        listener: (context, state) {
          if (state is CallEnded) {
            context.go('/review/${state.duration}?expertId=${widget.expertId}');
          } else if (state is CallError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorColor,
              ),
            );
            context.go('/experts');
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Column(
              children: [
                const Spacer(),
                // Caller info
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 80,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      widget.isIncoming ? 'Incoming Call' : 'Calling...',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Expert', // Should get name from state
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
                const Spacer(),
                // Call status
                if (state is CallConnecting)
                  Column(
                    children: [
                      const CircularProgressIndicator(
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Connecting...',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  )
                else if (state is CallRinging)
                  Column(
                    children: [
                      const AudioVisualizer(isActive: true),
                      const SizedBox(height: 16),
                      Text(
                        'Ringing...',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  )
                else if (state is CallConnected)
                  Column(
                    children: [
                      const AudioVisualizer(isActive: true),
                      const SizedBox(height: 24),
                      CallTimer(duration: state.duration),
                      const SizedBox(height: 8),
                      Text(
                        '${AppConstants.currencySymbol}${state.cost.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.secondaryColor,
                        ),
                      ),
                    ],
                  )
                else if (state is CallReconnecting)
                  Column(
                    children: [
                      const CircularProgressIndicator(
                        color: AppTheme.warningColor,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Reconnecting (${state.attempt}/${AppConstants.callReconnectMaxRetries})...',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.warningColor,
                        ),
                      ),
                    ],
                  ),
                const Spacer(),
                // Controls
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Mute button
                      MuteButton(
                        isMuted: state is CallConnected && state.isMuted,
                        onPressed: _muteToggle,
                      ),
                      // End call button
                      GestureDetector(
                        onTap: _endCall,
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: const BoxDecoration(
                            color: AppTheme.errorColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.call_end,
                            size: 32,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      // Placeholder for other controls
                      const SizedBox(width: 64),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }
}