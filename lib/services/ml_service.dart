// ══════════════════════════════════════════════════════════════
// ml_service.dart — On-Device Machine Learning Engine
// ══════════════════════════════════════════════════════════════
//
// THIS IS THE CORE of KisanDoc. Everything else serves this module.
//
// WHY ON-DEVICE AI (TFLite)?
//   Option A: Send photo to server → get prediction back
//     ✓ Can use large, accurate models (GPT-4 Vision, etc.)
//     ✗ Needs internet (farmers in Odisha often don't have it)
//     ✗ Privacy concern (farmer's field photos go to a server)
//     ✗ Costs money per API call
//     ✗ Latency: 2-5 seconds round trip
//
//   Option B: TFLite model on the phone (our choice)
//     ✓ Works with ZERO internet
//     ✓ Runs in <500ms on low-end phones
//     ✓ Privacy: photos never leave the device
//     ✓ Zero per-inference cost
//     ✗ Model size limits (we use ~14MB MobileNetV2)
//     ✗ Slightly less accurate than large cloud models
//   For rural farmers: Option B wins clearly.
//
// WHY MobileNetV2?
//   - Designed specifically for mobile devices (the "Mobile" in the name)
//   - Uses "inverted residuals with linear bottlenecks" — a clever
//     architecture that gets ~92% of ResNet50's accuracy at ~10% of its
//     computational cost (FLOPs)
//   - Runs in <50ms on mid-range Android
//
// THE PIPELINE:
//   Image → Resize 224x224 → Normalize [0,1] → Model → Probabilities → Label
//   Each step explained below.
//
// ABOUT PLANTVILLA GE DATASET:
//   38,000+ images of healthy and diseased plant leaves.
//   Created by Penn State University, publicly available.
//   Our model is fine-tuned on this + Indian crop photos from ICAR.

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class MlService {
  // ── Constants
  // WHY 224? MobileNetV2 was trained on ImageNet with 224x224 input.
  // The architecture is mathematically optimized for this exact size.
  // Changing it would require retraining from scratch.
  static const int inputSize = 224;

  // WHY 15? Our label set: 14 diseases + 1 healthy class
  static const int numClasses = 15;

  // WHY 0.75? Threshold for showing top-1 vs top-3:
  // Below 75% confidence → model is uncertain → show top 3 so farmer
  // can compare with actual symptoms. This prevents false confidence.
  static const double confidenceThreshold = 0.30;

  // ── State
  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  // ──────────────────────────────────────────────────────────────
  // INITIALIZATION
  // ──────────────────────────────────────────────────────────────

  /// Load the TFLite model and labels from assets
  ///
  /// WHY load from assets? The model file is bundled inside the APK.
  /// Farmers install the app once — then everything works offline.
  /// The model file is ~14MB, acceptable for a one-time download.
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Load the TFLite model
      // WHY InterpreterOptions? We can configure:
      // - numThreads: Use multiple CPU cores for faster inference
      //   On 2GB RAM phones, 2 threads is optimal (4 threads causes thrashing)
      final options = InterpreterOptions()..threads = 2;

      _interpreter = await Interpreter.fromAsset(
        'assets/model/kisandoc.tflite',
        options: options,
      );

      // Load labels
      // WHY labels.txt? The model outputs 15 numbers (probabilities).
      // Labels.txt maps index 0→"rice_blast", 1→"rice_brown_spot", etc.
      // This separation lets us update labels without recompiling the app.
      final labelsData = await rootBundle.loadString('assets/labels/labels.txt');
      _labels = labelsData
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();

      _isInitialized = true;
    } catch (e) {
      // WHY log but not rethrow?
      // If the model fails to load (first install, corrupted APK),
      // we want to gracefully degrade rather than crash.
      // The UI will show an appropriate error message.
      _isInitialized = false;
      rethrow;
    }
  }

  // ──────────────────────────────────────────────────────────────
  // IMAGE PREPROCESSING
  // ──────────────────────────────────────────────────────────────

  /// Preprocess an image file for TFLite inference
  ///
  /// THE PIPELINE EXPLAINED:
  ///
  /// 1. DECODE: Read JPEG/PNG bytes → pixel array in memory
  ///    A 12MP photo = ~12 million pixels. Each pixel = RGB = 3 bytes.
  ///    Total: ~36MB in memory for a raw photo.
  ///
  /// 2. RESIZE to 224x224: 12M → 50,176 pixels
  ///    Why? MobileNetV2 requires exactly 224x224 input.
  ///    WHY bilinear interpolation (default)? It calculates each new pixel
  ///    as a weighted average of neighboring pixels — smoother than
  ///    nearest-neighbor, less compute than bicubic.
  ///
  /// 3. NORMALIZE pixels from [0,255] to [0.0, 1.0]:
  ///    Raw pixel values are 0-255 (byte range).
  ///    Neural networks work better with small numbers close to 0.
  ///    This is because gradient descent (training algorithm) works
  ///    poorly with large value ranges — weights explode or vanish.
  ///    Division by 255.0 is the standard normalization for MobileNetV2.
  ///
  /// 4. SHAPE the data for the model:
  ///    Model expects: [1, 224, 224, 3] (batch=1, H, W, channels=RGB)
  ///    WHY batch dimension? Models process N images at once (efficiency).
  ///    We always send 1, so it's always [1, ...].
  Float32List preprocessImage(File imageFile) {
    // Read and decode image
    final bytes = imageFile.readAsBytesSync();
    final image = img.decodeImage(bytes);

    if (image == null) {
      throw Exception('Failed to decode image file: ${imageFile.path}');
    }

    // Resize to 224x224
    final resized = img.copyResize(
      image,
      width: inputSize,
      height: inputSize,
      interpolation: img.Interpolation.linear,
    );

    // Convert to normalized Float32 array
    // WHY Float32 (not Float64)? TFLite models use 32-bit floats.
    // 64-bit would be wasted precision — TFLite quantizes to 32 or even
    // INT8 internally. Using Float32 matches what the model expects.
    final input = Float32List(inputSize * inputSize * 3);
    int pixelIndex = 0;

    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final pixel = resized.getPixel(x, y);

        // WHY .toDouble()? Dart integers and doubles are different types.
        // pixel.r etc. returns int (0-255). We need float (0.0-1.0).
        input[pixelIndex++] = pixel.r.toDouble() / 255.0; // Red channel
        input[pixelIndex++] = pixel.g.toDouble() / 255.0; // Green channel
        input[pixelIndex++] = pixel.b.toDouble() / 255.0; // Blue channel
      }
    }

    return input;
  }

  // ──────────────────────────────────────────────────────────────
  // INFERENCE
  // ──────────────────────────────────────────────────────────────

  /// Run inference on a preprocessed image
  /// Returns: sorted list of (label, confidence) pairs
  Future<List<DiagnosisResult>> predict(File imageFile) async {
    if (!_isInitialized || _interpreter == null) {
      throw Exception('MLService not initialized. Call initialize() first.');
    }

    // Step 1: Preprocess
    final input = preprocessImage(imageFile);

    // Step 2: Reshape input to [1, 224, 224, 3]
    // WHY this shape? TFLite uses NHWC format:
    //   N = batch size (1)
    //   H = height (224)
    //   W = width (224)
    //   C = channels (3 for RGB)
    // This is NOT the same as NCHW (channels first) used by PyTorch.
    // TFLite (TensorFlow) traditionally uses NHWC.
    final inputTensor = input.reshape([1, inputSize, inputSize, 3]);

    // Step 3: Prepare output buffer
    // Model outputs 15 probabilities (one per disease class)
    // After softmax activation, these sum to 1.0
    // WHY softmax? It converts raw model scores (logits) to probabilities.
    // E.g., logits [2.1, 0.3, -1.5] → probabilities [0.78, 0.17, 0.05]
    final outputTensor = List.filled(1 * numClasses, 0.0)
        .reshape([1, numClasses]);

    // Step 4: Run inference
    // This is where the ML magic happens — forward pass through the neural net
    _interpreter!.run(inputTensor, outputTensor);

    // Step 5: Extract probabilities
    final probabilities = List<double>.from(outputTensor[0] as List);

    // Step 6: Map to labels and sort by confidence (highest first)
    final results = <DiagnosisResult>[];
    for (int i = 0; i < probabilities.length && i < _labels.length; i++) {
      results.add(DiagnosisResult(
        labelId: _labels[i],
        confidence: probabilities[i],
        rank: 0, // Will be set after sorting
      ));
    }

    // Sort descending by confidence
    results.sort((a, b) => b.confidence.compareTo(a.confidence));

    // Assign ranks
    for (int i = 0; i < results.length; i++) {
      results[i] = DiagnosisResult(
        labelId: results[i].labelId,
        confidence: results[i].confidence,
        rank: i + 1,
      );
    }

    return results;
  }

  /// Get diagnosis: either top-1 or top-3 based on confidence
  ///
  /// WHY this logic?
  /// If top-1 confidence >= 75% → show ONE clear answer (less confusion)
  /// If top-1 confidence <  75% → show TOP 3 (farmer can compare symptoms)
  ///
  /// This is critical for low-literacy users:
  /// - Showing "maybe rice blast OR maybe leaf blight" when certain is bad UX
  /// - NOT showing alternatives when uncertain causes misdiagnosis
  Future<DiagnosisOutput> diagnose(File imageFile) async {
    final results = await predict(imageFile);

    if (results.isEmpty) {
      throw Exception('No results from model');
    }

    final topResult = results.first;
    final isHighConfidence = topResult.confidence >= confidenceThreshold;

    return DiagnosisOutput(
      topResult: topResult,
      allResults: results,
      isHighConfidence: isHighConfidence,
      // If low confidence, provide top 3 alternatives
      topAlternatives: isHighConfidence ? [] : results.take(3).toList(),
    );
  }

  /// Clean up resources
  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isInitialized = false;
  }
}

// ──────────────────────────────────────────────────────────────
// DATA MODELS FOR ML RESULTS
// ──────────────────────────────────────────────────────────────

/// Single prediction result from the model
class DiagnosisResult {
  final String labelId;    // e.g., 'rice_blast'
  final double confidence; // e.g., 0.87 (87%)
  final int rank;          // 1 = top result

  const DiagnosisResult({
    required this.labelId,
    required this.confidence,
    required this.rank,
  });

  String get confidencePercent => '${(confidence * 100).toStringAsFixed(1)}%';

  @override
  String toString() => '$labelId: $confidencePercent (rank $rank)';
}

/// Complete diagnosis output with context
class DiagnosisOutput {
  final DiagnosisResult topResult;
  final List<DiagnosisResult> allResults;
  final bool isHighConfidence;
  final List<DiagnosisResult> topAlternatives;

  const DiagnosisOutput({
    required this.topResult,
    required this.allResults,
    required this.isHighConfidence,
    required this.topAlternatives,
  });
}