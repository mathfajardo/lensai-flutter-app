import 'package:camera/camera.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lensai/camera/fonte_camera.dart';

const _frontal = CameraDescription(
    name: 'f', lensDirection: CameraLensDirection.front, sensorOrientation: 0);
const _traseira = CameraDescription(
    name: 't', lensDirection: CameraLensDirection.back, sensorOrientation: 0);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ligar sem câmeras mostra erro e não ativa', () async {
    final fonte = FonteCamera(listarCameras: () async => []);
    var avisos = 0;
    fonte.addListener(() => avisos++);
    await fonte.ligar();
    expect(fonte.ativa, isFalse);
    expect(fonte.erro, 'Nenhuma câmera encontrada');
    expect(avisos, greaterThanOrEqualTo(1));
  });

  test('ligar com permissão negada mostra erro e não ativa', () async {
    final fonte = FonteCamera(
        listarCameras: () async =>
            throw CameraException('CameraAccessDenied', ''));
    await fonte.ligar();
    expect(fonte.ativa, isFalse);
    expect(fonte.erro, 'Permissão da câmera negada');
  });

  test('escolhe a traseira, senão a primeira, senão nenhuma', () {
    expect(escolherCamera([_frontal, _traseira]), _traseira);
    expect(escolherCamera([_frontal]), _frontal);
    expect(escolherCamera([]), isNull);
  });
}
