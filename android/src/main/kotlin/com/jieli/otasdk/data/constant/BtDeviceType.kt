package com.jieli.otasdk.data.constant

import android.bluetooth.BluetoothDevice

/**
 * 蓝牙设备物理类型枚举（对应 Android [BluetoothDevice.getType] 返回值）
 *
 * 插件层只输出语言无关的枚举码和稳定标识，由宿主按自己的国际化规则展示文案。
 */
enum class BtDeviceType(val code: Int, val value: String) {
    /** 未知蓝牙设备类型 */
    UNKNOWN(BluetoothDevice.DEVICE_TYPE_UNKNOWN, "unknown"),

    /** 经典蓝牙设备（BR/EDR） */
    CLASSIC(BluetoothDevice.DEVICE_TYPE_CLASSIC, "classic"),

    /** 低功耗蓝牙设备（BLE） */
    BLE(BluetoothDevice.DEVICE_TYPE_LE, "ble"),

    /** 双模蓝牙设备（同时支持 BR/EDR 与 BLE） */
    DUAL(BluetoothDevice.DEVICE_TYPE_DUAL, "dual");

    companion object {
        /**
         * 把 [BluetoothDevice.getType] 的返回值转成枚举。
         * 无法识别时返回 [UNKNOWN]。
         */
        fun fromAndroidType(type: Int): BtDeviceType =
            entries.firstOrNull { it.code == type } ?: UNKNOWN
    }
}
