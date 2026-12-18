/// OTA 升级结果码
///
/// `otaState` 事件的 `code` 按平台取值：
/// - Android 成功为 0，取消为 [androidCancelled]。其余正值透传杰理 `ErrorCode`。
///   设备未连接时插件仍上报本地码 1，任务已在执行时上报本地码 3。这两个本地码不是 iOS 的 `JL_OTAResult`。
/// - iOS 失败时 `code` 为 `JL_OTAResult.rawValue`。`message` 是对应的稳定标识，不再是本地化文案。
///
/// 头文件 `JL_OTAResultUnknown` 没有显式赋值，紧跟 `0xFE`，因此是 `0xFF`。
class OtaResultCode {
  /// OTA 升级成功。Android 与 iOS 通用。
  static const int success = 0x00;

  /// Android 插件侧：OTA 已取消。与杰理 SDK 的非负错误码隔离。
  static const int androidCancelled = -1001;

  /// Android 杰理 `ErrorCode.ERR_UNKNOWN`。
  static const int androidUnknown = 1048575;

  /// Android 杰理 `ErrorCode.SUB_ERR_OTA_IN_HANDLE`，已有升级任务在执行。
  static const int androidOtaInProgress = 16392;

  /// Android 杰理 `ErrorCode.SUB_ERR_DATA_NOT_FOUND`，没有找到升级数据。
  static const int androidNoOtaFile = 20485;

  /// iOS `JL_OTAResultFail`：OTA 升级失败。
  /// Android 的 code 1 是插件本地的“设备未连接”，不要和这个值混用。
  static const int iosFail = 0x01;

  /// iOS `JL_OTAResultDataIsNull`：升级数据为空。
  static const int iosDataIsNull = 0x02;

  /// iOS `JL_OTAResultCommandFail`：OTA 指令发送失败。
  static const int iosCommandFail = 0x03;

  /// iOS `JL_OTAResultSeekFail`：升级偏移查找失败。
  static const int iosSeekFail = 0x04;

  /// iOS `JL_OTAResultInfoFail`：固件信息错误。
  static const int iosInfoFail = 0x05;

  /// iOS `JL_OTAResultLowPower`：设备电量过低。
  static const int iosLowPower = 0x06;

  /// iOS `JL_OTAResultEnterFail`：未能进入 OTA 模式。
  static const int iosEnterFail = 0x07;

  /// iOS `JL_OTAResultUpgrading`：正在升级。
  static const int iosUpgrading = 0x08;

  /// iOS `JL_OTAResultReconnect`：需要按 UUID 回连。
  static const int iosReconnect = 0x09;

  /// iOS `JL_OTAResultReboot`：设备需要重启。
  static const int iosReboot = 0x0a;

  /// iOS `JL_OTAResultPreparing`：正在准备升级。
  static const int iosPreparing = 0x0b;

  /// iOS `JL_OTAResultPrepared`：升级准备完成。
  static const int iosPrepared = 0x0f;

  /// iOS `JL_OTAResultStatusIsUpdating`：设备已在升级中。
  static const int iosStatusIsUpdating = 0x10;

  /// iOS `JL_OTAResultFailedConnectMore`：固件同时连接了多台设备。
  static const int iosFailedConnectMore = 0x11;

  /// iOS `JL_OTAResultFailSameSN`：升级数据校验失败，SN 重复。
  static const int iosFailSameSn = 0xe0;

  /// iOS `JL_OTAResultCancel`：用户或系统取消升级。
  static const int iosCancel = 0xe1;

  /// iOS `JL_OTAResultFailVerification`：升级数据校验失败。
  static const int iosFailVerification = 0xf1;

  /// iOS `JL_OTAResultFailCompletely`：升级失败。
  static const int iosFailCompletely = 0xf2;

  /// iOS `JL_OTAResultFailKey`：固件加密 Key 不匹配。
  static const int iosFailKey = 0xf3;

  /// iOS `JL_OTAResultFailErrorFile`：升级文件错误。
  static const int iosFailErrorFile = 0xf4;

  /// iOS `JL_OTAResultFailUboot`：uboot 不匹配。
  static const int iosFailUboot = 0xf5;

  /// iOS `JL_OTAResultFailLenght`：升级过程长度错误。命名沿用杰理头文件拼写。
  static const int iosFailLenght = 0xf6;

  /// iOS `JL_OTAResultFailFlash`：升级过程 flash 读写失败。
  static const int iosFailFlash = 0xf7;

  /// iOS `JL_OTAResultFailCmdTimeout`：升级指令超时。
  static const int iosFailCmdTimeout = 0xf8;

  /// iOS `JL_OTAResultFailSameVersion`：固件版本与设备当前版本一致。
  static const int iosFailSameVersion = 0xf9;

  /// iOS `JL_OTAResultFailTWSDisconnect`：TWS 耳机未连接。
  static const int iosFailTwsDisconnect = 0xfa;

  /// iOS `JL_OTAResultFailNotInBin`：耳机未在充电仓。
  static const int iosFailNotInBin = 0xfb;

  /// iOS `JL_OTAResultReconnectWithMacAddr`：需要按 MAC 回连。
  static const int iosReconnectWithMacAddr = 0xfc;

  /// iOS `JL_OTAResultDisconnect`：升级过程中设备断开。
  static const int iosDisconnect = 0xfd;

  /// iOS `JL_OTAResultReconnectUpdateSource`：需要回连后继续更新资源。
  static const int iosReconnectUpdateSource = 0xfe;

  /// iOS `JL_OTAResultUnknown`：未知错误。头文件未显式赋值，值为 `0xFF`。
  static const int iosUnknown = 0xff;
}
