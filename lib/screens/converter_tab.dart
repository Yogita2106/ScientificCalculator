import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/converter_data.dart';

class ConverterTab extends StatefulWidget {
  const ConverterTab({super.key});

  @override
  State<ConverterTab> createState() => _ConverterTabState();
}

class _ConverterTabState extends State<ConverterTab> {
  String _selectedCategory = 'Length';
  String _fromUnit = '';
  String _toUnit = '';
  final TextEditingController _inputController = TextEditingController();
  String _result = '';

  @override
  void initState() {
    super.initState();
    _initCategory();
  }

  void _initCategory() {
    final units = ConverterData.categories[_selectedCategory]!.units;
    _fromUnit = units.keys.first;
    _toUnit = units.keys.elementAt(1);
    _result = '';
    _inputController.clear();
  }

  void _convert() {
    final input = double.tryParse(_inputController.text);
    if (input == null) { setState(() => _result = 'Invalid'); return; }
    final category = ConverterData.categories[_selectedCategory]!;
    double result = category.convert(input, _fromUnit, _toUnit);
    setState(() {
      if (result.isNaN || result.isInfinite) _result = 'Error';
      else if (result.abs() > 1e10 || (result.abs() < 1e-6 && result != 0))
        _result = result.toStringAsExponential(6);
      else
        _result = double.parse(result.toStringAsFixed(8)).toString().replaceAll(RegExp(r'\.?0+$'), '');
    });
  }

  void _swap() {
    HapticFeedback.mediumImpact();
    setState(() {
      final tmp = _fromUnit; _fromUnit = _toUnit; _toUnit = tmp;
      if (_result.isNotEmpty && _result != 'Error' && _result != 'Invalid') {
        _inputController.text = _result;
        _convert();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final categories = ConverterData.categories.keys.toList();
    final units = ConverterData.categories[_selectedCategory]!.units.keys.toList();

    return Column(
      children: [
        // Category chips
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final cat = categories[i];
              final isSel = cat == _selectedCategory;
              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() { _selectedCategory = cat; _initCategory(); });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSel ? const Color(0xFFFF8C00) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 4, offset: const Offset(0,2))],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(ConverterData.categories[cat]!.icon, style: const TextStyle(fontSize: 13)),
                      const SizedBox(width: 5),
                      Text(cat, style: TextStyle(
                        color: isSel ? Colors.white : const Color(0xFF555555),
                        fontSize: 13,
                        fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
                      )),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(children: [
              // Main card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0,4))],
                ),
                child: Column(children: [
                  _buildUnitRow(label: 'From', selectedUnit: _fromUnit, units: units,
                      onChanged: (v) { setState(() { _fromUnit = v!; _convert(); }); },
                      controller: _inputController, isInput: true),
                  const SizedBox(height: 16),
                  // Swap
                  GestureDetector(
                    onTap: _swap,
                    child: Container(
                      width: 46, height: 46,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF8C00),
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: const Color(0xFFFF8C00).withOpacity(0.3), blurRadius: 10, offset: const Offset(0,4))],
                      ),
                      child: const Icon(Icons.swap_vert_rounded, color: Colors.white, size: 24),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildUnitRow(label: 'To', selectedUnit: _toUnit, units: units,
                      onChanged: (v) { setState(() { _toUnit = v!; _convert(); }); },
                      resultText: _result, isInput: false),
                ]),
              ),
              const SizedBox(height: 14),
              // Convert button
              SizedBox(
                width: double.infinity, height: 54,
                child: GestureDetector(
                  onTap: () { HapticFeedback.mediumImpact(); _convert(); },
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF8C00),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: const Color(0xFFFF8C00).withOpacity(0.35), blurRadius: 16, offset: const Offset(0,5))],
                    ),
                    child: const Center(child: Text('Convert', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600))),
                  ),
                ),
              ),
              if (ConverterData.categories[_selectedCategory]!.formula != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFF8C00).withOpacity(0.25)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.info_outline_rounded, color: Color(0xFFFF8C00), size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(ConverterData.categories[_selectedCategory]!.formula!,
                        style: const TextStyle(color: Color(0xFF777777), fontSize: 12))),
                  ]),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildUnitRow({required String label, required String selectedUnit, required List<String> units,
    required ValueChanged<String?> onChanged, TextEditingController? controller, String? resultText, required bool isInput}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Color(0xFFAAAAAA), fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.8)),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(flex: 3, child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF6F6F6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isInput ? const Color(0xFFFF8C00).withOpacity(0.4) : const Color(0xFFEEEEEE)),
          ),
          child: isInput
              ? TextField(controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              style: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 18, fontWeight: FontWeight.w400),
              decoration: const InputDecoration(border: InputBorder.none, hintText: '0', hintStyle: TextStyle(color: Color(0xFFCCCCCC))),
              onChanged: (_) => _convert())
              : Padding(padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(resultText?.isEmpty ?? true ? '—' : resultText!,
                  style: TextStyle(color: resultText == 'Error' ? Colors.redAccent : const Color(0xFF1A1A1A), fontSize: 18))),
        )),
        const SizedBox(width: 10),
        Expanded(flex: 2, child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(color: const Color(0xFFF6F6F6), borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFEEEEEE))),
          child: DropdownButtonHideUnderline(child: DropdownButton<String>(
            value: selectedUnit, isExpanded: true, dropdownColor: Colors.white,
            style: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 13),
            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFFAAAAAA), size: 18),
            items: units.map((u) => DropdownMenuItem(value: u, child: Text(u, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)))).toList(),
            onChanged: onChanged,
          )),
        )),
      ]),
    ]);
  }
}
