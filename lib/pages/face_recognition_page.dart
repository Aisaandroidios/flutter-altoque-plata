import 'package:permission_handler/permission_handler.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:altoqueplata/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../common/userDataHelper.dart';


class FaceRecognitionPage extends StatefulWidget {
  const FaceRecognitionPage({super.key});

  @override
  _FaceRecognitionPageState createState() => _FaceRecognitionPageState();
}

class _FaceRecognitionPageState extends State<FaceRecognitionPage> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  bool isLoading = false;
  bool isCameraInitialized = false;
  bool isPermissionGranted = false;
  String? base64Image;

  static DateTime? _lastConfirmTime;

  static const Duration _cooldown = Duration(seconds: 5);

  @override
  void initState() {
    super.initState();
    setState(() {
      isPermissionGranted = false;
    });
  }

  void _onPermissionGranted() {
    setState(() {
      isPermissionGranted = true;
    });
    _initializeCamera();
  }
  Future<void> _initializeCamera() async {
    // await AnalyticsService.checkInWithGeolocator('KYC_Office');

    PermissionStatus status = await Permission.camera.request();
    if (status.isGranted) {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        final firstCamera = cameras.first;
        _controller = CameraController(
          firstCamera,
          ResolutionPreset.high,
        );

        _initializeControllerFuture = _controller.initialize();
        _initializeControllerFuture.then((_) {
          setState(() {
            isCameraInitialized = true;
          });
        }).catchError((e) {
          setState(() {
            isCameraInitialized = false;
          });
          _showErrorDialog("Error initializing camera, please try again.");
        });
      } else {
        setState(() {
          isCameraInitialized = false;
        });
        _showErrorDialog("No cameras were found available.");
      }
    } else {
      _showErrorDialog("No permissions were granted to use the camera, please enable permissions.");
    }
  }
  //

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

  Future<void> _takePicture() async {
    try {
      if (!_controller.value.isInitialized) return;

      final image = await _controller.takePicture();
      final bytes = await image.readAsBytes();
      base64Image = base64Encode(bytes);

      await _submitPhoto(base64Image!);
    } catch (e) {

      _showErrorDialog("Error taking photo, please try again.");
    }
  }

  Future<Uint8List> _compressImage(Uint8List imageBytes) async {
    // Decode the image
    img.Image? image = img.decodeImage(imageBytes);
    if (image == null) return imageBytes;

    // int maxWidth = 1024;
    // int maxHeight = 512;
    // if (image.width > maxWidth || image.height > maxHeight) {
    //   image = img.copyResize(image, width: maxWidth, height: maxHeight, interpolation: img.Interpolation.linear);
    // }
    return Uint8List.fromList(img.encodeJpg(image, quality: 85));
  }

  Future<void> _submitPhoto(String base64Image) async {
    final now = DateTime.now();
    if (_lastConfirmTime != null && now.difference(_lastConfirmTime!) < _cooldown) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    final headers = await RequestHeaders.commonFileUploadHeaders;
    Uint8List imageBytes = base64Decode(base64Image);
    Uint8List compressedBytes = await _compressImage(imageBytes);
    final formData = FormData.fromMap({
      'multipartFile': MultipartFile.fromBytes(
        compressedBytes,
        filename: 'photo.jpg',
      ),
    });

    try {
      final dio = Dio();
      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.uploadImage}',
        data: formData,
        options: Options(
          headers: headers,
        ),
      );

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
          'message': response.data['msg'] ?? 'Error al subir la foto',
          'url': null,
        });
      }
    } catch (e) {

      _showErrorDialog("Error uploading photo, please try again.");
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // AnalyticsService.logScreenView('KYC_face_recognition_page_${UserDataHelper.getPhoneNumber()}');
    return Scaffold(
      // appBar: AppBar(title: Text("Autenticación Facial")),
      appBar: AppBar(title: Text("Facial recognition",
        style: TextStyle(color: AppColors.white, fontSize: 20)),
        backgroundColor: AppColors.primaryColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: ListView(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  isPermissionGranted
                      ? 'Please look into the camera to authenticate.'
                      : 'To continue with facial authentication, we need access to your camera. Do you want to allow it?',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: AppColors.textPrimary),
                ),
              ),
              if (isCameraInitialized)
                FutureBuilder<void>(
                  future: _initializeControllerFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.done) {
                      return CameraPreview(_controller);
                    } else {
                      return Center(child: CircularProgressIndicator());
                    }
                  },
                ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(bottom: 40, left: 30, right: 30),
                child: ElevatedButton(
                  onPressed: isPermissionGranted && !isLoading ? _takePicture : _onPermissionGranted,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    padding: EdgeInsets.symmetric(vertical: 12),
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  child: isLoading
                      ? CircularProgressIndicator()
                      : Text( isPermissionGranted ? 'Click to authenticate' : 'Allow access to the camera',
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),

    );
  }
}