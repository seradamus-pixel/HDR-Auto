# HDR-Auto

[Polski](README.md) | [English](README.en.md)

A lightweight Windows system-tray app that turns HDR on while media is playing
and restores the previous HDR state when playback stops.

## Download and run on Windows

1. [Download the Windows package](https://github.com/seradamus-pixel/HDR-Auto/releases/latest/download/HDR-Auto-Windows.zip).
2. Extract the ZIP to a folder of your choice.
3. Run `Uruchom-HDR-Auto.cmd`.
4. Right-click the tray icon to enable HDR manually, disable HDR, or exit the
   app.

No installer or administrator privileges are required. Windows 10 or 11 and an
active HDR-capable display are required.

Automatic switching uses media playback status reported by Windows. A media
player may need to support the system media controls for playback to be
detected.

## Start automatically with Windows

Run `Zainstaluj-Autostart.cmd`. It adds a shortcut for the current user to the
Windows Startup folder and launches HDR-Auto immediately.

## Notes

- HDR support is required from the display, graphics adapter, and cable.
- The app does not control or close the media player.
- If HDR was already enabled before playback starts, it remains enabled after
  playback stops.

## License

This project is distributed under the MIT License. See `LICENSE` for details.
