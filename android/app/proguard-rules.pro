# TFLite
-keep class org.tensorflow.** { *; }
-keep class org.tensorflow.lite.** { *; }
-keep class org.tensorflow.lite.gpu.** { *; }
-dontwarn org.tensorflow.lite.gpu.**

# Flutter plugins
-keep class io.flutter.** { *; }
-keep class com.eyedeadevelopment.** { *; }

# Hive
-keepclassmembers class * {
    @HiveField <fields>;
}

# Google Play Core — Flutter references these but we don't use deferred components
# R8 strips them aggressively; tell it to ignore missing references instead
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }
-dontwarn io.flutter.embedding.android.FlutterPlayStoreSplitApplication
-dontwarn io.flutter.embedding.engine.deferredcomponents.**