# Flutter's own consumer rules already keep the engine; keeping io.flutter.** here
# as well pulled the whole engine surface into the dex and cost megabytes.
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod
-dontwarn com.google.android.play.core.**
-keepclassmembers enum * { *; }

# google_mobile_ads pulls androidx.work, and androidx.startup opens the Room
# database before any Dart code runs. R8 strips WorkDatabase_Impl's no-arg
# constructor, so the release build crashes at launch while analyze, the tests
# and a debug build all pass. Only the database and its generated implementation
# are kept: keeping all of androidx.work and androidx.room cost about four
# megabytes of dex for a class that is never used by the app itself.
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
-keep class * extends androidx.room.RoomDatabase { *; }
-keepclassmembers class * extends androidx.room.RoomDatabase { <init>(); }
-dontwarn androidx.work.**
-dontwarn androidx.room.**
