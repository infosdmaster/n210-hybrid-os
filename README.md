# N210 Hybrid OS (`live-build` Tree)

Minimal Debian 13 (`trixie`, `amd64`) hybrid live ISO configuration tailored for the **Samsung NP-N210 PLUS** (Intel Atom N450, 2 GB RAM, 128 GB SSD, Intel GMA 3150, `1024×600`).

Output file: `n210-hybrid-os-13-amd64.hybrid.iso` + `.sha256` (701 packages resolved cleanly against live Debian 13.8 `trixie`: 526 MB `.deb` archives / 1,835 MB unpacked, ~580–680 MB compressed ISO).

## Option 1 — Build for Free in the Cloud (GitHub Actions, no Linux needed)
1. Upload the contents of this folder to a new **Public** GitHub repository.
2. Open **Actions → Build N210 Hybrid OS ISO → Run workflow**.
3. Wait ~5–10 minutes, go back to the main **Code** page, open **Releases** (on the right), and download `n210-hybrid-os-13-amd64.hybrid.iso` directly (published via GitHub Releases, which allows up to 2 GiB per file for free — avoiding the 500 MB Actions artifact cap on GitHub Free).

## Option 2 — Build with Docker (Windows / macOS / Linux)
- **Windows (PowerShell):** `.\build-with-docker.ps1`
- **Linux / macOS:** `./build-with-docker.sh`

## Option 3 — Build Directly on Debian / Ubuntu / Kali / WSL2
```bash
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  live-build debootstrap debian-archive-keyring \
  syslinux-common isolinux grub-efi-amd64-bin grub-pc-bin \
  mtools dosfstools xorriso squashfs-tools zstd ca-certificates
sudo ./build.sh
```

## Flash with Rufus
- **Boot selection:** `n210-hybrid-os-13-amd64.hybrid.iso`
- **Partition scheme:** `MBR` · **Target system:** `BIOS (or UEFI-CSM)`
- **Write mode:** `ISO Image mode` (use `DD Image mode` if the boot menu fails to appear)

## Verify Tree Without Building an ISO
```bash
PYTHONDONTWRITEBYTECODE=1 python3 tests/verify_tree.py
```
