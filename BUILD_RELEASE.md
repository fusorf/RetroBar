# Building RetroBar with Windows 7 Aero Theme

## Prerequisites

- Windows OS
- .NET SDK 6.0 or later (for net6.0-windows target)
- OR Visual Studio 2019/2022 with .NET desktop development workload

## Quick Build

### Using Command Line

```powershell
# Navigate to the RetroBar directory
cd RetroBar

# Restore NuGet packages
dotnet restore

# Build for .NET 6.0 Windows (recommended)
dotnet build -c Release -f net6.0-windows

# OR build for .NET Core 3.1
dotnet build -c Release -f netcoreapp3.1

# OR build for .NET Framework 4.8
dotnet build -c Release -f net480
```

### Using Visual Studio

1. Open `RetroBar.sln` in Visual Studio
2. Select "Release" configuration
3. Build → Build Solution (Ctrl+Shift+B)

## Output Locations

- **net6.0-windows**: `RetroBar/bin/Release/net6.0-windows/`
- **netcoreapp3.1**: `RetroBar/bin/Release/netcoreapp3.1/`
- **net480**: `RetroBar/bin/Release/net480/`

## Testing the Windows 7 Aero Theme

1. Build the project using the instructions above
2. Navigate to the output directory
3. Run `RetroBar.exe`
4. Right-click the taskbar → RetroBar Settings
5. Go to "Theme" tab
6. Select "Windows 7 Aero" from the dropdown
7. Click Apply

## What to Test

### Visual Appearance
- ✓ Taskbar height should be 40px (taller than Vista)
- ✓ Background should be lighter and more translucent than Vista Aero
- ✓ Glass effect should be visible with Aero transparency
- ✓ Floating Start button should work (separate window)

### Functionality
- ✓ All taskbar buttons should work normally
- ✓ Start menu should open/close correctly
- ✓ System tray icons should display properly
- ✓ Clock should be visible
- ✓ Multi-monitor support should work
- ✓ Auto-hide functionality should work

### Different Orientations
- ✓ Test taskbar at bottom (default)
- ✓ Test taskbar at top
- ✓ Test taskbar on left side
- ✓ Test taskbar on right side

## Creating a Release Build

### Manual Release Package

```powershell
# Build for net6.0-windows (recommended)
dotnet publish -c Release -f net6.0-windows -r win-x64 --self-contained false -o publish/RetroBar-Windows7

# Create a zip file
Compress-Archive -Path publish/RetroBar-Windows7/* -DestinationPath RetroBar-Windows7-v1.0.0.8-preview.zip
```

### Self-Contained Release (includes .NET runtime)

```powershell
# Build with runtime included (larger file, but no .NET required)
dotnet publish -c Release -f net6.0-windows -r win-x64 --self-contained true -o publish/RetroBar-Windows7-Standalone

# Create a zip file
Compress-Archive -Path publish/RetroBar-Windows7-Standalone/* -DestinationPath RetroBar-Windows7-v1.0.0.8-preview-standalone.zip
```

## Known Limitations in Current Release

This is a preview release with the base Windows 7 Aero theme. The following advanced features are **not yet implemented**:

- ❌ Start button fade animation on hover
- ❌ Task button hover effect with dominant icon color
- ❌ Application pinning functionality
- ❌ Jump lists
- ❌ Progress indicators in taskbar buttons
- ❌ Aero Peek thumbnails (may be provided by ManagedShell)

These features will be added in future releases.

## Troubleshooting

### Theme not appearing in list
- Make sure `RetroBar/Themes/Windows 7 Aero.xaml` exists in the output directory
- Check that the file was copied during build (it should be set to CopyToOutputDirectory)

### Compilation errors
- Ensure you have the correct .NET SDK installed
- Try restoring NuGet packages: `dotnet restore`
- Clean and rebuild: `dotnet clean && dotnet build`

### Runtime errors
- Check Windows Event Viewer for detailed error messages
- Ensure ManagedShell NuGet package was restored correctly
- Try running as Administrator (some shell integration features may require elevated privileges)

## Reporting Issues

If you encounter any issues with the Windows 7 Aero theme:
1. Note your Windows version
2. Note which .NET target you're using (net6.0-windows, netcoreapp3.1, or net480)
3. Include screenshots if visual issues
4. Check the application log (if available)

## Next Steps

After testing this base theme, the following enhancements are planned:
1. Start button fade animation
2. Task button hover effects with icon color extraction
3. Application pinning support
4. Enhanced glass reflection overlay texture
