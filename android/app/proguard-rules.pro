# Keep Google Play Services classes
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# Keep smart_auth plugin classes
-keep class fman.ge.smart_auth.** { *; }
-dontwarn fman.ge.smart_auth.**

# Keep authentication related classes
-keep class com.google.android.gms.auth.** { *; }
-keep class com.google.android.gms.auth.api.** { *; }
-keep class com.google.android.gms.auth.api.credentials.** { *; }

# Keep Google Play Core classes for split installs
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.splitcompat.** { *; }
-keep class com.google.android.play.core.splitinstall.** { *; }
-keep class com.google.android.play.core.tasks.** { *; }

# Keep Firebase classes if using Firebase
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# General Flutter rules
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
