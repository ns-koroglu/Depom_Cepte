

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:depom_cepte/core/services/connectivity_service.dart';

class ConnectivityBanner extends StatelessWidget {
  const ConnectivityBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamProvider<ConnectivityStatus>.value(
      value: ConnectivityService().status,
      initialData: ConnectivityStatus.online,
      child: Consumer<ConnectivityStatus>(
        builder: (context, status, child) {
          if (status == ConnectivityStatus.offline) {
            return Container(
              width: double.infinity,
              color: Colors.red,
              padding: const EdgeInsets.all(8.0),
              child: const Text(
                'Çevrimdışı Mod - İnternet bağlantısı yok.',
                style: TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
            );
          }
          
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
