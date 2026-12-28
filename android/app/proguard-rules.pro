# The app reads only Latin script. The plugin also refers to these optional
# language packages, so the release build must not fail when they are missing.
# Remove a line when you add the package for that language.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
