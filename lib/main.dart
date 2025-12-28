import 'package:flutter/material.dart';

void main() {
  runApp(const InteractiveGraphApp());
}

class InteractiveGraphApp extends StatelessWidget {
  const InteractiveGraphApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo, useMaterial3: true),
      home: const GraphScreen(),
    );
  }
}

class GraphScreen extends StatefulWidget {
  const GraphScreen({super.key});

  @override
  State<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends State<GraphScreen> {
  final TextEditingController _aController = TextEditingController(text: "1");
  final TextEditingController _bController = TextEditingController(text: "0");
  final TextEditingController _cController = TextEditingController(text: "0");

  double a = 1, b = 0, c = 0;

  // Interaktivlik uchun o'zgaruvchilar
  double _scale = 40.0; // Masshtab
  Offset _offset = Offset.zero; // Surish (pan) koordinatasi
  double _baseScale = 40.0;

  void _updateGraph() {
    setState(() {
      a = double.tryParse(_aController.text) ?? 0;
      b = double.tryParse(_bController.text) ?? 0;
      c = double.tryParse(_cController.text) ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Interaktiv Kvadrat Funksiya")),
      body: Column(
        children: [
          // Kirish qismi
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                _buildInput(_aController, "a"),
                const SizedBox(width: 8),
                _buildInput(_bController, "b"),
                const SizedBox(width: 8),
                _buildInput(_cController, "c"),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _updateGraph, child: const Icon(Icons.refresh)),
              ],
            ),
          ),

          // Grafik qismi
          Expanded(
            child: GestureDetector(
              onScaleStart: (details) {
                _baseScale = _scale;
              },
              onScaleUpdate: (details) {
                setState(() {
                  // Surish (Pan)
                  _offset += details.focalPointDelta;
                  // Kattalashtirish (Zoom)
                  _scale = (_baseScale * details.scale).clamp(5.0, 500.0);
                });
              },
              child: Container(
                color: Colors.grey[100],
                width: double.infinity,
                height: double.infinity,
                child: ClipRect(
                  child: CustomPaint(
                    painter: InteractiveGraphPainter(a, b, c, _scale, _offset),
                  ),
                ),
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.indigo.withOpacity(0.1),
            child: Text(
              "Masshtab: ${_scale.toStringAsFixed(1)} | Surish: x=${_offset.dx.toInt()}, y=${_offset.dy.toInt()}",
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInput(TextEditingController controller, String label) {
    return Expanded(
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      ),
    );
  }
}

class InteractiveGraphPainter extends CustomPainter {
  final double a, b, c, scale;
  final Offset offset;

  InteractiveGraphPainter(this.a, this.b, this.c, this.scale, this.offset);

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2 + offset.dx;
    final centerY = size.height / 2 + offset.dy;

    final axisPaint = Paint()..color = Colors.black..strokeWidth = 2;
    final gridPaint = Paint()..color = Colors.blueGrey.withOpacity(0.2)..strokeWidth = 1;
    final graphPaint = Paint()..color = Colors.red..style = PaintingStyle.stroke..strokeWidth = 3;

    // 1. To'r va Raqamlarni chizish (Dinamik)
    // Gorizontal va vertikal chiziqlar sonini ekran o'lchamiga qarab aniqlaymiz
    int rangeX = (size.width / scale).ceil() + 10;
    int rangeY = (size.height / scale).ceil() + 10;

    for (int i = -rangeX - (offset.dx / scale).toInt(); i <= rangeX - (offset.dx / scale).toInt(); i++) {
      double xPos = centerX + (i * scale);
      canvas.drawLine(Offset(xPos, 0), Offset(xPos, size.height), gridPaint);
      if (i != 0) _drawText(canvas, "$i", Offset(xPos - 5, centerY + 5));
    }

    for (int i = -rangeY + (offset.dy / scale).toInt(); i <= rangeY + (offset.dy / scale).toInt(); i++) {
      double yPos = centerY - (i * scale);
      canvas.drawLine(Offset(0, yPos), Offset(size.width, yPos), gridPaint);
      if (i != 0) _drawText(canvas, "$i", Offset(centerX + 8, yPos - 10));
    }

    // 2. O'qlarni chizish
    canvas.drawLine(Offset(0, centerY), Offset(size.width, centerY), axisPaint);
    canvas.drawLine(Offset(centerX, 0), Offset(centerX, size.height), axisPaint);

    // 3. Parabolani chizish
    Path path = Path();
    bool firstPoint = true;

    // Grafikni aniqroq chizish uchun ekran kengligi bo'yicha loop
    for (double px = 0; px <= size.width; px += 1) {
      double x = (px - centerX) / scale;
      double y = a * x * x + b * x + c;
      double py = centerY - (y * scale);

      if (firstPoint) {
        path.moveTo(px, py);
        firstPoint = false;
      } else {
        path.lineTo(px, py);
      }
    }
    canvas.drawPath(path, graphPaint);
  }

  void _drawText(Canvas canvas, String text, Offset offset) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: const TextStyle(color: Colors.grey, fontSize: 10)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant InteractiveGraphPainter oldDelegate) =>
      oldDelegate.a != a || oldDelegate.b != b || oldDelegate.c != c ||
          oldDelegate.scale != scale || oldDelegate.offset != offset;
}