# Runbook: Windows Sunshine to Arch Moonlight

## Purpose

Stream the Windows gaming PC to the Arch desktop over the dedicated Ethernet
link without changing the Wi-Fi default route.

## Network baseline

- Arch client: `10.42.0.1/30` on `enp0s20f0u5u1c2`.
- Windows host: `10.42.0.2/30` on `Ethernet 3`.
- No gateway or DNS belongs on either dedicated adapter.
- The measured link is Fast Ethernet: use a Moonlight bitrate of 40 Mb/s at
  first, and keep it at or below 60 Mb/s.

## Windows host

1. Install and open Sunshine on Windows.
2. Open `https://localhost:47990`, accept the local certificate warning, and
   create Sunshine's administrator credentials.
3. Permit Sunshine through Windows Defender Firewall on Private networks when
   prompted. Do not enable public-network access for this direct link.
4. Leave the default Desktop application available for initial pairing.

## Arch client

1. Start `moonlight-qt`.
2. Add `10.42.0.2` manually; discovery is not required on this isolated link.
3. Pair with the PIN shown by Moonlight in the Sunshine web interface.
4. Start with 1920x1080 at 60 FPS, H.264, hardware decoding enabled, and a
   40 Mb/s bitrate. Test HEVC only after the baseline is stable.

## Validation

- In Moonlight statistics, watch packet loss, decode time, rendering time, and
  end-to-end latency during a game.
- If there is loss or latency variation, reduce bitrate in 5 Mb/s steps before
  changing codec or display settings.

## Recovery

- Stop the Moonlight stream to return control to the local Arch session.
- To remove the dedicated Arch profile:

  ```bash
  sudo nmcli connection down adapter-to-windows
  sudo nmcli connection delete adapter-to-windows
  ```
