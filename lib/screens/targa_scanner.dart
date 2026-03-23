import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class TargaScanner extends StatefulWidget {
  @override
  _TargaScannerState createState() => _TargaScannerState();
}

class _TargaScannerState extends State<TargaScanner>
    with SingleTickerProviderStateMixin {
  CameraController? controller;
  final textRecognizer = TextRecognizer();

  bool isProcessing = false;
  bool foundPlate = false;
  String status = "Inquadra la targa";

  late AnimationController animController;

  @override
  void initState() {
    super.initState();
    initCamera();

    animController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  Future<void> initCamera() async {
    final cameras = await availableCameras();

    final backCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
    );

    controller = CameraController(
      backCamera,
      ResolutionPreset.medium, // ⚡ più veloce
      enableAudio: false,
    );

    await controller!.initialize();

    if (!mounted) return;
    setState(() {});

    Future.delayed(Duration(milliseconds: 800), autoScan);
  }

  String normalizePlate(String text) {
    return text.replaceAll(RegExp(r'[^A-Z0-9]'), '').toUpperCase();
  }

  bool isItalianPlate(String text) {
    if (text.length != 7) return false;

    final c = text.split('');

    return RegExp(r'[A-Z]').hasMatch(c[0]) &&
        RegExp(r'[A-Z]').hasMatch(c[1]) &&
        RegExp(r'[0-9]').hasMatch(c[2]) &&
        RegExp(r'[0-9]').hasMatch(c[3]) &&
        RegExp(r'[0-9]').hasMatch(c[4]) &&
        RegExp(r'[A-Z]').hasMatch(c[5]) &&
        RegExp(r'[A-Z]').hasMatch(c[6]);
  }

  String fixOCR(String text) {
    final chars = text.split('');

    for (int i in [0, 1, 5, 6]) {
      chars[i] = chars[i]
          .replaceAll('0', 'O')
          .replaceAll('1', 'I')
          .replaceAll('8', 'B');
    }

    for (int i in [2, 3, 4]) {
      chars[i] = chars[i]
          .replaceAll('O', '0')
          .replaceAll('I', '1')
          .replaceAll('B', '8');
    }

    return chars.join();
  }

  Future<void> autoScan() async {
    while (!foundPlate && mounted) {
      await scanOCR();
      await Future.delayed(Duration(milliseconds: 600));
    }
  }

  Future<void> scanOCR() async {
    if (isProcessing || foundPlate) return;

    isProcessing = true;

    try {
      final picture = await controller!.takePicture();

      final inputImage = InputImage.fromFilePath(picture.path);

      final recognizedText =
          await textRecognizer.processImage(inputImage);

      for (final block in recognizedText.blocks) {
        for (final line in block.lines) {
          final normalized = normalizePlate(line.text);

          for (int i = 0; i <= normalized.length - 7; i++) {
            final candidate = normalized.substring(i, i + 7);
            final fixed = fixOCR(candidate);

            if (isItalianPlate(fixed)) {
              foundPlate = true;

              setState(() {
                status = "Targa trovata: $fixed";
              });

              animController.stop();

              HapticFeedback.heavyImpact();

              await Future.delayed(Duration(milliseconds: 500));

              if (mounted) {
                Navigator.pop(context, fixed);
              }

              return;
            }
          }
        }
      }
    } catch (e) {
      print("ERRORE: $e");
    }

    isProcessing = false;
  }

  @override
  void dispose() {
    controller?.dispose();
    textRecognizer.close();
    animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("Scanner targa PRO"),
        backgroundColor: Colors.black,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          CameraPreview(controller!),

          Container(
            color: Colors.black.withOpacity(0.4),
          ),

          Center(
            child: AnimatedBuilder(
              animation: animController,
              builder: (_, __) {
                return Container(
                  width: 260,
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: foundPlate
                          ? Colors.green
                          : Colors.yellow.withOpacity(animController.value),
                      width: 3,
                    ),
                  ),
                );
              },
            ),
          ),

          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                status,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  backgroundColor: Colors.black54,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}