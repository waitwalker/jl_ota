/// Android 蓝牙设备物理类型
///
/// 对应 Android `BluetoothDevice.getType()`，以及 Android `otaConnection` 事件里的
/// `deviceType` / `deviceTypeCode`。稳定标识是 `unknown`、`classic`、`ble`、`dual`。
///
/// iOS 的 `deviceType` 仍是产品形态原字符串（例如 `sound box`、`unKnow`），
/// `deviceTypeCode` 是 `JL_DeviceType.rawValue`，未就绪时为 `-999`。不要用这个枚举解析 iOS 的码。
enum BtDeviceType {
  /// 未知蓝牙设备类型
  unknown(0, 'unknown'),

  /// 经典蓝牙设备（BR/EDR）
  classic(1, 'classic'),

  /// 低功耗蓝牙设备（BLE）
  ble(2, 'ble'),

  /// 双模蓝牙设备（同时支持 BR/EDR 与 BLE）
  dual(3, 'dual');

  /// 原生整型枚举码
  final int code;

  /// 语言无关的稳定标识
  final String value;

  const BtDeviceType(this.code, this.value);

  /// 按整型枚举码解析。无法识别或为空时返回 [unknown]。
  static BtDeviceType fromCode(int? code) {
    for (final type in values) {
      if (type.code == code) return type;
    }
    return unknown;
  }

  /// 按稳定字符串标识解析。无法识别或为空时返回 [unknown]。
  static BtDeviceType fromValue(String? value) {
    for (final type in values) {
      if (type.value == value) return type;
    }
    return unknown;
  }
}
