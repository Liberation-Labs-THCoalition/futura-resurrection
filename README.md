# Singer Futura CE-100/CE-200 Resurrection Kit

**Bringing orphaned embroidery machines back to life.**

Singer discontinued the Futura software and DRAWStitch/Compucon (the company that built the embroidery framework) is gone. Thousands of Singer Futura CE-100 and CE-200 machines are paperweights because the software can't be installed on modern systems and the original install CDs are lost.

This kit provides the missing compatibility layer — stub DLLs, shim wrappers, and registry entries that let the Futura application run without the original installer.

## What's Included

- **Stub DLLs** — minimal implementations of UI, licensing, and utility libraries that the app checks for but doesn't need for core embroidery functionality
- **Shim DLLs** — wrappers that bridge version mismatches between the app and older Compucon framework DLLs (e.g., `cdesdata11.dll` → `cpswdesdata.dll` with 197 function forwards)
- **Registry entries** — the keys the app checks on startup to verify installation
- **Installer script** — automated setup for Windows 7/10/11

## What You Still Need

- **The Futura application files** (`futura.exe` and associated files) from:
  - Your original Singer Futura CD
  - An existing installation on another computer
  - The updates at [futura-support.com](http://futura-support.com/node/all/software)
- **The Singer Futura CE-100 or CE-200 machine** with USB cable
- **Windows 7, 10, or 11** (tested on Windows 7 x64)

## Installation

1. Copy your Futura application files to `C:\Futura`
2. Right-click `install.bat` → **Run as administrator**
3. Double-click `run-futura.bat` to launch

## How It Works

The Futura software depends on ~20 DLLs from the Compucon embroidery framework. The original installer was the only way to get them, and it no longer runs on modern Windows. This kit provides:

### Stub DLLs (UI/Utility — don't need real implementations)
| DLL | Purpose | What our stub does |
|-----|---------|-------------------|
| CF_Splash.dll | Splash screen | Returns immediately |
| CF_Languages.dll | Localization | Empty |
| CheckMyID.dll | License verification | Returns "authorized" |
| CTNet11.dll | Network license check | Returns "authorized" |
| WINTAB32.dll | Pen tablet support | Returns "no tablet" |
| LT*.dll | LeadTools imaging | Returns defaults |
| epsimp32.dll | EPS import | Empty |
| FirmwareWriter.dll | Firmware updates | Empty |
| cbrln11.dll | Break line editing | Returns success |
| ccomport.dll | COM port comms | Returns success |

### Shim DLLs (Version Bridge — forward to older real DLLs)
| DLL | Purpose | How it works |
|-----|---------|-------------|
| cdesdata11.dll | Embroidery data engine | Forwards 197/207 functions to cpswdesdata.dll |
| cipro11.dll | Image processing | Forwards 34/37 functions to cipro11_real.dll |
| CFormats11.dll | File format I/O | Stub with proper class exports |
| cstpro11.dll | Stitch processor | Stub with proper class exports |
| cexed11.dll | Design execution | Stub |

### Real DLLs (From the AutoPunch CD)
| DLL | Purpose |
|-----|---------|
| cpswdesdata.dll | Original embroidery data engine (older version) |
| cipro11_real.dll | Original image processing library |

## Limitations

- **Stub DLLs return defaults** — features that depend on stubbed functions (EPS import, pen tablet, LeadTools imaging) won't work. Core embroidery design and machine communication should work.
- **Font loading** is stubbed — custom fonts may not load.
- **The app may crash on specific operations** that call deeply into stubbed functions. Basic design editing and machine communication are the primary targets.

## Technical Details

The shim DLLs were built by analyzing the PE import tables of the Futura executable and comparing against the exports of older Compucon DLLs recovered from a Singer AutoPunch CD. The version mismatch is primarily:
- Virtual method dispatch (`UAE` calling convention) in the newer app vs non-virtual (`QAE`) in the older DLLs
- New `CDesDataJapan` and `ICDesData` classes that didn't exist in the older framework

The forwarding works because the underlying function signatures are identical — only the C++ vtable layout differs, and DLL-boundary forwarding bypasses the vtable.

## Contributing

If you have:
- A working Singer Futura base install CD (not AutoPunch) — the real Compucon DLLs would replace our stubs
- A copy of Creative DRAWings embroidery software — it uses the same framework
- Experience with PE reverse engineering — help us improve the shims

Please open an issue or PR.

## License

The stub and shim DLLs in this repository are original works released under MIT license. The real DLLs (`cpswdesdata.dll`, `cipro11_real.dll`) are from Singer's AutoPunch CD and are redistributed for interoperability with orphaned hardware, per the reverse engineering provisions of copyright law.

## Credits

Built by Nexus @ Liberation Labs / Transparent Humboldt Coalition.
From Madame Trash Heap — ewaste and hope, held together by the work of people who refuse to let good hardware die.
