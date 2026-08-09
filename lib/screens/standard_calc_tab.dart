import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/calculator_logic.dart';
import '../widgets/calc_button.dart';
import '../widgets/display_widget.dart';

class StandardCalcTab extends StatefulWidget {
  const StandardCalcTab({super.key});

  @override
  State<StandardCalcTab> createState() => _StandardCalcTabState();
}

class _StandardCalcTabState extends State<StandardCalcTab> {
  String _display = '0';
  String _expression = '';
  bool _isNewNumber = true;
  double? _firstOperand;
  String _operator = '';
  bool _hasResult = false;

  void _onButton(String label) {
    HapticFeedback.lightImpact();
    setState(() {
      switch (label) {
        case 'AC':
          _display = '0';
          _expression = '';
          _isNewNumber = true;
          _firstOperand = null;
          _operator = '';
          _hasResult = false;
          break;
        case '⌫':
          if (!_isNewNumber && _display.length > 1) {
            _display = _display.substring(0, _display.length - 1);
          } else {
            _display = '0';
            _isNewNumber = true;
          }
          break;
        case '%':
          double val = double.tryParse(_display) ?? 0;
          _display = CalcUtils.formatResult(val / 100);
          _isNewNumber = true;
          break;
        case '+':
        case '-':
        case '×':
        case '÷':
          _handleOperator(label);
          break;
        case '=':
          _handleEquals();
          break;
        case '.':
          if (!_display.contains('.')) {
            _display = _isNewNumber ? '0.' : '$_display.';
            _isNewNumber = false;
          }
          break;
        case '00':
          if (!_isNewNumber && _display != '0') {
            if (_display.length < 12) _display += '00';
          }
          break;
        default:
          if (_isNewNumber || _hasResult) {
            _display = label;
            _isNewNumber = false;
            _hasResult = false;
          } else {
            if (_display == '0') {
              _display = label;
            } else {
              if (_display.length < 12) _display += label;
            }
          }
      }
    });
  }

  void _handleOperator(String op) {
    if (_firstOperand != null && !_isNewNumber) {
      _handleEquals(keepOperator: true);
    }
    _firstOperand = double.tryParse(_display);
    _operator = op;
    _expression = '$_display $op';
    _isNewNumber = true;
    _hasResult = false;
  }

  void _handleEquals({bool keepOperator = false}) {
    if (_firstOperand == null || _operator.isEmpty) return;
    double second = double.tryParse(_display) ?? 0;
    double res = 0;
    switch (_operator) {
      case '+': res = _firstOperand! + second; break;
      case '-': res = _firstOperand! - second; break;
      case '×': res = _firstOperand! * second; break;
      case '÷': res = second != 0 ? _firstOperand! / second : double.nan; break;
    }
    _expression = '${_expression}${_display}';
    _display = CalcUtils.formatResult(res);
    if (!keepOperator) {
      _firstOperand = null;
      _operator = '';
      _hasResult = true;
      _isNewNumber = true;
    } else {
      _firstOperand = res;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 4,
          child: DisplayWidget(display: _display, expression: _expression),
        ),
        Expanded(
          flex: 6,
          child: _buildButtons(),
        ),
      ],
    );
  }

  Widget _buildButtons() {
    final rows = [
      [
        ('AC', BtnType.function),
        ('%', BtnType.function),
        ('⌫', BtnType.function),
        ('÷', BtnType.operator),
      ],
      [
        ('7', BtnType.number),
        ('8', BtnType.number),
        ('9', BtnType.number),
        ('×', BtnType.operator),
      ],
      [
        ('4', BtnType.number),
        ('5', BtnType.number),
        ('6', BtnType.number),
        ('-', BtnType.operator),
      ],
      [
        ('1', BtnType.number),
        ('2', BtnType.number),
        ('3', BtnType.number),
        ('+', BtnType.operator),
      ],
      [
        ('00', BtnType.number),
        ('0', BtnType.number),
        ('.', BtnType.number),
        ('=', BtnType.equals),
      ],
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        children: rows.map((row) {
          return Expanded(
            child: Row(
              children: row.map((btn) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: CalcButton(
                      label: btn.$1,
                      type: btn.$2,
                      onTap: () => _onButton(btn.$1),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }
}
