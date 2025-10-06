import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/foundation.dart' show kIsWeb;


void main() async {

  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    await MobileAds.instance.initialize();
  }
  runApp(const SmartCalculatorApp());
}

class SmartCalculatorApp extends StatelessWidget {
  const SmartCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Minimal Calculator',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigoAccent,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF6F6F9),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigoAccent,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _expression = '';
  String _result = '';
  List<String> _history = [];
  bool _scientific = false;
  bool _adsRemoved = false;

  BannerAd? _bannerAd;

  @override
  void initState() {
    super.initState();
    _loadAds();
  }

  void _loadAds() {
    if (kIsWeb) return;
    final banner = BannerAd(
      adUnitId: 'ca-app-pub-3940256099942544/6300978111',
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) => setState(() => _bannerAd = ad as BannerAd),
        onAdFailedToLoad: (ad, _) => ad.dispose(),
      ),
    );
    banner.load();
  }

  void _append(String value) => setState(() => _expression += value);

  void _clear() => setState(() {
    _expression = '';
    _result = '';
  });

  void _calculate() {
    try {
      Parser p = Parser();
      Expression exp = p.parse(
          _expression.replaceAll('×', '*').replaceAll('÷', '/').replaceAll('√', 'sqrt'));
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      setState(() {
        _result = eval.toString();
        _history.insert(0, '$_expression = $_result');
      });
    } catch (_) {
      setState(() => _result = 'Error');
    }
  }

  Widget _calcButton(String text,
      {Color? color, Color? textColor, double height = 65, double font = 22}) {
    final theme = Theme.of(context).colorScheme;
    bool isOp = ['÷', '×', '-', '+', '=', '%'].contains(text);
    return Expanded(
      child: InkWell(
        onTap: () {
          if (text == 'C') _clear();
          else if (text == '=') _calculate();
          else _append(text);
        },
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: height,
          margin: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: isOp
                  ? [theme.primary, theme.primaryContainer]
                  : [theme.surface, theme.surfaceVariant],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                offset: const Offset(2, 2),
                blurRadius: 5,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              color: textColor ??
                  (isOp ? Colors.white : theme.onSurface),
              fontSize: font,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(List<String> values) => Row(
    children: values.map((v) => _calcButton(v)).toList(),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Smart Minimal Calculator"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_scientific ? Icons.science_outlined : Icons.calculate_outlined),
            tooltip: 'Toggle scientific mode',
            onPressed: () => setState(() => _scientific = !_scientific),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          children: [
            Text("History",
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: theme.primary)),
            const Divider(),
            if (_history.isEmpty)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: Text("No history yet")),
              )
            else
              ..._history.map((e) => ListTile(title: Text(e))).toList(),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 12),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.all(16),
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                decoration: BoxDecoration(
                  color: theme.surfaceVariant.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12.withOpacity(0.2),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(_expression,
                        style: TextStyle(
                            fontSize: 28,
                            color: theme.onSurface,
                            fontWeight: FontWeight.w400)),
                    const SizedBox(height: 8),
                    Text(_result,
                        style: TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                            color: theme.primary)),
                  ],
                ),
              ),
              _row(['7', '8', '9', '÷']),
              _row(['4', '5', '6', '×']),
              _row(['1', '2', '3', '-']),
              _row(['0', '.', 'C', '+']),
              _row(['(', ')', '=', '%']),
              if (_scientific) ...[
                _row(['sin', 'cos', 'tan', '√']),
                _row(['log', 'ln', '^', 'π']),
              ],
              if (!_adsRemoved && _bannerAd != null)
                Container(
                  alignment: Alignment.center,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  width: _bannerAd!.size.width.toDouble(),
                  height: _bannerAd!.size.height.toDouble(),
                  child: AdWidget(ad: _bannerAd!),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text("🎙️ Voice input coming soon!"),
              duration: Duration(seconds: 2)));
        },
        label: const Text("Voice"),
        icon: const Icon(Icons.mic_none_outlined),
      ),
    );
  }
}