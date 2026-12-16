import 'package:flutter/material.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculator',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final List<String> _tokens = [];
  String _currentNumber = '';
  String _liveResult = '';
  bool _isFinal = false;

  static const _operators = ['+', '-', '×', '÷'];

  String get _fullExpression {
    final buffer = StringBuffer();
    for (int i = 0; i < _tokens.length; i++) {
      final t = _tokens[i];
      if (_operators.contains(t)) {
        buffer.write(' $t ');
      } else {
        buffer.write(t);
      }
    }
    if (_currentNumber.isNotEmpty) {
      buffer.write(_currentNumber);
    }
    return buffer.toString();
  }

  void _onButtonPressed(String label) {
    setState(() {
      if (label == 'C') {
        _tokens.clear();
        _currentNumber = '';
        _liveResult = '';
        _isFinal = false;
        return;
      }

      if (label == '⌫') {
        if (_isFinal) {
          _isFinal = false;
        }
        if (_currentNumber.isNotEmpty) {
          _currentNumber = _currentNumber.substring(0, _currentNumber.length - 1);
        } else if (_tokens.isNotEmpty) {
          final last = _tokens.removeLast();
          if (!_operators.contains(last) && last != '(' && last != ')') {
            _currentNumber = last.length > 1 ? last.substring(0, last.length - 1) : '';
          }
        }
        _recalculateLive();
        return;
      }

      if (label == '=') {
        if (_fullExpression.isEmpty) return;
        _commitCurrentNumber();
        final evaluated = _evaluateTokens(_tokens);
        if (evaluated != null) {
          _liveResult = _formatNumber(evaluated);
          _isFinal = true;
        } else {
          _liveResult = 'Error';
          _isFinal = true;
        }
        return;
      }

      // If starting fresh after '='
      if (_isFinal) {
        if (_operators.contains(label) && _liveResult != 'Error' && _liveResult.isNotEmpty) {
          // Continue calculating with previous result
          final prev = _liveResult;
          _tokens
            ..clear()
            ..add(prev)
            ..add(label);
          _currentNumber = '';
          _isFinal = false;
          _recalculateLive();
          return;
        } else {
          _tokens.clear();
          _currentNumber = '';
          _liveResult = '';
          _isFinal = false;
        }
      }

      if (label == '()') {
        _handleParentheses();
        _recalculateLive();
        return;
      }

      if (label == '%') {
        if (_currentNumber.isNotEmpty) {
          final val = double.tryParse(_currentNumber);
          if (val != null) {
            _currentNumber = _formatNumber(val / 100);
          }
        } else if (_tokens.isNotEmpty && _tokens.last == ')') {
          _tokens.add('÷');
          _tokens.add('100');
        }
        _recalculateLive();
        return;
      }

      if (_operators.contains(label)) {
        if (_currentNumber.isNotEmpty) {
          _commitCurrentNumber();
          _tokens.add(label);
        } else if (_tokens.isNotEmpty) {
          if (_operators.contains(_tokens.last)) {
            // Replace trailing operator
            _tokens[_tokens.length - 1] = label;
          } else if (_tokens.last != '(') {
            _tokens.add(label);
          }
        } else if (label == '-') {
          // Allow leading negative number
          _currentNumber = '-';
        }
        _recalculateLive();
        return;
      }

      if (label == '.') {
        if (_tokens.isNotEmpty && _tokens.last == ')' && _currentNumber.isEmpty) {
          _tokens.add('×');
        }
        if (_currentNumber.isEmpty || _currentNumber == '-') {
          _currentNumber += '0.';
        } else if (!_currentNumber.contains('.')) {
          _currentNumber += '.';
        }
        _recalculateLive();
        return;
      }

      // Digits 0-9
      if (_tokens.isNotEmpty && _tokens.last == ')' && _currentNumber.isEmpty) {
        _tokens.add('×');
      }
      if (_currentNumber == '0') {
        _currentNumber = label;
      } else if (_currentNumber == '-0') {
        _currentNumber = '-$label';
      } else {
        _currentNumber += label;
      }
      _recalculateLive();
    });
  }

  void _handleParentheses() {
    int openCount = 0;
    int closeCount = 0;
    for (final t in _tokens) {
      if (t == '(') openCount++;
      if (t == ')') closeCount++;
    }

    if (_currentNumber.isNotEmpty && _currentNumber != '-') {
      _commitCurrentNumber();
      if (openCount > closeCount) {
        _tokens.add(')');
      } else {
        _tokens.add('×');
        _tokens.add('(');
      }
      return;
    }

    if (_tokens.isEmpty || _operators.contains(_tokens.last) || _tokens.last == '(') {
      _tokens.add('(');
    } else if (_tokens.last == ')') {
      if (openCount > closeCount) {
        _tokens.add(')');
      } else {
        _tokens.add('×');
        _tokens.add('(');
      }
    }
  }

  void _commitCurrentNumber() {
    if (_currentNumber.isNotEmpty && _currentNumber != '-') {
      if (_currentNumber.endsWith('.')) {
        _currentNumber = _currentNumber.substring(0, _currentNumber.length - 1);
      }
      _tokens.add(_currentNumber);
      _currentNumber = '';
    }
  }

  void _recalculateLive() {
    final previewTokens = List<String>.from(_tokens);
    if (_currentNumber.isNotEmpty && _currentNumber != '-') {
      var clean = _currentNumber;
      if (clean.endsWith('.')) clean = clean.substring(0, clean.length - 1);
      previewTokens.add(clean);
    }

    // Trim trailing operators or unmatched open parens for live preview
    while (previewTokens.isNotEmpty &&
        (_operators.contains(previewTokens.last) || previewTokens.last == '(')) {
      previewTokens.removeLast();
    }

    if (previewTokens.isEmpty) {
      _liveResult = '';
      return;
    }

    // Auto-close open parentheses for live preview
    int openCount = 0;
    int closeCount = 0;
    for (final t in previewTokens) {
      if (t == '(') openCount++;
      if (t == ')') closeCount++;
    }
    while (openCount > closeCount) {
      previewTokens.add(')');
      closeCount++;
    }

    final val = _evaluateTokens(previewTokens);
    _liveResult = val != null ? _formatNumber(val) : '';
  }

  double? _evaluateTokens(List<String> inputTokens) {
    if (inputTokens.isEmpty) return null;

    // Validate balanced parentheses
    int balance = 0;
    for (final t in inputTokens) {
      if (t == '(') balance++;
      if (t == ')') balance--;
      if (balance < 0) return null;
    }
    if (balance != 0) return null;

    // Shunting-yard algorithm to Reverse Polish Notation (RPN)
    final output = <String>[];
    final ops = <String>[];

    int precedence(String op) {
      if (op == '+' || op == '-') return 1;
      if (op == '×' || op == '÷') return 2;
      return 0;
    }

    for (final token in inputTokens) {
      final numVal = double.tryParse(token);
      if (numVal != null) {
        output.add(token);
      } else if (token == '(') {
        ops.add(token);
      } else if (token == ')') {
        while (ops.isNotEmpty && ops.last != '(') {
          output.add(ops.removeLast());
        }
        if (ops.isEmpty) return null;
        ops.removeLast(); // pop '('
      } else if (_operators.contains(token)) {
        while (ops.isNotEmpty &&
            ops.last != '(' &&
            precedence(ops.last) >= precedence(token)) {
          output.add(ops.removeLast());
        }
        ops.add(token);
      }
    }

    while (ops.isNotEmpty) {
      final op = ops.removeLast();
      if (op == '(' || op == ')') return null;
      output.add(op);
    }

    // Evaluate RPN stack
    final stack = <double>[];
    for (final token in output) {
      final numVal = double.tryParse(token);
      if (numVal != null) {
        stack.add(numVal);
      } else if (_operators.contains(token)) {
        if (stack.length < 2) return null;
        final b = stack.removeLast();
        final a = stack.removeLast();
        switch (token) {
          case '+':
            stack.add(a + b);
            break;
          case '-':
            stack.add(a - b);
            break;
          case '×':
            stack.add(a * b);
            break;
          case '÷':
            if (b == 0) return null;
            stack.add(a / b);
            break;
        }
      }
    }

    return stack.length == 1 ? stack.single : null;
  }

  String _formatNumber(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value % 1 == 0 && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    return value
        .toStringAsFixed(8)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  Widget _buildButton(
    String label, {
    Color bg = const Color(0xFF333333),
    Color fg = Colors.white,
  }) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: fg,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            padding: const EdgeInsets.all(16),
          ),
          onPressed: () => _onButtonPressed(label),
          child: Text(
            label,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const topBtn = Color(0xFFA5A5A5);
    const opBtn = Color(0xFFFF9F0A);

    final exprText = _fullExpression.isEmpty ? '0' : _fullExpression;
    final activeText = _currentNumber.isNotEmpty
        ? _currentNumber
        : (_tokens.isNotEmpty ? _tokens.last : '0');
    final resultText = _liveResult.isEmpty ? '' : '= $_liveResult';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 3-Line Display Area
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Line 1: Full running expression
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Text(
                        exprText,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFFB0B0B0),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Line 2: Current active input token
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Text(
                        activeText,
                        style: TextStyle(
                          fontSize: _isFinal ? 28 : 42,
                          fontWeight: FontWeight.w400,
                          color: _isFinal ? const Color(0xFF888888) : Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Line 3: "= Calculated Value"
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        resultText,
                        style: TextStyle(
                          fontSize: _isFinal ? 48 : 32,
                          fontWeight: _isFinal ? FontWeight.w600 : FontWeight.w400,
                          color: _liveResult == 'Error'
                              ? Colors.redAccent
                              : (_isFinal ? const Color(0xFFFF9F0A) : const Color(0xFF7FD18B)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(color: Color(0xFF2A2A2A), height: 1),
            // 5-Row Keypad
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(children: [
                        _buildButton('C', bg: topBtn, fg: Colors.black),
                        _buildButton('()', bg: topBtn, fg: Colors.black),
                        _buildButton('%', bg: topBtn, fg: Colors.black),
                        _buildButton('÷', bg: opBtn),
                      ]),
                    ),
                    Expanded(
                      child: Row(children: [
                        _buildButton('7'),
                        _buildButton('8'),
                        _buildButton('9'),
                        _buildButton('×', bg: opBtn),
                      ]),
                    ),
                    Expanded(
                      child: Row(children: [
                        _buildButton('4'),
                        _buildButton('5'),
                        _buildButton('6'),
                        _buildButton('-', bg: opBtn),
                      ]),
                    ),
                    Expanded(
                      child: Row(children: [
                        _buildButton('1'),
                        _buildButton('2'),
                        _buildButton('3'),
                        _buildButton('+', bg: opBtn),
                      ]),
                    ),
                    Expanded(
                      child: Row(children: [
                        _buildButton('0'),
                        _buildButton('.'),
                        _buildButton('⌫'),
                        _buildButton('=', bg: opBtn),
                      ]),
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
