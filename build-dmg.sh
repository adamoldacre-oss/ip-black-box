#!/bin/bash
set -e

APP_NAME="IPBlackBox"
DMG_NAME="IPBlackBox"
DMG_FINAL="${DMG_NAME}.dmg"
DMG_TEMP="${DMG_NAME}-temp.dmg"
STAGING_DIR="dmg-staging"
VOLUME_NAME="IP Black Box"

# Build the app bundle first
bash build-app.sh

echo "Creating DMG..."

# Set up staging directory
rm -rf "${STAGING_DIR}"
mkdir -p "${STAGING_DIR}"
cp -r "${APP_NAME}.app" "${STAGING_DIR}/"
ln -s /Applications "${STAGING_DIR}/Applications"

# Create writable DMG from staging dir
rm -f "${DMG_TEMP}" "${DMG_FINAL}"
hdiutil create \
    -volname "${VOLUME_NAME}" \
    -srcfolder "${STAGING_DIR}" \
    -ov \
    -format UDRW \
    "${DMG_TEMP}" > /dev/null

# Convert to compressed read-only DMG
hdiutil convert "${DMG_TEMP}" \
    -format UDZO \
    -imagekey zlib-level=9 \
    -o "${DMG_FINAL}" > /dev/null

# Clean up
rm -f "${DMG_TEMP}"
rm -rf "${STAGING_DIR}"

SIZE=$(du -sh "${DMG_FINAL}" | cut -f1)
echo "Done: ${DMG_FINAL} (${SIZE})"
echo "Install: open ${DMG_FINAL}"
