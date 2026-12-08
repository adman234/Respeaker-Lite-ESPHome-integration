# Firmware channels

Each device can use three types of firmware:

| Channel | Firmware | Version example |
| --- | --- | --- |
| `Stable` | The releases. Use this channel if you are not sure. | `2026.12.2` |
| `Beta` | The test versions of the next release. A beta version can have defects. | `2026.12.3b1` |
| `Incubator (EXPERIMENTAL)` | The firmware for the Voice Incubator app. Read [About the incubator firmware](#about-the-incubator-firmware) before you use it. | `2026.12.2-incubator` |

The [releases page](https://github.com/formatBCE/Respeaker-ESPHome-integration/releases) shows all versions. It shows
the beta versions as pre-releases.

The procedure to change the channel is different for the two types of installation:

- If you installed the device with the web installer, read [Devices from the web installer](#devices-from-the-web-installer).
  These devices have a `Firmware channel` entity in Home Assistant.
- If you build the firmware in your own ESPHome dashboard, read
  [Devices that you build yourself](#devices-that-you-build-yourself).

## Devices from the web installer

The device has two configuration entities in Home Assistant:

- `Firmware channel` selects the channel. The default is `Stable`.
- `Install firmware` installs the latest firmware of the selected channel.

The device keeps the selected channel after an update and after a restart.

### Change the channel

**CAUTION: Do not disconnect the power during the installation. On the XVF3800, the device can also update the DSP
firmware after the restart.**

1. In Home Assistant, open the page of the device.
2. In the configuration entities, set `Firmware channel` to the new channel.
3. Wait for 10 seconds. The device reads the latest version of the channel.
4. If Home Assistant shows a firmware update, install it.
5. If Home Assistant shows no firmware update, push `Install firmware`.

Home Assistant shows an update only if the version of the channel is newer than the installed version. So Home Assistant
shows no update in these cases:

- You change from `Beta` to `Stable`. A beta version is newer than the latest release.
- You change to or from `Incubator (EXPERIMENTAL)`. The incubator firmware has its own versions, for example
  `2026.12.4-incubator`. Home Assistant can see the version of the new channel as older.

`Install firmware` installs the firmware of the channel in all cases. If the installed version is the latest version of
the channel, `Install firmware` does nothing.

After the change, Home Assistant shows each new version of the channel as an update.

### The version that each channel gives

- `Stable` gives the latest release.
- `Beta` gives the latest beta version. If a release is newer than the latest beta version, `Beta` gives that release.
- `Incubator (EXPERIMENTAL)` gives the latest incubator release. The incubator firmware has no beta versions.

## Devices that you build yourself

A device that you build yourself has no `Firmware channel` entity. Your configuration selects the firmware:

- The `respeaker_lite_ref` substitution selects the version.
- The file in `packages:` selects the firmware: the Home Assistant firmware or the incubator firmware.

After each change, install the configuration on the device again.

### Stable

Set `respeaker_lite_ref` to the tag of a release:

```yaml
substitutions:
  respeaker_lite_ref: 2026.12.2
```

### Beta

Set `respeaker_lite_ref` to the tag of a beta version:

```yaml
substitutions:
  respeaker_lite_ref: 2026.12.3b1
```

To go back, set `respeaker_lite_ref` to the tag of a release.

You can also set `respeaker_lite_ref` to `beta`, the name of the branch. The branch gets each change before the next
beta version. A branch changes, but a tag does not. ESPHome keeps a copy of the remote files for one day. So after a
change on the branch, select **Clean Build Files** in the ESPHome dashboard before you build.

### Incubator

Read [About the incubator firmware](#about-the-incubator-firmware) first.

Set `respeaker_lite_ref` to the tag of an incubator release. An incubator tag ends in `-incubator`, for example
`2026.12.4-incubator`. Then replace the base file of your device with its incubator file:

| Device | Base file | Incubator file |
| --- | --- | --- |
| Respeaker Lite | `config/common/respeaker-satellite-base.yaml` | `config/common/respeaker-satellite-incubator-base.yaml` |
| Respeaker XVF3800 | `config/common/respeaker-xvf-satellite-base.yaml` | `config/common/respeaker-xvf-satellite-incubator-base.yaml` |
| Koala Satellite | `config/common/koala-base.yaml` | `config/common/koala-incubator-base.yaml` |

The Respeaker Lite example configuration has the file in one line. Change the file in that line:

```yaml
packages:
  respeaker-satellite: github://formatBCE/Respeaker-ESPHome-integration/config/common/respeaker-satellite-incubator-base.yaml@${respeaker_lite_ref}
```

The Respeaker XVF3800 and the Koala Satellite example configurations have a `files:` list. Change the file in that
list. For example, on the Respeaker XVF3800:

```yaml
packages:
  respeaker:
    url: https://github.com/formatBCE/Respeaker-ESPHome-integration
    ref: ${respeaker_lite_ref}
    refresh: 1d
    files:
      - config/common/respeaker-xvf-satellite-incubator-base.yaml
```

To go back, put the base file back in `packages:`. Then set `respeaker_lite_ref` to the tag of a release.

Do not change `esphome.name`. With the same name, Home Assistant keeps the same device.

## About the incubator firmware

**CAUTION: The incubator firmware is experimental. Use it only if you run the Voice Incubator app.**

The incubator firmware makes the device a satellite of the
[Voice Incubator app](https://github.com/OHF-Voice/app-voice-incubator), not of Home Assistant Assist. The app keeps the
wake words, the timers and the alarms. Without the app, the device does not hear a command.

The incubator firmware does not have these functions of the other firmware:

- The voice pipelines of Home Assistant.
- The wake word selects and the daily alarm of the device.
- The timers that Home Assistant keeps.

To get these functions again, change back to `Stable` or `Beta`.
