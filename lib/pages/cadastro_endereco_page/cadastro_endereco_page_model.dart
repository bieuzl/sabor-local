import '/backend/api_requests/api_calls.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'cadastro_endereco_page_widget.dart' show CadastroEnderecoPageWidget;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class CadastroEnderecoPageModel
    extends FlutterFlowModel<CadastroEnderecoPageWidget> {
  ///  Local state fields for this page.

  bool _cepInvalido = false;
  set cepInvalido(bool value) {
    _cepInvalido = value;
    debugLogWidgetClass(this);
  }

  bool get cepInvalido => _cepInvalido;

  bool? _mostrarForm = true;
  set mostrarForm(bool? value) {
    _mostrarForm = value;
    debugLogWidgetClass(this);
  }

  bool? get mostrarForm => _mostrarForm;

  bool? _temEnderecos = false;
  set temEnderecos(bool? value) {
    _temEnderecos = value;
    debugLogWidgetClass(this);
  }

  bool? get temEnderecos => _temEnderecos;

  ///  State fields for stateful widgets in this page.

  // Stores action output result for [Custom Action - temEnderecosSalvos] action in CadastroEnderecoPage widget.
  bool? _possuiEnderecos;
  set possuiEnderecos(bool? value) {
    _possuiEnderecos = value;
    debugLogWidgetClass(this);
  }

  bool? get possuiEnderecos => _possuiEnderecos;

  // Stores action output result for [Custom Action - podeVoltar] action in IconButton widget.
  bool? _consegueVoltar;
  set consegueVoltar(bool? value) {
    _consegueVoltar = value;
    debugLogWidgetClass(this);
  }

  bool? get consegueVoltar => _consegueVoltar;

  // State field(s) for CEPField widget.
  FocusNode? cEPFieldFocusNode;
  TextEditingController? cEPFieldTextController;
  String? Function(BuildContext, String?)? cEPFieldTextControllerValidator;
  // Stores action output result for [Backend Call - API (ConsultarCEP)] action in CEPField widget.
  ApiCallResponse? _apiResultbs4;
  set apiResultbs4(ApiCallResponse? value) {
    _apiResultbs4 = value;
    debugLogWidgetClass(this);
  }

  ApiCallResponse? get apiResultbs4 => _apiResultbs4;

  // State field(s) for LogradouroField widget.
  FocusNode? logradouroFieldFocusNode;
  TextEditingController? logradouroFieldTextController;
  String? Function(BuildContext, String?)?
      logradouroFieldTextControllerValidator;
  // State field(s) for BairroField widget.
  FocusNode? bairroFieldFocusNode;
  TextEditingController? bairroFieldTextController;
  String? Function(BuildContext, String?)? bairroFieldTextControllerValidator;
  // State field(s) for NumeroField widget.
  FocusNode? numeroFieldFocusNode;
  TextEditingController? numeroFieldTextController;
  String? Function(BuildContext, String?)? numeroFieldTextControllerValidator;
  // State field(s) for ComplementoField widget.
  FocusNode? complementoFieldFocusNode;
  TextEditingController? complementoFieldTextController;
  String? Function(BuildContext, String?)?
      complementoFieldTextControllerValidator;
  // State field(s) for ReferenciaField widget.
  FocusNode? referenciaFieldFocusNode;
  TextEditingController? referenciaFieldTextController;
  String? Function(BuildContext, String?)?
      referenciaFieldTextControllerValidator;

  final Map<String, DebugDataField> debugGeneratorVariables = {};
  final Map<String, DebugDataField> debugBackendQueries = {};
  final Map<String, FlutterFlowModel> widgetBuilderComponents = {};
  @override
  void initState(BuildContext context) {
    debugLogWidgetClass(this);
  }

  @override
  void dispose() {
    cEPFieldFocusNode?.dispose();
    cEPFieldTextController?.dispose();

    logradouroFieldFocusNode?.dispose();
    logradouroFieldTextController?.dispose();

    bairroFieldFocusNode?.dispose();
    bairroFieldTextController?.dispose();

    numeroFieldFocusNode?.dispose();
    numeroFieldTextController?.dispose();

    complementoFieldFocusNode?.dispose();
    complementoFieldTextController?.dispose();

    referenciaFieldFocusNode?.dispose();
    referenciaFieldTextController?.dispose();
  }

  @override
  WidgetClassDebugData toWidgetClassDebugData() => WidgetClassDebugData(
        localStates: {
          'cepInvalido': debugSerializeParam(
            cepInvalido,
            ParamType.bool,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroEnderecoPage',
            searchReference:
                'reference=QiUKFAoLY2VwSW52YWxpZG8SBTlvbG1tKgcSBWZhbHNlcgQIBSABUAFaC2NlcEludmFsaWRvYhRDYWRhc3Ryb0VuZGVyZWNvUGFnZQ==',
            name: 'bool',
            nullable: false,
          ),
          'mostrarForm': debugSerializeParam(
            mostrarForm,
            ParamType.bool,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroEnderecoPage',
            searchReference:
                'reference=Qh0KFwoLbW9zdHJhckZvcm0SCDZnYXJ6aWdkcgIIBVABWgttb3N0cmFyRm9ybWIUQ2FkYXN0cm9FbmRlcmVjb1BhZ2U=',
            name: 'bool',
            nullable: true,
          ),
          'temEnderecos': debugSerializeParam(
            temEnderecos,
            ParamType.bool,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroEnderecoPage',
            searchReference:
                'reference=Qh4KGAoMdGVtRW5kZXJlY29zEgg2NG45MWRwcHICCAVQAVoMdGVtRW5kZXJlY29zYhRDYWRhc3Ryb0VuZGVyZWNvUGFnZQ==',
            name: 'bool',
            nullable: true,
          )
        }.entries,
        widgetStates: {
          'cEPFieldText': debugSerializeParam(
            cEPFieldTextController?.text,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroEnderecoPage',
            name: 'String',
            nullable: true,
          ),
          'logradouroFieldText': debugSerializeParam(
            logradouroFieldTextController?.text,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroEnderecoPage',
            name: 'String',
            nullable: true,
          ),
          'bairroFieldText': debugSerializeParam(
            bairroFieldTextController?.text,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroEnderecoPage',
            name: 'String',
            nullable: true,
          ),
          'numeroFieldText': debugSerializeParam(
            numeroFieldTextController?.text,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroEnderecoPage',
            name: 'String',
            nullable: true,
          ),
          'complementoFieldText': debugSerializeParam(
            complementoFieldTextController?.text,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroEnderecoPage',
            name: 'String',
            nullable: true,
          ),
          'referenciaFieldText': debugSerializeParam(
            referenciaFieldTextController?.text,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroEnderecoPage',
            name: 'String',
            nullable: true,
          )
        }.entries,
        actionOutputs: {
          'possuiEnderecos': debugSerializeParam(
            possuiEnderecos,
            ParamType.bool,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroEnderecoPage',
            name: 'bool',
            nullable: true,
          ),
          'consegueVoltar': debugSerializeParam(
            consegueVoltar,
            ParamType.bool,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroEnderecoPage',
            name: 'bool',
            nullable: true,
          ),
          'apiResultbs4': debugSerializeParam(
            apiResultbs4,
            ParamType.ApiResponse,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=CadastroEnderecoPage',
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
            'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH/tab=uiBuilder&page=CadastroEnderecoPage',
        searchReference:
            'reference=OhRDYWRhc3Ryb0VuZGVyZWNvUGFnZVABWhRDYWRhc3Ryb0VuZGVyZWNvUGFnZQ==',
        widgetClassName: 'CadastroEnderecoPage',
      );
}
