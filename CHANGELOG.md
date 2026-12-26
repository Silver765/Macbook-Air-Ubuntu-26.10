# Revisions

These notes and commits were written after the work was done. Each commit groups one stage, so commits don't
match the exact order or time of every edit.

## Revision 7: fixes from daily use in the ISO (25 December 2026)
- The setup script's Mac fixes, the Intel video driver and no crash report tool, built into the private ISO
- The start menu of the installed system is hidden. The stick's own menu isn't
- Tested in VMs: start, shut down, full offline install, "Restart now", the installed system, Esc for the menu

## Setup script update: fixes from daily use (25 December 2026)
- On T2 Macs, `setup-ubuntu.sh` now fixes the speaker tuning (MacBookAir8,1 only), the keyboard light after sleep and
  the missing startup animation (issues 15 to 17), and installs the Intel video driver (issue 18)
- It removes Ubuntu's crash report tool, which frees about 500 MB (issue 13)
- Notes on video, slow sleep, the light sensor and heat (issues 18 to 21)
- `--undo` removes the added files, but doesn't bring the crash report tool back

## Revision 6: Wi-Fi built in, clean shutdown (25 December 2026)
- MacBookAir8,1 Wi-Fi firmware added to a **private** ISO (issues 5 and 6)
- The stick is no longer ejected while in use (issue 7)
- "Restart now" works after installing (issue 8)
- Shutdown wait cut from 90 to 15 seconds on the stick (issue 9)
- Tested in VMs only

## Revision 5: installed on the real MacBook Air (25 December 2026)
- Ubuntu starts. The user reported working keyboard, sound, Wi-Fi and Bluetooth
- Wi-Fi files copied by hand before restarting
- No ISO change

## Revision 4: T2 kernels and startup recorder
- t2linux kernels 7.4.0-1 and 6.18.71-1 replace the generic 7.3 kernel (issue 2)
- Startup recorder (issue 3)
- Start menu with an older kernel and test options

## Revision 3: USB layout
- GPT and EFI partition like the official ISO (issue 1), and a correct checksum list (issue 14)

## Revision 2: Ubuntu 26.10 ISO
- T2-Ubuntu moved from 26.04 to 26.10, with signature checks on the download
- Mac driver build fixed, and failures now stop the build (issue 4)
- OpenBubbles (an unofficial iMessage app) preinstalled, with weekly updates
- This revision restarted the real Mac while loading

## Revision 1: setup script
- `setup-ubuntu.sh`: Windows programs through Wine, and low-memory settings. Can be undone

## Dropped: custom lightweight system
- An Ubuntu-based system with its own desktop. Replaced by normal Ubuntu. Its build files were deleted; two of its
  test scripts remain in `test/dropped-custom-system`
