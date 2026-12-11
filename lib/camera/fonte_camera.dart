import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';

CameraDescription? escolherCamera(List<CameraDescription> cameras) {
  for (final c in cameras) {
    if (c.lensDirection == CameraLensDirection.back) return c;
  }
  return cameras.isEmpty ? null : cameras.first;
}

String _mensagem(CameraException e) => switch (e.code) {
      'CameraAccessDenied' ||
      'CameraAccessDeniedWithoutPrompt' ||
      'CameraAccessRestricted' =>
        'Permissão da câmera negada',
      _ => e.description ?? e.code,
    };

class FonteCamera extends ChangeNotifier with WidgetsBindingObserver {
  FonteCamera({this.listarCameras = availableCameras});

  final Future<List<CameraDescription>> Function() listarCameras;

  bool _ativa = false;
  CameraDescription? _camera;
  CameraController? _controller;
  ui.Image? _foto;
  String? _erro;
  bool _reabrindo = false;

  bool get ativa => _ativa;
  CameraController? get controller => _controller;
  ui.Image? get foto => _foto;
  String? get erro => _erro;

  Future<void> ligar() async {
    _erro = null;
    try {
      final camera = escolherCamera(await listarCameras());
      if (camera == null) {
        _erro = 'Nenhuma câmera encontrada';
      } else {
        _camera = camera;
        await _abrir();
        _ativa = true;
        WidgetsBinding.instance.addObserver(this);
      }
    } on CameraException catch (e) {
      _erro = _mensagem(e);
    }
    notifyListeners();
  }

  Future<void> desligar() async {
    WidgetsBinding.instance.removeObserver(this);
    _ativa = false;
    final controller = _controller;
    _controller = null;
    _foto?.dispose();
    _foto = null;
    notifyListeners();
    await controller?.dispose();
  }

  Future<void> capturar() async {
    final controller = _controller;
    if (controller == null || controller.value.isTakingPicture) return;
    final arquivo = await controller.takePicture();
    final codec = await ui.instantiateImageCodec(await arquivo.readAsBytes(),
        targetWidth: 1920);
    final quadro = await codec.getNextFrame();
    codec.dispose();
    _foto?.dispose();
    _foto = quadro.image;
    notifyListeners();
  }

  void descartarFoto() {
    _foto?.dispose();
    _foto = null;
    notifyListeners();
  }

  Future<void> _abrir() async {
    final controller =
        CameraController(_camera!, ResolutionPreset.high, enableAudio: false);
    try {
      await controller.initialize();
    } catch (_) {
      await controller.dispose();
      rethrow;
    }
    _controller = controller;
  }

  Future<void> _reabrir() async {
    _reabrindo = true;
    try {
      await _abrir();
      if (!_ativa) {
        await _controller?.dispose();
        _controller = null;
      }
    } on CameraException catch (e) {
      _erro = _mensagem(e);
      _ativa = false;
      WidgetsBinding.instance.removeObserver(this);
    } finally {
      _reabrindo = false;
    }
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      final controller = _controller;
      if (controller == null) return;
      _controller = null;
      notifyListeners();
      controller.dispose();
    } else if (state == AppLifecycleState.resumed &&
        _ativa &&
        _controller == null &&
        !_reabrindo) {
      _reabrir();
    }
  }
}

final fonteCamera = FonteCamera();
