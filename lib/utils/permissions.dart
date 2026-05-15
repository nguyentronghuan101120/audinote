import 'package:core/core.dart';
import 'package:flutter/material.dart';

/// Microphone permission for audio recording.
///
/// TODO: Implement actual permission request using permission_handler package
/// when ready for production.
class MicrophonePermission implements PermissionItem {
  @override
  String get title => 'Microphone Access';

  @override
  String get description => 'We need microphone access to record audio for transcription.';

  @override
  IconData get icon => Icons.mic;

  @override
  Future<bool> request() async {
    // TODO: Implement actual permission request
    // final status = await Permission.microphone.request();
    // return status.isGranted;

    // Mock: simulate permission granted after delay
    await Future.delayed(const Duration(milliseconds: 500));
    return true;
  }

  @override
  Future<bool> isGranted() async {
    // TODO: Implement actual permission check
    // return await Permission.microphone.isGranted;

    // Mock: return false initially
    return false;
  }
}

/// Storage permission for saving transcription files.
///
/// TODO: Implement actual permission request using permission_handler package
/// when ready for production.
class StoragePermission implements PermissionItem {
  @override
  String get title => 'Storage Access';

  @override
  String get description => 'We need storage access to save your transcription files.';

  @override
  IconData get icon => Icons.folder;

  @override
  Future<bool> request() async {
    // TODO: Implement actual permission request
    // final status = await Permission.storage.request();
    // return status.isGranted;

    // Mock: simulate permission granted after delay
    await Future.delayed(const Duration(milliseconds: 500));
    return true;
  }

  @override
  Future<bool> isGranted() async {
    // TODO: Implement actual permission check
    // return await Permission.storage.isGranted;

    // Mock: return false initially
    return false;
  }
}

/// Notification permission for transcription completion alerts.
///
/// TODO: Implement actual permission request using permission_handler package
/// when ready for production.
class NotificationPermission implements PermissionItem {
  @override
  String get title => 'Notifications';

  @override
  String get description => 'Get notified when your transcription is complete.';

  @override
  IconData get icon => Icons.notifications;

  @override
  Future<bool> request() async {
    // TODO: Implement actual permission request
    // final status = await Permission.notification.request();
    // return status.isGranted;

    // Mock: simulate permission granted after delay
    await Future.delayed(const Duration(milliseconds: 500));
    return true;
  }

  @override
  Future<bool> isGranted() async {
    // TODO: Implement actual permission check
    // return await Permission.notification.isGranted;

    // Mock: return false initially
    return false;
  }
}
