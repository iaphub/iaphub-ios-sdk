#!/bin/sh

# Set the project name
PROJECT_NAME="Iaphub"
SCHEME_NAME="Iaphub"
BUILD_DIR="build"

# Ensure we are in the project root
cd "$(dirname "$0")/.."

# Clean the build directory
rm -rf $BUILD_DIR
mkdir $BUILD_DIR

# Archive for iOS Device
xcodebuild archive \
  -project $PROJECT_NAME.xcodeproj \
  -scheme $SCHEME_NAME \
  -destination "generic/platform=iOS" \
  -archivePath "$BUILD_DIR/$PROJECT_NAME-iOS" \
  SKIP_INSTALL=NO \
  BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
  GENERATE_INFOPLIST_FILE=YES

# Archive for iOS Simulator
xcodebuild archive \
  -project $PROJECT_NAME.xcodeproj \
  -scheme $SCHEME_NAME \
  -destination "generic/platform=iOS Simulator" \
  -archivePath "$BUILD_DIR/$PROJECT_NAME-iOS_Simulator" \
  SKIP_INSTALL=NO \
  BUILD_LIBRARY_FOR_DISTRIBUTION=YES \
  GENERATE_INFOPLIST_FILE=YES

# Create XCFramework
xcodebuild -create-xcframework \
  -framework "$BUILD_DIR/$PROJECT_NAME-iOS.xcarchive/Products/Library/Frameworks/$PROJECT_NAME.framework" \
  -framework "$BUILD_DIR/$PROJECT_NAME-iOS_Simulator.xcarchive/Products/Library/Frameworks/$PROJECT_NAME.framework" \
  -output "$BUILD_DIR/$PROJECT_NAME.xcframework"

# Zip the XCFramework
cd $BUILD_DIR
zip -r "$PROJECT_NAME.xcframework.zip" "$PROJECT_NAME.xcframework"
