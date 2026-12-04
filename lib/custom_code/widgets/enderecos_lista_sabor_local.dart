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

import 'package:flutter/services.dart';
import '/services/entrega_calculator.dart';

class EnderecosListaSaborLocal extends StatefulWidget {
  const EnderecosListaSaborLocal({
    super.key,
    this.width,
    this.height,
  });

  final double? width;
  final double? height;

  @override
  State<EnderecosListaSaborLocal> createState() =>
      _EnderecosListaSaborLocalState();
}

class _EnderecosListaSaborLocalState extends State<EnderecosListaSaborLocal> {
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _cremeSurface = Color(0xFFFAF6EE);
  static const Color _borda = Color(0xFFE5DEC9);
  static const Color _texto = Color(0xFF2C2520);
  static const Color _textoSuave = Color(0xFF4A453E);

  List<Map<String, dynamic>> _lista(FFAppState estado) {
    final salvos = estado.enderecosSalvos.whereType<Map>().toList();
    return salvos.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final estado = FFAppState();
    return SizedBox(
      width: widget.width,
      child: AnimatedBuilder(
        animation: estado,
        builder: (context, _) {
          final enderecos = _lista(estado);
          if (enderecos.isEmpty) {
            return const SizedBox.shrink();
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: enderecos.asMap().entries.map((entry) {
              final i = entry.key;
              final end = entry.value;
              final temPadraoMarcado = enderecos.any((e) => e['padrao'] == true);
              final padrao = end['padrao'] == true || (!temPadraoMarcado && i == 0);
              final rua = (end['rua'] ?? end['logradouro'] ?? '').toString();
              final numero = end['numero']?.toString() ?? '';
              final bairro = end['bairro']?.toString() ?? '';
              final cep = end['cep']?.toString() ?? '';
              final complemento = end['complemento']?.toString() ?? '';
              final detalhesLinha = [
                if (bairro.trim().isNotEmpty) 'Bairro ${bairro.trim()}',
                if (cep.trim().isNotEmpty) 'CEP ${cep.trim()}',
              ].join(' • ');
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  HapticFeedback.selectionClick();
                  definirEnderecoPadraoAppState(i);
                },
                child: Container(
                margin: EdgeInsets.only(
                  bottom: i == enderecos.length - 1 ? 0 : 10,
                ),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: padrao ? const Color(0xFFF2F8F2) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: padrao ? _verde : _borda,
                    width: padrao ? 1.5 : 1,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D000000),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _cremeSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.home,
                        color: _verde,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  numero.trim().isNotEmpty
                                      ? '$rua, $numero'
                                      : rua,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: _verde,
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (padrao)
                                Container(
                                  margin: const EdgeInsets.only(left: 8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _verde.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: _verde),
                                  ),
                                  child: const Text(
                                    'Padrão',
                                    style: TextStyle(
                                      color: _verde,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          if (detalhesLinha.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              detalhesLinha,
                              style: const TextStyle(
                                color: _texto,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                          if (complemento.trim().isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              complemento,
                              style: const TextStyle(
                                color: _textoSuave,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (enderecos.length > 1)
                      IconButton(
                        tooltip: 'Remover endereço',
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: Color(0xFF8B3E1D),
                          size: 20,
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          final restante = List<Map<String, dynamic>>.from(
                            enderecos,
                          )..removeAt(i);
                          if (restante.isNotEmpty &&
                              !restante.any((e) => e['padrao'] == true)) {
                            restante[0] = {...restante[0], 'padrao': true};
                          }
                          estado.update(() => estado.enderecosSalvos = restante);
                          persistirEnderecosAppState();
                          EntregaCalculator.calcularParaEnderecoAtivo(
                              forcar: true);
                        },
                      ),
                  ],
                ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
