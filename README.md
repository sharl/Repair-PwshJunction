# Repair-PwshJunction

Repair the old PowerShell path after updating the MSIX package.

PowerShell 7.7 and later are installed as an MSIX package. The package folder under `C:\Program Files\WindowsApps` contains the version number, so it changes when PowerShell is updated.

Existing shortcuts, file associations, and other settings may still point to the old MSI path:

```text
C:\Program Files\PowerShell\7\pwsh.exe
```

This script creates or repoints a directory junction at `C:\Program Files\PowerShell\7` so that the old path reaches the current MSIX package folder.

## Usage

Open Windows PowerShell 5.1, update PowerShell, then run the script from the directory where you saved it:

```powershell
winget update Microsoft.PowerShell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Repair-PwshJunction.ps1
```

If the junction already points to the current package folder, the script prints `No change` and does nothing.

To check what would happen without changing anything:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Repair-PwshJunction.ps1 -WhatIf
```

Creating the junction under `C:\Program Files` requires administrator rights. The script asks for elevation only when it needs to create or repoint the junction.

## Safety

- If the link path already exists and is not a junction, the script refuses to replace it.
- If the junction already points to the current package folder, the script does nothing.
- The script does not modify shortcuts, file associations, or Windows Terminal profiles.

## Limitations

This is a workaround, not a complete migration fix.

- References that contain the versioned WindowsApps path directly are not repaired. For example, an old Windows Terminal profile or a shortcut icon may still point to the previous package folder.
- The script looks up the `Microsoft.PowerShell` package for the current user. If the everyday account and the administrator account are separate, and the administrator account does not have the MSIX package, the lookup may fail.
- This does not provide an install-for-all-users or SYSTEM installation of PowerShell.

## Background

Japanese write-up:

https://zenn.dev/sharl/articles/d8f16ad4ff1304

Related issue:

https://github.com/PowerShell/PowerShell/issues/28612

## License

MIT
