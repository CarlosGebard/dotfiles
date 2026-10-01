# Audio sources

WirePlumber controls which PipeWire audio inputs appear in applications such as
OBS and WireMix. The managed configuration is
`.config/wireplumber/wireplumber.conf.d/60-hide-unused-internal-inputs.conf`.

## Kept visible

- `Audio Adapter (Unitek Y-247A) Mono`
- `USB PnP Audio Device Mono`
- `Webcam C270 Mono`

## Hidden

- `Cannon Point-LP High Definition Audio Controller Stereo Microphone`
- `Cannon Point-LP High Definition Audio Controller Digital Microphone`

Only those input nodes are disabled; headphones, HDMI, and other outputs on the
internal controller are unchanged.

## Apply or verify

Install or refresh the dotfiles, then restart the policy manager:

```sh
~/dotfiles/install.sh
systemctl --user restart wireplumber
wpctl status
```

The wanted sources should remain in the `Sources` section. The two hidden
internal microphones should be absent.

## Revert

Remove the two match blocks, or set `node.disabled = false`, then restart
WirePlumber. To stop managing the rule entirely, remove the symlink:

```sh
rm ~/.config/wireplumber/wireplumber.conf.d/60-hide-unused-internal-inputs.conf
systemctl --user restart wireplumber
```
