import '/backend/api_requests/api_calls.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'cardapio_widget.dart' show CardapioWidget;
import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class CardapioModel extends FlutterFlowModel<CardapioWidget> {
  ///  Local state fields for this page.

  String? _categoriaAtiva = '';
  set categoriaAtiva(String? value) {
    _categoriaAtiva = value;
    debugLogWidgetClass(this);
  }

  String? get categoriaAtiva => _categoriaAtiva;

  ///  State fields for stateful widgets in this page.

  // State field(s) for buscaCardapio widget.
  FocusNode? buscaCardapioFocusNode;
  TextEditingController? buscaCardapioTextController;
  String? Function(BuildContext, String?)? buscaCardapioTextControllerValidator;

  final Map<String, DebugDataField> debugGeneratorVariables = {};
  final Map<String, DebugDataField> debugBackendQueries = {};
  final Map<String, FlutterFlowModel> widgetBuilderComponents = {};
  @override
  void initState(BuildContext context) {
    debugLogWidgetClass(this);
  }

  @override
  void dispose() {
    buscaCardapioFocusNode?.dispose();
    buscaCardapioTextController?.dispose();
  }

  @override
  WidgetClassDebugData toWidgetClassDebugData() => WidgetClassDebugData(
        widgetParameters: {
          'categoriaInicial': debugSerializeParam(
            widget?.categoriaInicial,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=cardapio',
            searchReference:
                'reference=SikKHAoQY2F0ZWdvcmlhSW5pY2lhbBIIZ2dqa3NhbDNyAggDegCKAQIIAVABWhBjYXRlZ29yaWFJbmljaWFs',
            name: 'String',
            nullable: true,
          )
        }.withoutNulls.entries,
        localStates: {
          'categoriaAtiva': debugSerializeParam(
            categoriaAtiva,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=cardapio',
            searchReference:
                'reference=QiAKGgoOY2F0ZWdvcmlhQXRpdmESCGl3Zzl6dDdxcgIIA1ABWg5jYXRlZ29yaWFBdGl2YWIIY2FyZGFwaW8=',
            name: 'String',
            nullable: true,
          )
        }.entries,
        widgetStates: {
          'buscaCardapioText': debugSerializeParam(
            buscaCardapioTextController?.text,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=cardapio',
            name: 'String',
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
            'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH/tab=uiBuilder&page=cardapio',
        searchReference: 'reference=OghjYXJkYXBpb1ABWghjYXJkYXBpbw==',
        widgetClassName: 'cardapio',
      );
}
