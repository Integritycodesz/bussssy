import 'dart:io';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceDetectionService {
  late FaceDetector _faceDetector;

  FaceDetectionService() {
    // Configure detector for performance (fast mode)
    final options = FaceDetectorOptions(
      performanceMode: FaceDetectorMode.fast,
      enableLandmarks: false,
      enableContours: false,
      enableClassification: false, // Set to true if we want to detect eyes open (liveness)
    );
    _faceDetector = FaceDetector(options: options);
  }

  Future<bool> hasFace(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final List<Face> faces = await _faceDetector.processImage(inputImage);

      if (faces.isEmpty) {
        print('No face detected.');
        return false;
      }

      if (faces.length > 1) {
        print('Multiple faces detected. Please capture only one student.');
        // Depending on requirements, we might allow this or not.
        // For individual attendance, usually 1 face.
        return true; 
      }

      print('Face detected successfully.');
      return true;
    } catch (e) {
      print('Face detection failed: $e');
      return false;
    }
  }

  void dispose() {
    _faceDetector.close();
  }
}
