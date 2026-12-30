# Flutter wrapper and platform channels
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.embedding.** { *; }
-keep class com.kinetix.courier.** { *; }

# WebView JavaScript bridges (Turnstile & Seal Holder)
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}

# Firebase App Check & Play Integrity
-keep class com.google.firebase.appcheck.** { *; }
-keep class com.google.android.play.core.integrity.** { *; }

# Mobile Scanner (CameraX & ML Kit Barcode)
-keep class com.google.mlkit.** { *; }
-keep class androidx.camera.** { *; }

# Flutter Secure Storage / Tink / Keystore
-keep class com.google.crypto.tink.** { *; }
-keep class com.it_nomads.fluttersecurestorage.** { *; }
