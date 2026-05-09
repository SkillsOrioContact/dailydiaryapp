import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';
import 'home_screen.dart';

class LockScreen extends ConsumerStatefulWidget {
  @override
  _LockScreenState createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  final LocalAuthentication auth = LocalAuthentication();
  bool _isAuthenticated = false;
  bool _isChecking = false;

  void _checkAuth(bool isLockEnabled) async {
    if (_isChecking) return;

    if (!isLockEnabled) {
      if (mounted) {
        setState(() {
          _isAuthenticated = true;
        });
      }
      return;
    }

    setState(() {
      _isChecking = true;
    });

    try {
      final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
      final bool canAuthenticate =
          canAuthenticateWithBiometrics || await auth.isDeviceSupported();

      if (canAuthenticate) {
        final bool didAuthenticate = await auth.authenticate(
          localizedReason: 'Please authenticate to access your diary',
          options: const AuthenticationOptions(
            stickyAuth: true,
            biometricOnly: false,
          ),
        );
        if (mounted) {
          setState(() {
            _isAuthenticated = didAuthenticate;
            _isChecking = false;
          });
        }
      } else {
         // If device has no lock screen set up at all, fallback to allow access
         if (mounted) {
            setState(() {
              _isAuthenticated = true;
              _isChecking = false;
            });
         }
      }
    } catch (e) {
      print(e);
      // In case of error (like running on emulator without setup), handle it gracefully
       if (mounted) {
         setState(() {
            _isAuthenticated = false;
            _isChecking = false;
         });
       }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isAuthenticated) {
      return HomeScreen();
    }

    final settingsAsyncValue = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: settingsAsyncValue.when(
        data: (isLockEnabled) {
           if (!isLockEnabled && !_isAuthenticated) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                 _checkAuth(false);
              });
              return Center(child: CircularProgressIndicator(color: Colors.tealAccent));
           }

           if (isLockEnabled && !_isChecking && !_isAuthenticated) {
             WidgetsBinding.instance.addPostFrameCallback((_) {
                 _checkAuth(true);
             });
           }

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock, size: 80, color: Colors.tealAccent),
                SizedBox(height: 20),
                Text(
                  'App is Locked',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
                SizedBox(height: 40),
                if (!_isChecking)
                  ElevatedButton(
                    onPressed: () => _checkAuth(isLockEnabled),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.tealAccent,
                      foregroundColor: Colors.black,
                    ),
                    child: Text('Unlock'),
                  ),
                if (_isChecking)
                   CircularProgressIndicator(color: Colors.tealAccent),
              ],
            ),
          );
        },
        loading: () => Center(child: CircularProgressIndicator(color: Colors.tealAccent)),
        error: (e, st) => Center(child: Text('Error loading settings', style: TextStyle(color: Colors.white))),
      )
    );
  }
}
