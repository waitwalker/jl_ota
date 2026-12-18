package com.jieli.otasdk.data.constant

import com.jieli.jl_bt_ota.constant.ErrorCode

/**
 * Android 端 OTA 升级结束结果码
 *
 * - 0：升级成功
 * - 负值（如 -1001）：插件侧定义的流程结果，避免和杰理 SDK 的非负错误码冲突
 * - 其余正值：透传杰理 [ErrorCode]
 */
enum class OtaEndCode(val code: Int) {
    /** OTA 升级成功完成 */
    SUCCESS(ErrorCode.ERR_NONE),

    /** OTA 升级已取消（用户或系统主动取消） */
    CANCELLED(-1001),

    /** 当前已有 OTA 升级任务正在执行 */
    OTA_IN_PROGRESS(ErrorCode.SUB_ERR_OTA_IN_HANDLE),

    /** 未找到有效的固件升级文件 */
    NO_OTA_FILE(ErrorCode.SUB_ERR_DATA_NOT_FOUND),

    /** 未知错误 */
    UNKNOWN(ErrorCode.ERR_UNKNOWN);
}
