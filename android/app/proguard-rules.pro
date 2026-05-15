# Flutter ProGuard Rules
# https://flutter.dev/docs/deployment/android#shrinking-code

# Play In-App Update
-keep class com.google.android.play.core.appupdate.** { *; }

# Play Core tasks: Flutter embedding references old play.core.tasks.* (moved to GMS).
# App does not use deferred components; these paths are never executed.
# Suppress R8 missing-class errors for SDK 34 compatibility.
-dontwarn com.google.android.play.core.tasks.OnFailureListener
-dontwarn com.google.android.play.core.tasks.OnSuccessListener
-dontwarn com.google.android.play.core.tasks.Task

# Keep Flutter wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Keep Google Play Services used by Android phone number hints and maps.
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# Credential Manager classes may be referenced by transitive Android libraries.
-keep class androidx.credentials.** { *; }
-keep class androidx.credentials.playservices.** { *; }

# Keep native video playback / ExoPlayer
-keep class com.google.android.exoplayer2.** { *; }
-dontwarn com.google.android.exoplayer2.**

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep Parcelables
-keepclassmembers class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator *;
}

# Keep Serializable classes
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# ConnectRPC / Protobuf
-keep class * extends com.google.protobuf.GeneratedMessageLite { *; }
-keep class * extends com.google.protobuf.GeneratedMessageV3 { *; }
