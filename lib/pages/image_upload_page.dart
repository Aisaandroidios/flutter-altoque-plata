import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:dio/dio.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';
import '../basa/constant/request_headers.dart';
import '../basa/constant/api_urls.dart';
import '../common/snackBarHelper.dart';
import '../utils/app_colors.dart';

class ImageUploadPage extends StatefulWidget {
  final String type;
  const ImageUploadPage({Key? key, required this.type}) : super(key: key);

  @override
  _ImageUploadPageState createState() => _ImageUploadPageState();
}

class _ImageUploadPageState extends State<ImageUploadPage> {
  bool isLoading = false;
  bool isPickingImage = false;
  Uint8List? imageBytes;
  late Dio dio;
  static DateTime? _lastConfirmTime;
  static const Duration _cooldown = Duration(seconds: 5);

  @override
  void initState() {
    super.initState();
    dio = Dio();
  }

  Future<void> _showImageSourceDialog() async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 0),
          title: const Text('Please select', style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text('Choose how you want to upload the image'),
          actions: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _checkGalleryPermissionAndPick();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Upload from gallery', style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        _checkCameraPermissionAndNavigate();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Take a photo', style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _checkCameraPermissionAndNavigate() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      _navigateToCameraScreen();
    } else {
      SnackBarHelper.showSnackBar( 'Camera permission denied');
    }
  }

  Future<void> _checkGalleryPermissionAndPick() async {
    final status = await Permission.photos.request();
    if (status.isGranted || status.isLimited) {
      _pickImage();
    } else {
      SnackBarHelper.showSnackBar( 'Gallery permission denied. Please enable it in settings.');
      await openAppSettings();
    }
  }

  Future<void> _navigateToCameraScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CameraScreen()),
    );
    if (result != null) {
      final bytes = result as Uint8List;
      setState(() {
        imageBytes = bytes;
      });
      _uploadImageFromBytes(bytes);
    }
  }

  Future<void> _pickImage() async {
    if (isPickingImage) return;
    setState(() => isPickingImage = true);
    try {
      final picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();

        setState(() {
          imageBytes = bytes;
        });
        _uploadImageFromBytes(bytes);
        // setState(() {
        //   imageBytes = bytes;
        // });
        // _uploadImageFromBytes(bytes);
      } else {
        SnackBarHelper.showSnackBar( 'No photo was selected.');
      }
    } finally {
      setState(() => isPickingImage = false);
    }
  }

  Future<Uint8List> _compressImage(Uint8List bytes) async {
    final img.Image? image = img.decodeImage(bytes);
    if (image == null) return bytes;
    return Uint8List.fromList(img.encodeJpg(image, quality: 85));
  }

  Future<void> _uploadImageFromBytes(Uint8List bytes) async {
    final now = DateTime.now();
    if (_lastConfirmTime != null && now.difference(_lastConfirmTime!) < _cooldown) return;
    _lastConfirmTime = now;
    setState(() => isLoading = true);
    try {
      final headers = await RequestHeaders.commonFileUploadHeaders;
      final String typeParam = widget.type == 'FRONT' ? 'FRONT' : 'BACK';
      final Uint8List compressed = await _compressImage(bytes);
      final formData = FormData.fromMap({
        'multipartFile': MultipartFile.fromBytes(compressed, filename: 'photo.jpg'),
      });
      final response = await dio.post(
        '${ApiUrls.services}${ApiUrls.ocrUrl}?type=$typeParam',
        data: formData,
        options: Options(headers: headers),
      );
      if (response.statusCode == 200 && response.data['code'] == 200) {
        final data = response.data['data'];
        final url = data['url'];
        SnackBarHelper.showSnackBar( response.data['msg'] ?? 'Success');
        Navigator.pop(context, {'isSuccess': true, 'message': response.data['msg'], 'data': data, 'url': url});
      } else {
        SnackBarHelper.showSnackBar( response.data['msg'] ?? 'Error');
        Navigator.pop(context, {'isSuccess': false, 'message': response.data['msg'] ?? 'Unknown error', 'data': null});
      }
    } catch (e) {
      Navigator.pop(context, {'isSuccess': false, 'message': 'Error: $e', 'data': null});
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<Uint8List> _cropToFrame(Uint8List bytes, double frameWidth, double frameHeight) async {
    final img.Image? image = img.decodeImage(bytes);
    if (image == null) return bytes;

    final imageAspectRatio = image.width / image.height;
    final frameAspectRatio = frameWidth / frameHeight;

    double cropWidth, cropHeight;
    if (imageAspectRatio > frameAspectRatio) {
      cropHeight = image.height.toDouble();
      cropWidth = cropHeight * frameAspectRatio;
    } else {
      cropWidth = image.width.toDouble();
      cropHeight = cropWidth / frameAspectRatio;
    }

    final x = (image.width - cropWidth) / 2;
    final y = (image.height - cropHeight) / 2;

    final cropped = img.copyCrop(
      image,
      x: x.toInt(),
      y: y.toInt(),
      width: cropWidth.toInt(),
      height: cropHeight.toInt(),
    );

    return Uint8List.fromList(img.encodeJpg(cropped));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal information', style: TextStyle(color: Colors.white, fontSize: 20)),
        backgroundColor: AppColors.primaryColor,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
      ),
      body: Container(
        color: const Color(0xFFF4F4F4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _showImageSourceDialog,
              child: Container(
                width: 340,
                height: 242,
                decoration: BoxDecoration(border: Border.all(color: const Color(0xFFDDE6F2)), borderRadius: BorderRadius.circular(10)),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(width: 320, height: 220, color: const Color(0xFFFDFFF9)),
                    if (imageBytes != null)
                      Image.memory(imageBytes!, width: 320, height: 220, fit: BoxFit.cover),
                    if (imageBytes == null)
                      const Icon(Icons.camera_alt, size: 90, color: AppColors.primaryColor),
                    if (isLoading)
                      const CircularProgressIndicator(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text('Upload your ID photo', style: TextStyle(fontSize: 12, color: AppColors.textPrimary)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    Padding(padding: const EdgeInsets.all(8.0), child: Image.asset('assets/images/picture.png', width: 58, height: 58)),
                    const SizedBox(height: 8),
                    const SizedBox(width: 98, child: Text('1.ID photos must be clear and well lit.', style: TextStyle(fontSize: 12), textAlign: TextAlign.left)),
                  ],
                ),
                Column(
                  children: [
                    Padding(padding: const EdgeInsets.all(8.0), child: Image.asset('assets/images/profile.png', width: 58, height: 58)),
                    const SizedBox(height: 8),
                    const SizedBox(width: 98, child: Text('2.Do not use other people\'s ID photos', style: TextStyle(fontSize: 12), textAlign: TextAlign.left)),
                  ],
                ),
              ],
            ),
            const Spacer(),
            if (imageBytes != null && !isLoading)
              Padding(
                padding: const EdgeInsets.only(top: 5, bottom: 20),
                child: GestureDetector(onTap: _showImageSourceDialog, child: const Text('Take another photo', style: TextStyle(color: Color(0xFF00CC66), fontSize: 16))),
              ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class CameraScreen extends StatefulWidget {
  const CameraScreen({Key? key}) : super(key: key);
  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  double? _previewAspectRatio;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    _controller = CameraController(cameras.first, ResolutionPreset.high, enableAudio: false);
    _initializeControllerFuture = _controller!.initialize().then((_) {
      _previewAspectRatio = _controller!.value.aspectRatio;
      setState(() {});
    });
  }

  Future<void> _captureImage() async {
    await _initializeControllerFuture;
    final file = await _controller!.takePicture();
    final bytes = await file.readAsBytes();
    final croppedBytes = _cropImage(bytes);
    Navigator.pop(context, croppedBytes);
  }

  Uint8List _cropImage(Uint8List bytes) {
    final img.Image? image = img.decodeImage(bytes);
    if (image == null) return bytes;

    const frameWidth = 320.0;
    const frameHeight = 220.0;
    final previewAspectRatio = _previewAspectRatio ?? 1.0;

    double cropWidth, cropHeight;
    if (previewAspectRatio > frameWidth / frameHeight) {
      cropHeight = image.height.toDouble();
      cropWidth = cropHeight * (frameWidth / frameHeight);
    } else {
      cropWidth = image.width.toDouble();
      cropHeight = cropWidth / (frameWidth / frameHeight);
    }

    final x = (image.width - cropWidth) / 2;
    final y = (image.height - cropHeight) / 2;

    final cropped = img.copyCrop(
        image, x: x.toInt(), y: y.toInt(),
        width: cropWidth.toInt(), height: cropHeight.toInt());

    return Uint8List.fromList(img.encodeJpg(cropped));
  }

  @override
  Widget build(BuildContext context) {
    const frameWidth = 320.0;
    const frameHeight = 220.0;

    return Scaffold(
      appBar: AppBar(
        title: Text('Take a photo', style: const TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: frameWidth,
              height: frameHeight,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white70, width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRect(
                child: FutureBuilder<void>(
                  future: _initializeControllerFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.done) {
                      return OverflowBox(
                        maxWidth: double.infinity,
                        maxHeight: double.infinity,
                        alignment: Alignment.center,
                        child: FittedBox(
                          fit: BoxFit.cover,
                          child: SizedBox(
                            width: frameWidth,
                            height: frameHeight * _controller!.value.aspectRatio,
                            child: CameraPreview(_controller!),
                          ),
                        ),
                      );
                    } else {
                      return const Center(child: CircularProgressIndicator());
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            IconButton(
              icon: const Icon(Icons.camera_alt, size: 60, color: Colors.white),
              onPressed: _captureImage,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}