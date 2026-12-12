import 'package:flutter/material.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import '../theme/colors.dart';
import '../theme/app_theme.dart';

class DeviceInfoPage extends StatefulWidget {
  const DeviceInfoPage({super.key});

  @override
  State<DeviceInfoPage> createState() => _DeviceInfoPageState();
}

class _DeviceInfoPageState extends State<DeviceInfoPage> {
  Map<String, String> _deviceData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDeviceInfo();
  }

  Future<void> _loadDeviceInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    final Map<String, String> data = {};

    try {
      if (kIsWeb) {
        final webInfo = await deviceInfo.webBrowserInfo;
        data['Platform'] = 'Web';
        data['Browser'] = webInfo.browserName.name;
        data['User Agent'] = webInfo.userAgent ?? 'Unknown';
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        final androidInfo = await deviceInfo.androidInfo;
        data['Platform'] = 'Android';
        data['Model'] = androidInfo.model;
        data['Brand'] = androidInfo.brand;
        data['Android Version'] = androidInfo.version.release;
        data['SDK'] = androidInfo.version.sdkInt.toString();
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosInfo = await deviceInfo.iosInfo;
        data['Platform'] = 'iOS';
        data['Name'] = iosInfo.name;
        data['Model'] = iosInfo.model;
        data['System Version'] = iosInfo.systemVersion;
      } else if (defaultTargetPlatform == TargetPlatform.windows) {
        final winInfo = await deviceInfo.windowsInfo;
        data['Platform'] = 'Windows';
        data['Computer Name'] = winInfo.computerName;
        data['Number of Cores'] = winInfo.numberOfCores.toString();
      } else {
        data['Platform'] = defaultTargetPlatform.name;
      }
    } catch (e) {
      data['Error'] = e.toString();
    }

    if (!mounted) return;
    setState(() {
      _deviceData = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(title: const Text("Device Information")),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: _deviceData.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final key = _deviceData.keys.elementAt(index);
                final value = _deviceData[key] ?? '-';
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        key,
                        style: AppTheme.bodyStyle(
                          fontSize: 13,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Flexible(
                        child: Text(
                          value,
                          textAlign: TextAlign.end,
                          style: AppTheme.bodyStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
