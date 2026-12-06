# myron-ntsync-permission

Magisk / KernelSU / APatch module that grants controlled access to `/dev/ntsync` on Xiaomi **myron** (Redmi K90 Pro Max, SM8850), where Xiaomi ships a backported `mi_ntsync.ko`.

Tested on:

- Xiaomi K90 Pro Max (`myron`, `25102RKBEC`)
- HyperOS 4 / Android 17
- kernel `6.12.69-android16-6`
- `mi_ntsync` loaded from `/vendor/lib/modules/mi_ntsync.ko`

## What it does

- `post-fs-data.sh` and `service.sh` wait for `/dev/ntsync`, then:
  - `chmod 0666 /dev/ntsync`
  - `chcon u:object_r:ntsync_device:s0 /dev/ntsync`
- `sepolicy.rule` allows `untrusted_app_34`, `untrusted_app_all` and `shell` to open/read/write/ioctl the node, plus the 13 NTSYNC ioctls (`0x4e80`–`0x4e8d`).

No `type ntsync_device dev_type` line is included because myron already defines the `ntsync_device` type and labels the node with it.

## Requirements

- Root with Magisk, KernelSU or APatch
- `/dev/ntsync` must already exist
- The device policy must already define `ntsync_device`
- If `/dev/ntsync` is missing, load the kernel module first, for example:
  ```sh
  su -c 'modprobe mi_ntsync'
  ```

## Build

```sh
./build.sh
```

This creates `dist/NTSync-Permission-myron-<version>.zip`. Install that zip in Magisk/KernelSU/APatch and reboot.

## Verify

```sh
adb shell 'ls -lZ /dev/ntsync'
```

Expected after boot:

```text
crw-rw-rw- ... u:object_r:ntsync_device:s0 /dev/ntsync
```

Start a Wine-based app (DroidDeck, WinPlay, Winlator, etc.), then:

```sh
adb shell 'su -c "lsof /dev/ntsync"'
```

You should see the Wine processes holding the node, for example `wineserver`, `services.exe`, `explorer.exe` and the game executable.

On myron:

- WinPlay runs as `product_hyperengine` (UID/GID 7100) and already owns the node.
- DroidDeck runs as `u0_a269` in `untrusted_app_34`; this module is what lets it open the kernel driver.

## Security

This module intentionally relaxes both DAC (`0666`) and SELinux for `/dev/ntsync`.

- `untrusted_app_all` means **all normal third-party apps** can open the node and issue the NTSYNC ioctls.
- `ntsync` is a kernel char driver and a newer attack surface. Exposing it to all apps increases the risk of resource-exhaustion DoS and kernel-bug exploitation.
- `untrusted_app_34` is a targetSdk bucket, not a per-app identity. All apps with the same targetSdk bucket share it, and an app can change its own `targetSdk`.
- If you only need one app, remove `untrusted_app_all` from `sepolicy.rule` and keep `untrusted_app_34`. This narrows the allow list but does not make it per-app.
- Per-app scoping would require a dedicated SELinux domain/seinfo or a privileged fd-passing helper; this module does not do that.

Remove the module and reboot to restore the stock `0600 7100:7100` mode/ownership and policy.

## Credits and license

Based on the `modules/ntsync` module from
[xingguangcuican6666/ABK](https://github.com/xingguangcuican6666/ABK) by Rakkashin.

Changes in this repository:

- no duplicate `type ntsync_device dev_type`
- allow `untrusted_app_34` / `untrusted_app_all` / `shell`
- `service.sh` always reapplies mode/label so the post-fs-data `chmod 0600` from `init.target.rc` cannot win
- myron-specific documentation and build script

License: GPL-2.0. See `LICENSE`.
