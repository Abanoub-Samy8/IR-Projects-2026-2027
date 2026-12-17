import 'package:flutter/foundation.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

enum AppUpdateStatus { idle, checking, upToDate, available, downloading, restartRequired, unavailable, failed }

class ShorebirdUpdateService extends ChangeNotifier {
  ShorebirdUpdateService({ShorebirdUpdater? updater}) : _updater = updater ?? ShorebirdUpdater();

  final ShorebirdUpdater _updater;
  AppUpdateStatus _status = AppUpdateStatus.idle;
  String? _error;
  int? _currentPatch;
  int? _nextPatch;

  AppUpdateStatus get status => _status;
  String? get error => _error;
  int? get currentPatch => _currentPatch;
  int? get nextPatch => _nextPatch;
  bool get isAvailable => _updater.isAvailable;

  Future<void> check() async {
    if (!_updater.isAvailable) {
      _status = AppUpdateStatus.unavailable;
      notifyListeners();
      return;
    }
    _status = AppUpdateStatus.checking;
    _error = null;
    notifyListeners();
    try {
      final current = await _updater.readCurrentPatch();
      _currentPatch = current?.number;
      final status = await _updater.checkForUpdate();
      switch (status) {
        case UpdateStatus.upToDate:
          _status = AppUpdateStatus.upToDate;
        case UpdateStatus.outdated:
          _status = AppUpdateStatus.available;
        case UpdateStatus.restartRequired:
          final next = await _updater.readNextPatch();
          _nextPatch = next?.number;
          _status = AppUpdateStatus.restartRequired;
        case UpdateStatus.unavailable:
          _status = AppUpdateStatus.unavailable;
      }
    } catch (e) {
      _error = e.toString();
      _status = AppUpdateStatus.failed;
    }
    notifyListeners();
  }

  Future<bool> downloadUpdate() async {
    if (!_updater.isAvailable) return false;
    _status = AppUpdateStatus.downloading;
    _error = null;
    notifyListeners();
    try {
      await _updater.update();
      final next = await _updater.readNextPatch();
      _nextPatch = next?.number;
      _status = AppUpdateStatus.restartRequired;
      notifyListeners();
      return true;
    } on UpdateException catch (e) {
      _error = e.message;
      _status = AppUpdateStatus.failed;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _status = AppUpdateStatus.failed;
      notifyListeners();
      return false;
    }
  }
}
