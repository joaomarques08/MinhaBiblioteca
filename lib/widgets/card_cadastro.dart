import 'package:flutter/material.dart';

class CardCadastro extends StatelessWidget {
  const CardCadastro({
    super.key,
    required this.titulo,
    required this.icone,
    required this.editar,
    required this.excluir,
    this.subtitulo,
  });

  final String titulo;
  final Widget icone;
  final VoidCallback editar;
  final VoidCallback excluir;
  final String? subtitulo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cores = tema.colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Card(
          color: Colors.white,
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 10),
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: cores.outlineVariant),
          ),
          child: InkWell(
            onTap: editar,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
              child: Row(
                children: [
                  icone,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titulo,
                          style: tema.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (subtitulo != null) ...[
                          const SizedBox(height: 4),
                          Text(subtitulo!, style: tema.textTheme.bodySmall),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Editar',
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: editar,
                  ),
                  IconButton(
                    tooltip: 'Excluir',
                    icon: const Icon(Icons.delete_outline, size: 20),
                    color: cores.error,
                    onPressed: excluir,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
