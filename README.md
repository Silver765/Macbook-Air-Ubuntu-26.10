# Macbook Air Ubuntu 26.10

Scripts and notes for running **Ubuntu 26.10 on a 2018 MacBook Air (MacBookAir8,1, T2 chip)**, with Windows programs
and OpenBubbles. It's based on [t2linux/T2-Ubuntu](https://github.com/t2linux/T2-Ubuntu).

![Ubuntu 26.10 installed, in a test VM](docs/images/installed.png)

- **[ISSUES.md](ISSUES.md)**: every problem we had, its cause and its fix
- **[CHANGELOG.md](CHANGELOG.md)**: the revisions
- **[Install guide](docs/INSTALL-GUIDE.md)**: step by step, for a Mac with no macOS

## There is no ISO to download

The finished ISO contains Wi-Fi firmware that belongs to Apple, so it can't be shared. This repo has the scripts, not
the ISO or the firmware. If you only want Ubuntu on a T2 Mac, start with the
[official T2-Ubuntu releases](https://github.com/t2linux/T2-Ubuntu/releases) and the
[t2linux wiki](https://wiki.t2linux.org/).

## What works

| | Real MacBook Air | Notes |
|---|---|---|
| Starting and installing | Yes | |
| Keyboard | Yes | |
| Trackpad | No problems reported | Not checked separately |
| Sound | Yes | Speaker tuning needs `setup-ubuntu.sh` |
| Wi-Fi | Yes | Needs Apple's firmware |
| Bluetooth | Finds devices | Pairing not tested |
| Windows programs | Partly | Wine runs its own test commands. No real program tried yet |
| OpenBubbles | Not confirmed | Preinstalled; signing in not tested |
| Sleep | Yes, in a few tests | See issues 16, 19 and 20 |

**It doesn't work on Apple silicon Macs (M1 or newer).** For those, see [Asahi Linux](https://asahilinux.org/).

## Do I need the script or the ISO?

The ISO is private, so if you found this repo on GitHub, install the official T2-Ubuntu and run `setup-ubuntu.sh`. The
script is also needed after installing from the private ISO if you want Windows programs.

| | Private ISO | `setup-ubuntu.sh` |
|---|---|---|
| T2 kernels, installer and shutdown fixes | Yes | No, they're part of the ISO build |
| Apple's Wi-Fi firmware | Yes | No. See issue 6, or the [t2linux wiki](https://wiki.t2linux.org/) |
| OpenBubbles | Yes | No |
| **Windows programs (Wine)** | **No** | **Yes** |
| Compressed memory, smaller logs, no animations | No | Yes |
| Speaker tuning (MacBookAir8,1) | Yes | Yes |
| Keyboard light after sleep | Yes | Yes |
| Startup animation | Yes | Yes |
| Intel video driver | Yes | Yes, on T2 Macs |
| Crash report tool removed (about 500 MB) | Yes | Yes |
| Hidden start menu | Yes | No |
| Video, sleep, light sensor and heat settings | No | No. Set these yourself: issues 18 to 21 |

## Windows programs and low memory

On a normal Ubuntu 26.04 or 26.10:

    bash setup-ubuntu.sh          # add
    bash setup-ubuntu.sh --undo   # remove

On T2 Macs it also fixes the speaker tuning (MacBookAir8,1 only), the keyboard light after sleep and the startup
animation.

## What's in here

| Folder | What it is |
|---|---|
| `iso-build/` | T2-Ubuntu's build scripts, changed for 26.10 |
| `iso-fixes/` | Changes made to the built ISO afterwards |
| `tools/` | Writes the ISO to one specific USB stick on Windows and checks it |
| `test/` | The VM test scripts, kept as they were used |

**This isn't a one-click build.** `iso-build/` produces revision 2, plus the layout from revision 3. The rest was
applied by hand, in this order, inside a privileged Ubuntu 26.10 container:

1. `kern.sh`, `fix1.sh`: swap the kernels
2. `ov.sh`, `ini2.sh`: startup image and recorder
3. `menu.sh`: start menu
4. `fwx.sh`, `fwy.sh`, `fwz.sh`: get the Wi-Fi firmware from Apple and compare it
5. `noeject.sh`, `wifi.sh`, `zp.sh`, `to.sh`: the live system fixes
6. `mac.sh`, `mk2.sh`: the fixes from daily use, then pack everything again

`asm.sh` puts the ISO together. The scripts in steps 5 and 6 already run it.

They use fixed paths: `/w` is the work folder, `/o` is the project folder with `T2-Ubuntu/` and `iso/`, and `/src/test`
holds the scripts. Read them before running anything. Some erase folders or disks.

## Licence and credits

GPL-2.0, like T2-Ubuntu. Most of the hard work was done by the [t2linux](https://t2linux.org/) community.
This is a personal project, not affiliated with Canonical, Apple or t2linux. Written with help from Claude.
