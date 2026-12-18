import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:jl_ota/ble_method.dart';
import 'package:jl_ota/model/bt_device_type.dart';
import 'package:jl_ota_example/channel/example_event.dart';
import 'package:jl_ota_example/channel/example_method.dart';
import 'package:jl_ota/constant/ble_event_constants.dart';
import 'package:jl_ota_example/channel/example_channel_constants.dart';
import 'package:jl_ota/constant/constants.dart';
import 'package:jl_ota_example/extensions/hex_color.dart';
import 'package:jl_ota_example/pages/file_share_page.dart';
import 'package:jl_ota_example/pages/qr_code_page.dart';
import 'package:jl_ota_example/utils/app_util.dart';
import 'package:jl_ota_example/widgets/toast_utils.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../data/ota_connection_manager.dart';
import '../data/dialog_manager.dart';
import '../data/ota_file_manager.dart';
import '../data/popup_menu_manager.dart';
import '../l10n/app_localizations.dart';
import '../utils/share_preference.dart';
import '../widgets/ota_file_list.dart';
import '../utils/data_notifier.dart';

/// Firmware Update Page
///
/// This page is one of the core functional modules of the application, primarily responsible for device firmware update functionality.
/// Main features include:
/// 1. Displaying the current device connection status and type
/// 2. Providing file selection options (local add, computer transfer, scan-to-download)
/// 3. Managing OTA file list (view, select, delete)
/// 4. Executing firmware update operations
/// 5. Interacting with the native platform for file operations
class UpdatePage extends StatefulWidget {
  const UpdatePage({super.key});

  @override
  State<UpdatePage> createState() => _UpdatePageState();
}

class _UpdatePageState extends State<UpdatePage> {
  late int _state = AppConstants.connectionDisconnect;
  late String _deviceType = '';
  List<Map<String, String>> _otaFileList = []; // 用于存储文件列表
  String? _selectedFilePath; // 用于存储当前选中的文件路径
  final GlobalKey _addFileButtonKey = GlobalKey();
  Map<String, dynamic>? _otaData;

  bool _isStorageEnvironmentChecked = false;
  bool _isOtaStarted = false;
  bool _isInitialDataLoaded = false;

  static const MethodChannel _methodChannel = ExampleMethod.methodChannel;
  StreamSubscription<List<Map<String, String>>>? _otaFileListSubscription;

  late OtaFileManager _otaFileManager;
  late DialogManager _dialogManager;
  late PopupMenuManager _popupMenuManager;
  late OtaConnectionManager _otaConnectionManager;

  bool _hasCameraPermission = false;

  @override
  void initState() {
    super.initState();
    _initializeManagers();
    _initialize();
    _methodChannel.setMethodCallHandler(_handleMethodCall);
    FilePreferenceManager.loadOtaPath().then((path) {
      setState(() {
        _selectedFilePath = path;
      });
    });
  }

  void _initializeManagers() {
    _otaFileManager = OtaFileManager(
      otaFileList: _otaFileList,
      onFileListUpdated: (newList) {
        setState(() {
          _otaFileList = newList;
        });
      },
      onSelectedFileChanged: (filePath) {
        setState(() {
          if (_selectedFilePath == filePath) {
            _selectedFilePath = null;
          }
        });
      },
    );

    _dialogManager = DialogManager(context: context, methodChannel: _methodChannel);

    _popupMenuManager = PopupMenuManager();

    _otaConnectionManager = OtaConnectionManager(onOtaDataCleaned: _cleanOtaData);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    _otaData = Provider.of<DataNotifier>(context).otaData;
    final isAndroid = AppUtil.isAndroid;

    if (!_isOtaStarted && _otaData != null && _otaData!.isNotEmpty) {
      _state = _otaData?[BleEventConstants.KEY_STATE] ?? 0;
      _deviceType = _otaData?[BleEventConstants.KEY_DEVICE_TYPE] ?? '';
      if (_state == AppConstants.connectionDisconnect) {
        _deviceType = '';
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.update,
          style: TextStyle(color: Color(0xFF242424), fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 24, top: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${loc.deviceStatus}：',
                          style: TextStyle(fontSize: 15, color: HexColor.hexColor("#242424"), fontWeight: FontWeight.bold),
                        ),
                        TextSpan(
                          text: _state == AppConstants.connectionOK ? loc.connected : loc.disconnected,
                          style: TextStyle(fontSize: 15, color: HexColor.hexColor("#628DFF"), fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    '${loc.deviceType}：${_formatDeviceType(loc, _deviceType)}',
                    style: TextStyle(fontSize: 15, color: HexColor.hexColor("#242424"), fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            SizedBox(height: 17),
            Container(
              width: MediaQuery.of(context).size.width - 32,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    margin: EdgeInsets.only(top: 16),
                    color: HexColor.hexColor("#FFFFFF"),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          loc.fileSelection,
                          style: TextStyle(fontSize: 15, color: HexColor.hexColor("#242424"), fontWeight: FontWeight.bold),
                        ),
                        InkWell(
                          key: _addFileButtonKey,
                          onTap: () {
                            if (!_isStorageEnvironmentChecked && isAndroid) {
                              _checkStorageEnvironment();
                              return;
                            }
                            _popupMenuManager.removeAddFilePopupMenu();

                            _popupMenuManager.showAddFilePopupMenu(
                              context: context,
                              buttonKey: _addFileButtonKey,
                              onLocalAdd: _handleLocalAdd,
                              onComputerTransfer: _handleComputerTransfer,
                              onScanDownload: _handleScanDownload,
                            );
                          },
                          child: Image.asset('assets/images/ic_add_file.png', width: 24, height: 24),
                        ),
                      ],
                    ),
                  ),
                  if (_isInitialDataLoaded && _otaFileList.isEmpty)
                    Container(
                      height: 170,
                      margin: EdgeInsets.only(top: 40, bottom: 63),
                      child: Image.asset('assets/images/img_empty_folder.png', width: 154, height: 106),
                    )
                  else
                    OtaFileListView(
                      otaFileList: _otaFileList,
                      selectedFilePath: _selectedFilePath,
                      onFileSelected: (filePath) {
                        FilePreferenceManager.saveOtaPath(filePath);
                        setState(() {
                          _selectedFilePath = filePath;
                        });
                        if (filePath != null && filePath.isNotEmpty) {
                          _logSelectedFile(filePath);
                        } else {
                          log('【文件取消】已取消选中固件文件', name: 'JL_OTA');
                        }
                      },
                      onFileLongPressed: _showLongClickPopupMenu,
                      popupMenuManager: _popupMenuManager,
                      onDeleteFile: _deleteFile,
                    ),
                ],
              ),
            ),
            Visibility(
              //visible: !_otaState,
              child: Container(
                margin: EdgeInsets.only(top: 45, left: 16, right: 16),
                child: ElevatedButton(
                  onPressed: _state == AppConstants.connectionOK
                      ? () {
                          if (_otaFileList.isEmpty) {
                            ToastUtils.show(context, loc.selectUpgradeFile);
                            return;
                          }
                          _handleStartOta();
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(MediaQuery.of(context).size.width - 32, 48),
                    backgroundColor: _state == AppConstants.connectionOK ? HexColor.hexColor("#628DFF") : HexColor.hexColor("#D7DADD"),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  child: Text(
                    loc.update,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 打印选中的固件文件信息（大小以 KB 为单位）
  void _logSelectedFile(String filePath) {
    try {
      final file = File(filePath);
      final fileName = filePath.split(Platform.pathSeparator).last;
      if (file.existsSync()) {
        final int bytes = file.lengthSync();
        final double kb = bytes / 1024.0;
        log('【固件文件】名称: $fileName | 大小: ${kb.toStringAsFixed(1)} KB ($bytes Bytes) | 路径: $filePath', name: 'JL_OTA');
      } else {
        log('【固件文件】名称: $fileName | 路径: $filePath (文件不存在)', name: 'JL_OTA');
      }
    } catch (e) {
      log('【固件文件】读取文件信息异常: $e', name: 'JL_OTA');
    }
  }

  @override
  void dispose() {
    _popupMenuManager.removeAddFilePopupMenu();
    _popupMenuManager.removeLongClickPopupMenu();
    _otaFileListSubscription?.cancel();
    _otaConnectionManager.dispose();
    super.dispose();
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    if (call.method == ExampleChannelConstants.methodOnFilePicked) {
      final fileName = call.arguments[ExampleChannelConstants.keyFileName];

      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await _dialogManager.showSaveFileDialog(fileName);
      });
    }
  }

  Future<void> _startOTA() async {
    setState(() {
      _isOtaStarted = true;
    });
    if (_selectedFilePath != null && _selectedFilePath!.isNotEmpty) {
      _logSelectedFile(_selectedFilePath!);
    }
    await BleMethod.startOTA(_selectedFilePath!);
  }

  void _handleStartOta() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _dialogManager.showOtaDialog();
    });
    _startOTA();
  }

  void _handleLocalAdd() {
    if (AppUtil.isAndroid) {
      AppUtil.pickFile();
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (context) => FileSharePage()));
    }
  }

  void _handleComputerTransfer() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _dialogManager.showComputerTransferDialog();
    });
  }

  void _handleScanDownload() {
    if (AppUtil.isIOS) {
      _openQrScanner();
    } else {
      _initializePermissions().then((_) {
        if (_hasCameraPermission) {
          if (mounted) {
            _enterQrcodePage();
          }
        } else {
          log("Permissions not granted");
          if (mounted) {
            ToastUtils.show(context, AppLocalizations.of(context)!.systemSetCamera);
          }
        }
      });
    }
  }

  void _openQrScanner() async {
    try {
      final result = await Navigator.push(context, CupertinoPageRoute(fullscreenDialog: true, builder: (context) => QrCodePage()));

      if (result != null && result is String && mounted) {
        _dialogManager.showDownloadFileDialog(result);
      }
    } catch (e) {
      log("Error in QR scanner: $e");
    }
  }

  void _enterQrcodePage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QrCodePage(
          onScanResult: (result) {
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              _dialogManager.showDownloadFileDialog(result);
            });
          },
        ),
      ),
    );
  }

  Future<void> _initializePermissions() async {
    try {
      final cameraStatus = await Permission.camera.request();
      setState(() {
        _hasCameraPermission = cameraStatus.isGranted;
      });
    } catch (e) {
      log("Permission error: $e");
    }
  }

  Future<void> _checkStorageEnvironment() async {
    try {
      bool result = await ExampleMethod.tryToCheckStorageEnvironment();
      setState(() {
        _isStorageEnvironmentChecked = result;
      });
      if (result && mounted) {
        _popupMenuManager.removeAddFilePopupMenu();
        _popupMenuManager.showAddFilePopupMenu(
          context: context,
          buttonKey: _addFileButtonKey,
          onLocalAdd: _handleLocalAdd,
          onComputerTransfer: _handleComputerTransfer,
          onScanDownload: _handleScanDownload,
        );
      }
    } catch (e) {
      log("Failed to check storage environment: $e");
    }
  }

  void _showLongClickPopupMenu(BuildContext context, Map<String, String> file, GlobalKey itemKey, int index) {
    _popupMenuManager.showLongClickPopupMenu(context: context, file: file, itemKey: itemKey, index: index, onDelete: _deleteFile);
  }

  Future<void> _deleteFile(Map<String, String> file, int index) async {
    await _otaFileManager.deleteFile(index);
  }

  void _initialize() async {
    AppUtil.readFileList();
    _startListeningToOtaFileList();
    _subscribeToOtaConnectionStream();
    _subscribeToDeviceConnectionStream();
  }

  void _startListeningToOtaFileList() {
    _otaFileListSubscription?.cancel();
    _otaFileListSubscription = ExampleEvent.otaFileListStream.listen((fileList) {
      if (mounted) {
        setState(() {
          _otaFileList = fileList;
          _isInitialDataLoaded = true;
        });
      }
    });
  }

  /// Android 的设备类型是稳定标识，这里映射成示例工程自己的文案。iOS 继续显示产品形态原字符串。
  String _formatDeviceType(AppLocalizations loc, String rawType) {
    if (rawType.isEmpty) return '';
    if (!AppUtil.isAndroid) return rawType;
    return switch (BtDeviceType.fromValue(rawType)) {
      BtDeviceType.classic => loc.classicBluetooth,
      BtDeviceType.ble => loc.bleDevice,
      BtDeviceType.dual => loc.dualModeBluetooth,
      BtDeviceType.unknown => loc.unknownType,
    };
  }

  void _cleanOtaData() {
    setState(() {
      _state = AppConstants.connectionDisconnect;
      _deviceType = '';
      if (_otaData != null) {
        _otaData!.clear();
        _otaData = null;
      }
    });
  }

  void _subscribeToOtaConnectionStream() {
    if (_isOtaStarted) {
      _otaConnectionManager.subscribeToOtaConnectionStream();
    }
  }

  void _subscribeToDeviceConnectionStream() {
    _otaConnectionManager.subscribeToDeviceConnectionStream();
  }
}
