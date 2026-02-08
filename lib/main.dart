import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My-Calculator',
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: Colors.white,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[300],
            foregroundColor: Colors.black,
          ),
        ),
      ),
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[800],
            foregroundColor: Colors.white,
          ),
        ),
      ),
      themeMode: _themeMode,
      home: CalculatorPage(onToggleTheme: toggleTheme),
    );
  }
}

class Calculation {
  final String expression;
  final String result;
  Calculation(this.expression, this.result);
}

class CalculatorPage extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const CalculatorPage({super.key, required this.onToggleTheme});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String display = "0";
  String expression = "";
  double num1 = 0;
  String operator = "";
  bool isScientificMode = false;
  String pendingFunction = "";
  List<Calculation> history = [];

  void _vibrate() {
    HapticFeedback.lightImpact();
  }

  void addToHistory(String expr, String res) {
    setState(() {
      history.insert(0, Calculation(expr, res));
      if (history.length > 20) history.removeLast();
    });
  }

  void clearHistory() {
    setState(() => history.clear());
  }

  void onButtonPress(String value) {
    _vibrate();
    setState(() {
      // Your existing logic remains unchanged
      if (value == "AC") {
        display = "0";
        expression = "";
        num1 = 0;
        operator = "";
        pendingFunction = "";
      } else if (value == "DEL") {
        if (display.length > 1) {
          display = display.substring(0, display.length - 1);
        } else {
          display = "0";
        }
        if (pendingFunction.isNotEmpty) {
          expression = pendingFunction == "√"
              ? "√($display)"
              : "$pendingFunction($display)";
        }
      } else if (value == "sin" ||
          value == "cos" ||
          value == "tan" ||
          value == "√") {
        pendingFunction = value;
        expression = pendingFunction == "√" ? "√(" : "$pendingFunction(";
        display = "0";
      } else if (value == "x²") {
        double num = double.tryParse(display) ?? 0;
        double result = num * num;
        String resultStr = result.toStringAsFixed(
          result.truncateToDouble() == result ? 0 : 2,
        );
        display = resultStr;
        expression = "$num²";
        addToHistory("$num²", resultStr);
      } else if (value == "π") {
        display = math.pi.toStringAsFixed(8);
        expression = "π";
      } else if (value == "+" || value == "-" || value == "×" || value == "÷") {
        num1 = double.tryParse(display) ?? 0;
        operator = value;
        expression += pendingFunction.isEmpty ? display : "";
        expression += " $value ";
        display = "0";
        pendingFunction = "";
      } else if (value == "=") {
        double num2 = double.tryParse(display) ?? 0;
        double result = 0;
        String fullExpr = expression + display;
        if (pendingFunction.isNotEmpty) {
          switch (pendingFunction) {
            case "sin":
              result = math.sin(num2 * math.pi / 180);
              fullExpr = "sin($num2)";
              break;
            case "cos":
              result = math.cos(num2 * math.pi / 180);
              fullExpr = "cos($num2)";
              break;
            case "tan":
              result = math.tan(num2 * math.pi / 180);
              fullExpr = "tan($num2)";
              break;
            case "√":
              if (num2 < 0) {
                display = "Error";
                return;
              }
              result = math.sqrt(num2);
              fullExpr = "√($num2)";
              break;
          }
          pendingFunction = "";
        } else if (operator.isNotEmpty) {
          switch (operator) {
            case "+":
              result = num1 + num2;
              break;
            case "-":
              result = num1 - num2;
              break;
            case "×":
              result = num1 * num2;
              break;
            case "÷":
              if (num2 == 0) {
                display = "Error";
                return;
              }
              result = num1 / num2;
              break;
          }
          fullExpr = "$num1 $operator $num2";
        } else {
          result = num2;
        }
        String resultStr = result
            .toStringAsFixed(result.truncateToDouble() == result ? 0 : 6)
            .replaceAll(RegExp(r'0+$'), '')
            .replaceAll(RegExp(r'\.$'), '');
        display = resultStr;
        expression = "$fullExpr =";
        addToHistory("$fullExpr =", resultStr);
        operator = "";
      } else {
        if (display == "0" || display == "Error") {
          display = value;
        } else {
          display += value;
        }
        if (pendingFunction.isNotEmpty) {
          expression = pendingFunction == "√"
              ? "√($display)"
              : "$pendingFunction($display)";
        }
      }
    });
  }

  Widget calcButton(
    String text, {
    Color? color,
    double fontSize = 28,
    int flex = 1,
  }) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4), // Reduced from 6 → tighter spacing
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor:
                color ??
                Theme.of(
                  context,
                ).elevatedButtonTheme.style?.backgroundColor?.resolve({}),
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: () => onButtonPress(text),
          child: Center(
            child: text == "x²"
                ? Text(
                    "x²",
                    style: TextStyle(
                      fontSize: fontSize - 4,
                      fontFeatures: [FontFeature.superscripts()],
                    ),
                  )
                : Text(
                    text,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 700; // For smaller phones

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar - smaller on mobile
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: isSmallScreen ? 4 : 8,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () =>
                        setState(() => isScientificMode = !isScientificMode),
                    child: Text(
                      "Scientific ${isScientificMode ? 'ON' : 'OFF'}",
                      style: TextStyle(
                        fontSize: isSmallScreen ? 14 : 16,
                        fontWeight: FontWeight.bold,
                        color: isScientificMode
                            ? Colors.purple
                            : Colors.grey[600],
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      if (history.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 24),
                          tooltip: "Clear History",
                          onPressed: clearHistory,
                        ),
                      IconButton(
                        icon: Icon(
                          Theme.of(context).brightness == Brightness.dark
                              ? Icons.wb_sunny
                              : Icons.nightlight_round,
                          size: 24,
                        ),
                        onPressed: widget.onToggleTheme,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // History - more compact
            if (history.isNotEmpty)
              SizedBox(
                height: isSmallScreen ? 100 : 140,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final calc = history[index];
                    return ListTile(
                      dense: true,
                      visualDensity: VisualDensity.compact,
                      title: Text(
                        calc.expression,
                        style: const TextStyle(fontSize: 16),
                      ),
                      trailing: Text(
                        calc.result,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          display = calc.result;
                          expression = calc.expression;
                        });
                      },
                    );
                  },
                ),
              ),

            // Expression display
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  expression,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 22 : 28,
                    color: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.color?.withValues(alpha: .6),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),

            // Main display
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      display,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 60 : 72,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Button grid - more compact
            Expanded(
              flex: 10,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: isSmallScreen ? 4 : 8,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isScientificMode)
                      SizedBox(
                        width: isSmallScreen ? 70 : 90,
                        child: Column(
                          children: [
                            Expanded(
                              child: calcButton(
                                "sin",
                                color: Colors.purple[400],
                                fontSize: 22,
                              ),
                            ),
                            Expanded(
                              child: calcButton(
                                "cos",
                                color: Colors.purple[400],
                                fontSize: 22,
                              ),
                            ),
                            Expanded(
                              child: calcButton(
                                "tan",
                                color: Colors.purple[400],
                                fontSize: 22,
                              ),
                            ),
                            Expanded(
                              child: calcButton(
                                "π",
                                color: Colors.purple[400],
                                fontSize: 22,
                              ),
                            ),
                            Expanded(
                              child: calcButton(
                                "√",
                                color: Colors.indigo[400],
                                fontSize: 22,
                              ),
                            ),
                            Expanded(
                              child: calcButton(
                                "x²",
                                color: Colors.indigo[400],
                                fontSize: 22,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Expanded(
                                  child: calcButton(
                                    "AC",
                                    color: Colors.red,
                                    fontSize: 26,
                                  ),
                                ),
                                Expanded(
                                  child: calcButton(
                                    "DEL",
                                    color: Colors.orange,
                                    fontSize: 26,
                                  ),
                                ),
                                Expanded(
                                  child: calcButton(
                                    "÷",
                                    color: Colors.blue,
                                    fontSize: 26,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                Expanded(child: calcButton("7", fontSize: 28)),
                                Expanded(child: calcButton("8", fontSize: 28)),
                                Expanded(child: calcButton("9", fontSize: 28)),
                                Expanded(
                                  child: calcButton(
                                    "×",
                                    color: Colors.blue,
                                    fontSize: 28,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                Expanded(child: calcButton("4", fontSize: 28)),
                                Expanded(child: calcButton("5", fontSize: 28)),
                                Expanded(child: calcButton("6", fontSize: 28)),
                                Expanded(
                                  child: calcButton(
                                    "-",
                                    color: Colors.blue,
                                    fontSize: 28,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                Expanded(child: calcButton("1", fontSize: 28)),
                                Expanded(child: calcButton("2", fontSize: 28)),
                                Expanded(child: calcButton("3", fontSize: 28)),
                                Expanded(
                                  child: calcButton(
                                    "+",
                                    color: Colors.blue,
                                    fontSize: 28,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: calcButton("0", fontSize: 28),
                                ),
                                Expanded(child: calcButton(".", fontSize: 28)),
                                Expanded(
                                  child: calcButton(
                                    "=",
                                    color: Colors.green,
                                    fontSize: 28,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
