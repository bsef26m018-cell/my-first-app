import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Color(0xFFF4F7FB),
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  runApp(const SplotMateApp());
}

class SplotMateApp extends StatelessWidget {
  const SplotMateApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'SplotMate',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0F9D82),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        home: const SplotMateHome(),
      );
}

class SplotMateHome extends StatefulWidget {
  const SplotMateHome({super.key});

  @override
  State<SplotMateHome> createState() => _SplotMateHomeState();
}

class _SplotMateHomeState extends State<SplotMateHome> {
  late final WebViewController _web;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFF4F7FB))
      ..addJavaScriptChannel(
        'SplotApp',
        onMessageReceived: (message) async {
          await Clipboard.setData(ClipboardData(text: message.message));
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Backup copied. Save it somewhere safe.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _loading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          onWebResourceError: (error) {
            if ((error.isForMainFrame ?? false) && mounted) {
              setState(() {
                _failed = true;
                _loading = false;
              });
            }
          },
          onNavigationRequest: (request) => request.url.startsWith('file:')
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
        ),
      )
      ..loadFlutterAsset('assets/index.html');
  }

  Future<void> _handleBack() async {
    if (await _web.canGoBack()) {
      await _web.goBack();
    } else {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _handleBack();
        },
        child: Scaffold(
          backgroundColor: const Color(0xFFF4F7FB),
          body: SafeArea(
            child: _failed
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.wifi_off_rounded, size: 42),
                          const SizedBox(height: 12),
                          const Text(
                            'SplotMate could not open.',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Please try loading the app again.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            onPressed: () {
                              setState(() {
                                _failed = false;
                                _loading = true;
                              });
                              _web.loadFlutterAsset('assets/index.html');
                            },
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
                  )
                : Stack(
                    children: [
                      WebViewWidget(controller: _web),
                      if (_loading)
                        const ColoredBox(
                          color: Color(0xFFF4F7FB),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF0F9D82),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      );
}
