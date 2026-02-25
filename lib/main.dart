import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

void main() {
  debugPaintSizeEnabled = false;
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]).then((
    _,
  ) {
    runApp(const MyApp());
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String numbers = "0";
  String lastnumbers = "";
  String bin = "";
  List<String> specialChar = ["+", "-", "%", "÷", "X"];

  void parser(double a) {
    if ((a % 1) > 0) {
      numbers = "${a.round()}";
    } else {
      int c = a.ceil();
      numbers = "$c";
    }
  }

  void addNumber(String number) {
    setState(() {
      if (numbers == "0" || numbers == "Nie dziel przez zero!") {
        numbers = number;
      } else {
        numbers += number;
      }
    });
  }

  void delLastSymbol() {
    setState(() {
      if (numbers.isEmpty ||
          numbers == "0" ||
          numbers == "Nie dziel przez zero!") {
        numbers = "0";
      } else {
        numbers = numbers.substring(0, numbers.length - 1);
        if (numbers.isEmpty) {
          numbers = "0";
        }
      }
    });
  }

  void addKropka() {
    setState(() {
      if (["+", "-", "%", "÷", "X"].any((s) => numbers.contains(s))) {
        List<String> variables = numbers.split(RegExp(r'[+_%÷X]'));
        if (!variables[1].contains(".")) {
          if (variables[1].isEmpty) {
            numbers += "0.";
          } else {
            numbers += ".";
          }
        }
      } else if (!numbers.contains(".")) {
        numbers += ".";
      }
    });
  }

  void addOp(String op) {
    setState(() {
      if (!["+", "-", "%", "÷", "X"].any((s) => numbers.contains(s)) &&
          !numbers.contains("Nie dziel przez zero!")) {
        if ((double.parse(numbers) % 1) == 0) {
          parser(double.parse(numbers));
        }
        numbers += op;
      }

      if (!numbers.contains("%")) {
        if (op == "%") {
          if (["+", "-", "÷", "X"].any((s) => numbers.contains(s)) &&
              !numbers.contains("Nie dziel przez zero!")) {
            List<String> variables = numbers.split(RegExp(r'[+\-÷X]'));
            if (!variables[1].contains("%")) {
              if (variables[1].isNotEmpty) {
                double procent = double.parse(variables[0]) * (double.parse(variables[1]) / 100);
                numbers = numbers.replaceAll(variables[1], "$procent");
              }
            }
          }
        }
      }

    });
  }

  void calculate() {
    setState(() {
      if (numbers.contains("%")) {
        List<String> variables = numbers.split("%");
        double result = double.parse(variables[0]) % double.parse(variables[1]);
        lastnumbers = numbers;
        parser(result);
      } else if (numbers.contains("X")) {
        List<String> variables = numbers.split("X");
        double result = double.parse(variables[0]) * double.parse(variables[1]);
        lastnumbers = numbers;

        parser(result);
      } else if (numbers.contains("÷")) {
        List<String> variables = numbers.split("÷");
        double result = double.parse(variables[0]) / double.parse(variables[1]);

        lastnumbers = numbers;

        parser(result);
        if (numbers == "Infinity") {
          numbers = "Nie dziel przez zero!";
          lastnumbers = numbers;
        }
      } else if (numbers.contains("+")) {
        List<String> variables = numbers.split("+");
        double result = double.parse(variables[0]) + double.parse(variables[1]);
        lastnumbers = numbers;

        parser(result);
      } else if (numbers.contains("-")) {
        List<String> variables = numbers.split("-");
        double result = double.parse(variables[0]) - double.parse(variables[1]);
        lastnumbers = numbers;
        parser(result);
      } else {
        lastnumbers = numbers;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.deepPurple,
          title: Center(
            child: Text(
              "Kalkulator",
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),

        body: Column(
          children: [
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.only(right: 25, left: 35),
                    height: 125,
                    width: double.infinity,
                    color: Colors.white70,
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          lastnumbers,
                          style: TextStyle(fontSize: 25, color: Colors.black54),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.only(
                      bottom: 15,
                      right: 15,
                      left: 15,
                    ),
                    height: 125,
                    width: double.infinity,
                    color: Colors.white70,
                    child: Align(
                      alignment: Alignment.bottomRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          numbers,
                          style: TextStyle(fontSize: 120, color: Colors.black),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: GridView.count(
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                mainAxisSpacing: 15,
                crossAxisSpacing: 15,
                padding: const EdgeInsets.all(15),
                children: [
                  FilledButton(
                    onPressed: () {
                      delLastSymbol();
                    },
                    child: Text("⌫", style: TextStyle(fontSize: 25)),
                  ),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        numbers = "0";
                        lastnumbers = "";
                      });
                    },
                    child: Text("AC", style: TextStyle(fontSize: 25)),
                  ),
                  FilledButton.tonal(
                    onPressed: () {
                      addOp("%");
                    },
                    child: Text("%", style: TextStyle(fontSize: 25)),
                  ),
                  FilledButton.tonal(
                    onPressed: () {
                      addOp("÷");
                    },
                    child: Text("÷", style: TextStyle(fontSize: 25)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      addNumber("7");
                    },
                    child: Text("7", style: TextStyle(fontSize: 25)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      addNumber("8");
                    },
                    child: Text("8", style: TextStyle(fontSize: 25)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      addNumber("9");
                    },
                    child: Text("9", style: TextStyle(fontSize: 25)),
                  ),
                  FilledButton.tonal(
                    onPressed: () {
                      addOp("X");
                    },
                    child: Text("X", style: TextStyle(fontSize: 25)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      addNumber("4");
                    },
                    child: Text("4", style: TextStyle(fontSize: 25)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      addNumber("5");
                    },
                    child: Text("5", style: TextStyle(fontSize: 25)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      addNumber("6");
                    },
                    child: Text("6", style: TextStyle(fontSize: 25)),
                  ),
                  FilledButton.tonal(
                    onPressed: () {
                      addOp("-");
                    },
                    child: Text("-", style: TextStyle(fontSize: 25)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      addNumber("1");
                    },
                    child: Text("1", style: TextStyle(fontSize: 25)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      addNumber("2");
                    },
                    child: Text("2", style: TextStyle(fontSize: 25)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      addNumber("3");
                    },
                    child: Text("3", style: TextStyle(fontSize: 25)),
                  ),
                  FilledButton.tonal(
                    onPressed: () {
                      addOp("+");
                    },
                    child: Text("+", style: TextStyle(fontSize: 25)),
                  ),
                  FilledButton.tonal(
                    onPressed: () {
                      setState(() {
                        if (["%", "÷", "X"].any((s) => numbers.contains(s))) {
                          if (numbers.contains("%")) {
                            bin = "%";
                          } else if (numbers.contains("X")) {
                            bin = "X";
                          } else {
                            bin = "÷";
                          }
                          List<String> variables = numbers.split(
                            RegExp(r'[%÷X]'),
                          );
                          double wynik = double.parse(variables[1]) * -1;
                          numbers = "${double.parse(variables[0])}$bin$wynik";
                        } else {
                          double wynik = double.parse(numbers) * -1;
                          numbers = "$wynik";
                        }
                      });
                    },
                    child: Text("±", style: TextStyle(fontSize: 25)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      addNumber("0");
                    },
                    child: Text("0", style: TextStyle(fontSize: 25)),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      addKropka();
                    },
                    child: Text(".", style: TextStyle(fontSize: 25)),
                  ),
                  FilledButton(
                    onPressed: () {
                      calculate();
                    },
                    child: Text("=", style: TextStyle(fontSize: 25)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
