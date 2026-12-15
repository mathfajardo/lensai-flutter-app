import 'package:flutter/material.dart';

import 'tema.dart';
import 'widgets/menu_demos.dart';

class OrdensServicoPage extends StatelessWidget {
  const OrdensServicoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: slate50,
      appBar: AppBar(title: const Text('Ordens de serviço')),
      bottomNavigationBar: const MenuDemos(atual: 'Ordens de serviço'),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: cores.secondary.withValues(alpha: 0.12),
              child: Icon(Icons.construction, color: cores.secondary, size: 38),
            ),
            const SizedBox(height: 20),
            Text(
              'Em breve',
              style: TextStyle(
                color: cores.primary,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Logo você poderá abrir e acompanhar as ordens de serviço por aqui.',
              style: TextStyle(color: Colors.black54, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
