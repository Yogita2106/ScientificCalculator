import 'package:flutter/material.dart';
import '../widgets/tab_bar_widget.dart';
import 'standard_calc_tab.dart';
import 'scientific_calc_tab.dart';
import 'converter_tab.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() => _currentIndex = _tabController.index);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      body: SafeArea(
        child: Column(
          children: [
            CalcTabBar(
              tabController: _tabController,
              currentIndex: _currentIndex,
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  StandardCalcTab(),
                  ScientificCalcTab(),
                  ConverterTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
