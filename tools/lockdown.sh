#!/usr/bin/env bash
# Optional: hide the stock LineageOS apps so the phone really has only 3 skills.
# Nothing is deleted. Undo any app with:  adb shell pm enable <package>
# Run with the phone plugged in and USB debugging on.
set -u

APPS=(
  org.lineageos.jelly       # browser
  org.lineageos.eleven      # music
  org.lineageos.etar        # calendar
  org.lineageos.recorder    # recorder
  org.lineageos.glimpse     # gallery
)

echo "Making Minimal the home screen..."
adb shell cmd package set-home-activity dev.minimal.minimal_phone/.MainActivity

for pkg in "${APPS[@]}"; do
  if adb shell pm list packages | tr -d "\r" | grep -q "package:$pkg$"; then
    echo "Hiding $pkg"
    adb shell pm disable-user --user 0 "$pkg" >/dev/null
  fi
done

echo "Done. Press the home button."
