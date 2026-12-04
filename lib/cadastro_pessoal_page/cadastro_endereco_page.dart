import '/backend/api_requests/api_calls.dart';
import '/cadastro_pessoal_page/dados_cadastro_pendente.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Etapa 2 do cadastro: Endereço de entrega do cliente Sabor Local.
class CadastroEnderecoPage extends StatefulWidget {
  const CadastroEnderecoPage({
    super.key,
    required this.nome,
    required this.email,
    required this.cpf,
    required this.celular,
    required this.senha,
  });

  final String nome;
  final String email;
  final String cpf;
  final String celular;
  final String senha;

  @override
  State<CadastroEnderecoPage> createState() => _CadastroEnderecoPageState();
}

class _CadastroEnderecoPageState extends State<CadastroEnderecoPage> {
  static const Color _verde = Color(0xFF1B3B1A);
  static const Color _verdeBotaoFim = Color(0xFF2E632B);
  static const Color _campoFundo = Color(0xFFF3F4F6);
  static const Color _borda = Color(0xFFE5E7EB);
  static const Color _texto = Color(0xFF111827);
  static const Color _textoSuave = Color(0xFF6B7280);
  static const Color _erro = Color(0xFFD9381E);

  final TextEditingController _cepCtrl = TextEditingController();
  final TextEditingController _ruaCtrl = TextEditingController();
  final TextEditingController _numeroCtrl = TextEditingController();
  final TextEditingController _complementoCtrl = TextEditingController();
  final TextEditingController _bairroCtrl = TextEditingController();
  final TextEditingController _cidadeCtrl = TextEditingController();
  final TextEditingController _estadoCtrl = TextEditingController();

  bool _buscandoCep = false;
  String _ultimoCepBuscado = '';
  bool _enviando = false;

  @override
  void dispose() {
    _cepCtrl.dispose();
    _ruaCtrl.dispose();
    _numeroCtrl.dispose();
    _complementoCtrl.dispose();
    _bairroCtrl.dispose();
    _cidadeCtrl.dispose();
    _estadoCtrl.dispose();
    super.dispose();
  }

  void _avisar(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: _erro,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          duration: const Duration(milliseconds: 3500),
          content: Text(
            msg,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
  }

  Future<void> _consultarCepCadastro(String rawCep) async {
    final digitos = rawCep.replaceAll(RegExp(r'\D'), '');
    if (digitos.length != 8 || digitos == _ultimoCepBuscado || _buscandoCep) {
      return;
    }
    _ultimoCepBuscado = digitos;
    safeSetState(() => _buscandoCep = true);
    try {
      final resp = await ConsultarCEPCall.call(cep: digitos);
      if (!mounted) return;
      final body = resp.jsonBody ?? '';
      final erro = getJsonField(body, r'''$.erro''');
      if (resp.succeeded && erro != true && erro?.toString() != 'true') {
        final rua = (ConsultarCEPCall.logradouro(body) ?? '').trim();
        final bairro = (ConsultarCEPCall.bairro(body) ?? '').trim();
        final cidade = (ConsultarCEPCall.localidade(body) ?? '').trim();
        final uf = (ConsultarCEPCall.uf(body) ?? '').trim().toUpperCase();
        safeSetState(() {
          if (rua.isNotEmpty && rua != 'null') _ruaCtrl.text = rua;
          if (bairro.isNotEmpty && bairro != 'null') _bairroCtrl.text = bairro;
          if (cidade.isNotEmpty && cidade != 'null') _cidadeCtrl.text = cidade;
          if (uf.isNotEmpty && uf != 'null') _estadoCtrl.text = uf;
        });
      }
    } catch (_) {
    } finally {
      if (mounted) safeSetState(() => _buscandoCep = false);
    }
  }

  bool _ehErroXano(ApiCallResponse resp) {
    if (!resp.succeeded) return true;
    final body = resp.jsonBody;
    if (body is Map) {
      final code = (body['code'] ?? '').toString().trim().toUpperCase();
      if (code.startsWith('ERROR')) return true;
      final err = body['error'];
      if (err != null && err != false && err.toString().trim().isNotEmpty) {
        return true;
      }
      if (body['success'] == false || body['valido'] == false) return true;
    }
    return false;
  }

  String _extrairMensagemErroXano(ApiCallResponse resp, String fallback) {
    final body = resp.jsonBody;
    if (body is Map) {
      final msg = (body['message'] ?? '').toString().trim();
      if (msg.isNotEmpty && msg.toLowerCase() != 'null') return msg;
      final payload = body['payload'];
      if (payload is String &&
          payload.trim().isNotEmpty &&
          payload.trim().toLowerCase() != 'null') {
        return payload.trim();
      }
      if (payload is Map) {
        final pMsg =
            (payload['message'] ?? payload['error'] ?? '').toString().trim();
        if (pMsg.isNotEmpty && pMsg.toLowerCase() != 'null') return pMsg;
      }
      final err = (body['error'] ?? '').toString().trim();
      if (err.isNotEmpty && err.toLowerCase() != 'null') return err;
    }
    final rawTxt = resp.bodyText.trim();
    if (rawTxt.isNotEmpty && !rawTxt.startsWith('<')) {
      try {
        final dec = jsonDecode(rawTxt);
        if (dec is Map) {
          final msg =
              (dec['message'] ?? dec['payload'] ?? dec['error'] ?? '')
                  .toString()
                  .trim();
          if (msg.isNotEmpty && msg.toLowerCase() != 'null') return msg;
        }
      } catch (_) {
        if (rawTxt.length <= 180) return rawTxt;
      }
    }
    return fallback;
  }

  Future<void> _concluirCadastro() async {
    if (_enviando) return;
    FocusScope.of(context).unfocus();

    final cepDigitos = _cepCtrl.text.replaceAll(RegExp(r'\D'), '');
    final cepFormatado = cepDigitos.length == 8
        ? '${cepDigitos.substring(0, 5)}-${cepDigitos.substring(5)}'
        : _cepCtrl.text.trim();
    final rua = _ruaCtrl.text.trim();
    final numero = _numeroCtrl.text.trim();
    final complemento = _complementoCtrl.text.trim();
    final bairro = _bairroCtrl.text.trim();
    final cidade = _cidadeCtrl.text.trim();
    final estadoUf = _estadoCtrl.text.trim().toUpperCase();
    final emailNormalizado = widget.email.trim().toLowerCase();

    if (cepDigitos.length != 8) {
      _avisar('Informe um CEP válido com 8 números.');
      return;
    }
    if (rua.isEmpty) {
      _avisar('Informe a rua do endereço de entrega.');
      return;
    }
    if (numero.isEmpty) {
      _avisar('Informe o número do endereço.');
      return;
    }
    if (bairro.isEmpty) {
      _avisar('Informe o bairro do endereço.');
      return;
    }
    if (cidade.isEmpty || estadoUf.length != 2) {
      _avisar('Informe a cidade e a sigla do estado (UF).');
      return;
    }

    HapticFeedback.lightImpact();
    safeSetState(() => _enviando = true);

    try {
      // Não cria o usuário nem salva dados localmente antes da validação do código.
      // Dispara apenas o envio do código de verificação por e-mail no Xano.
      final envioResp = await EnviarCodigoCall.call(
        email: emailNormalizado,
      );

      if (!mounted) return;
      if (_ehErroXano(envioResp)) {
        _avisar(
          _extrairMensagemErroXano(
            envioResp,
            'Não foi possível enviar o código de verificação. Verifique o e-mail e tente novamente.',
          ),
        );
        return;
      }

      final dadosPendentes = DadosCadastroPendente(
        nome: widget.nome.trim(),
        email: emailNormalizado,
        cpf: widget.cpf,
        celular: widget.celular.trim(),
        senha: widget.senha,
        cep: cepFormatado,
        rua: rua,
        numero: numero,
        complemento: complemento,
        bairro: bairro,
        cidade: cidade,
        estado: estadoUf,
      );

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VerificaoPageWidget(
            email: emailNormalizado,
            dadosCadastroPendente: dadosPendentes,
          ),
        ),
      );
    } finally {
      if (mounted) safeSetState(() => _enviando = false);
    }
  }

  InputDecoration _decoracaoCampo({
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(
        color: const Color(0xFF9CA3AF),
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
      ),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 16, right: 12),
        child: Icon(
          prefixIcon,
          color: _textoSuave,
          size: 20,
        ),
      ),
      prefixIconConstraints: const BoxConstraints(
        minWidth: 48,
        minHeight: 54,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: _campoFundo,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.transparent, width: 1.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _verde, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _erro, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _erro, width: 1.6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Barra superior limpa com botão de voltar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  child: Row(
                    children: [
                      Material(
                        color: _campoFundo,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.of(context).pop();
                          },
                          child: const SizedBox(
                            width: 42,
                            height: 42,
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: _texto,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _verde.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: _borda,
                          ),
                        ),
                        child: Text(
                          'Etapa 2 de 2',
                          style: GoogleFonts.inter(
                            color: _verde,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: _verde.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.location_on_outlined,
                                color: _verde,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Endereço de entrega',
                                    style: GoogleFonts.inter(
                                      color: _texto,
                                      fontSize: 23,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.4,
                                      height: 1.15,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Informe onde entregamos seus pedidos.',
                                    style: GoogleFonts.inter(
                                      color: _textoSuave,
                                      fontSize: 13.2,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),

                        SizedBox(
                          height: 54,
                          child: TextFormField(
                            controller: _cepCtrl,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9\-]'),
                              ),
                              LengthLimitingTextInputFormatter(9),
                            ],
                            onChanged: (v) {
                              final dig = v.replaceAll(RegExp(r'\D'), '');
                              if (dig.length == 8) {
                                _consultarCepCadastro(dig);
                              }
                            },
                            style: GoogleFonts.inter(
                              color: _texto,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                            ),
                            cursorColor: _verde,
                            decoration: _decoracaoCampo(
                              hint: 'CEP (00000-000)',
                              prefixIcon: Icons.markunread_mailbox_outlined,
                              suffixIcon: _buscandoCep
                                  ? const Padding(
                                      padding: EdgeInsets.all(15),
                                      child: SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: _verde,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        SizedBox(
                          height: 54,
                          child: TextFormField(
                            controller: _ruaCtrl,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            style: GoogleFonts.inter(
                              color: _texto,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                            ),
                            cursorColor: _verde,
                            decoration: _decoracaoCampo(
                              hint: 'Rua / Avenida',
                              prefixIcon: Icons.signpost_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: SizedBox(
                                height: 54,
                                child: TextFormField(
                                  controller: _numeroCtrl,
                                  keyboardType: TextInputType.text,
                                  textInputAction: TextInputAction.next,
                                  style: GoogleFonts.inter(
                                    color: _texto,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  cursorColor: _verde,
                                  decoration: _decoracaoCampo(
                                    hint: 'Número',
                                    prefixIcon: Icons.tag_rounded,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 6,
                              child: SizedBox(
                                height: 54,
                                child: TextFormField(
                                  controller: _complementoCtrl,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  textInputAction: TextInputAction.next,
                                  style: GoogleFonts.inter(
                                    color: _texto,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  cursorColor: _verde,
                                  decoration: _decoracaoCampo(
                                    hint: 'Complemento (opcional)',
                                    prefixIcon: Icons.apartment_outlined,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        SizedBox(
                          height: 54,
                          child: TextFormField(
                            controller: _bairroCtrl,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            style: GoogleFonts.inter(
                              color: _texto,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                            ),
                            cursorColor: _verde,
                            decoration: _decoracaoCampo(
                              hint: 'Bairro',
                              prefixIcon: Icons.map_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              flex: 7,
                              child: SizedBox(
                                height: 54,
                                child: TextFormField(
                                  controller: _cidadeCtrl,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  style: GoogleFonts.inter(
                                    color: _texto,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  cursorColor: _verde,
                                  decoration: _decoracaoCampo(
                                    hint: 'Cidade',
                                    prefixIcon: Icons.location_city_outlined,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 3,
                              child: SizedBox(
                                height: 54,
                                child: TextFormField(
                                  controller: _estadoCtrl,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _concluirCadastro(),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'[a-zA-Z]'),
                                    ),
                                    LengthLimitingTextInputFormatter(2),
                                  ],
                                  style: GoogleFonts.inter(
                                    color: _texto,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  cursorColor: _verde,
                                  decoration: InputDecoration(
                                    hintText: 'UF',
                                    hintStyle: GoogleFonts.inter(
                                      color: const Color(0xFF9CA3AF),
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w400,
                                    ),
                                    filled: true,
                                    fillColor: _campoFundo,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 16,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: const BorderSide(
                                        color: Colors.transparent,
                                        width: 1.0,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: const BorderSide(
                                        color: _verde,
                                        width: 1.6,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),

                        // Botão principal "Cadastrar"
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [_verde, _verdeBotaoFim],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: _verde.withValues(alpha: 0.24),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(28),
                              onTap: _enviando ? null : _concluirCadastro,
                              child: SizedBox(
                                width: double.infinity,
                                height: 54,
                                child: Center(
                                  child: _enviando
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.4,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          'Cadastrar',
                                          style: GoogleFonts.inter(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: -0.1,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
