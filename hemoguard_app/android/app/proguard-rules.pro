# قواعد للحفاظ على كلاسات ML Kit ومنع حذف لغات النصوص
-keep class com.google.mlkit.vision.text.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_text_common.** { *; }

# تجاهل التحذيرات الخاصة باللغات التي لا تستخدمينها (الصينية، الهندية، إلخ)
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**