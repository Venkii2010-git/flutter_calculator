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
  String _display = '0';
  String _currentInput = '';
  double _firstOperand = 0;
  String _pendingOperator = '';
  bool _resetNext = false;

  void _onButtonPressed(String label) {
    setState(() {
      if (label == 'C') {
        _display = '0';
        _currentInput = '';
        _firstOperand = 0;
        _pendingOperator = '';
        _resetNext = false;
      } else if (label == '⌫') {
        if (_currentInput.isNotEmpty && !_resetNext) {
          _currentInput = _currentInput.substring(0, _currentInput.length - 1);
          _display = _currentInput.isEmpty ? '0' : _currentInput;
        }
      } else if (label == '%') {
        final val = double.tryParse(_display);
        if (val != null) {
          _currentInput = _formatResult(val / 100);
          _display = _currentInput;
        }
      } else if (['+', '-', '×', '÷'].contains(label)) {
        if (_currentInput.isNotEmpty) {
          if (_pendingOperator.isNotEmpty && !_resetNext) {
            _calculate();
          }
          _firstOperand = double.tryParse(_display) ?? 0;
        }
        _pendingOperator = label;
        _resetNext = true;
      } else if (label == '=') {
        _calculate();
      } else if (label == '.') {
        if (_resetNext) {
          _currentInput = '0.';
          _resetNext = false;
        } else if (!_currentInput.contains('.')) {
          _currentInput = _currentInput.isEmpty ? '0.' : '$_currentInput.';
        }
        _display = _currentInput;
      } else {
        // Digit 0-9
        if (_resetNext) {
          _currentInput = label;
          _resetNext = false;
        } else {
          _currentInput = (_currentInput == '0') ? label : '$_currentInput$label';
        }
        _display = _currentInput;
      }
    });
  }

  void _calculate() {
    final secondOperand = double.tryParse(_display);
    if (secondOperand == null || _pendingOperator.isEmpty) return;

    double result;
    switch (_pendingOperator) {
      case '+':
        result = _firstOperand + secondOperand;
        break;
      case '-':
        result = _firstOperand - secondOperand;
        break;
      case '×':
        result = _firstOperand * secondOperand;
        break;
      case '÷':
        if (secondOperand == 0) {
          _display = 'Error';
          _currentInput = '';
          _pendingOperator = '';
          _resetNext = true;
          return;
        }
        result = _firstOperand / secondOperand;
        break;
      default:
        return;
    }

    _currentInput = _formatResult(result);
    _display = _currentInput;
    _pendingOperator = '';
    _resetNext = true;
  }

  String _formatResult(double value) {
    if (value % 1 == 0) {
      return value.toInt().toString();
    }
    return value
        .toStringAsFixed(6)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  Widget _buildButton(String label, {Color bg = const Color(0xFF333333), Color fg = Colors.white, int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: fg,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            padding: const EdgeInsets.all(20),
          ),
          onPressed: () => _onButtonPressed(label),
          child: Text(label, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w500)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const topBtn = Color(0xFFA5A5A5);
    const opBtn = Color(0xFFFF9F0A);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.all(24),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _display,
                    style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w300, color: Colors.white),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Column(
                  children: [
                    Expanded(
                      child: Row(children: [
                        _buildButton('C', bg: topBtn, fg: Colors.black),
                        _buildButton('⌫', bg: topBtn, fg: Colors.black),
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
                        _buildButton('0', flex: 2),
                        _buildButton('.'),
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
