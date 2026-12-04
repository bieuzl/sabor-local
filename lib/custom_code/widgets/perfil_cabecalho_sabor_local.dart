// Automatic FlutterFlow imports
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/custom_code/widgets/index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

class PerfilCabecalhoSaborLocal extends StatefulWidget {
  const PerfilCabecalhoSaborLocal({
    super.key,
    this.width,
    this.height,
  });

  final double? width;
  final double? height;

  @override
  State<PerfilCabecalhoSaborLocal> createState() =>
      _PerfilCabecalhoSaborLocalState();
}

class _PerfilCabecalhoSaborLocalState extends State<PerfilCabecalhoSaborLocal> {
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _terracota = Color(0xFF8B3E1D);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _borda = Color(0xFFE5DEC9);
  static const Color _textoSuave = Color(0xFF4A453E);

  String _iniciais(String nome) {
    final limpo = nome.trim();
    if (limpo.isEmpty || limpo.toLowerCase().startsWith('cliente sabor')) {
      return '';
    }
    final partes = limpo.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (partes.isEmpty) return '';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return '${partes.first[0]}${partes.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final estado = FFAppState();
    return SizedBox(
      width: widget.width,
      child: AnimatedBuilder(
        animation: estado,
        builder: (context, _) {
          final rawNome = estado.usuarioNome.trim();
          final nome = (rawNome.isNotEmpty &&
                  rawNome.toLowerCase() != 'cliente sabor local')
              ? rawNome
              : 'Cliente Sabor Local';
          final iniciais = _iniciais(nome);
          final email = estado.usuarioEmail.trim().isNotEmpty
              ? estado.usuarioEmail.trim()
              : 'Seu sabor mineiro, dentro da capital';
          final telefone = estado.usuarioTelefone.trim();
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _borda),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0D1B3B1A),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: _verde,
                    shape: BoxShape.circle,
                    border: Border.all(color: _dourado, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: iniciais.isNotEmpty
                      ? Text(
                          iniciais,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        )
                      : const Icon(
                          Icons.person_outline_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        nome,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _verde,
                          fontSize: 17.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _terracota,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (telefone.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          telefone,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _textoSuave,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: const Color(0xFFFAF6EE),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => abrirEditarPerfil(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _borda),
                      ),
                      child: const Icon(
                        Icons.edit_outlined,
                        color: _verde,
                        size: 19,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
