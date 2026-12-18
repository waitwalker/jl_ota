# example 示例应用专属 R8 规则（配合 AGP 9 proguard-android-optimize.txt 与 R8 Full Mode）
# jl_ota 插件自身及杰理 OTA JNI 规则已由插件 consumer-rules.pro 自动传递，无需在此重复声明。

# 保留行号便于通过 mapping.txt 还原 Release 崩溃栈，并隐藏原始源文件名
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# RxBus 的 @Subscribe / @Produce 规则由 rxbus AAR 的 proguard.txt 传递。
# 当前示例和 jl_file_transfer 都没有这些注解，这里不再重复声明。

# OkHttp 可选 TLS 提供者（JVM 侧依赖，Android 运行时不存在）
-dontwarn org.bouncycastle.**
-dontwarn org.conscrypt.**
-dontwarn org.openjsse.**
