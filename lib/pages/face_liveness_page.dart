import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../common/userDataHelper.dart';
import '../services/startup_config_api_service.dart';

import '../utils/app_colors.dart';

class FaceLivenessPage extends StatefulWidget {
  final List<String> faceLiveSteps;
  const FaceLivenessPage({Key? key, required this.faceLiveSteps}) : super(key: key);

  @override
  _FaceLivenessPageState createState() => _FaceLivenessPageState();
}

class _FaceLivenessPageState extends State<FaceLivenessPage> {
  static const platform = MethodChannel('com.example.face_liveness/channel');
  List<String> _imagePaths = [];
  bool _isDetecting = false;
  String _status = "After placing the face completely in the circle, click the Photograph button";
  static DateTime? _lastConfirmTime;
  static const Duration _cooldown = Duration(seconds: 5);
  bool _hasCameraPermission = false;

  @override
  void initState() {
    super.initState();
    _checkCameraPermission();
  }

  Future<void> _checkCameraPermission() async {
    var status = await Permission.camera.status;
    if (status.isGranted) {
      setState(() {
        _hasCameraPermission = true;
      });
    } else {
      status = await Permission.camera.request();
      if (status.isGranted) {
        setState(() {
          _hasCameraPermission = true;
        });
      } else {
        setState(() {
          _status = "Camera permission denied. Enable it in Settings.";
        });
        _showPermissionDialog();
      }
    }
  }


  Future<void> _startFaceDetection() async {
    if (!_hasCameraPermission) {
      _showPermissionDialog();
      return;
    }
    setState(() {
      _isDetecting = true;
      _status = "Starting detection...";
      _imagePaths.clear();
    });

    try {
      final List<dynamic> result = await platform
          .invokeMethod('startFaceDetection', {'actions': widget.faceLiveSteps})
          .timeout(Duration(seconds: 30), onTimeout: () {
        throw PlatformException(code: 'TIMEOUT', message: 'Face detection timed out.');
      });

      if (result.isEmpty) {
        setState(() {
          _isDetecting = false;
          _status = "Face detection failed. Please try again.";
        });
        _showErrorDialog("Face detection failed. Ensure your face is within the circle and try again.");
        return;
      }

      setState(() {
        _isDetecting = false;
        _imagePaths = List<String>.from(result);
        _status = "After placing the face completely in the circle, click the Photograph button";
      });

      if (_imagePaths.isNotEmpty) {
        await _submitPhoto(_imagePaths.first);
      }
    } on PlatformException catch (e) {
      setState(() {
        _isDetecting = false;
        _status = "Error: '${e.message}'";
      });
      _showErrorDialog("Failed to perform facial liveness detection, please try again..");
    }
  }

  Future<void> _submitPhoto(String imagePath) async {
    final now = DateTime.now();
    if (_lastConfirmTime != null && now.difference(_lastConfirmTime!) < _cooldown) {
      return;
    }
    _lastConfirmTime = now;

    setState(() {
      _isDetecting = true;
      _status = "Uploading image...";
    });

    try {
      final headers = await RequestHeaders.commonFileUploadHeaders;
      final fileBytes = await File(imagePath).readAsBytes();
      final base64Image = base64Encode(fileBytes);

      final formData = FormData.fromMap({
        'multipartFile': MultipartFile.fromBytes(
          fileBytes,
          filename: 'photo.jpg',
        ),
      });

      final dio = Dio();
      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.uploadImage}',
        data: formData,
        options: Options(
          headers: headers,
        ),
      );

      setState(() {
        _isDetecting = false;
      });

      if (response.statusCode == 200 && response.data['code'] == 200) {
        String url = response.data['data']['url'];
        Navigator.pop(context, {
          'isSuccess': true,
          'message': response.data['msg'],
          'url': url,
        });
      } else {
        Navigator.pop(context, {
          'isSuccess': false,
          'message': response.data['msg'] ?? 'Error uploading image',
          'url': null,
        });
      }
    } catch (e) {
      setState(() {
        _isDetecting = false;
        _status = "Error uploading image";
      });
      _showErrorDialog("Error uploading image, Please try again.");
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Error"),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: Text("Accept"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Permission required"),
          content: Text("Camera permission is required to continue. Please enable it in Settings.."),
          actions: <Widget>[
            TextButton(
              child: Text("Cancel"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text("Go to Settings"),
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // AnalyticsService.logScreenView('KYC_face_liveness_page_${UserDataHelper.getPhoneNumber()}');
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          SafeArea(
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.0),
                  child: Text(
                    'Facial verification',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 80),
                SizedBox(
                  width: 154,
                  height: 154,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        painter: FaceGridPainter(),
                        child: Container(),
                      ),
                      AnimatedOrbitingDots(),
                      Image.asset(
                        'assets/images/rapc_im_body_flag_face.png',
                        width: 154,
                        height: 154,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Text(
                    _status,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: SizedBox(
                    width: 340,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: _isDetecting
                          ? null
                          : _hasCameraPermission
                          ? _startFaceDetection
                          : _checkCameraPermission,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Text(
                        _hasCameraPermission
                            ? (_isDetecting ? 'Processing...' : 'start')
                            : 'Request permission',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_isDetecting)
            const Center(
              child: CircularProgressIndicator(),
            ),
          // Back button
          Positioned(
            top: 16,
            left: 16,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}


class FaceGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;


    canvas.drawCircle(center, radius, paint);


    paint.strokeWidth = 1.0;
    canvas.drawLine(
      Offset(center.dx - radius / 2, center.dy),
      Offset(center.dx + radius / 2, center.dy),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - radius / 2),
      Offset(center.dx, center.dy + radius / 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AnimatedOrbitingDots extends StatefulWidget {
  @override
  _AnimatedOrbitingDotsState createState() => _AnimatedOrbitingDotsState();
}

class _AnimatedOrbitingDotsState extends State<AnimatedOrbitingDots> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _animation = CurvedAnimation(parent: _controller, curve: Curves.linear);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          painter: OrbitingDotsPainter(_animation.value),
          size: const Size(154, 154),
        );
      },
    );
  }
}

class OrbitingDotsPainter extends CustomPainter {
  final double animationValue;

  OrbitingDotsPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 60.0;
    const dotRadius = 4.0;
    const dotCount = 8;

    for (int i = 0; i < dotCount; i++) {
      final angle = (2 * 3.14159 * i / dotCount) + (animationValue * 2 * 3.14159);
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);
      canvas.drawCircle(Offset(x, y), dotRadius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}