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
import 'package:google_fonts/google_fonts.dart';
import '/auth/custom_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/services/perfil_usuario_service.dart';

class CartaoInterativoSaborLocal extends StatefulWidget {
  const CartaoInterativoSaborLocal({
    super.key,
    this.width,
    this.height,
  });

  final double? width;
  final double? height;

  @override
  State<CartaoInterativoSaborLocal> createState() =>
      _CartaoInterativoSaborLocalState();
}

class _CartaoNumeroFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitos = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limitado = digitos.length > 16 ? digitos.substring(0, 16) : digitos;
    final buffer = StringBuffer();
    for (int i = 0; i < limitado.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(limitado[i]);
    }
    final formatado = buffer.toString();
    return TextEditingValue(
      text: formatado,
      selection: TextSelection.collapsed(offset: formatado.length),
    );
  }
}

class _ValidadeFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitos = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limitado = digitos.length > 4 ? digitos.substring(0, 4) : digitos;
    final formatado = limitado.length > 2
        ? '${limitado.substring(0, 2)}/${limitado.substring(2)}'
        : limitado;
    return TextEditingValue(
      text: formatado,
      selection: TextSelection.collapsed(offset: formatado.length),
    );
  }
}

class _CartaoInterativoSaborLocalState
    extends State<CartaoInterativoSaborLocal> {
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeClaro = Color(0xFF284F27);
  static const Color _verdeEscuro = Color(0xFF122811);
  static const Color _verdeSucesso = Color(0xFF1F7A3A);
  static const Color _dourado = Color(0xFFE89B25);
  static const Color _fundoCampo = Color(0xFFF6F7F9);
  static const Color _borda = Color(0xFFECEEF2);
  static const Color _texto = Color(0xFF111827);
  static const Color _textoSuave = Color(0xFF6B7280);
  static const Color _erro = Color(0xFFD9381E);

  bool _carregandoCartoes = false;

  @override
  void initState() {
    super.initState();
    _carregarCartoesXano();
  }

  int? _userIdNumerico() => int.tryParse(currentUserUid.trim());

  Map<String, dynamic> _normalizarCartaoXano(Map raw, String uidAtual) {
    final id = (raw['id'] ?? raw['card_id'] ?? '').toString().trim();
    final last4Raw = (raw['last4'] ??
            raw['last_4'] ??
            raw['last_digits'] ??
            raw['credit_card_number'] ??
            raw['ultimos4'] ??
            '')
        .toString()
        .replaceAll(RegExp(r'\D'), '');
    final ultimos4 = last4Raw.length >= 4
        ? last4Raw.substring(last4Raw.length - 4)
        : (last4Raw.isNotEmpty ? last4Raw : '0000');
    final bandeira = (raw['brand'] ??
            raw['credit_card_brand'] ??
            raw['bandeira'] ??
            'CARTÃO')
        .toString()
        .trim()
        .toUpperCase();
    final titular = (raw['holder_name'] ?? raw['titular'] ?? 'TITULAR')
        .toString()
        .trim()
        .toUpperCase();
    final token = (raw['credit_card_token'] ??
            raw['token'] ??
            raw['card_token'] ??
            '')
        .toString()
        .trim();
    final mes = (raw['expiry_month'] ?? '').toString().trim();
    final ano = (raw['expiry_year'] ?? '').toString().trim();
    final anoCurto = ano.length >= 2 ? ano.substring(ano.length - 2) : ano;
    final validadeSalva = (raw['validade'] ?? '').toString().trim();
    final validade = validadeSalva.isNotEmpty
        ? validadeSalva
        : (mes.isNotEmpty && anoCurto.isNotEmpty ? '$mes/$anoCurto' : '');
    final modalidade =
        (raw['modalidade'] ?? 'CRÉDITO').toString().trim().toUpperCase();

    return {
      'id': id.isNotEmpty ? id : 'card_$ultimos4',
      'user_uid': uidAtual,
      'ultimos4': ultimos4,
      'titular': titular,
      'validade': validade,
      'bandeira': bandeira.isNotEmpty ? bandeira : 'CARTÃO',
      'modalidade': modalidade,
      if (token.isNotEmpty) 'credit_card_token': token,
    };
  }

  Future<void> _carregarCartoesXano() async {
    final userId = await PerfilUsuarioService.resolverUserIdLogado();
    final uidAtual = currentUserUid.trim().isNotEmpty
        ? currentUserUid.trim()
        : (userId?.toString() ?? '');
    if (userId == null || uidAtual.isEmpty) return;

    if (mounted) setState(() => _carregandoCartoes = true);
    try {
      final resp = await GetSavedCardsCall.call(userId: userId);
      if (!mounted) return;
      if (resp.succeeded) {
        final rawBody = resp.jsonBody;
        final List listaBruta = rawBody is List
            ? rawBody
            : (rawBody is Map && rawBody['items'] is List
                ? rawBody['items'] as List
                : (rawBody is Map && rawBody['cards'] is List
                    ? rawBody['cards'] as List
                    : const []));
        final normalizados = listaBruta
            .whereType<Map>()
            .map((m) => _normalizarCartaoXano(m, uidAtual))
            .toList();
        final estado = FFAppState();
        estado.update(() {
          estado.cartoesSalvos = normalizados;
        });
      }
    } catch (_) {
      // Mantém lista local caso sem conexão momentânea
    } finally {
      if (mounted) setState(() => _carregandoCartoes = false);
    }
  }

  String _extrairMensagemErroApi(ApiCallResponse resp, String padrao) {
    final body = resp.jsonBody;
    if (body is Map) {
      if (body['errors'] is List && (body['errors'] as List).isNotEmpty) {
        final first = (body['errors'] as List).first;
        if (first is Map) {
          final desc = (first['description'] ?? first['message'] ?? '')
              .toString()
              .trim();
          if (desc.isNotEmpty) return desc;
        }
      }
      final msg =
          (body['message'] ?? body['mensagem'] ?? body['error'] ?? '')
              .toString()
              .trim();
      if (msg.isNotEmpty) return msg;
    }
    return padrao;
  }

  String _detectarBandeira(String numero) {
    final digitos = numero.replaceAll(RegExp(r'\D'), '');
    if (digitos.startsWith('4')) return 'VISA';
    if (digitos.startsWith('34') || digitos.startsWith('37')) return 'AMEX';
    if (digitos.startsWith('6') ||
        digitos.startsWith('50') ||
        digitos.startsWith('4389') ||
        digitos.startsWith('4514') ||
        digitos.startsWith('4576')) {
      return 'ELO';
    }
    if (digitos.startsWith('5') || digitos.startsWith('2')) return 'MASTERCARD';
    return 'CARTÃO';
  }

  List<Map<String, dynamic>> _cartoesDoUsuario(FFAppState estado) {
    final uidAtual = currentUserUid.trim();
    return estado.cartoesSalvos
        .whereType<Map>()
        .where((c) {
          final dono = (c['user_uid'] ?? '').toString().trim();
          if (uidAtual.isEmpty) return false;
          if (dono.isEmpty) return true;
          return dono == uidAtual;
        })
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  String _modoAtivoEfetivo(
    FFAppState estado,
    List<Map<String, dynamic>> cartoes,
  ) {
    final raw = estado.formaPagamentoPadrao.trim();
    if (raw == 'pix' || raw == 'entrega_cartao' || raw == 'entrega_dinheiro') {
      return raw;
    }
    if (cartoes.isNotEmpty) return 'cartao';
    return 'pix';
  }

  String _cartaoAtivoId(
    FFAppState estado,
    List<Map<String, dynamic>> cartoes,
  ) {
    if (cartoes.isEmpty) return '';
    final salvo = estado.cartaoPadraoId.trim();
    if (salvo.isNotEmpty &&
        cartoes.any((c) => c['id']?.toString() == salvo)) {
      return salvo;
    }
    return cartoes.first['id']?.toString() ?? '';
  }

  void _mostrarAviso(String mensagem) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: _verde,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(milliseconds: 2400),
          content: Text(
            mensagem,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
  }

  InputDecoration _decoracaoCampoModal(
    String label,
    String hint,
    IconData icon,
  ) =>
      InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: GoogleFonts.inter(
          color: _textoSuave,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: GoogleFonts.inter(
          color: const Color(0xFF9CA3AF),
          fontSize: 13.5,
        ),
        prefixIcon: Icon(icon, color: _verde, size: 19),
        filled: true,
        fillColor: _fundoCampo,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: _borda),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: _borda),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: _verde, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: _erro),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: _erro, width: 1.5),
        ),
      );

  Future<void> _abrirModalCadastroCartao({
    required String modalidadeInicial,
  }) async {
    final formKey = GlobalKey<FormState>();
    final numeroCtrl = TextEditingController();
    final titularCtrl = TextEditingController();
    final validadeCtrl = TextEditingController();
    final cvvCtrl = TextEditingController();

    // Pré-preenche CEP e número de cobrança com o endereço ativo do usuário (se houver)
    String cepInicial = '';
    String numInicial = '';
    final enderecos = FFAppState().enderecosSalvos.whereType<Map>().toList();
    if (enderecos.isNotEmpty) {
      final ativo = enderecos.firstWhere(
        (e) => e['padrao'] == true,
        orElse: () => enderecos.first,
      );
      cepInicial = (ativo['cep'] ?? '')
          .toString()
          .replaceAll(RegExp(r'\D'), '');
      if (cepInicial.length > 8) cepInicial = cepInicial.substring(0, 8);
      numInicial = (ativo['numero'] ?? '').toString().trim();
    }
    final cepCtrl = TextEditingController(text: cepInicial);
    final numeroEndCtrl = TextEditingController(text: numInicial);

    final modalidade = modalidadeInicial.toUpperCase();
    final ehDebito = modalidade == 'DÉBITO';
    bool salvando = false;
    String? erroApi;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final viewInsets = MediaQuery.of(sheetCtx).viewInsets.bottom;
            final safeBottom = MediaQuery.of(sheetCtx).padding.bottom;
            final digitos = numeroCtrl.text.replaceAll(RegExp(r'\D'), '');
            final bandeira = _detectarBandeira(digitos);
            final numeroPreview = numeroCtrl.text.trim().isEmpty
                ? '•••• •••• •••• ••••'
                : numeroCtrl.text.trim();
            final titularPreview = titularCtrl.text.trim().isEmpty
                ? 'NOME DO TITULAR'
                : titularCtrl.text.trim().toUpperCase();
            final validadePreview = validadeCtrl.text.trim().isEmpty
                ? 'MM/AA'
                : validadeCtrl.text.trim();

            Future<void> salvarCartaoSeguro() async {
              if (salvando) return;
              if (!(formKey.currentState?.validate() ?? false)) return;
              final userId = await PerfilUsuarioService.resolverUserIdLogado();
              if (!sheetCtx.mounted) return;
              if (userId == null) {
                setSheetState(() {
                  erroApi =
                      'Faça login com sua conta Sabor Local para cadastrar um cartão.';
                });
                return;
              }

              HapticFeedback.lightImpact();
              setSheetState(() {
                salvando = true;
                erroApi = null;
              });

              final limpos = numeroCtrl.text.replaceAll(RegExp(r'\D'), '');
              final ultimos4 = limpos.length >= 4
                  ? limpos.substring(limpos.length - 4)
                  : limpos;
              final titular = titularCtrl.text.trim().toUpperCase();
              final validade = validadeCtrl.text.trim();
              final partesVal = validade.split('/');
              final expMonth = partesVal.isNotEmpty ? partesVal[0].trim() : '';
              final expYearRaw =
                  partesVal.length > 1 ? partesVal[1].trim() : '';
              final expYear = expYearRaw.length == 2
                  ? '20$expYearRaw'
                  : expYearRaw;
              final ccv = cvvCtrl.text.replaceAll(RegExp(r'\D'), '');
              final cepLimpo = cepCtrl.text.replaceAll(RegExp(r'\D'), '');
              final numEnd = numeroEndCtrl.text.trim();
              final uidAtual = currentUserUid.trim();

              try {
                final resp = await SaveCardCall.call(
                  userId: userId,
                  holderName: titular,
                  number: limpos,
                  expiryMonth: expMonth,
                  expiryYear: expYear,
                  ccv: ccv,
                  postalCode: cepLimpo,
                  addressNumber: numEnd,
                );
                if (!sheetCtx.mounted) return;

                if (!resp.succeeded) {
                  final msgErro = _extrairMensagemErroApi(
                    resp,
                    'Não foi possível validar e salvar este cartão no Asaas. Confira os dados e tente novamente.',
                  );
                  setSheetState(() {
                    salvando = false;
                    erroApi = msgErro;
                  });
                  return;
                }

                final rawResp = resp.jsonBody;
                Map<String, dynamic> cartaoSalvo;
                if (rawResp is Map) {
                  cartaoSalvo = _normalizarCartaoXano(rawResp, uidAtual);
                  if ((cartaoSalvo['titular'] ?? '').toString().isEmpty ||
                      cartaoSalvo['titular'] == 'TITULAR') {
                    cartaoSalvo['titular'] = titular;
                  }
                  if ((cartaoSalvo['validade'] ?? '').toString().isEmpty) {
                    cartaoSalvo['validade'] = validade;
                  }
                  if ((cartaoSalvo['ultimos4'] ?? '0000') == '0000') {
                    cartaoSalvo['ultimos4'] = ultimos4;
                  }
                  if ((cartaoSalvo['bandeira'] ?? 'CARTÃO') == 'CARTÃO') {
                    cartaoSalvo['bandeira'] = bandeira;
                  }
                  cartaoSalvo['modalidade'] = modalidade;
                } else {
                  cartaoSalvo = {
                    'id': DateTime.now().millisecondsSinceEpoch.toString(),
                    'user_uid': uidAtual,
                    'ultimos4': ultimos4,
                    'titular': titular,
                    'validade': validade,
                    'bandeira': bandeira,
                    'modalidade': modalidade,
                  };
                }

                final novoId = cartaoSalvo['id'].toString();
                final estado = FFAppState();
                final listaAtual = _cartoesDoUsuario(estado)
                    .where((c) => c['id']?.toString() != novoId)
                    .toList();

                // SEGURANÇA: nunca persistimos número completo nem CVV localmente.
                // Guardamos apenas bandeira, últimos 4 dígitos e token Asaas vinculado ao user_uid.
                listaAtual.insert(0, cartaoSalvo);

                estado.update(() {
                  estado.cartoesSalvos = listaAtual;
                });
                estado.selecionarFormaPagamento('cartao', cartaoId: novoId);

                Navigator.of(sheetCtx).pop();
                _mostrarAviso(
                  '${cartaoSalvo['bandeira']} •••• ${cartaoSalvo['ultimos4']} salvo com segurança!',
                );
                _carregarCartoesXano();
              } catch (_) {
                if (!sheetCtx.mounted) return;
                setSheetState(() {
                  salvando = false;
                  erroApi =
                      'Sem conexão ao cadastrar o cartão. Tente novamente em instantes.';
                });
              }
            }

            return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(sheetCtx).size.height * 0.90,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  viewInsets + safeBottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD1D5DB),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: ehDebito
                                    ? const Color(0xFFF3E8FF)
                                    : const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.credit_card_rounded,
                                color: ehDebito
                                    ? const Color(0xFF7C3AED)
                                    : const Color(0xFF2563EB),
                                size: 21,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ehDebito
                                        ? 'Novo cartão de débito'
                                        : 'Novo cartão de crédito',
                                    style: GoogleFonts.inter(
                                      color: _texto,
                                      fontSize: 17.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'Apenas os últimos 4 dígitos serão salvos.',
                                    style: GoogleFonts.inter(
                                      color: _textoSuave,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(sheetCtx).pop(),
                              icon: const Icon(
                                Icons.close_rounded,
                                color: _textoSuave,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Cartão virtual dinâmico Sabor Mineiro Pay
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [_verde, _verdeClaro, _verdeEscuro],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _verde.withValues(alpha: 0.24),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 30,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          color: _dourado,
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        ehDebito ? 'DÉBITO' : 'CRÉDITO',
                                        style: GoogleFonts.inter(
                                          color: Colors.white
                                              .withValues(alpha: 0.85),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      bandeira,
                                      style: GoogleFonts.inter(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Text(
                                numeroPreview,
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.6,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      titularPreview,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        color: Colors.white
                                            .withValues(alpha: 0.90),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    validadePreview,
                                    style: GoogleFonts.inter(
                                      color: _dourado,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: numeroCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [_CartaoNumeroFormatter()],
                          onChanged: (_) => setSheetState(() {}),
                          decoration: _decoracaoCampoModal(
                            'Número do cartão',
                            '0000 0000 0000 0000',
                            Icons.credit_card_rounded,
                          ),
                          validator: (v) {
                            final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                            if (d.length < 13) {
                              return 'Informe um número de cartão válido.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: titularCtrl,
                          textCapitalization: TextCapitalization.characters,
                          onChanged: (_) => setSheetState(() {}),
                          decoration: _decoracaoCampoModal(
                            'Nome impresso no cartão',
                            'Ex.: MARIA S OLIVEIRA',
                            Icons.person_outline_rounded,
                          ),
                          validator: (v) {
                            if ((v ?? '').trim().length < 3) {
                              return 'Informe o nome do titular.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: validadeCtrl,
                                keyboardType: TextInputType.number,
                                inputFormatters: [_ValidadeFormatter()],
                                onChanged: (_) => setSheetState(() {}),
                                decoration: _decoracaoCampoModal(
                                  'Validade',
                                  'MM/AA',
                                  Icons.calendar_today_rounded,
                                ),
                                validator: (v) {
                                  final txt = (v ?? '').trim();
                                  if (!RegExp(r'^(0[1-9]|1[0-2])/\d{2}$')
                                      .hasMatch(txt)) {
                                    return 'Use MM/AA';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: cvvCtrl,
                                keyboardType: TextInputType.number,
                                obscureText: true,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(4),
                                ],
                                decoration: _decoracaoCampoModal(
                                  'CVV',
                                  '•••',
                                  Icons.lock_outline_rounded,
                                ),
                                  validator: (v) {
                                    final d = (v ?? '').trim();
                                    if (d.length < 3) {
                                      return '3 ou 4 dígitos';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: TextFormField(
                                  controller: cepCtrl,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(8),
                                  ],
                                  decoration: _decoracaoCampoModal(
                                    'CEP de cobrança',
                                    '00000000',
                                    Icons.location_on_outlined,
                                  ),
                                  validator: (v) {
                                    final d = (v ?? '')
                                        .replaceAll(RegExp(r'\D'), '');
                                    if (d.length != 8) {
                                      return 'CEP com 8 dígitos';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: numeroEndCtrl,
                                  keyboardType: TextInputType.text,
                                  decoration: _decoracaoCampoModal(
                                    'Número',
                                    'Ex.: 120',
                                    Icons.home_outlined,
                                  ),
                                  validator: (v) {
                                    if ((v ?? '').trim().isEmpty) {
                                      return 'Obrigatório';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          if (erroApi != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFFECACA),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline_rounded,
                                    color: _erro,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      erroApi!,
                                      style: GoogleFonts.inter(
                                        color: const Color(0xFF991B1B),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          SizedBox(
                            height: 52,
                            child: FilledButton(
                              onPressed: salvando ? null : salvarCartaoSeguro,
                              style: FilledButton.styleFrom(
                                backgroundColor: _verde,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(26),
                                ),
                              ),
                              child: salvando
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.3,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      'Salvar cartão',
                                      style: GoogleFonts.inter(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );

      numeroCtrl.dispose();
      titularCtrl.dispose();
      validadeCtrl.dispose();
      cvvCtrl.dispose();
      cepCtrl.dispose();
      numeroEndCtrl.dispose();
    }

  Widget _badgeTextoBandeira(
    String texto, {
    required Color bg,
    required Color fg,
    Color? border,
    bool italic = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
        border: border != null ? Border.all(color: border, width: 0.8) : null,
      ),
      child: Text(
        texto,
        style: GoogleFonts.inter(
          color: fg,
          fontSize: 9.5,
          fontWeight: FontWeight.w900,
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          letterSpacing: 0.2,
          height: 1.05,
        ),
      ),
    );
  }

  Widget _badgeMastercardMini() {
    return Container(
      width: 28,
      height: 18,
      decoration: BoxDecoration(
        color: const Color(0xFF18181B),
        borderRadius: BorderRadius.circular(5),
      ),
      alignment: Alignment.center,
      child: SizedBox(
        width: 17,
        height: 10,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Color(0xFFEB001B),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              right: 0,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: const Color(0xFFF79E1B).withValues(alpha: 0.92),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _badgesCartoesPrincipais() => [
        _badgeTextoBandeira(
          'VISA',
          bg: const Color(0xFFF3F6FB),
          fg: const Color(0xFF1A1F71),
          border: _borda,
          italic: true,
        ),
        _badgeMastercardMini(),
        _badgeTextoBandeira(
          'elo',
          bg: const Color(0xFF18181B),
          fg: const Color(0xFFFFCA00),
        ),
        _badgeTextoBandeira(
          'AMEX',
          bg: const Color(0xFF006FCF),
          fg: Colors.white,
        ),
      ];

  Widget _badgeBandeiraSalvo(String bandeira) {
    final upper = bandeira.toUpperCase();
    if (upper.contains('MASTER')) {
      return Container(
        width: 44,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFF18181B),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 15,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  child: Container(
                    width: 15,
                    height: 15,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEB001B),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  child: Container(
                    width: 15,
                    height: 15,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF79E1B).withValues(alpha: 0.92),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (upper.contains('VISA')) {
      return Container(
        width: 44,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F6FB),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _borda),
        ),
        child: const Center(
          child: Text(
            'VISA',
            style: TextStyle(
              color: Color(0xFF1A1F71),
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      );
    }
    if (upper.contains('AMEX')) {
      return Container(
        width: 44,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFF006FCF),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: Text(
            'AMEX',
            style: TextStyle(
              color: Colors.white,
              fontSize: 9.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      );
    }
    if (upper.contains('ELO')) {
      return Container(
        width: 44,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFF18181B),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: Text(
            'elo',
            style: TextStyle(
              color: Color(0xFFFFCA00),
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
    }
    return Container(
      width: 44,
      height: 30,
      decoration: BoxDecoration(
        color: _verde.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.credit_card_rounded, color: _verde, size: 18),
    );
  }

  Widget _linhaOpcaoCardUnico({
    required Widget iconeEsquerdo,
    required String titulo,
    String? subtitulo,
    List<Widget>? badges,
    bool ativo = false,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              iconeEsquerdo,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            titulo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              color: _texto,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.1,
                            ),
                          ),
                        ),
                        if (ativo) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF3),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              'Ativo',
                              style: GoogleFonts.inter(
                                color: _verdeSucesso,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (subtitulo != null && subtitulo.isNotEmpty) ...[
                      const SizedBox(height: 2.5),
                      Text(
                        subtitulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          color: _textoSuave,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    if (badges != null && badges.isNotEmpty) ...[
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 6,
                        runSpacing: 5,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: badges,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF9CA3AF),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconeRedondo({
    required IconData icon,
    required Color bg,
    required Color fg,
    bool circular = true,
  }) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: bg,
        shape: circular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circular ? null : BorderRadius.circular(12),
      ),
      child: Icon(icon, color: fg, size: 21),
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = FFAppState();
    return SizedBox(
      width: widget.width,
      child: AnimatedBuilder(
        animation: estado,
        builder: (context, _) {
          final cartoes = _cartoesDoUsuario(estado);
          final modoAtivo = _modoAtivoEfetivo(estado, cartoes);
          final cartaoPadraoId = _cartaoAtivoId(estado, cartoes);

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Card único em branco puro (#FFFFFF, radius 20) com todos os métodos de pagamento
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    // 1. Cartão de crédito
                    _linhaOpcaoCardUnico(
                      iconeEsquerdo: _iconeRedondo(
                        icon: Icons.credit_card_rounded,
                        bg: const Color(0xFFEFF6FF),
                        fg: const Color(0xFF2563EB),
                        circular: false,
                      ),
                      titulo: 'Cartão de crédito',
                      badges: _badgesCartoesPrincipais(),
                      onTap: () => _abrirModalCadastroCartao(
                        modalidadeInicial: 'CRÉDITO',
                      ),
                    ),
                    const Divider(height: 1, indent: 72, color: _borda),

                    // 2. Cartão de débito
                    _linhaOpcaoCardUnico(
                      iconeEsquerdo: _iconeRedondo(
                        icon: Icons.credit_card_rounded,
                        bg: const Color(0xFFF3E8FF),
                        fg: const Color(0xFF7C3AED),
                        circular: false,
                      ),
                      titulo: 'Cartão de débito',
                      badges: _badgesCartoesPrincipais(),
                      onTap: () => _abrirModalCadastroCartao(
                        modalidadeInicial: 'DÉBITO',
                      ),
                    ),
                    const Divider(height: 1, indent: 72, color: _borda),

                    // 3. Pix
                    _linhaOpcaoCardUnico(
                      iconeEsquerdo: _iconeRedondo(
                        icon: Icons.pix_rounded,
                        bg: const Color(0xFFCCFBF1),
                        fg: const Color(0xFF0D9488),
                        circular: true,
                      ),
                      titulo: 'Pix',
                      subtitulo: 'Aprovação imediata',
                      ativo: modoAtivo == 'pix',
                      onTap: () {
                        estado.selecionarFormaPagamento('pix');
                        _mostrarAviso(
                          'Pix selecionado como forma de pagamento.',
                        );
                      },
                    ),
                    const Divider(height: 1, indent: 72, color: _borda),

                    // 4. Dinheiro na entrega
                    _linhaOpcaoCardUnico(
                      iconeEsquerdo: _iconeRedondo(
                        icon: Icons.payments_outlined,
                        bg: _dourado.withValues(alpha: 0.16),
                        fg: _verde,
                        circular: true,
                      ),
                      titulo: 'Dinheiro na entrega',
                      subtitulo: 'Pague ao receber seu pedido',
                      ativo: modoAtivo == 'entrega_dinheiro',
                      onTap: () {
                        estado.selecionarFormaPagamento('entrega_dinheiro');
                        _mostrarAviso(
                          'Dinheiro na entrega selecionado como forma de pagamento.',
                        );
                      },
                    ),
                  ],
                ),
              ),

              if (_carregandoCartoes && cartoes.isEmpty) ...[
                const SizedBox(height: 18),
                const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: _verde,
                    ),
                  ),
                ),
              ],

              // Cartões salvos do usuário autenticado (seleção em 1 toque no Checkout/Carteira)
              if (cartoes.isNotEmpty) ...[
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 10),
                  child: Text(
                    'Meus cartões salvos',
                    style: GoogleFonts.inter(
                      color: _texto,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                ...cartoes.map((cartao) {
                  final id = cartao['id']?.toString() ?? '';
                  final ultimos4 = cartao['ultimos4']?.toString() ?? '0000';
                  final titular = cartao['titular']?.toString() ?? '';
                  final validade = cartao['validade']?.toString() ?? '';
                  final bandeira = cartao['bandeira']?.toString() ?? 'CARTÃO';
                  final modalidade =
                      (cartao['modalidade']?.toString() ?? 'CRÉDITO')
                          .toUpperCase();
                  final ehDebito = modalidade == 'DÉBITO';
                  final selecionado =
                      modoAtivo == 'cartao' && cartaoPadraoId == id;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: selecionado
                          ? Border.all(color: _verde, width: 1.5)
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          estado.selecionarFormaPagamento(
                            'cartao',
                            cartaoId: id,
                          );
                          _mostrarAviso(
                            '$bandeira •••• $ultimos4 definido como padrão.',
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                          child: Row(
                            children: [
                              _badgeBandeiraSalvo(bandeira),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            '$bandeira •••• $ultimos4',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.inter(
                                              color: _texto,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _fundoCampo,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            ehDebito ? 'Débito' : 'Crédito',
                                            style: GoogleFonts.inter(
                                              color: _textoSuave,
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$titular • Val. $validade',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        color: _textoSuave,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                selecionado
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_off_rounded,
                                color: selecionado
                                    ? _verde
                                    : const Color(0xFFD1D5DB),
                                size: 21,
                              ),
                              IconButton(
                                tooltip: 'Remover cartão',
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: _textoSuave,
                                  size: 20,
                                ),
                                onPressed: () {
                                  final novaLista = cartoes
                                      .where((c) => c['id']?.toString() != id)
                                      .toList();
                                  estado.update(
                                    () => estado.cartoesSalvos = novaLista,
                                  );
                                  if (selecionado) {
                                    if (novaLista.isNotEmpty) {
                                      estado.selecionarFormaPagamento(
                                        'cartao',
                                        cartaoId:
                                            novaLista.first['id']?.toString() ??
                                                '',
                                      );
                                    } else {
                                      estado.selecionarFormaPagamento('pix');
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],

              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 15,
                    color: _textoSuave,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Seus cartões são salvos apenas com os últimos 4 dígitos.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: _textoSuave,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
