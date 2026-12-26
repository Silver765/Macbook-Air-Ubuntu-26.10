# Issues we had and how we fixed them

Everything here is about a **2018 MacBook Air (MacBookAir8,1, T2 chip, 8 GB)** and Ubuntu 26.10.
"Real Mac" means it was seen working on that machine. "VM" means it was only checked in a virtual machine that
pretends to be that Mac. A VM has no T2 chip and no Apple Wi-Fi.

| # | Problem | Fixed? | Checked on |
|---|---|---|---|
| 1 | The ISO had no proper partition table | Yes | Real Mac |
| 2 | Mac restarted while Ubuntu was loading | Yes | Real Mac |
| 3 | A sudden restart left no log | Yes, with a recorder | Real Mac |
| 4 | Keyboard and trackpad drivers could silently be missing | Yes | Real Mac (keyboard) |
| 5 | No Wi-Fi from the stick | Yes | Files: VM. Same files work on the real Mac |
| 6 | Wi-Fi files disappear when macOS is erased | Yes | Real Mac (copied by hand), VM (built in) |
| 7 | "access beyond end of device" forever at shutdown | Yes | VM |
| 8 | "Restart now" crashed at the end of the install | Yes | VM |
| 9 | Shutdown from the stick took up to 90 seconds | Yes, about 20 seconds | VM |
| 10 | First start from the disk: "LoadImage failed" | No, start it again | VM only |
| 11 | Encrypted install | Not supported here | Not tested |
| 12 | Start menu on the stick was never seen | Not solved | Real Mac |
| 13 | Ubuntu uses a lot of memory | Partly | Real Mac (crash report memory), containers |
| 14 | Checksum list in the ISO was wrong | Yes | VM |
| 15 | Speaker tuning never loaded | Yes | Real Mac |
| 16 | Keyboard light stayed off after sleep | Probably | Real Mac (one wake) |
| 17 | No startup animation | Yes | Real Mac |
| 18 | YouTube was choppy in Firefox and Brave | Yes, partly by hand | Real Mac |
| 19 | Going to sleep took 25 seconds | Yes, an app setting | Real Mac |
| 20 | Light sensor errors after waking | Avoided | Real Mac |
| 21 | The Mac got very hot | Yes, a power setting | Real Mac |

## 1. The ISO had no proper partition table

- **Symptom:** written to a USB stick, the ISO had no GPT and no visible EFI partition. T2-Ubuntu has a similar
  report: [issue 173](https://github.com/t2linux/T2-Ubuntu/issues/173).
- **Cause:** the upstream `xorriso` options build a CD-style layout.
- **Fix:** use the same layout as Ubuntu's official ISOs, with a GPT and an appended EFI partition.
  See [`iso-build/02_create_iso.sh`](iso-build/02_create_iso.sh).

## 2. The Mac restarted while Ubuntu was loading

- **Symptom:** the loading screen appeared, then the Mac reset. No error, before the installer appeared.
- **Likely cause:** Ubuntu's generic 7.3 kernel has a PCIe error-handling change that cuts the power on some T2 Macs
  ([linux-t2-patches 70](https://github.com/t2linux/linux-t2-patches/pull/70), later closed as fixed upstream).
  We didn't prove that this exact bug hit this Mac.
- **Fix:** t2linux's own kernels: **7.4.0-1-t2** by default and **6.18.71-1-t2** as a fallback. The generic kernel is
  removed. Start options: `intel_iommu=on iommu=pt pm_async=off`.
- **Result:** the real Mac starts, and the restarts stopped.
- **Scripts:** [`kern.sh`](iso-fixes/kern.sh), [`fix1.sh`](iso-fixes/fix1.sh), [`ini2.sh`](iso-fixes/ini2.sh),
  [`menu.sh`](iso-fixes/menu.sh).

## 3. A sudden restart left no log

- **Cause:** the reset happens before anything is saved to disk.
- **Fix:** a small program in the startup image writes kernel messages straight to a 16 MB partition on the stick,
  from about 4 seconds after the kernel starts. Read them back with [`test/readrec.py`](test/readrec.py).
- **Code:** [`iso-fixes/bootrec/bootrec.c`](iso-fixes/bootrec/bootrec.c).
- **Note:** it's still in the ISO. It records kernel messages on the stick, which can include hardware addresses. Don't
  post a recording without reading it first.

## 4. Mac drivers could silently be missing

- **Symptom:** the upstream script ignored failed driver builds (`|| true`). Without `apple-bce` there is no keyboard
  or trackpad. The driver also didn't build on 7.3, because that kernel no longer has `strncpy`.
- **Fix:** a small patch, and the build now stops if a driver fails. Issue 2 made this unnecessary for the final ISO,
  because the T2 kernels already include the drivers.

## 5. No Wi-Fi from the stick

- **Symptom:** the network list was empty and `wlp2s0` was "unavailable".
- **Cause:** the Wi-Fi chip (BCM4355) needs Apple's firmware. A service copies it from the macOS partition, but it
  finished about 30 seconds into startup, after the network service had given up on the chip.
- **Quick fix:** `sudo systemctl restart wpa_supplicant NetworkManager`
- **Real fix:** have the files in the system from the start, and turn that service off.

## 6. The Wi-Fi files disappear when macOS is erased

- **Cause:** they normally come from macOS on the same Mac.
- **Fix on the Mac:** before restarting out of the installer, copy them into the new system:

      sudo cp /lib/firmware/brcm/*4355c1* /target/usr/lib/firmware/brcm/

- **Fix in the ISO:** extract them from Apple's macOS recovery download. The files that work on this Mac are from
  **Big Sur**: firmware 9.30.444.18.32.5.65, August 2021. Sonoma and Ventura have newer versions, which we didn't try.
  Our way of unpacking found nothing in the Monterey download.
- **Scripts:** [`fwx.sh`](iso-fixes/fwx.sh), [`fwy.sh`](iso-fixes/fwy.sh), [`fwz.sh`](iso-fixes/fwz.sh),
  [`wifi.sh`](iso-fixes/wifi.sh).
- **The firmware belongs to Apple. It isn't in this repo, and an ISO that contains it must not be shared.**

## 7. Endless "access beyond end of device" at shutdown

- **Symptom:** shutting down from the stick filled the screen with this message and never finished.
- **Cause:** Ubuntu's live system (`casper-stop`) ejects the stick as if it were a CD, while still running from it.
  Every read after that fails.
- **Fix:** turn off `casper.service` in the live system: [`noeject.sh`](iso-fixes/noeject.sh).
- **Proof:** side by side in two VMs, the old version was still looping after 25 seconds. The other was off after 8.

## 8. "Restart now" crashed at the end of the install

- **Symptom:** "System program problem detected", and no restart. Ubuntu was already fully installed.
- **Cause:** the installer runs `zpool export -a` if `zpool` exists. The T2 kernels have no ZFS module, so it always
  fails and stops the restart.
- **Fix:** remove `zpool` from the live system, so the installer skips that step: [`zp.sh`](iso-fixes/zp.sh).
- **Side effect:** the installer's experimental ZFS options don't work.

## 9. Shutdown from the stick took up to 90 seconds

- **Cause:** the open installer window ignores the request to close, and systemd waits 90 seconds by default.
- **Fix:** 15 seconds, on the stick only: [`to.sh`](iso-fixes/to.sh). The installed system keeps the default.
- **Note:** this was the last change. Shutdown was retested, but not the whole install.

## 10. "LoadImage failed: Not Found" on the first start from the disk

- **Seen in:** one VM test only. The second start worked. Not seen on the real Mac.
- **Workaround:** turn the Mac off and on again.

## 11. Encrypted installs

- We expect an encrypted install not to start with this version, so the guide says to choose **No encryption**.
  Not tested and not fixed.

## 12. The start menu on the stick was never seen

- On the real Mac, Ubuntu started without showing the menu that offers the older kernel. In VMs the menu shows for
  30 seconds. Cause unknown.

## 13. Memory use

- Ubuntu's desktop used almost half of the 8 GB. [`setup-ubuntu.sh`](setup-ubuntu.sh) adds compressed memory (zram),
  limits logs and turns off animations. We haven't measured how much it saves on the Mac.
- Ubuntu's `kdump-tools` also set aside 512 MB for crash reports. Removing it raised the total from 7287 to 7799 MB on
  the real Mac and removed nothing else. `setup-ubuntu.sh` now does this, unless other packages would go with it.

## 14. The checksum list was wrong

- **Cause:** `md5sum.txt` listed itself and files that change while the ISO is made.
- **Fix:** leave those out. All 800 files in the final ISO check out.

## 15. Speaker tuning never loaded

- **Cause:** the `t2-dsp` package (0.3.0-1) looks for a sound driver called `snd_apple_t2`. Kernel 7.4.0-1-t2 calls it
  `t2bce_audio`, so the card kept the name "Audio" and the speaker filter didn't stay loaded.
- **Fix:** one more udev rule, then restart. `setup-ubuntu.sh` adds it on a MacBookAir8,1:

      ACTION=="add", SUBSYSTEM=="sound", KERNEL=="card[0-9]*", DRIVERS=="t2bce_audio", ATTR{[dmi/id]product_name}=="MacBookAir8,1", ATTR{id}="t2-8_1"

- **Other models** need their own id from the package's `89-t2-dsp.rules`. We haven't tried any.

## 16. Keyboard light stayed off after sleep

- **Cause:** the keyboard is detected again on wake, so its light becomes a new device. UPower keeps using the old one
  ("error writing brightness").
- **First try:** a udev rule that restarted UPower. It raced with GNOME's power service, so we dropped it.
- **Fix:** a sleep hook that restarts UPower before the desktop wakes up. `setup-ubuntu.sh` adds it.
- **Not proven:** the light came back by itself on the one wake we checked, but one error was still logged.

## 17. No startup animation

- **Cause:** the installed system started without `quiet splash`.
- **Fix:** `setup-ubuntu.sh` adds those options in `/etc/default/grub.d`. It leaves the start menu alone, because the
  menu is how you pick the older kernel.
- **To hide the menu too**, set `GRUB_TIMEOUT_STYLE=hidden` and `GRUB_TIMEOUT=2` in `/etc/default/grub`, then run
  `sudo update-grub`. Our own ISO does this. **Esc** pressed once during those 2 seconds opens the menu. Pressing it
  again leads to a `grub>` prompt: type `normal`, press Enter, then press Esc once. Tested in a VM only.

## 18. YouTube was choppy in Firefox and Brave

- **Cause:** YouTube sent AV1 video, which this Mac's graphics chip can't decode, so the processor did the work.
- **Missing driver:** Brave (the `.deb` version) couldn't use the graphics chip at all without `intel-media-va-driver`.
  `setup-ubuntu.sh` now installs it. The Firefox snap has its own copy.
- **Fix in Firefox:** open `about:config` and set `media.av1.enabled` to `false`. YouTube then uses a format the
  graphics chip can decode. The script doesn't change this. The setting was still there after an update to 162.
- **Fix in Brave:** the `enhanced-h264ify` extension with only **Block AV1** ticked. By default it also blocks VP9 and
  60 fps, so untick those. It's made by someone else, and we haven't reviewed its code.
- **Avoid** `--disable-features=Dav1dVideoDecoder`. Brave still tells sites it can play AV1, so videos may not play.

## 19. Going to sleep took 25 seconds

- **Cause:** if an app is keeping the Mac awake when the lid closes, GNOME's power service asks for the screen to be
  locked while it's already locking, gets no answer and waits 25 seconds.
- **Fix:** here it was the Claude app's "Keep awake on battery power" setting. With it off, sleep started in 0.8 seconds.

## 20. Light sensor errors after waking

- **Symptom:** "Claiming light sensor failed: Timeout was reached", about 25 seconds after most wakes.
- **Avoid it:** turn off automatic screen brightness in Settings. We didn't make that the default.

## 21. The Mac got very hot

- **Cause:** it was in the **Performance** power mode. We don't know what set it, and our build scripts don't.
- **Measured under load:** 100 °C in Performance, 81 °C in Balanced.
- **Fix:** choose **Balanced** in Settings > Power. Processor power limits that we wrote by hand didn't hold.

## Optional: screen colours

- Notebookcheck's review of the 2018 MacBook Air links a measured colour profile for this screen (panel APPA039). The
  gain is small: their average colour error went from 1.2 to 0.5. We found no licence that allows sharing the file, so
  it isn't here. Ubuntu's automatic profile is fine.

## Messages that look bad but are harmless

- `FAILED` for `grub2-common`, `grub-initrd-fallback` and `anacron`, and `DEPEND` lines for `sssd` sockets.
- `brcm/BCM.hcd` not found: Bluetooth still turns on without it.

## Mistakes we made along the way

- **Wrong idea first:** we started with a custom lightweight desktop. It looked nothing like Ubuntu, so we dropped it.
- **Wrong Wi-Fi diagnosis:** we first blamed the missing macOS. The files were there; the timing was the problem.
- **Tests that were too short:** shutdown looked fixed until we also tested it right after an install. That's how we
  found issues 8 and 9.
