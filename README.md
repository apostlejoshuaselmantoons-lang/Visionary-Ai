# VisionForge AI (Android)

A creative studio prototype for planning images, videos, characters and storyboards.
Image and video generation is not connected yet.

## Install
Download `VisionForgeAI.apk` from the Releases page, open it on an Android 8.0+ phone,
and allow installation from your browser when asked.

## Edit and build
The whole interface is `app/assets/index.html`. Run `bash build.sh` on Ubuntu 24.04.
GitHub Actions also builds a **test** APK on each push. It is signed with a throwaway key,
so it cannot update an installed release. Sign releases with your own private key:

    KEYSTORE=/path/to/visionforge.jks KEYSTORE_PASS=yourpassword bash build.sh

Never commit the keystore or its password.
