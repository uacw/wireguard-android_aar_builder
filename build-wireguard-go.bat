@echo off
REM Скрипт сборки libwg-go.so для всех Android архитектур с 16KB поддержкой

echo Building WireGuard Go library for Android with 16KB page size support...

REM Путь к Android NDK
REM УКАЖИТЕ СВОЙ ПУТЬ!
set ANDROID_NDK_HOME=D:\Main\AndroidStudio\sdk\ndk\27.0.12077973

REM Общие настройки Go
set GOOS=android
set CGO_ENABLED=1
set CGO_LDFLAGS=-O2 -s -w -Wl,-z,max-page-size=16384

REM Переход в папку с Go кодом
cd /d D:\Main\Android_Intern\projects\wireguard-android\tunnel\tools\libwg-go

REM Создаем выходные папки
mkdir output\arm64-v8a 2>NUL
mkdir output\armeabi-v7a 2>NUL
mkdir output\x86 2>NUL
mkdir output\x86_64 2>NUL

echo Building for arm64-v8a...
set GOARCH=arm64
set CC=%ANDROID_NDK_HOME%\toolchains\llvm\prebuilt\windows-x86_64\bin\aarch64-linux-android21-clang.cmd
go build -tags linux -ldflags="-X golang.zx2c4.com/wireguard/ipc.socketDirectory=/data/data/com.wireguard.android/cache/wireguard -buildid=" -v -trimpath -buildvcs=false -o output\arm64-v8a\libwg-go.so -buildmode c-shared

echo Building for armeabi-v7a...
set GOARCH=arm
set CC=%ANDROID_NDK_HOME%\toolchains\llvm\prebuilt\windows-x86_64\bin\armv7a-linux-androideabi21-clang.cmd
go build -tags linux -ldflags="-X golang.zx2c4.com/wireguard/ipc.socketDirectory=/data/data/com.wireguard.android/cache/wireguard -buildid=" -v -trimpath -buildvcs=false -o output\armeabi-v7a\libwg-go.so -buildmode c-shared

echo Building for x86_64...
set GOARCH=amd64
set CC=%ANDROID_NDK_HOME%\toolchains\llvm\prebuilt\windows-x86_64\bin\x86_64-linux-android21-clang.cmd
go build -tags linux -ldflags="-X golang.zx2c4.com/wireguard/ipc.socketDirectory=/data/data/com.wireguard.android/cache/wireguard -buildid=" -v -trimpath -buildvcs=false -o output\x86_64\libwg-go.so -buildmode c-shared

echo Building for x86...
set GOARCH=386
set CC=%ANDROID_NDK_HOME%\toolchains\llvm\prebuilt\windows-x86_64\bin\i686-linux-android21-clang.cmd
go build -tags linux -ldflags="-X golang.zx2c4.com/wireguard/ipc.socketDirectory=/data/data/com.wireguard.android/cache/wireguard -buildid=" -v -trimpath -buildvcs=false -o output\x86\libwg-go.so -buildmode c-shared

echo.
echo Build completed! Libraries saved in output\ folder
echo.
echo Verifying 16KB alignment:
echo.

REM Проверка выравнивания (если есть readelf в PATH)
for %%f in (output\*\libwg-go.so) do (
    echo Checking %%f
    readelf -l "%%f" | findstr "LOAD.*align"
    echo.
)

echo Done!
pause