-keep class io.flutter.** { *; }
-dontwarn io.flutter.**
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod
-dontwarn com.google.android.play.core.**
-keepclassmembers enum * { *; }

# google_mobile_ads pulls androidx.work, and androidx.startup opens the Room
# database before any Dart code runs. R8 strips WorkDatabase_Impl's no-arg
# constructor, so the release build crashes at launch while analyze, the tests
# and a debug build all pass. Kept here so that cannot happen again.
-keep class androidx.work.** { *; }
-keep class * extends androidx.room.RoomDatabase { *; }
-keepclassmembers class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.room.** { *; }
-dontwarn androidx.work.**
-dontwarn androidx.room.**
