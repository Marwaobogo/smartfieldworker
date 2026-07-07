import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

class AuthGate extends StatefulWidget {
  final Widget child;

  const AuthGate({super.key, required this.child});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final LocalAuthentication auth = LocalAuthentication();
  bool _isAuthenticating = false;
  String _statusMessage = 'Please use your fingerprint to continue.';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkBiometrics();
    });
  }

  Future<void> _checkBiometrics() async {
    if (!mounted) return;

    setState(() {
      _isAuthenticating = true;
      _statusMessage = 'Checking biometric availability...';
    });

    try {
      final bool canCheckBiometrics = await auth.canCheckBiometrics;
      final bool isDeviceSupported = await auth.isDeviceSupported();
      final List<BiometricType> availableBiometrics = await auth.getAvailableBiometrics();

      if (!mounted) return;

      if (!canCheckBiometrics && !isDeviceSupported) {
        setState(() {
          _isAuthenticating = false;
          _statusMessage = 'Fingerprint is not available on this device.';
        });
        return;
      }

      if (availableBiometrics.isEmpty) {
        setState(() {
          _isAuthenticating = false;
          _statusMessage = 'No biometrics are enrolled on this device.';
        });
        return;
      }

      final bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Use your fingerprint to continue',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (!mounted) return;

      if (didAuthenticate) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => widget.child),
        );
      } else {
        setState(() {
          _isAuthenticating = false;
          _statusMessage = 'Fingerprint authentication was cancelled.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isAuthenticating = false;
        _statusMessage = 'Fingerprint error: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.fingerprint, size: 100, color: Colors.blueAccent),
              const SizedBox(height: 20),
              const Text(
                'Secure access',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                _statusMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              if (_isAuthenticating)
                const CircularProgressIndicator()
              else
                Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _checkBiometrics,
                      icon: const Icon(Icons.fingerprint),
                      label: const Text('Try fingerprint again'),
                    ),
                    const SizedBox(height: 12),
                  //  TextButton(
                     // onPressed: () {
                      //  Navigator.pushReplacement(
                        //  context,
                         // MaterialPageRoute(builder: (context) => widget.child),
                       // );
                    //  },
                     // child: const Text('Continue to app'),
                   // ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}