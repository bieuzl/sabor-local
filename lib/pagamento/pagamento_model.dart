import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import 'pagamento_widget.dart' show PagamentoWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class PagamentoModel extends FlutterFlowModel<PagamentoWidget> {
  ///  Local state fields for this page.

  String _formadepagamento = 'credito';
  set formadepagamento(String value) {
    _formadepagamento = value;
    debugLogWidgetClass(this);
  }

  String get formadepagamento => _formadepagamento;

  final Map<String, DebugDataField> debugGeneratorVariables = {};
  final Map<String, DebugDataField> debugBackendQueries = {};
  final Map<String, FlutterFlowModel> widgetBuilderComponents = {};
  @override
  void initState(BuildContext context) {
    debugLogWidgetClass(this);
  }

  @override
  void dispose() {}

  @override
  WidgetClassDebugData toWidgetClassDebugData() => WidgetClassDebugData(
        widgetParameters: {
          'apenasCadastro': debugSerializeParam(
            widget?.apenasCadastro,
            ParamType.bool,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=Pagamento',
            searchReference:
                'reference=SicKGgoOYXBlbmFzQ2FkYXN0cm8SCHlkNW4waTVqcgIIBXoAigECCAFQAVoOYXBlbmFzQ2FkYXN0cm8=',
            name: 'bool',
            nullable: true,
          )
        }.withoutNulls.entries,
        localStates: {
          'formadepagamento': debugSerializeParam(
            formadepagamento,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=Pagamento',
            searchReference:
                'reference=QiUKGQoQZm9ybWFkZXBhZ2FtZW50bxIFazN4OWYqAhIAcgQIAyABUAFaEGZvcm1hZGVwYWdhbWVudG9iCVBhZ2FtZW50bw==',
            name: 'String',
            nullable: false,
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
            'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH/tab=uiBuilder&page=Pagamento',
        searchReference: 'reference=OglQYWdhbWVudG9QAVoJUGFnYW1lbnRv',
        widgetClassName: 'Pagamento',
      );
}
