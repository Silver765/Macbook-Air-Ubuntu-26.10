# Installing Ubuntu 26.10 on a 2018 MacBook Air with no macOS

These steps **erase the whole MacBook** and install Ubuntu on it. Do the parts in order, and keep this guide open
on your phone, because the MacBook restarts several times.

**Good to know first**

- This guide is for the private ISO described in the README. Its previous version was installed on a real 2018
  MacBook Air. This version adds that Mac's Wi-Fi files, and fixes shutting down and restarting from the stick. These changes were only tested on a simulated Mac.
- That ISO contains Apple's Wi-Fi files for this Mac model (MacBookAir8,1). **Keep it for yourself. Don't share or
  upload the ISO.**
- Ubuntu 26.10 gets updates until about July 2027. Before then, move to a newer version that t2linux supports.

## What you need

- [ ] The USB stick with Ubuntu on it. This repo has no ISO to download (see the README). Write yours to a
      stick of 16 GB or more with [balenaEtcher](https://etcher.balena.io/). That erases the stick.
- [ ] A USB-C adapter, unless the stick is USB-C.
- [ ] A USB keyboard and mouse, in case the built-in ones don't work.
- [ ] As a backup for Wi-Fi: a USB-C Ethernet adapter, or a phone sharing its internet over a USB cable.
- [ ] The charger, plugged in the whole time.

## Part 1. Start from the stick

1. Shut down the Mac and plug in the stick.
2. Turn on the Mac and immediately hold **Option** until you see a row of disks.
3. Choose the orange **EFI Boot**. If there are two, try the one furthest right first.
4. A black menu appears. **Try or Install Ubuntu** is already selected, so press Return.
5. White text scrolls past. This is normal and can take a few minutes. **Film it with your phone the first time**,
   in case the Mac restarts again.

**If the Mac restarts by itself,** go to "The Mac restarts while Ubuntu is loading" near the end.

## Part 2. Try Ubuntu first

1. Go through language, accessibility, keyboard and internet, clicking **Next** each time.
   Choose **Do not connect to the internet** for now.
2. At "What do you want to do with Ubuntu?", choose **Try Ubuntu**.
3. Test these:

- [ ] **Keyboard:** type something in Text Editor.
- [ ] **Trackpad:** move, click, and scroll with two fingers.
- [ ] **Sound:** in Settings > Sound, test the speakers.
- [ ] **Wi-Fi:** connect from the top-right menu and open a website.
- [ ] Leave it running for about 10 minutes to check that it doesn't restart.

**No Wi-Fi in the menu?** Open Terminal, run this, and wait 20 seconds:

    sudo systemctl restart wpa_supplicant NetworkManager

**If the keyboard or trackpad doesn't work, or the Mac restarts, stop here and don't install.**

## Part 3. Install Ubuntu

> **This permanently deletes everything on the MacBook's internal disk.**

1. Turn Wi-Fi off in the top-right menu, then open the installer again: click its icon at the top of the dock.
2. Click through to "What do you want to do with Ubuntu?" and choose **Install Ubuntu**.
   On the internet page, choose **Do not connect to the internet**. It makes the install quicker and safer.
3. Keep **Interactive installation**, then **Default selection**, and leave the software boxes empty.
4. **How do you want to install Ubuntu?** Keep **Erase disk and install Ubuntu**.
5. If it asks which disk, choose the internal one, **nvme0n1** or "APPLE SSD". Don't choose the USB stick.
6. **Encryption:** keep **No encryption**. An encrypted install probably won't start with this version.
7. Create your account and keep the password safe. You need it for updates and new programs.
8. Choose your time zone.
9. On the review page, check that **Installation disk** says **nvme0n1**. Then click **Install**.
10. When it finishes, choose **Restart now**. White text appears for up to a minute. Then unplug the stick.
    If the black menu from Part 1 comes back, the stick was still in: turn the Mac off, unplug it, and turn it on again.

Ubuntu should start by itself. If it doesn't, hold **Option** while turning on the Mac and choose **EFI Boot**.
A short menu and some text appear at each start. That's normal.

## Part 4. Wi-Fi and updates

1. Sign in and click through the welcome screens.
2. Connect to Wi-Fi from the top-right menu. The Wi-Fi files are already installed.
   No Wi-Fi? Use Ethernet or a phone with a USB cable, run `get-apple-firmware get_from_online`, then restart.
3. Install the updates. This is a large download. Don't turn off the Mac while it runs.

        sudo apt update && sudo apt full-upgrade

4. Restart, then test the keyboard, trackpad, sound and Wi-Fi again.
5. Run `uname -r`. The answer should contain `t2`.

**Don't accept an upgrade to Ubuntu 27.04 until t2linux supports it.** The keyboard could stop working.

## Part 5. Windows programs

The ISO doesn't include Windows program support, so this step is still needed if you want it.

1. Copy `setup-ubuntu.sh` to your **Downloads** folder in Ubuntu.
2. Open Terminal and run:

        bash ~/Downloads/setup-ubuntu.sh

3. Enter your Ubuntu password. Nothing appears while you type; that's normal.
4. When it says "Done", restart.
5. Double-click any `.exe` or `.msi` file. The first one takes about a minute longer.

This also tunes Ubuntu for low memory, turns off desktop animations and, if they're missing, adds the fixes for the speaker tuning, the keyboard light
after sleep and the startup animation. Not every Windows program works; look
yours up at [appdb.winehq.org](https://appdb.winehq.org/).

If the setup stops partway, for example because the internet dropped, just run it again. To remove what it added,
run `bash ~/Downloads/setup-ubuntu.sh --undo`. Your Windows programs' own files stay in the hidden folder `.wine`
in your home folder.

## Part 6. iMessage with OpenBubbles

You need a real Mac once, to make a code. Your other Mac is a good choice, and it can stay off afterwards.

1. On that Mac, open the [OpenBubbles quickstart](https://openbubbles.app/quickstart.html), then download and run
   the code generator.
2. Copy the activation code. Keep it private.
3. On Ubuntu, open **OpenBubbles** from Show Apps (the Ubuntu logo at the bottom of the dock).
4. Enter the code and sign in to your Apple account.

- OpenBubbles is unofficial. Its makers say Apple blocks an account in extremely rare cases, which a call to
  Apple support usually fixes.
- Never make the code on a virtual machine. They warn that this could get your account banned.
- A Mac can't register your phone number, so new chats may come from your Apple account email.
- Signing in and sending messages haven't been tested on this Ubuntu.

## If something goes wrong

**The Mac restarts while Ubuntu is loading**
The first version of this stick used a Linux version with a known fault that cuts the power on some T2 Macs. This
version has the fix. If it still restarts, start from the stick again and use the arrow keys in the black menu to
try these, one at a time:

1. **Ubuntu - older Mac kernel**
2. **Ubuntu - without Mac keyboard, trackpad and sound** (you need the USB keyboard and mouse)
3. **Ubuntu - test only, without internal disk and Thunderbolt** (you can't install from this one)

Note which ones restart and which reach the desktop. The stick records each start, so plug it back into the PC
afterwards. If Windows offers to format it, click **Cancel**.

**The desktop appears, then freezes or has no sound**
Choose **Ubuntu - without Mac sound** in the black menu.

**The stick doesn't show up when holding Option**
Plug it in *before* turning on the Mac, then try another port or adapter.

**"LoadImage failed" or a stuck screen the first time Ubuntu starts from the disk**
Hold the power button until the Mac turns off, then start it again. In testing, the second start worked.

**The screen stays blank after choosing EFI Boot**
Wait a few minutes, hold the power button until the Mac turns off, and try once more. If it stays blank, ask for
help before installing.

**The keyboard or trackpad stopped after an update**
Plug in the USB keyboard and restart. The startup menu is hidden: press **Esc once**, within about 2 seconds of the
screen going black. Choose **Advanced options for Ubuntu**, then the older entry with **t2** in its name.

- **You see `grub>` instead:** Esc was pressed more than once. Type `normal`, press Enter, then press Esc once.
- **Ubuntu starts anyway:** you were too late. Restart and try again.

This was only tested in a virtual machine, so the timing on a real Mac may differ.

**The Mac gets very hot**
In **Settings > Power**, choose **Balanced** instead of **Performance**.

**Sleep doesn't work well**
If it takes about 25 seconds to fall asleep, an app is probably keeping the Mac awake. In the Claude app, turn off
**Keep awake on battery power**.

This is a known weak spot on these Macs. Shut down instead of closing the lid for long periods. t2linux keeps a
[list of what works](https://wiki.t2linux.org/state/).

## Going back to macOS

Turn on the Mac while holding **Option + Command + R**. Apple's recovery starts over the internet. Erase the
internal disk in Disk Utility, then choose **Reinstall macOS**. This permanently deletes Ubuntu and all files in it.
