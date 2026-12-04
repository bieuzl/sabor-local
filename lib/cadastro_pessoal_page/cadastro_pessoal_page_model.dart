import '/backend/api_requests/api_calls.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'cadastro_pessoal_page_widget.dart' show CadastroPessoalPageWidget;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class CadastroPessoalPageModel
    extends FlutterFlowModel<CadastroPessoalPageWidget> {
  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Custom Action - podeVoltar] action in IconButton widget.
  bool? _consegueVoltar;
  set consegueVoltar(bool? value) {
    _consegueVoltar = value;
    debugLogWidgetClass(this);
  }

  bool? get consegueVoltar => _consegueVoltar;

  // State field(s) for NomeCompletoFiel widget.
  FocusNode? nomeCompletoFielFocusNode;
  TextEditingController? nomeCompletoFielTextController;
  String? Function(BuildContext, String?)?
      nomeCompletoFielTextControllerValidator;
  // State field(s) for EmailField widget.
  FocusNode? emailFieldFocusNode;
  TextEditingController? emailFieldTextController;
  String? Function(BuildContext, String?)? emailFieldTextControllerValidator;
  // State field(s) for CPFfield widget.
  FocusNode? cPFfieldFocusNode;
  TextEditingController? cPFfieldTextController;
  String? Function(BuildContext, String?)? cPFfieldTextControllerValidator;
  // State field(s) for CelularField widget.
  FocusNode? celularFieldFocusNode;
  TextEditingController? celularFieldTextController;
  String? Function(BuildContext, String?)? celularFieldTextControllerValidator;
  // State field(s) for SenhaField widget.
  late FocusNode senhaFieldPasswordVisibilityFocusNode;
  FocusNode? senhaFieldFocusNode;
  TextEditingController? senhaFieldTextController;
  late bool senhaFieldVisibility;
  String? Function(BuildContext, String?)? senhaFieldTextControllerValidator;
  // Stores action output result for [Backend Call - API (validarcpf)] action in Button widget.
  ApiCallResponse? _respostacpf;
  set respostacpf(ApiCallResponse? value) {
    _respostacpf = value;
    debugLogWidgetClass(this);
  }

  ApiCallResponse? get respostacpf => _respostacpf;

  // Stores action output result for [Backend Call - API (CadastrarUsuario)] action in Button widget.
  ApiCallResponse? _cadastroUsuarioResponse;
  set cadastroUsuarioResponse(ApiCallResponse? value) {
    _cadastroUsuarioResponse = value;
    debugLogWidgetClass(this);
  }

  ApiCallResponse? get cadastroUsuarioResponse => _cadastroUsuarioResponse;

  // Stores action output result for [Backend Call - API (EnviarCodigo)] action in Button widget.
  ApiCallResponse? _apiResultapc;
  set apiResultapc(ApiCallResponse? value) {
    _apiResultapc = value;
    debugLogWidgetClass(this);
  }

  ApiCallResponse? get apiResultapc => _apiResultapc;

  final Map<String, DebugDataField> debugGeneratorVariables = {};
  final Map<String, DebugDataField> debugBackendQueries = {};
  final Map<String, FlutterFlowModel> widgetBuilderComponents = {};
  @override
  void initState(BuildContext context) {
    senhaFieldPasswordVisibilityFocusNode = FocusNode();
    senhaFieldVisibility = false;

    debugLogWidgetClass(this);
  }

  @override
  void dispose() {
    nomeCompletoFielFocusNode?.dispose();
    nomeCompletoFielTextController?.dispose();

    emailFieldFocusNode?.dispose();
    emailFieldTextController?.dispose();

    cPFfieldFocusNode?.dispose();
    cPFfieldTextController?.dispose();

    celularFieldFocusNode?.dispose();
    celularFieldTextController?.dispose();

    senhaFieldFocusNode?.dispose();
    senhaFieldTextController?.dispose();
    senhaFieldPasswordVisibilityFocusNode.dispose();
  }

  @override
  WidgetClassDebugData toWidgetClassDebugData() => WidgetClassDebugData(
        widgetStates: {
          'nomeCompletoFielText': debugSerializeParam(
            nomeCompletoFielTextController?.text,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroPessoalPage',
            name: 'String',
            nullable: true,
          ),
          'emailFieldText': debugSerializeParam(
            emailFieldTextController?.text,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroPessoalPage',
            name: 'String',
            nullable: true,
          ),
          'cPFfieldText': debugSerializeParam(
            cPFfieldTextController?.text,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroPessoalPage',
            name: 'String',
            nullable: true,
          ),
          'celularFieldText': debugSerializeParam(
            celularFieldTextController?.text,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroPessoalPage',
            name: 'String',
            nullable: true,
          ),
          'senhaFieldText': debugSerializeParam(
            senhaFieldTextController?.text,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroPessoalPage',
            name: 'String',
            nullable: true,
          )
        }.entries,
        actionOutputs: {
          'consegueVoltar': debugSerializeParam(
            consegueVoltar,
            ParamType.bool,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroPessoalPage',
            name: 'bool',
            nullable: true,
          ),
          'respostacpf': debugSerializeParam(
            respostacpf,
            ParamType.ApiResponse,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroPessoalPage',
            name: 'ApiCallResponse',
            nullable: true,
          ),
          'cadastroUsuarioResponse': debugSerializeParam(
            cadastroUsuarioResponse,
            ParamType.ApiResponse,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroPessoalPage',
            name: 'ApiCallResponse',
            nullable: true,
          ),
          'apiResultapc': debugSerializeParam(
            apiResultapc,
            ParamType.ApiResponse,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroPessoalPage',
            name: 'ApiCallResponse',
            nullable: true,
          )
        }.entries,
        generatorVariables: debugGeneratorVariables.entries,
        backendQueries: debugBackendQueries.entries,
        componentStates: {
          ...widgetBuilderComponents.map(
            (key, value) => MapEntry(
              key,
              value.toWidgetClassDebugData(),
            ),
          ),
        }.withoutNulls.entries,
        link:
            'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH/tab=uiBuilder&page=CadastroPessoalPage',
        searchReference:
            'reference=OhNDYWRhc3Ryb1Blc3NvYWxQYWdlUAFaE0NhZGFzdHJvUGVzc29hbFBhZ2U=',
        widgetClassName: 'CadastroPessoalPage',
      );
}
