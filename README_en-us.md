**[简体中文](./README.md) | English**

# MagixPlayer Introduction

MagixPlayer is a powerful local music player software designed to provide users with the best local music playback experience. It integrates a wide range of features including lyric display, karaoke-style lyric rendering, online lyric downloading, lyric editing, song tag recognition, album cover display, online album cover downloading, spectrum analysis, audio effect settings, taskbar thumbnail controls, theme colors, format conversion, and more. The player also offers highly customizable interface layouts and supports multiple playback kernels (BASS and FFMpeg). It is compatible with most common audio formats.

# Related Links

Please [click here](https://github.com/qjxmgs/MagixPlayer/releases) to download the latest version of MagixPlayer.

Extract the Windows x64 portable ZIP and run `MagixPlayer.exe`. The ZIP includes the Visual C++ and MFC runtimes and saves settings in the application directory by default. The FFmpeg playback engine is available separately.

# Main Features

* Lyrics display
* Mini mode
* Lyrics karaoke style display
* Show lyrics in the taskbar search box
* Desktop lyrics display
* Lyrics online download
* lyrics editing
* Song tag recognition and editing
* Spectrum analysis
* Album cover display
* Auto match download lyrics and album cover
* Sound effect settings (equalizer and reverb)
* Taskbar thumbnail button
* Theme color
* Support for cue format
* Background Gaussian Blur
* Format conversion
* Media library function
* customize interface layouts by xml

# Operating Instructions

You have the following ways to open and play a song:

1. Select the "Open File" item on the File menu;
2. Select the "Open folder" item on the File menu;
3. Click the "Select Folder" button or select the "Select Folder" item on the "Tools" menu, select a recently played folder in the popped up dialog, or click the "Open new folder" button to play a new folder;
4. Drag and drop the file or folder directly into the main window of the program;
5. Drag and drop the file or folder directly onto the program's icon or its shortcut icon.

# Instructions for use

**[Upstream usage guide](https://github.com/zhongyang219/MusicPlayer2/wiki) (Chinese).**

# Screen shoots

The player interface supports switching between multiple layouts, as well as dark and light modes.

Main window (UI2, light mode)▼

<img src="Screenshots/Main_window.png" style="zoom:80%;" />

Main window (UI2, light mode, show playlist)▼

<img src="Screenshots/main_window_with_playlist.png" style="zoom:80%;" />

Main window (UI2, dark mode)▼

<img src="Screenshots/Main_window2.png" style="zoom:80%;" />

Main window (UI1)▼

<img src="Screenshots/main_window_ui1.png" style="zoom:80%;" />

Main window (UI2)▼

<img src="Screenshots/main_window_ui2.png" style="zoom:80%;" />

Main window (UI3)▼

<img src="Screenshots/main_window_ui3.png" style="zoom:80%;" />

Main window (UI4)▼

<img src="Screenshots/main_window_ui4.png" style="zoom:80%;" />

Playback detail page (UI4)▼

<img src="Screenshots/main_window_ui4_detail.png" style="zoom:80%;" />

Main window (UI5)▼

<img src="Screenshots/main_window_ui5.png" style="zoom:80%;" />

Main window (Groove Music Style Windows 11)

<img src="Screenshots/main_window_ui_groove_music.png" style="zoom:80%;" />

Playback detail page (Groove Music Style Windows 11)

<img src="Screenshots/main_window_ui_groove_music_detail.png" style="zoom:80%;" />

Mini mode▼

<img src="Screenshots/Mini_mode.png" style="zoom:80%;" />

Show lyrics in Windows 10 search box▼

<img src="Screenshots/Cortana_lyric.png" style="zoom:80%;" />

Desktop lyrics▼

<img src="Screenshots/desktop_lyric.jpg" style="zoom:80%;" />

Option settings - Appearance Settings▼

<img src="Screenshots/en_us/options.png" style="zoom:80%;" />

Option settings - General Settings▼

<img src="Screenshots/en_us/options2.png" style="zoom:80%;" />

# Update log

**[Click here to view the update log.](https://github.com/qjxmgs/MagixPlayer/blob/master/Documents/update_log_en-us.md)**

# Development Environment Setup

Install Visual Studio 2022 with Desktop Development with C++, the Windows SDK, and the x86/x64 MFC component. Add CMake 3.24 or later and Ninja to `PATH`. Run `build_portable.bat` from the repository root. The x64 Release ZIP is written to `build-msvc-x64/packages/`. The script verifies and extracts the matching x64 audio dependencies.

You can also open `MagixPlayer.sln` to build with Visual Studio.
