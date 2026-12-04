import '/auth/custom_auth/auth_util.dart';
import '/backend/api_requests/api_calls.dart';
import '/flutter_flow/ff_builtin_enums.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_styled_border.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import 'dart:ui';
import '/custom_code/actions/index.dart' as actions;
import '/index.dart';
import 'login_page_widget.dart' show LoginPageWidget;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class LoginPageModel extends FlutterFlowModel<LoginPageWidget> {
  ///  Local state fields for this page.

  bool _isCadastro = false;
  set isCadastro(bool value) {
    _isCadastro = value;
    debugLogWidgetClass(this);
  }

  bool get isCadastro => _isCadastro;

  ///  State fields for stateful widgets in this page.

  // State field(s) for Email widget.
  FocusNode? emailFocusNode;
  TextEditingController? emailTextController;
  String? Function(BuildContext, String?)? emailTextControllerValidator;
  // State field(s) for Senha widget.
  late FocusNode senhaPasswordVisibilityFocusNode;
  FocusNode? senhaFocusNode;
  TextEditingController? senhaTextController;
  late bool senhaVisibility;
  String? Function(BuildContext, String?)? senhaTextControllerValidator;
  // Stores action output result for [Backend Call - API (AutenticarUsuario)] action in Button widget.
  ApiCallResponse? _respostaLogin;
  set respostaLogin(ApiCallResponse? value) {
    _respostaLogin = value;
    debugLogWidgetClass(this);
  }

  ApiCallResponse? get respostaLogin => _respostaLogin;

  final Map<String, DebugDataField> debugGeneratorVariables = {};
  final Map<String, DebugDataField> debugBackendQueries = {};
  final Map<String, FlutterFlowModel> widgetBuilderComponents = {};
  @override
  void initState(BuildContext context) {
    senhaPasswordVisibilityFocusNode = FocusNode();
    senhaVisibility = false;

    debugLogWidgetClass(this);
  }

  @override
  void dispose() {
    emailFocusNode?.dispose();
    emailTextController?.dispose();

    senhaFocusNode?.dispose();
    senhaTextController?.dispose();
    senhaPasswordVisibilityFocusNode.dispose();
  }

  @override
  WidgetClassDebugData toWidgetClassDebugData() => WidgetClassDebugData(
        localStates: {
          'isCadastro': debugSerializeParam(
            isCadastro,
            ParamType.bool,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=LoginPage',
            searchReference:
                'reference=QhsKEwoKaXNDYWRhc3RybxIFcXJ2cXNyBAgFIAFQAVoKaXNDYWRhc3Ryb2IJTG9naW5QYWdl',
            name: 'bool',
            nullable: false,
          )
        }.entries,
        widgetStates: {
          'emailText': debugSerializeParam(
            emailTextController?.text,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=LoginPage',
            name: 'String',
            nullable: true,
          ),
          'senhaText': debugSerializeParam(
            senhaTextController?.text,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=LoginPage',
            name: 'String',
            nullable: true,
          )
        }.entries,
        actionOutputs: {
          'respostaLogin': debugSerializeParam(
            respostaLogin,
            ParamType.ApiResponse,
            link:
                'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH?tab=uiBuilder&page=LoginPage',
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
            'https://app.flutterflow.io/project/99t4rktTIBbrPhXrregH/tab=uiBuilder&page=LoginPage',
        searchReference: 'reference=OglMb2dpblBhZ2VQAVoJTG9naW5QYWdl',
        widgetClassName: 'LoginPage',
      );
}
