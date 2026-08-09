import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import '../utils/calculator_logic.dart';
import '../widgets/calc_button.dart';
import '../widgets/display_widget.dart';

class ScientificCalcTab extends StatefulWidget {
  const ScientificCalcTab({super.key});

  @override
  State<ScientificCalcTab> createState() => _ScientificCalcTabState();
}

class _ScientificCalcTabState extends State<ScientificCalcTab> {
  String _display = '0';
  String _expression = '';
  bool _isNewNumber = true;
  bool _isDegree = true;
  bool _isInverse = false;
  double? _firstOperand;
  String _operator = '';
  bool _hasResult = false;
  bool _isError = false;

  double _toRad(double val) => _isDegree ? val * math.pi / 180 : val;
  double _fromRad(double val) => _isDegree ? val * 180 / math.pi : val;

  void _onButton(String label) {
    HapticFeedback.lightImpact();
    setState(() {
      _isError = false;
      switch (label) {
        case 'DEG':
        case 'RAD':
          _isDegree = !_isDegree;
          break;
        case 'INV':
          _isInverse = !_isInverse;
          break;
        case 'AC':
          _display = '0'; _expression = ''; _isNewNumber = true;
          _firstOperand = null; _operator = ''; _hasResult = false;
          _isInverse = false;
          break;
        case '⌫':
          if (!_isNewNumber && _display.length > 1) {
            _display = _display.substring(0, _display.length - 1);
          } else { _display = '0'; _isNewNumber = true; }
          break;
        case 'sin': _applyTrig(_isInverse ? 'asin' : 'sin'); break;
        case 'cos': _applyTrig(_isInverse ? 'acos' : 'cos'); break;
        case 'tan': _applyTrig(_isInverse ? 'atan' : 'tan'); break;
        case 'log':
          _applyUnary(_isInverse ? '10^x' : 'log', (v) {
            if (_isInverse) return math.pow(10, v).toDouble();
            if (v <= 0) throw Exception('Domain error');
            return math.log(v) / math.ln10;
          });
          break;
        case 'ln':
          _applyUnary(_isInverse ? 'e^x' : 'ln', (v) {
            if (_isInverse) return math.exp(v);
            if (v <= 0) throw Exception('Domain error');
            return math.log(v);
          });
          break;
        case 'x²':
          _applyUnary(_isInverse ? '√' : 'x²', (v) {
            if (_isInverse) { if (v < 0) throw Exception('Domain'); return math.sqrt(v); }
            return v * v;
          });
          break;
        case '√':
          _applyUnary('√', (v) {
            if (v < 0) throw Exception('Domain'); return math.sqrt(v);
          });
          break;
        case '1/x':
          _applyUnary('1/x', (v) { if (v == 0) throw Exception('Div by 0'); return 1/v; });
          break;
        case 'n!':
          _applyUnary('n!', (v) {
            int n = v.toInt();
            if (n < 0 || n > 20) throw Exception('Domain');
            return _factorial(n).toDouble();
          });
          break;
        case 'π': _display = CalcUtils.formatResult(math.pi); _isNewNumber = true; break;
        case 'e': _display = CalcUtils.formatResult(math.e); _isNewNumber = true; break;
        case 'xʸ': _handleOperator('^'); break;
        case '+': case '-': case '×': case '÷': _handleOperator(label); break;
        case '=': _handleEquals(); break;
        case '.':
          if (!_display.contains('.')) {
            _display = _isNewNumber ? '0.' : '$_display.';
            _isNewNumber = false;
          }
          break;
        case '+/-':
          if (_display != '0') {
            _display = _display.startsWith('-') ? _display.substring(1) : '-$_display';
          }
          break;
        default:
          if (_isNewNumber || _hasResult) {
            _display = label; _isNewNumber = false; _hasResult = false;
          } else {
            if (_display == '0') _display = label;
            else if (_display.length < 12) _display += label;
          }
      }
    });
  }

  void _applyTrig(String fn) {
    try {
      double val = double.parse(_display);
      double result;
      switch (fn) {
        case 'sin': result = math.sin(_toRad(val)); break;
        case 'cos': result = math.cos(_toRad(val)); break;
        case 'tan':
          if (_isDegree && val % 180 == 90) throw Exception('Undefined');
          result = math.tan(_toRad(val)); break;
        case 'asin': if (val < -1 || val > 1) throw Exception('Domain'); result = _fromRad(math.asin(val)); break;
        case 'acos': if (val < -1 || val > 1) throw Exception('Domain'); result = _fromRad(math.acos(val)); break;
        case 'atan': result = _fromRad(math.atan(val)); break;
        default: result = val;
      }
      _expression = '$fn($_display)';
      _display = CalcUtils.formatResult(result);
      _isNewNumber = true; _hasResult = true;
    } catch (_) { _display = 'Error'; _isError = true; _isNewNumber = true; }
  }

  void _applyUnary(String fn, double Function(double) op) {
    try {
      double val = double.parse(_display);
      _expression = '$fn($_display)';
      _display = CalcUtils.formatResult(op(val));
      _isNewNumber = true; _hasResult = true;
    } catch (_) { _display = 'Error'; _isError = true; _isNewNumber = true; }
  }

  int _factorial(int n) => n <= 1 ? 1 : n * _factorial(n - 1);

  void _handleOperator(String op) {
    if (_firstOperand != null && !_isNewNumber) _handleEquals(keepOperator: true);
    _firstOperand = double.tryParse(_display);
    _operator = op;
    _expression = '$_display $op';
    _isNewNumber = true; _hasResult = false;
  }

  void _handleEquals({bool keepOperator = false}) {
    if (_firstOperand == null || _operator.isEmpty) return;
    try {
      double second = double.tryParse(_display) ?? 0;
      double res = 0;
      switch (_operator) {
        case '+': res = _firstOperand! + second; break;
        case '-': res = _firstOperand! - second; break;
        case '×': res = _firstOperand! * second; break;
        case '÷': if (second == 0) throw Exception(); res = _firstOperand! / second; break;
        case '^': res = math.pow(_firstOperand!, second).toDouble(); break;
      }
      _expression = '${_expression}$_display';
      _display = CalcUtils.formatResult(res);
      if (!keepOperator) { _firstOperand = null; _operator = ''; _hasResult = true; _isNewNumber = true; }
      else _firstOperand = res;
    } catch (_) { _display = 'Error'; _isError = true; _isNewNumber = true; }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 3,
          child: DisplayWidget(
            display: _display, expression: _expression, isError: _isError,
            badge: _isDegree ? 'DEG' : 'RAD',
            badgeColor: _isInverse ? const Color(0xFFFF8C00) : const Color(0xFF555555),
          ),
        ),
        Expanded(flex: 7, child: _buildButtons()),
      ],
    );
  }

  Widget _buildButtons() {
    final inv = _isInverse;
    final rows = [
      [(_isDegree ? 'DEG' : 'RAD', BtnType.special), ('INV', inv ? BtnType.active : BtnType.special), ('π', BtnType.special), ('e', BtnType.special)],
      [(inv ? 'asin' : 'sin', BtnType.scientific), (inv ? 'acos' : 'cos', BtnType.scientific), (inv ? 'atan' : 'tan', BtnType.scientific), ('n!', BtnType.scientific)],
      [(inv ? '10^x' : 'log', BtnType.scientific), (inv ? 'e^x' : 'ln', BtnType.scientific), (inv ? '√' : 'x²', BtnType.scientific), ('1/x', BtnType.scientific)],
      [('AC', BtnType.function), ('+/-', BtnType.function), ('xʸ', BtnType.operator), ('÷', BtnType.operator)],
      [('7', BtnType.number), ('8', BtnType.number), ('9', BtnType.number), ('×', BtnType.operator)],
      [('4', BtnType.number), ('5', BtnType.number), ('6', BtnType.number), ('-', BtnType.operator)],
      [('1', BtnType.number), ('2', BtnType.number), ('3', BtnType.number), ('+', BtnType.operator)],
      [('⌫', BtnType.function), ('0', BtnType.number), ('.', BtnType.number), ('=', BtnType.equals)],
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Column(
        children: rows.map((row) => Expanded(
          child: Row(
            children: row.map((btn) => Expanded(
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: CalcButton(label: btn.$1, type: btn.$2, onTap: () => _onButton(btn.$1), compact: true),
              ),
            )).toList(),
          ),
        )).toList(),
      ),
    );
  }
}
