# Ys WineBox
## Introduction and Status

This repository contain a WIP scripts needed to launch a number of Ys PC games on Rocknix CFW. It uses Wine + Box86/Box64. I tested these following games on Anbernic RG 40XX H and Powkiddy RGB30:
* Ys I & II Chronicles+
* Ys: The Oath in Felghana
* Ys VI: The Ark of Napishtim

Splash binary is taken from [JeodC/RHH-Wine](https://github.com/JeodC/RHH-Wine) repo and should not interfere with his wine bottles.

It uses GPTOKEYB2 for mouse control with the following scehme
* Right joystick for mouse control
* Select + DPAD for mouse control on device with only left or without joystick
* Select + R2 for left click

## Screenshot

<img width="2656" height="2665" alt="PXL_20260801_024609146 MP_edit" src="https://github.com/user-attachments/assets/5dac69e0-4bd3-42be-959f-455570638269" />

## Pre-requisite before installation

1. Purchase the game via Steam or GOG. 
2. Handheld running Rocknix or Aurknix. Only Rocknix and Aurknix have the dependedncy needed to run the game.
3. Wine runner binaries. There are 2 types of wine binaries that has been tested:
    * Wine x86 (10.4 or older). Pre-build binaries [here](https://github.com/Kron4ek/Wine-Builds/releases/tag/10.4). You can select standard, `staging`, or `staging-tkg` build. Just make sure to get `x86` and not `amd64` or `amd64-wow64`. Newer version would not work due to compatibility issue between `box86` and newer wine version.
        * Better performance.
        * Slower start-up time.
        * Requires 32-bit subsystem support. Would not work on SM8650 and SM8750 devices (Ayn Odin 3 or Ayaneo Pocket S2).
        * Requires `box86`, which is pre-installed on Rocknix and Aurknix with 32-bit support.
    * Wine Hangover. Pre-build binaries [here](https://www.google.com). Download the arch linux package. Any version should work as Rocknix and Aurknix are 64-bit OS.
        * Faster start-up time.
        * Includes `box64` within wine.
        * Can work without 32-bit subsystem support.
        * Potentially more future proof.
        * Worse performance due to 32-bit to 64-bit translation process.
4. Portmaster. The scripts uses some of portmaster components. If you just freshly installed Rocknix/Aurknix, run portmaster harbourmaster app atleast once before installation.
5. WiFi connection for first run. Wine needs to download wine mono on first run. Not needed on subsequent run except if wine prefix is deleted and has to be re-build.

## Installation

1. Download repository as a zip and unzip it. Or clone the repository with `git clone`
2. Copy following files/folders to `roms/windows` directory inside rocknix storage partition
    * `.winecellar`
    * `ys_*` folders
    * `Ys*.sh` files
    * You can excludes certain folders/files if you don't own the game.
3. Copy the game data to `ys_*/data` folder. Example, `ys_1` directory structure should look like this:
    ```
        ys_1/
        ├───ys1.ini
        ├───splash.png
        └───data
            ├───config.exe
            ├───ys1plus.exe
            ├───release
            └───....
    ```
4. Untar/unzip the wine runner you have selected to `.winecellar`. 
    * The wine hangover package is made for arch linux and has to modified first. 
        * Untar the `hangover_(version)_arch_aarch64.JeodC/RHH-Wine](https://github.com/JeodC/RHH-Wine) repotar`. 
        * Go inside the directory and untar `hangover-wine_(version)_arch_aarch64.tar.zst`. A usr folder should be extracted.
        * Copy the 3 dll file to `usr/lib/wine/aarch64-windows/` directory. 
        * Rename the extracted `usr` folder to  `wine-(version)-hangover`.
        * Copy the renammed folder to `.winecelar` directory in your SD card.

    * An example directory structure after unzipping would be:
        ```
            .winecellar/
            ├───tools
            │   ├───splash
            └───wine-10.4-x86
                ├───bin
                ├───lib
                └───share
        ```

5. Boot the handheld and launch the game at least once. On the first run of any of the game, it will create a wine prefix, download/install wine mono and the process may take up to 5 minutes+.
    * Use the mouse to click install wine mono if a window appears.
6. Once the config window appears, these set the following setting need to be set in order for the game to work properly:
    * Full Screen
    * Disable Movie Playback
    * Resolution to the screen native resolution. Not quite necsessary but in the later 3D game, it may stretch the rendering.
7. Enjoy!!

## Limitation

1. Video cutscenes would not work due to video playback support issue and has to be disabled in the config. 
2. For the later 3D games, you may need to adjust the setting to the lowest setting with compressed texture. Especially on 1GB RAM device.
3. Untested on 2nd SD card. But SD card has to be formatted to ext4 filesystem. Wine would not work exFAT filesystem.
4. By default, WineD3D is used to convert DX8/DX9 to OpenGL.
    1. For device with Mali GPU, panforst GPU driver is much preferred.
    2. For device with Adreno GPU, you may try DXVK to improve performance further. Simply copy `d3d8.dll` and `d3d9.dll` to the `data` folder (same directory as the exe) of each game.
    3. Libmali vulkan driver would not work with dxvk due to lacking some extension needed by DXVK. Possible exception with RK3588 device as I have seen report that DXVK-Sarek can work on RK3588 libmali vulkan driver.

## Notes

1. Ys Origin was tested. But I encounter weird behaviour and unable to play the game. Likely due to DX9 feature requirement being slightly higher than Ys 6 or Felgana. May work on Adreno GPU with DXVK.
2. Trails in the Sky FC was also tested. Game was able to launch to menu but the game only render blackscreen and text dialog.
3. It is possible to adapt this to be compatible with [Pharos](https://github.com/JeodC/RHH-Ports/tree/main/ports/released/apps/pharos/pharos). I just don't have the time to do it myself. Feel free to fork this repo. Keep in mind that this repo, Portmaster and RHH-Ports are licenses under MIT license.
