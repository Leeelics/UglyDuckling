import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:math';
import 'package:intl/intl.dart';
import 'dart:async';

// 定义动作阶段枚举
enum ExercisePhase {
  down,   // 手臂放下状态
  up,     // 手臂抬起状态
  completed // 完成一个完整动作
}

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key});

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  CameraController? _cameraController;
  final PoseDetector _poseDetector = PoseDetector(options: PoseDetectorOptions());
  bool _isDetecting = false;
  bool _isProcessing = true; // 初始状态设为true，确保图像流一开始就被处理
  int _count = 0;
  String _feedback = '准备开始...';
  bool _isInitialized = false;
  
  // 新增状态变量
  ExercisePhase _currentPhase = ExercisePhase.down;
  Timer? _stabilityTimer;
  bool _isStable = false;
  Pose? _latestPose;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      setState(() {
        _feedback = '需要相机权限';
      });
      return;
    }

    try {
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await _cameraController!.initialize();

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _startImageStream();
      }
    } catch (e) {
      setState(() {
        _feedback = '相机初始化失败: $e';
      });
    }
  }

  void _startImageStream() {
    _cameraController?.startImageStream((CameraImage image) {
      if (!_isDetecting) {
        _isDetecting = true;
        // 使用Future避免阻塞主线程
        Future(() => _processCameraImage(image));
      }
    });
  }

  Future<void> _processCameraImage(CameraImage image) async {
    try {
      final bytes = image.planes[0].bytes;

      final Size imageSize = Size(
        image.width.toDouble(),
        image.height.toDouble(),
      );

      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: InputImageMetadata(
          size: imageSize,
          rotation: InputImageRotation.rotation0deg,
          format: InputImageFormatValue.fromRawValue(image.format.raw) ?? InputImageFormat.yuv420,
          bytesPerRow: image.planes[0].bytesPerRow,
        ),
      );

      final poses = await _poseDetector.processImage(inputImage);

      if (poses.isNotEmpty) {
        setState(() {
          _latestPose = poses.first;
        });
        _analyzePose(poses.first);
      }
    } catch (e) {
      // 向用户显示错误信息
      if (mounted) {
        setState(() {
          _feedback = '检测出错，请调整姿势或光线';
        });
      }
      // 打印日志到控制台
      print('Pose detection error: $e');
    } finally {
      _isDetecting = false;
    }
  }

  void _analyzePose(Pose pose) {
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder];
    final leftWrist = pose.landmarks[PoseLandmarkType.leftWrist];
    final rightWrist = pose.landmarks[PoseLandmarkType.rightWrist];

    if (leftShoulder == null || rightShoulder == null ||
        leftWrist == null || rightWrist == null) {
      return;
    }

    // 计算肩膀宽度作为参考（相对比例）
    final shoulderWidth = (rightShoulder.x - leftShoulder.x).abs();
    // 使用肩膀宽度的一定比例作为阈值（如1/3）
    final armUpThreshold = shoulderWidth / 3;
    
    // 使用相对比例判断手臂是否抬起
    final leftArmUp = leftWrist.y < leftShoulder.y - armUpThreshold;
    final rightArmUp = rightWrist.y < rightShoulder.y - armUpThreshold;
    final bothArmsUp = leftArmUp && rightArmUp;
    
    // 姿态稳定性判断
    if (bothArmsUp) {
      if (!_isStable) {
        _stabilityTimer?.cancel();
        _stabilityTimer = Timer(const Duration(milliseconds: 500), () {
          if (mounted) {
            setState(() {
              _isStable = true;
              // 只有稳定后才更新动作阶段
              if (_currentPhase == ExercisePhase.down) {
                _currentPhase = ExercisePhase.up;
                _feedback = '很好！保持住';
              }
            });
          }
        });
      }
    } else {
      _stabilityTimer?.cancel();
      _isStable = false;
    }
    
    // 完整动作循环检测
    switch (_currentPhase) {
      case ExercisePhase.down:
        // 等待稳定性判断
        break;
      case ExercisePhase.up:
        if (!bothArmsUp && _isStable) {
          _currentPhase = ExercisePhase.completed;
          _count++;
          _feedback = '完成一次！继续';
          _saveProgress();
          // 短暂延迟后重置阶段
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              setState(() {
                _currentPhase = ExercisePhase.down;
                _isStable = false;
              });
            }
          });
        }
        break;
      case ExercisePhase.completed:
        // 等待重置
        break;
    }
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final totalCount = (prefs.getInt('total_count') ?? 0) + 1;
    await prefs.setInt('total_count', totalCount);

    final todayCount = (prefs.getInt('today_count') ?? 0) + 1;
    await prefs.setInt('today_count', todayCount);
    await prefs.setString('last_date', today);

    await prefs.setInt('history_$today', todayCount);
  }

  @override
  void dispose() {
    _stabilityTimer?.cancel();
    _isProcessing = false;
    _cameraController?.stopImageStream();
    _cameraController?.dispose();
    _poseDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            if (_isInitialized && _cameraController != null)
              Center(
                child: AspectRatio(
                  aspectRatio: _cameraController!.value.aspectRatio,
                  child: Stack(
                    children: [
                      CameraPreview(_cameraController!),
                      // 添加姿态可视化层
                      if (_latestPose != null)
                        Positioned.fill(
                          child: CustomPaint(
                            painter: PosePainter(_latestPose!),
                          ),
                        ),
                    ],
                  ),
                ),
              )
            else
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            Positioned(
              top: 16,
              left: 16,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 32),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  '$_count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 100,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      _feedback,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _isProcessing = !_isProcessing;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isProcessing ? Colors.red : Colors.green,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: Text(
                      _isProcessing ? '暂停' : '开始',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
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

// 自定义绘制器，用于实时姿态可视化
class PosePainter extends CustomPainter {
  final Pose pose;
  PosePainter(this.pose);
  
  @override
  void paint(Canvas canvas, Size size) {
    // 绘制关键点和连线
    final paint = Paint()
      ..color = Colors.green
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    
    final pointPaint = Paint()
      ..color = Colors.red
      ..strokeWidth = 5
      ..style = PaintingStyle.fill;
    
    // 绘制主要骨骼连线
    void drawLine(PoseLandmarkType from, PoseLandmarkType to) {
      final p1 = pose.landmarks[from];
      final p2 = pose.landmarks[to];
      if (p1 != null && p2 != null) {
        canvas.drawLine(
          Offset(p1.x, p1.y),
          Offset(p2.x, p2.y),
          paint,
        );
      }
    }
    
    // 绘制关键点
    void drawPoint(PoseLandmarkType type) {
      final point = pose.landmarks[type];
      if (point != null) {
        canvas.drawCircle(
          Offset(point.x, point.y),
          5,
          pointPaint,
        );
      }
    }
    
    // 绘制手臂骨骼
    drawLine(PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow);
    drawLine(PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist);
    drawLine(PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow);
    drawLine(PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist);
    
    // 绘制肩膀和手腕关键点
    drawPoint(PoseLandmarkType.leftShoulder);
    drawPoint(PoseLandmarkType.rightShoulder);
    drawPoint(PoseLandmarkType.leftWrist);
    drawPoint(PoseLandmarkType.rightWrist);
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
