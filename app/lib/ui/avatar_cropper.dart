import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'theme.dart';

/// 头像裁剪：圆形取景，拖拽移动、双指缩放（微信/QQ 风格）。
/// 返回裁剪好的正方形 PNG 的 base64；用户取消返回 null。
class AvatarCropperPage extends StatefulWidget {
  final Uint8List sourceBytes;
  const AvatarCropperPage({super.key, required this.sourceBytes});

  @override
  State<AvatarCropperPage> createState() => _AvatarCropperPageState();
}

class _AvatarCropperPageState extends State<AvatarCropperPage> {
  ui.Image? _image;
  ui.Codec? _codec;
  bool _ready = false;
  String? _error;

  // 取景框边长（正方形视口）
  double _box = 0;
  // 缩放：图片显示宽度 = 原始宽 * _scale。_baseScale 为“刚好盖满”时的缩放。
  double _baseScale = 1;
  double _scale = 1;
  // 图片左上角相对取景框左上角的偏移
  Offset _pos = Offset.zero;

  // 手势起始状态
  double _startScale = 1;
  Offset _startPos = Offset.zero;
  Offset _startFocal = Offset.zero;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  Future<void> _decode() async {
    try {
      final codec = await ui.instantiateImageCodec(widget.sourceBytes);
      _codec = codec;
      final frame = await codec.getNextFrame();
      if (!mounted) {
        frame.image.dispose();
        return;
      }
      setState(() {
        _image?.dispose();
        _image = frame.image;
        _ready = true;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '图片解析失败：$e');
    }
  }

  @override
  void dispose() {
    _image?.dispose();
    _codec?.dispose();
    super.dispose();
  }

  void _initLayout(double box) {
    final img = _image;
    if (img == null) return;
    _box = box;
    final iw = img.width.toDouble();
    final ih = img.height.toDouble();
    _baseScale = (box / iw) > (box / ih) ? (box / iw) : (box / ih);
    _scale = _baseScale;
    // 居中
    _pos = Offset(
      (box - iw * _scale) / 2,
      (box - ih * _scale) / 2,
    );
  }

  Offset _clampPos(Offset p, double scale) {
    final img = _image!;
    final w = img.width.toDouble() * scale;
    final h = img.height.toDouble() * scale;
    // 图片比取景框大：可移动范围 [box-w, 0]；比框小：居中定死（该轴不可拖）。
    double clampAxis(double v, double content, double box) {
      if (content <= box) return (box - content) / 2; // 居中
      return v.clamp(box - content, 0.0);
    }
    return Offset(
      clampAxis(p.dx, w, _box),
      clampAxis(p.dy, h, _box),
    );
  }

  void _onScaleStart(ScaleStartDetails d) {
    _startScale = _scale;
    _startPos = _pos;
    // 记录手势起点（取景框局部坐标），用于以手指为锚缩放
    _startFocal = d.localFocalPoint;
  }

  void _onScaleUpdate(ScaleUpdateDetails d) {
    if (_image == null) return;
    // 缩放：相对手势起始的累计缩放
    var newScale = _startScale * d.scale;
    final maxScale = _baseScale * 5;
    if (newScale < _baseScale) newScale = _baseScale;
    if (newScale > maxScale) newScale = maxScale;
    final scaleRatio = _startScale == 0 ? 1.0 : newScale / _startScale;
    // 以手势起点为锚缩放，再把手指的总体位移叠加进来（d.focalPoint 是当前焦点绝对位置，
    // 用它与起点之差得到累计平移，避免只吃单帧 delta 导致位置不累积）。
    final focalNow = d.localFocalPoint;
    final anchorDx = _startFocal.dx;
    final anchorDy = _startFocal.dy;
    var newPos = Offset(
      anchorDx - (anchorDx - _startPos.dx) * scaleRatio + (focalNow.dx - anchorDx),
      anchorDy - (anchorDy - _startPos.dy) * scaleRatio + (focalNow.dy - anchorDy),
    );
    newPos = _clampPos(newPos, newScale);
    setState(() {
      _scale = newScale;
      _pos = newPos;
    });
  }

  Future<void> _confirm() async {
    final img = _image;
    if (img == null) return;
    const outSize = 320;
    // 取景框（=整个视口，正方形）在源图中的位置
    final sx = (-_pos.dx) / _scale;
    final sy = (-_pos.dy) / _scale;
    final sw = _box / _scale;
    final sh = _box / _scale;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final dst = Rect.fromLTWH(0, 0, outSize.toDouble(), outSize.toDouble());
    final src = Rect.fromLTWH(sx, sy, sw, sh);
    canvas.drawImageRect(img, src, dst, Paint()..filterQuality = FilterQuality.high);
    final pic = recorder.endRecording();
    ui.Image? out;
    try {
      out = await pic.toImage(outSize, outSize);
      final bd = await out.toByteData(format: ui.ImageByteFormat.png);
      if (bd == null) return;
      final b64 = base64Encode(bd.buffer.asUint8List());
      if (mounted) Navigator.pop(context, b64);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('裁剪失败：$e')));
      }
    } finally {
      out?.dispose();
      pic.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: true,
        title: const Text('裁剪头像', style: TextStyle(fontSize: 16)),
        actions: [
          TextButton(
            onPressed: _ready ? _confirm : null,
            child: Text('完成', style: TextStyle(color: kGold, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('拖动移动 · 双指缩放',
                  style: TextStyle(color: Colors.white70, fontSize: 12.5)),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final side = (constraints.maxWidth < constraints.maxHeight
                          ? constraints.maxWidth
                          : constraints.maxHeight) *
                      0.92;
                  if (_ready && _box != side) {
                    // 首次或尺寸变化时初始化（构建后）
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        setState(() => _initLayout(side));
                      }
                    });
                  }
                  return Center(
                    child: SizedBox(
                      width: side,
                      height: side,
                      child: _ready && _box == side
                          ? _buildViewport()
                          : Center(
                              child: _error != null
                                  ? Padding(
                                      padding: const EdgeInsets.all(20),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(_error!,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 12.5)),
                                          const SizedBox(height: 12),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context),
                                            child: const Text('返回'),
                                          ),
                                        ],
                                      ),
                                    )
                                  : CircularProgressIndicator(color: kGold),
                            ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildViewport() {
    final img = _image!;
    return ClipOval(
      child: GestureDetector(
        onScaleStart: _onScaleStart,
        onScaleUpdate: _onScaleUpdate,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: Colors.black)),
            Positioned(
              left: _pos.dx,
              top: _pos.dy,
              width: img.width * _scale,
              height: img.height * _scale,
              child: RawImage(image: img, fit: BoxFit.fill),
            ),
          ],
        ),
      ),
    );
  }
}

/// 弹出相册选图 → 裁剪 → 返回 base64。取消返回 null。
Future<String?> pickAndCropAvatar(BuildContext context) async {
  final picker = ImagePicker();
  final XFile? file;
  try {
    file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 2000,
      maxHeight: 2000,
    );
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('无法打开相册：$e')),
      );
    }
    return null;
  }
  if (file == null) return null;
  final Uint8List bytes;
  try {
    bytes = await file.readAsBytes();
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('读取图片失败：$e')));
    }
    return null;
  }
  if (!context.mounted) return null;
  final b64 = await Navigator.push<String>(
    context,
    MaterialPageRoute(builder: (_) => AvatarCropperPage(sourceBytes: bytes)),
  );
  return b64;
}
