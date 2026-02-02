import 'package:permission_handler/permission_handler.dart';

class PermissionUtil {
  static Future<bool> requestCameraAndStorage() async {
    final status = await [
      Permission.camera,
      Permission.storage,
      Permission.photos,
    ].request();

    return status[Permission.camera] == PermissionStatus.granted &&
        (status[Permission.storage] == PermissionStatus.granted ||
            status[Permission.photos] == PermissionStatus.granted);
  }
}
