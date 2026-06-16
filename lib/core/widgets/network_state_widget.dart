import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';

class NetworkStateWidget extends StatefulWidget {
  final Widget child;

  const NetworkStateWidget({Key? key, required this.child}) : super(key: key);

  @override
  State<NetworkStateWidget> createState() => _NetworkStateWidgetState();
}

class _NetworkStateWidgetState extends State<NetworkStateWidget> {
  late StreamSubscription<List<ConnectivityResult>> _subscription;
  bool _isConnected = true;

  @override
  void initState() {
    super.initState();
    _checkInitialConnection();
    _subscription = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      _updateConnectionStatus(results);
    });
  }

  Future<void> _checkInitialConnection() async {
    final results = await Connectivity().checkConnectivity();
    _updateConnectionStatus(results);
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    bool isConnected = !results.contains(ConnectivityResult.none);
    if (_isConnected != isConnected) {
      setState(() {
        _isConnected = isConnected;
      });
      if (!isConnected) {
        _showNoInternetBanner();
      } else {
        ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
      }
    }
  }

  void _showNoInternetBanner() {
    ScaffoldMessenger.of(context).showMaterialBanner(
      MaterialBanner(
        content: const Text(
          'No Internet Connection. Showing offline data.',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.red.shade600,
        leading: const Icon(Icons.wifi_off, color: Colors.white),
        actions: [
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
            },
            child: const Text('DISMISS', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
