#if !targetEnvironment(simulator)
//
//  ToolsHelper.swift
//  JL_OTA
//
//  Created by EzioChan on 2022/10/10.
//  Copyright © 2022 Zhuhia Jieli Technology. All rights reserved.
//

import Foundation
import DFUnits
import JL_OTALib
import JLLogHelper

@objc enum ProductType: UInt {
    case normal = 0
    case broadcast = 1
}

@objc class ToolsHelper: NSObject {

    private var logTimer: Timer?
    private var targetPath: String = ""
    private var maxSize: Int = 0

    private static let helper = ToolsHelper()

    @objc class func share() -> ToolsHelper {
        return helper
    }

    private func countLogSize() {
        if let data = try? Data(contentsOf: URL(fileURLWithPath: targetPath)),
           data.count > maxSize {
            try? Data().write(to: URL(fileURLWithPath: targetPath), options: .atomic)
        }
    }

    /// 获取是否支持多选
    @objc class func isSupportSelectMore() -> Bool {
        if let val = DFTools.getUserByKey("SupportSelectMore") as? NSNumber {
            return val.boolValue
        } else {
            return false
        }
    }

    /// 设置是否可以多选
    /// - Parameter status: 是否多选
    @objc class func setSupportSelect(_ status: Bool) {
        DFTools.setUser(NSNumber(value: status), forKey: "SupportSelectMore")
    }

    /// 获取是否需要设备认证
    @objc class func isSupportPair() -> Bool {
        if let val = DFTools.getUserByKey("SupportPair") as? NSNumber {
            return val.boolValue
        } else {
            setSupportPair(true)
            return true
        }
    }

    /// 设置是否需要认证
    /// - Parameter status: 是否认证
    @objc class func setSupportPair(_ status: Bool) {
        DFTools.setUser(NSNumber(value: status), forKey: "SupportPair")
    }

    /// 设置是否HID
    /// - Parameter status: 是否HID
    @objc class func setSupportHID(_ status: Bool) {
        DFTools.setUser(NSNumber(value: status), forKey: "SupportHID")
    }

    /// 获取是否HID
    @objc class func isSupportHID() -> Bool {
        if let val = DFTools.getUserByKey("SupportHID") as? NSNumber {
            return val.boolValue
        } else {
            setSupportHID(false)
            return false
        }
    }

    /// 设置是否需要广播音箱过滤
    /// - Parameter status: 是否广播音箱过滤
    @objc class func setBroadcastFitter(_ status: Bool) {
        DFTools.setUser(NSNumber(value: status), forKey: "BroadcastFitter")
    }

    /// 获取是否需要广播音箱过滤
    @objc class func isBroadcastFitter() -> Bool {
        if let val = DFTools.getUserByKey("BroadcastFitter") as? NSNumber {
            return val.boolValue
        } else {
            setBroadcastFitter(true)
            return true
        }
    }

    /// 设置是否开启广播音箱
    /// - Parameter status: 是否广播音箱
    @objc class func setBroadcast(_ status: Bool) {
        DFTools.setUser(NSNumber(value: status), forKey: "Broadcast_tag")
    }

    /// 获取是否开启广播音箱
    @objc class func isBroadcast() -> Bool {
        if let val = DFTools.getUserByKey("Broadcast_tag") as? NSNumber {
            return val.boolValue
        } else {
            setBroadcast(false)
            return false
        }
    }

    /// 是否使用SDK蓝牙连接
    @objc class func isConnectBySDK() -> Bool {
        if let val = DFTools.getUserByKey("ConnectBySDK") as? NSNumber {
            return val.boolValue
        } else {
            setConnectBySDK(false)
            return false
        }
    }

    /// 设置是否使用SDK蓝牙连接
    /// - Parameter status: 是否使用SDK蓝牙连接
    @objc class func setConnectBySDK(_ status: Bool) {
        DFTools.setUser(NSNumber(value: status), forKey: "ConnectBySDK")
    }

    /// 是否使用GATT over EDR连接
    @objc class func isGattOverEdr() -> Bool {
        if let val = DFTools.getUserByKey("GattOverEdr") as? NSNumber {
            return val.boolValue
        } else {
            setGattOverEdr(false)
            return false
        }
    }

    /// 设置是否使用GATT over EDR
    /// - Parameter status: 是否使用GATT over EDR
    @objc class func setGattOverEdr(_ status: Bool) {
        DFTools.setUser(NSNumber(value: status), forKey: "GattOverEdr")
    }

    /// 设置GATT服务UUIDs
    /// - Parameter uuids: UUIDs
    @objc class func setGattServiceUUIDs(_ uuids: [Any]) {
        DFTools.setUser(uuids, forKey: "GattServiceUUIDs")
    }

    /// 获取GATT服务UUIDs
    @objc class func getGattServiceUUIDs() -> [Any]? {
        if let arr = DFTools.getUserByKey("GattServiceUUIDs") as? [Any] {
            return Array(arr)
        } else {
            return nil
        }
    }

    /// 是否启用自动化测试
    @objc class func isAutoTestOta() -> Bool {
        if let val = DFTools.getUserByKey("AutoTestOta") as? NSNumber {
            return val.boolValue
        } else {
            return false
        }
    }

    /// 设置是否启用自动化测试
    /// - Parameter status: 是否自动化测试
    @objc class func setAutoTestOta(_ status: Bool) {
        DFTools.setUser(NSNumber(value: status), forKey: "AutoTestOta")
        setSupportSelect(status)
    }

    /// 自动化测试次数
    @objc class func getAutoTestOtaNumber() -> Int {
        if let val = DFTools.getUserByKey("AutoTestOtaNumber") as? NSNumber {
            let num = val.intValue
            JLLogManager.logLevel(.DEBUG, content: "getAutoTestOtaNumber:\(num)")
            return num
        } else {
            JLLogManager.logLevel(.DEBUG, content: "getAutoTestOtaNumber:1")
            return 1
        }
    }

    /// 设置自动化测试次数
    /// - Parameter number: 次数
    @objc class func setAutoTestOtaNumber(_ number: Int) {
        JLLogManager.logLevel(.DEBUG, content: "setAutoTestOtaNumber:\(number)")
        DFTools.setUser(NSNumber(value: Int32(number)), forKey: "AutoTestOtaNumber")
    }

    /// 设置容错次数
    /// - Parameter status: 状态
    @objc class func setFaultTolerant(_ status: Bool) {
        DFTools.setUser(NSNumber(value: status), forKey: "fault_tolerant")
    }

    /// 获取是否需要容错
    @objc class func getFaultTolerant() -> Bool {
        if let val = DFTools.getUserByKey("fault_tolerant") as? NSNumber {
            return val.boolValue
        } else {
            return false
        }
    }

    /// 获取容错次数
    @objc class func getFaultTolerantTimes() -> Int {
        if let val = DFTools.getUserByKey("fault_tolerant_times") as? NSNumber {
            return val.intValue
        } else {
            return 5
        }
    }

    /// 设置容错次数
    /// - Parameter number: 容错次数
    @objc class func setFaultTolerantTimes(_ number: Int) {
        DFTools.setUser(NSNumber(value: Int32(number)), forKey: "fault_tolerant_times")
    }

    /// 返回与 [JL_OTAResult] 一一对应的稳定标识。宿主按这个标识做国际化，插件不再读本地化文案。
    /// - Parameter result: 杰理 OTA 结果
    @objc class func errorReason(_ result: JL_OTAResult) -> String {
        switch result {
        case .success:
            return "success" // 升级成功
        case .fail:
            return "fail" // 升级失败
        case .dataIsNull:
            return "data_is_null" // 升级数据为空
        case .commandFail:
            return "command_fail" // OTA 指令发送失败
        case .seekFail:
            return "seek_fail" // 升级偏移查找失败
        case .infoFail:
            return "info_fail" // 固件信息错误
        case .lowPower:
            return "low_power" // 设备电量过低
        case .enterFail:
            return "enter_fail" // 未能进入 OTA 模式
        case .upgrading:
            return "upgrading" // 正在升级
        case .reconnect:
            return "reconnect" // 需要按 UUID 回连
        case .reboot:
            return "reboot" // 设备需要重启
        case .preparing:
            return "preparing" // 正在准备升级
        case .prepared:
            return "prepared" // 升级准备完成
        case .failVerification:
            return "fail_verification" // 升级数据校验失败
        case .failCompletely:
            return "fail_completely" // 升级失败
        case .failKey:
            return "fail_key" // 固件加密 Key 不匹配
        case .failErrorFile:
            return "fail_error_file" // 升级文件错误
        case .failUboot:
            return "fail_uboot" // uboot 不匹配
        case .failLenght:
            return "fail_lenght" // 升级长度错误，标识沿用杰理枚举拼写
        case .failFlash:
            return "fail_flash" // 升级过程 flash 读写失败
        case .failCmdTimeout:
            return "fail_cmd_timeout" // 升级指令超时
        case .failSameVersion:
            return "fail_same_version" // 固件版本与设备当前版本一致
        case .failTWSDisconnect:
            return "fail_tws_disconnect" // TWS 耳机未连接
        case .failNotInBin:
            return "fail_not_in_bin" // 耳机未在充电仓
        case .reconnectWithMacAddr:
            return "reconnect_with_mac_addr" // 需要按 MAC 回连
        case .unknown:
            return "unknown" // 未知错误
        case .disconnect:
            return "disconnect" // 升级过程中设备断开
        case .failedConnectMore:
            return "failed_connect_more" // 固件同时连接了多台设备
        case .statusIsUpdating:
            return "status_is_updating" // 设备已在升级中
        case .failSameSN:
            return "fail_same_sn" // 升级数据校验失败，SN 重复
        case .cancel:
            return EventChannelConstants.MSG_OTA_CANCELLED // 用户或系统取消升级
        case .reconnectUpdateSource:
            return "reconnect_update_source" // 需要回连后继续更新资源
        @unknown default:
            return "unknown"
        }
    }

    @objc class func setProductType(_ type: ProductType) {
        DFTools.setUser(NSNumber(value: Int32(type.rawValue)), forKey: "ProductType")
    }

    @objc class func getproductType() -> ProductType {
        if let val = DFTools.getUserByKey("ProductType") as? NSNumber,
           let type = ProductType(rawValue: val.uintValue) {
            return type
        } else {
            return .normal
        }
    }

    @objc class func ufwDataSave(_ data: Data, path url: URL) {
        var fname = url.lastPathComponent
        guard let docDir = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first else {
            return
        }
        let basicPath = (docDir as NSString).appendingPathComponent(OTA_UPGRADE)
        let fm = FileManager.default
        var isDir: ObjCBool = false
        let isDirExist = fm.fileExists(atPath: basicPath, isDirectory: &isDir)

        if !(isDirExist && isDir.boolValue) {
            do {
                try fm.createDirectory(atPath: basicPath, withIntermediateDirectories: true, attributes: nil)
            } catch {
                JLLogManager.logLevel(.DEBUG, content: "Create upgrade Directory Failed.")
            }
        }
        var docPath = (basicPath as NSString).appendingPathComponent(fname)
        if fm.fileExists(atPath: docPath) {
            let arr = fname.components(separatedBy: ".")
            let dfm = DateFormatter()
            dfm.dateFormat = "yyyyMMddHHmmss"
            let newDateStr = dfm.string(from: Date())
            if arr.count >= 2 {
                fname = "\(arr[0])_\(newDateStr).\(arr[1])"
            } else {
                fname = "\(fname)_\(newDateStr)"
            }
        }
        docPath = (basicPath as NSString).appendingPathComponent(fname)
        fm.createFile(atPath: docPath, contents: data, attributes: nil)
    }

    /// 创建存储路径名字
    /// ufw名字
    /// - Parameter fileName: 文件名
    @objc class func targetSavePath(_ fileName: String) -> URL {
        var targetName = fileName
        let docDir = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first ?? ""
        let basicPath = (docDir as NSString).appendingPathComponent(OTA_UPGRADE)
        let fm = FileManager.default
        var isDir: ObjCBool = false
        let isDirExist = fm.fileExists(atPath: basicPath, isDirectory: &isDir)

        if !(isDirExist && isDir.boolValue) {
            do {
                try fm.createDirectory(atPath: basicPath, withIntermediateDirectories: true, attributes: nil)
            } catch {
                JLLogManager.logLevel(.DEBUG, content: "Create upgrade Directory Failed.")
            }
        }
        var docPath = (basicPath as NSString).appendingPathComponent(targetName)
        if fm.fileExists(atPath: docPath) {
            let arr = targetName.components(separatedBy: ".")
            let dfm = DateFormatter()
            dfm.dateFormat = "yyyyMMddHHmmss"
            let newDateStr = dfm.string(from: Date())
            if arr.count >= 2 {
                targetName = "\(arr[0])_\(newDateStr).\(arr[1])"
            } else {
                targetName = "\(targetName)_\(newDateStr)"
            }
        }
        docPath = (basicPath as NSString).appendingPathComponent(targetName)
        return URL(fileURLWithPath: docPath)
    }
}

#endif

