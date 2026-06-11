import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sfw_app/login.dart';

class SessionTimeoutWrapper extends StatefulWidget {
  final Widget child;
  final Duration timeoutDuration;

  // Global notifier: true = background process running (Don't log out!)
  static final ValueNotifier<bool> isProcessing = ValueNotifier<bool>(false);

  const SessionTimeoutWrapper({
    super.key, 
    required this.child, 
    this.timeoutDuration = const Duration(minutes: 5),
  });

  @override
  State<SessionTimeoutWrapper> createState() => _SessionTimeoutWrapperState();
}

class _SessionTimeoutWrapperState extends State<SessionTimeoutWrapper> {
  Timer? _inactivityTimer;

  @override
  void initState() {
    super.initState();
    _startInactivityTimer();
    // Watch the processing flag. If processing stops, refresh the timer.
    SessionTimeoutWrapper.isProcessing.addListener(_handleProcessingChange);
  }

  @override
  void dispose() {
    SessionTimeoutWrapper.isProcessing.removeListener(_handleProcessingChange);
    _inactivityTimer?.cancel();
    super.dispose();
  }

  void _handleProcessingChange() {
    if (!SessionTimeoutWrapper.isProcessing.value) {
      _startInactivityTimer(); // Process ended, reset clock
    }
  }

  void _startInactivityTimer() {
    _inactivityTimer?.cancel();

    // CRITICAL: If a process is actively ongoing, do NOT start the countdown
    if (SessionTimeoutWrapper.isProcessing.value) return;

    _inactivityTimer = Timer(widget.timeoutDuration, _clearSessionDirectly);
  }

  void _clearSessionDirectly() {
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (Route<dynamic> route) => false,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Session expired due to inactivity.'),
        backgroundColor: Color(0xFFEF4444),
        duration: Duration(seconds: 4),
      ),
    );
  }

  void _handleUserInteraction(PointerEvent event) {
    _startInactivityTimer();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _handleUserInteraction,
      onPointerMove: _handleUserInteraction,
      child: widget.child,
    );
  }
}