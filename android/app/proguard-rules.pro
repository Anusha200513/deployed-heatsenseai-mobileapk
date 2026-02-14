# ============================================
# HeatSense AI - ProGuard Rules for Production APK
# ============================================

# ============================================
# Flutter Engine Rules
# ============================================
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# ============================================
# HeatSense AI Model Classes
# Keep all model classes from being obfuscated
# ============================================
-keep class com.example.heatwavemobileapp.models.** { *; }

# Keep JSON serialization working
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes SourceFile,LineNumberTable

# Keep model classes with their JSON annotations
-keep class * implements java.io.Serializable { *; }
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    !static !transient <fields>;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# ============================================
# Supabase / GoTrue / Realtime
# ============================================
-keep class io.supabase.** { *; }
-keep class com.google.gson.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# ============================================
# OkHttp / Retrofit (if used)
# ============================================
-dontwarn okhttp3.**
-dontwarn okio.**
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }

# ============================================
# Kotlin Coroutines
# ============================================
-keepnames class kotlinx.coroutines.internal.MainDispatcherFactory {}
-keepnames class kotlinx.coroutines.CoroutineExceptionHandler {}
-keepclassmembernames class kotlinx.** {
    volatile <fields>;
}

# ============================================
# Geolocator Plugin
# ============================================
-keep class com.baseflow.geolocator.** { *; }

# ============================================
# URL Launcher Plugin
# ============================================
-keep class io.flutter.plugins.urllauncher.** { *; }

# ============================================
# Shared Preferences
# ============================================
-keep class io.flutter.plugins.sharedpreferences.** { *; }

# ============================================
# General Android Rules
# ============================================
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

-keepclassmembers class * extends android.app.Activity {
    public void *(android.view.View);
}

# Keep R8 from removing native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep enum classes
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# Keep Parcelables
-keepclassmembers class * implements android.os.Parcelable {
    public static final ** CREATOR;
}

# ============================================
# Debugging (Remove in production if desired)
# ============================================
# -keepattributes SourceFile,LineNumberTable
# -renamesourcefileattribute SourceFile

# ============================================
# Optimization Settings
# ============================================
-optimizationpasses 5
-dontusemixedcaseclassnames
-verbose

# Don't warn about missing classes from external libraries
-dontwarn java.lang.invoke.**
-dontwarn javax.annotation.**
-dontwarn kotlin.**
-dontwarn kotlinx.**

