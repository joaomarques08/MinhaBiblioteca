import 'package:flutter/material.dart';

class PainelFormulario extends StatelessWidget {
  const PainelFormulario({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Center(
          child: Container(
            width: 520,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                cores.primary.withValues(alpha: 0.08),
                cores.surface,
              ),
              border: Border.all(color: cores.outlineVariant),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
