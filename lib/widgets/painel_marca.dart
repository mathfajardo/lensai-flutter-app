import 'package:flutter/material.dart';

import '../tema.dart';

class PainelMarca extends StatelessWidget {
  const PainelMarca({super.key, this.rodape});

  final Widget? rodape;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 340,
      color: blue950,
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: blue600,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.lens_blur, color: Colors.white, size: 38),
          ),
          const SizedBox(height: 24),
          const Text.rich(
            TextSpan(
              text: 'Lens',
              children: [
                TextSpan(
                  text: 'AI',
                  style: TextStyle(color: blue400),
                ),
              ],
            ),
            style: TextStyle(
              color: Colors.white,
              fontSize: 44,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Demonstrações de lentes',
            style: TextStyle(color: Colors.white70, fontSize: 18),
          ),
          const Spacer(),
          ?rodape,
        ],
      ),
    );
  }
}
