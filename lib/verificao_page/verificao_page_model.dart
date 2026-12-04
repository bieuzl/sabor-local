import '/backend/api_requests/api_calls.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/index.dart';
import 'verificao_page_widget.dart' show VerificaoPageWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class VerificaoPageModel extends FlutterFlowModel<VerificaoPageWidget> {
  ///  Local state fields for this page.
  /// token codigo invalido
  bool _codigoInvalido = false;
  set codigoInvalido(bool value) {
    _codigoInvalido = value;
    debugLogWidgetClass(this);
  }

  bool get codigoInvalido => _codigoInvalido;

  ///  State fields for stateful widgets in this page.

  // State field(s) for TextField widget.
  FocusNode? textFieldFocusNode;
  TextEditingController? textController;
  String? Function(BuildContext, String?)? textControllerValidator;
  // Stores action output result for [Backend Call - API (VerificarCodigo)] action in Button widget.
  ApiCallResponse? _apiResultpsp;
  set apiResultpsp(ApiCallResponse? value) {
    _apiResultpsp = value;
    debugLogWidgetClass(this);
  }

  ApiCallResponse? get apiResultpsp => _apiResultpsp;

  final Map<String, DebugDataField> debugGeneratorVariables = {};
  final Map<String, DebugDataField> debugBackendQueries = {};
  final Map<String, FlutterFlowModel> widgetBuilderComponents = {};
  @override
  void initState(BuildContext context) {
    debugLogWidgetClass(this);
  }

  @override
  void dispose() {
    textFieldFocusNode?.dispose();
    textController?.dispose();
  }

  @override
  WidgetClassDebugData toWidgetClassDebugData() => WidgetClassDebugData(
        widgetParameters: {
          'email': debugSerializeParam(
            widget?.email,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=VerificaoPage',
            searchReference:
                'reference=ShcKDwoFZW1haWwSBnU0amd4bXIECAMgAVABWgVlbWFpbA==',
            name: 'String',
            nullable: true,
          )
        }.withoutNulls.entries,
        localStates: {
          'codigoInvalido': debugSerializeParam(
            codigoInvalido,
            ParamType.bool,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=VerificaoPage',
            searchReference:
                'reference=Qj8KFwoOY29kaWdvSW52YWxpZG8SBXVseHk2KgcSBWZhbHNlcgQIBSABehV0b2tlbiBjb2RpZ28gaW52YWxpZG9QAVoOY29kaWdvSW52YWxpZG9iDVZlcmlmaWNhb1BhZ2U=',
            name: 'bool',
            nullable: false,
          )
        }.entries,
        widgetStates: {
          'textFieldText': debugSerializeParam(
            textController?.text,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=VerificaoPage',
            name: 'String',
            nullable: true,
          )
        }.entries,
        actionOutputs: {
          'apiResultpsp': debugSerializeParam(
            apiResultpsp,
            ParamType.ApiResponse,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=VerificaoPage',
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
            'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH/tab=uiBuilder&page=VerificaoPage',
        searchReference:
            'reference=Og1WZXJpZmljYW9QYWdlUAFaDVZlcmlmaWNhb1BhZ2U=',
        widgetClassName: 'VerificaoPage',
      );
}
