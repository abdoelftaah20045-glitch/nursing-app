# قواعد R8 لنسخة الإصدار.
#
# الواجهة كلها Dart، فالجزء الجافا/كوتلن هو محرّك Flutter والإضافات
# (geolocator، image_picker، app_links، connectivity_plus، shared_preferences).
# كل إضافة بتشحن قواعدها بنفسها؛ اللي تحت شبكة أمان للمحرّك ونقاط الدخول.

-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }

# الإضافات المستخدمة فعليًا
-keep class com.baseflow.** { *; }
-keep class dev.fluttercommunity.plus.** { *; }

# لا تكسر أسماء الأنواع عند قراءة الأخطاء من الإصدار
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# Flutter's deferred-components manager references Play Core classes that are
# not on the classpath in a normal APK build. We do not use deferred
# components, so the missing references are warnings, not errors.
-dontwarn com.google.android.play.core.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**
