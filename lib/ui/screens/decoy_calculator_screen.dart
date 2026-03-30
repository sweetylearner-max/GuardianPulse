import 'package:flutter/material.dart';
import '../theme/theme.dart';

/// Decoy Calculator — disguises GuardianPulse as a normal calculator.
/// Entering the PIN "1108" activates SilentShield covert mode.
class DecoyCalculatorScreen extends StatefulWidget {
  final VoidCallback? onSecretTrigger;
  const DecoyCalculatorScreen({super.key, this.onSecretTrigger});

  @override
  State<DecoyCalculatorScreen> createState() => _DecoyCalculatorScreenState();
}

class _DecoyCalculatorScreenState extends State<DecoyCalculatorScreen> {
  String _display = '0';
  String _expression = '';
  bool _newInput = true;

  static const _secretCode = '1108';

  void _onKey(String key) {
    setState(() {
      if (key == 'C') {
        _display = '0';
        _expression = '';
        _newInput = true;
        return;
      }

      if (key == '=') {
        _evaluate();
        return;
      }

      if (['+', '-', '×', '÷'].contains(key)) {
        _expression = _display + key;
        _newInput = true;
        return;
      }

      if (key == '.') {
        if (_newInput) {
          _display = '0.';
          _newInput = false;
        } else if (!_display.contains('.')) {
          _display += '.';
        }
        return;
      }

      // Number key
      if (_newInput) {
        _display = key;
        _newInput = false;
      } else {
        if (_display == '0') {
          _display = key;
        } else {
          _display += key;
        }
      }

      // Check for secret PIN after 4 digits
      final digits = _display.replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.length >= 4 && digits.endsWith(_secretCode)) {
        _triggerSecret();
      }
    });
  }

  void _evaluate() {
    if (_expression.isEmpty) return;
    try {
      final op = _expression[_expression.length - 1];
      final a = double.parse(_expression.substring(0, _expression.length - 1));
      final b = double.parse(_display);
      double result = switch (op) {
        '+' => a + b,
        '-' => a - b,
        '×' => a * b,
        '÷' => b != 0 ? a / b : double.nan,
        _   => b,
      };
      _display = _formatResult(result);
      _expression = '';
      _newInput = true;
    } catch (_) {
      _display = 'Error';
      _newInput = true;
    }
  }

  String _formatResult(double val) {
    if (val.isNaN || val.isInfinite) return 'Error';
    if (val == val.truncateToDouble()) return val.toInt().toString();
    return val.toStringAsFixed(6).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  void _triggerSecret() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('🛡️ SilentShield'),
        content: const Text('Activating covert mode silently...'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              widget.onSecretTrigger?.call();
            },
            child: const Text('OK', style: TextStyle(color: guardianTeal)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
      body: SafeArea(
        child: Column(
          children: [
            // Display
            Expanded(
              flex: 2,
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (_expression.isNotEmpty)
                      Text(
                        _expression,
                        style: const TextStyle(color: Colors.grey, fontSize: 20),
                      ),
                    Text(
                      _display,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 56,
                        fontWeight: FontWeight.w300,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),

            // Keypad
            Expanded(
              flex: 3,
              child: _buildKeypad(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    final rows = [
      ['C', '±', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '-'],
      ['1', '2', '3', '+'],
      ['0', '.', '='],
    ];

    return Column(
      children: rows.map((row) {
        return Expanded(
          child: Row(
            children: row.map((key) {
              final isZero = key == '0';
              final isOperator = ['÷', '×', '-', '+', '='].contains(key);
              final isFunction = ['C', '±', '%'].contains(key);

              Color bg = const Color(0xFF3A3A3C);
              Color fg = Colors.white;
              if (isFunction) bg = const Color(0xFFA5A5A5), fg = Colors.black;
              if (isOperator) bg = const Color(0xFFFF9500), fg = Colors.white;

              return Expanded(
                flex: isZero ? 2 : 1,
                child: GestureDetector(
                  onTap: () => _onKey(key),
                  child: Container(
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(isZero ? 40 : 50),
                    ),
                    alignment: isZero
                        ? Alignment.centerLeft
                        : Alignment.center,
                    padding: isZero
                        ? const EdgeInsets.only(left: 28)
                        : EdgeInsets.zero,
                    child: Text(
                      key,
                      style: TextStyle(
                        color: fg,
                        fontSize: 26,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}
