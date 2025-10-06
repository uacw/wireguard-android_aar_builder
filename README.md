# Building a 16KB-Aligned wireguard-android Library on Windows

This guide provides the necessary files and instructions to build the `wireguard-android` library from source on a Windows environment. The primary goal is to produce a `.aar` artifact with native shared libraries (`.so`) that are **16KB page-aligned**, making them compliant with Google Play requirements for apps targeting Android 15+.

The official project's build scripts are incompatible with Windows, and the pre-built artifacts on Maven Central are not 16KB-aligned. This custom process bypasses these issues.

### Prerequisites

* **Go:** The Go language toolchain. Must be installed and available in your system's PATH.
* **Android NDK:** The Android NDK, installed via Android Studio's SDK Manager.
* **Git:** For cloning the source repository.

### Build Instructions

**Step 1: Clone the Official Repository**

First, clone the `wireguard-android` source code.

```bash
git clone [https://git.zx2c4.com/wireguard-android](https://git.zx2c4.com/wireguard-android)
```
**Step 2: Place the Custom Build Files**

Place the following two files from this Gist into the cloned repository:

build-wireguard-go.bat: Place this file in the root of the wireguard-android directory.

build.gradle.kts: Use this file to overwrite the existing file at wireguard-android/tunnel/build.gradle.kts. This modified version disables the faulty native build process.

**Step 3: CRUCIAL - Configure Paths in build-wireguard-go.bat**

You must open build-wireguard-go.bat in a text editor and manually update the following two lines to match the paths on your local machine:
```bat
REM UPDATE THIS PATH to point to your NDK installation
set ANDROID_NDK_HOME=D:\Main\AndroidStudio\sdk\ndk\27.0.12077973

REM UPDATE THIS PATH to point to the cloned repository's go source folder
cd /d D:\Main\Android_Intern\projects\wireguard-android\tunnel\tools\libwg-go
```
**Step 4: Build the Native Libraries (.so files)**

Open a terminal (CMD or PowerShell) in the root of the wireguard-android project and run the batch script:
```bash
.\build-wireguard-go.bat
```
This will compile the Go source code for all four major Android architectures and place the resulting .so libraries into a new output/ directory inside tunnel/tools/libwg-go/.

**Step 5: Assemble the Final Android Library (.aar file)**

After the .so files have been successfully created, you need to package them into a complete Android Archive.

Copy the .so libraries: Manually copy the architecture folders (arm64-v8a, armeabi-v7a, etc.) from the output/ directory into wireguard-android/tunnel/src/main/jniLibs/. Create the jniLibs folder if it does not exist.

Run the Gradle build: From the root of the wireguard-android project (preferably in a Git Bash terminal), run the following command:
```bash
./gradlew :tunnel:assembleRelease
```
**Step 6: Locate the Final Artifact**

The build process will generate the final library file. You can find it at:

wireguard-android/tunnel/build/outputs/aar/tunnel-release.aar

This .aar file is now ready to be used in any Android project.

Acknowledgments
This process builds upon the official WireGuard for Android project by Jason A. Donenfeld and the WireGuard team.