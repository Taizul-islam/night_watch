
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nightwatch/utils/extensions.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../widget/common_button.dart';


class TermsPage extends StatefulWidget {
  final String url;
  const TermsPage({super.key,required this.url});

  @override
  State<TermsPage> createState() => _TermsPageState();
}

class _TermsPageState extends State<TermsPage> {

  late final WebViewController _controller;
  bool loading=true;
  @override
  void initState() {
    super.initState();



    final WebViewController controller =
    WebViewController.fromPlatformCreationParams(PlatformWebViewControllerCreationParams());
    // #enddocregion platform_features

    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            debugPrint('WebView is loading (progress : $progress%)');
          },
          onPageStarted: (String url) {
            debugPrint('Page started loading: $url');
          },
          onPageFinished: (String url) {
            setState(() {
              loading=false;
            });
            debugPrint('Page finished loading: $url');
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('''
Page resource error:
  code: ${error.errorCode}
  description: ${error.description}
  errorType: ${error.errorType}
  isForMainFrame: ${error.isForMainFrame}
          ''');
          },
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.startsWith('https://www.youtube.com/')) {
              debugPrint('blocking navigation to ${request.url}');
              return NavigationDecision.prevent;
            }
            debugPrint('allowing navigation to ${request.url}');
            return NavigationDecision.navigate;
          },
          onHttpError: (HttpResponseError error) {
            debugPrint('Error occurred on page: ${error.response?.statusCode}');
          },
          onUrlChange: (UrlChange change) {
            debugPrint('url change to ${change.url}');
          },
          onHttpAuthRequest: (HttpAuthRequest request) {

          },
        ),
      )
      ..addJavaScriptChannel(
        'Toaster',
        onMessageReceived: (JavaScriptMessage message) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message.message)),
          );
        },
      )
      ..loadRequest(Uri.parse(widget.url));

    // setBackgroundColor is not currently supported on macOS.


    _controller = controller;
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: SystemUiOverlayStyle(
          statusBarIconBrightness:
          Platform.isAndroid ? Brightness.light : Brightness.dark,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
          statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          foregroundColor: Colors.white,
          elevation: 1,
          surfaceTintColor: Colors.white,
          shadowColor: Colors.grey.withOpacity(0.5),
          title: "Terms & Conditions".apply(
              fontWeight: FontWeight.w600, color: Colors.black, fontSize: 18),
          centerTitle: true,
          automaticallyImplyLeading: true,
          leading: IconButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: SvgPicture.asset("assets/icons/arrow_back.svg",color: Colors.black,),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              loading?LinearProgressIndicator():SizedBox(),
              Expanded(
                  child: WebViewWidget(controller: _controller),)



            ],
          ),
        ),
      ),
    );
  }


}
