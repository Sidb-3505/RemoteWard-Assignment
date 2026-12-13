import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';

class DeviceInfoService {
  final DeviceInfoPlugin _plugin = DeviceInfoPlugin();

  Future<int?> androidSdkInt() async {
    if (!Platform.isAndroid) return null;
    return (await _plugin.androidInfo).version.sdkInt;
  }

  /// e.g. "Google Pixel 7 (Android 14, SDK 34)"
  Future<String> describe() async {
    if (Platform.isAndroid) {
      final i = await _plugin.androidInfo;
      return '${i.manufacturer} ${i.model} (Android ${i.version.release}, SDK ${i.version.sdkInt})';
    }
    if (Platform.isIOS) {
      final i = await _plugin.iosInfo;
      return '${i.name} ${i.utsname.machine} (iOS ${i.systemVersion})';
    }
    return Platform.operatingSystem;
  }
}
