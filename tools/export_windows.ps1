# Builds a Windows copy of the game and zips it so you can send it to friends.
# One-time: in the Godot editor open Project > Export > "Manage Export Templates" > Download and Install (about 1 GB).
# Run from the repo root:  powershell -File tools/export_windows.ps1
$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force build | Out-Null
godot --headless --path godot --export-release "Windows Desktop" ../build/BibleGame.exe
if ($LASTEXITCODE -ne 0) { throw "Export failed. Are the export templates installed?" }
Compress-Archive -Path build/BibleGame.exe, build/libterrain.windows.release.x86_64.dll -DestinationPath build/BibleGame-windows.zip -Force
"{0:N0} MB -> build/BibleGame-windows.zip" -f ((Get-Item build/BibleGame-windows.zip).Length / 1MB)