# KOReader Fix for Kindle Basic 3 (2019) — ARMHF/Softfp Issue

KOReader v2026.03 crashes on Kindle Basic 3 (2019, firmware 5.16+) due to an undocumented ABI incompatibility between the softfp (ARMEL) build and the hardfp (ARMHF) system.

This repository documents the root cause and provides a complete fix.

## The Problem

**KOReader's Kindle build is compiled with ARMEL (softfp)** for backwards compatibility with older Kindles (Kindle 4/Touch from 2011-2012).

**The Kindle Basic 3 (2019) uses ARMHF (hardfp)** with a stricter dynamic linker that rejects softfp libraries (e_flags `0x05000200`).

Even after patching the ELF `e_flags` header to bypass the linker, the actual machine code still uses softfp calling conventions for floating-point arguments, causing **SIGSEGV** when the CRE renderer calls hardfp system libm functions.

## The Solution

Use the **Kobo build's libraries** (natively compiled as ARMHF) with the Kindle's Lua code and device-specific configuration.

## Requirements

- Kindle Basic 3 (2019), firmware 5.16+
- Jailbroken with KUAL installed
- Linux/WSL with Python 3

## Quick Install

```bash
VERSION='v2026.03'
KINDLE=/media/$USER/Kindle

# Download both builds
wget https://github.com/koreader/koreader/releases/download/$VERSION/koreader-kindle-$VERSION.zip
wget https://github.com/koreader/koreader/releases/download/$VERSION/koreader-kobo-$VERSION.zip

mkdir -p ~/KINDLE/kindle ~/KINDLE/kobo
cd ~/KINDLE/kindle && unzip ../koreader-kindle-$VERSION.zip
cd ~/KINDLE/kobo && unzip ../koreader-kobo-$VERSION.zip

# Install Kindle base
cp -r ~/KINDLE/kindle/koreader $KINDLE/

# Replace with Kobo's hardfp libraries
sudo cp ~/KINDLE/kobo/koreader/libs/* $KINDLE/koreader/libs/
sudo cp ~/KINDLE/kobo/koreader/luajit $KINDLE/koreader/luajit
sudo chmod +x $KINDLE/koreader/luajit

# Install SHA2 stub
sudo cp files/sha2_stub.lua $KINDLE/koreader/ffi/sha2.lua

# Apply koreader.sh patch
sudo cp files/koreader.sh $KINDLE/koreader/koreader.sh
```

Eject the Kindle, open KUAL, and launch KOReader.

## What Gets Modified

| File | Change | Reason |
|------|--------|--------|
| `koreader/libs/*.so` (36 files) | Replaced with Kobo build | Native hardfp libraries |
| `koreader/luajit` | Replaced with Kobo build | Native hardfp executable |
| `koreader/ffi/sha2.lua` | Replaced with stub | 64-bit arithmetic fails on ARM 32-bit |
| `koreader/koreader.sh` | 3 blocks added | remount exec, bind mount tmpfs, ld.so.preload |

## Technical Details

See [docs/KOReader_Kindle_Basic3_Fix_v2.pdf](docs/KOReader_Kindle_Basic3_Fix_v2.pdf) for the complete technical write-up including:

- ARM ABI deep-dive (ARMEL vs ARMHF)
- ELF `e_flags` field analysis
- All 5 problems encountered and solutions
- Step-by-step debugging process
- Common pitfalls (e.g., reading offset 0x18 instead of 0x24)

## Why This Isn't Documented

This specific issue affects **Kindle Basic 3 and newer Kindles with firmware ≥5.16** but has not been publicly diagnosed. There are open issues on the KOReader repository about these devices not working, but without technical analysis of the root cause.

## Credits

Discovered and documented by [@elsemia](https://github.com/elsemia) with technical assistance from Claude (Anthropic).

## License

MIT
