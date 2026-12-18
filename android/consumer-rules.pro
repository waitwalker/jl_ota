# jl_ota 插件传递给宿主的最小 R8/ProGuard 规则（适配 AGP 9 R8 Full Mode）
# 只保留 JNI / 插件入口必须维持原名的符号。禁止全局 -keep io.flutter.** 或宽泛 -keepattributes。

# GeneratedPluginRegistrant 直接 new。允许混淆类名，但禁止裁掉类和无参构造
# （规避 R8 误删 FlutterPlugin 实现，见 flutter/flutter#154580）。
-keep,allowobfuscation class com.jieli.otasdk.JlOtaPlugin {
    public <init>();
}

# libjl_ota_auth.so：FindClass("com/jieli/jl_bt_ota/impl/RcspAuth")
# + RegisterNatives 只查找下面 4 个 native 方法。类名不能混淆，其余 Java 方法可以。
-keep class com.jieli.jl_bt_ota.impl.RcspAuth {
    native boolean nativeInit();
    native byte[] getRandomAuthData();
    native int setLinkKey(byte[]);
    native byte[] getEncryptedAuthData(byte[]);
}

# 导出符号 Java_com_jieli_jl_1bt_1ota_util_ParseDataUtil_nativeFilterFile
# 类名和方法名都不能混淆。同文件里的 Java 解析方法仍可由 R8 混淆或裁剪。
-keep class com.jieli.jl_bt_ota.util.ParseDataUtil {
    native int nativeFilterFile(byte[], int, int, int);
}
