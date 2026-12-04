import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/index.dart';
import 'descricao_widget.dart' show DescricaoWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class DescricaoModel extends FlutterFlowModel<DescricaoWidget> {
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
          'produto': debugSerializeParam(
            widget?.produto,
            ParamType.JSON,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=descricao',
            searchReference:
                'reference=Sh4KEQoHcHJvZHV0bxIGNXBjem5wcgQICSAAigECCAFQAVoHcHJvZHV0bw==',
            name: 'dynamic',
            nullable: true,
          )
        }.withoutNulls.entries,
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
            'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH/tab=uiBuilder&page=descricao',
        searchReference: 'reference=OglkZXNjcmljYW9QAVoJZGVzY3JpY2Fv',
        widgetClassName: 'descricao',
      );
}
