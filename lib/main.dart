import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const BMICalculatorApp());
}

class BMICalculatorApp extends StatelessWidget {
  const BMICalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BMI Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const BMICalculatorScreen(),
    );
  }
}

class BMICalculatorScreen extends StatefulWidget {
  const BMICalculatorScreen({super.key});

  @override
  State<BMICalculatorScreen> createState() => _BMICalculatorScreenState();
}

class _BMICalculatorScreenState extends State<BMICalculatorScreen> {
  final weightController = TextEditingController();
  final heightCmController = TextEditingController();
  final heightMController = TextEditingController();
  final heightFtController = TextEditingController();
  final heightInController = TextEditingController();

  String weightUnit = 'kg';
  String heightUnit = 'cm';

  double? bmi;
  String category = '';

  void calculateBMI() {
    double? w = double.tryParse(weightController.text);
    if (w == null || w <= 0) {
      _showError('Please enter a valid weight.');
      return;
    }

    double hMeters = 0;

    if (heightUnit == 'cm') {
      double? h = double.tryParse(heightCmController.text);
      if (h == null || h <= 0) {
        _showError('Please enter a valid height.');
        return;
      }
      hMeters = h / 100;
    } else if (heightUnit == 'm') {
      double? h = double.tryParse(heightMController.text);
      if (h == null || h <= 0) {
        _showError('Please enter a valid height.');
        return;
      }
      hMeters = h;
    } else if (heightUnit == 'ft') {
      double ft = double.tryParse(heightFtController.text) ?? 0;
      double inch = double.tryParse(heightInController.text) ?? 0;

      // Inch carry logic
      if (inch >= 12) {
        ft += (inch ~/ 12);
        inch = inch % 12;
        heightFtController.text = ft.toString();
        heightInController.text = inch.toString();
      }

      double totalInches = ft * 12 + inch;
      hMeters = totalInches * 0.0254;
      if (hMeters <= 0) {
        _showError('Please enter a valid height.');
        return;
      }
    }

    if (weightUnit == 'lb') {
      w = w * 0.453592; // Convert lb → kg
    }

    double result = w / pow(hMeters, 2);
    setState(() {
      bmi = double.parse(result.toStringAsFixed(1));
      category = _getBMICategory(result);
    });
  }

  String _getBMICategory(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  Color _getCategoryColor(String cat) {
    switch (cat) {
      case 'Underweight':
        return Colors.blue;
      case 'Normal':
        return Colors.green;
      case 'Overweight':
        return Colors.orange;
      case 'Obese':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.redAccent),
    );
  }

  void _resetAllInputs() {
    weightController.clear();
    heightCmController.clear();
    heightMController.clear();
    heightFtController.clear();
    heightInController.clear();
    setState(() {
      bmi = null;
      category = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: const Text(
          "BMI Calculator",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        backgroundColor: Colors.green.shade400,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Text(
              "Enter your details below",
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),

            // Weight Section
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Weight",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: weightController,
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      labelText: "Enter weight",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ToggleButtons(
                  borderRadius: BorderRadius.circular(10),
                  selectedColor: Colors.white,
                  fillColor: Colors.green,
                  isSelected: [weightUnit == 'kg', weightUnit == 'lb'],
                  onPressed: (index) {
                    setState(() {
                      weightUnit = index == 0 ? 'kg' : 'lb';
                      _resetAllInputs(); // 👈 সব ইনপুট ও রেজাল্ট ক্লিয়ার
                    });
                  },
                  children: const [
                    Padding(padding: EdgeInsets.all(8), child: Text("kg")),
                    Padding(padding: EdgeInsets.all(8), child: Text("lb")),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 25),

            // Height Section
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Height",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800),
              ),
            ),
            const SizedBox(height: 8),
            ToggleButtons(
              borderRadius: BorderRadius.circular(10),
              selectedColor: Colors.white,
              fillColor: Colors.green,
              isSelected: [
                heightUnit == 'cm',
                heightUnit == 'm',
                heightUnit == 'ft'
              ],
              onPressed: (index) {
                setState(() {
                  heightUnit = ['cm', 'm', 'ft'][index];
                  _resetAllInputs(); // 👈 টগল করলে ইনপুট ক্লিয়ার
                });
              },
              children: const [
                Padding(padding: EdgeInsets.all(8), child: Text("cm")),
                Padding(padding: EdgeInsets.all(8), child: Text("m")),
                Padding(padding: EdgeInsets.all(8), child: Text("ft + in")),
              ],
            ),
            const SizedBox(height: 10),

            if (heightUnit == 'cm')
              TextField(
                controller: heightCmController,
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 16),
                decoration: InputDecoration(
                  labelText: "Enter height (cm)",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            if (heightUnit == 'm')
              TextField(
                controller: heightMController,
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 16),
                decoration: InputDecoration(
                  labelText: "Enter height (m)",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            if (heightUnit == 'ft')
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: heightFtController,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(fontSize: 16),
                      decoration: InputDecoration(
                        labelText: "ft",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: heightInController,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(fontSize: 16),
                      decoration: InputDecoration(
                        labelText: "in",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onEditingComplete: () {
                        double ft =
                            double.tryParse(heightFtController.text) ?? 0;
                        double inch =
                            double.tryParse(heightInController.text) ?? 0;
                        if (inch >= 12) {
                          ft += (inch ~/ 12);
                          inch = inch % 12;
                          setState(() {
                            heightFtController.text = ft.toString();
                            heightInController.text = inch.toString();
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 30),

            // ✅ Green Calculate Button (Rounded 10)
            ElevatedButton(
              onPressed: calculateBMI,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade500,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding:
                const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              ),
              child: const Text(
                "Calculate BMI",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 30),

            if (bmi != null)
              Card(
                elevation: 5,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        "Your BMI: ${bmi!.toStringAsFixed(1)}",
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Chip(
                        label: Text(
                          category,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16),
                        ),
                        backgroundColor: _getCategoryColor(category),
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
