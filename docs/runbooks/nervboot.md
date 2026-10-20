# Nervboot before hidden GRUB

Nervboot is the visible UEFI menu. It chainloads the existing Arch GRUB EFI
binary; GRUB remains a firmware-level recovery entry and starts the selected
Arch kernel without showing a menu.

The managed menu configuration is `boot/nerv/nerv.conf`. It deliberately
disables BLS and UKI discovery as well as the systemd-boot handoff. Do not add
Windows here while its EFI loader is on a different ESP.

## Install and one-shot test

Run this from the installed Arch system, not a chroot or a container. The ESP
must be mounted at `/boot/efi`.

```sh
cd ~/repos/nervboot
rustup target add x86_64-unknown-uefi
cargo build --release --target x86_64-unknown-uefi

sudo install -Dm644 target/x86_64-unknown-uefi/release/nerv-boot.efi \
  /boot/efi/EFI/nerv/nerv-boot.efi
sudo install -Dm644 ~/dotfiles/boot/nerv/nerv.conf \
  /boot/efi/EFI/nerv/nerv.conf
```

Hide GRUB's menu after Nervboot has been installed:

```sh
sudoedit /etc/default/grub
```

Set these values (adding `GRUB_RECORDFAIL_TIMEOUT=0` if it is absent):

```ini
GRUB_TIMEOUT_STYLE=hidden
GRUB_TIMEOUT=0
GRUB_RECORDFAIL_TIMEOUT=0
```

Then regenerate GRUB and create, but do not promote, the firmware entry:

```sh
sudo grub-mkconfig -o /boot/grub/grub.cfg

esp_source=$(findmnt -no SOURCE /boot/efi)
esp_disk=$(lsblk -no PKNAME "$esp_source")
esp_part=$(lsblk -no PARTN "$esp_source")

sudo efibootmgr --create --disk "/dev/$esp_disk" --part "$esp_part" \
  --label NERV --loader '\EFI\nerv\nerv-boot.efi'
sudo efibootmgr -v
```

Record the new NERV boot ID and test it only once. For example, if it is
`0003`:

```sh
sudo efibootmgr -n 0003
sudo reboot
```

`BootNext` applies to one boot only. A failed test therefore returns to the
existing GRUB boot order on the next restart.

## Promote after a successful test

Inspect the current order and place NERV first while keeping the Arch GRUB
entry immediately after it. Replace the IDs with the values printed locally:

```sh
sudo efibootmgr -v
sudo efibootmgr -o 0003,0002
sudo efibootmgr -v
```

## Recovery

Use the firmware boot menu to select the existing Arch/GRUB entry. To stop
using Nervboot permanently, set that GRUB ID first with `efibootmgr -o` or
delete only the NERV entry with `sudo efibootmgr -b 0003 -B`.
