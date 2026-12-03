# Firmware channel

A device that you installed with the web installer has two configuration entities in Home Assistant:

- `Firmware channel` selects the source of the firmware updates: `Stable`, `Beta` or `Incubator (EXPERIMENTAL)`. The
  default is `Stable`.
- `Install firmware` installs the latest firmware of the selected channel.

The device keeps the selected channel after an update and after a restart.

## Channels

| Channel | Firmware | Version example |
| --- | --- | --- |
| `Stable` | The releases. | `2026.12.1` |
| `Beta` | The test releases of the next release. A beta release can have defects. | `2026.12.2b1` |
| `Incubator (EXPERIMENTAL)` | The Voice Incubator firmware of each release. Read [Incubator](#incubator). | `2026.12.1-incubator` |

The `Beta` channel gives the newer firmware of `Stable` and `Beta`. If a release is newer than the latest beta release,
the `Beta` channel gives that release.

The [releases page](https://github.com/formatBCE/Respeaker-ESPHome-integration/releases) shows the beta releases as
pre-releases.

## Change to Beta

1. In Home Assistant, open the page of the device.
2. In the configuration entities, set `Firmware channel` to `Beta`.
3. Wait for the firmware update. Home Assistant shows the update after some seconds.
4. Install the update.

## Change back to Stable

Home Assistant shows an update only if the version is newer than the installed version. A beta release is newer than
the latest release, so Home Assistant can show no update. The `Install firmware` button installs the firmware also in
this case. Use the same steps to go back from `Incubator (EXPERIMENTAL)`.

**CAUTION: Do not disconnect the power during the installation. On the XVF3800, the device can also update the DSP
firmware after the restart.**

1. In the configuration entities, set `Firmware channel` to `Stable`.
2. Wait for some seconds. The device reads the version of the channel.
3. Push `Install firmware`.

If the installed version is the latest version of the channel, `Install firmware` does nothing.

## Incubator

**CAUTION: The incubator firmware is experimental. Use it only if you run the Voice Incubator app.**

The incubator firmware makes the device a satellite of the
[Voice Incubator app](https://github.com/OHF-Voice/app-voice-incubator), not of Home Assistant Assist. The app keeps the
wake words, the timers and the alarms. Without the app, the device does not hear a command. The daily alarm and the
timers of Home Assistant do not work with this firmware.

Each stable release has an incubator firmware, for example `2026.12.1-incubator`. Home Assistant sees `2026.12.1-incubator` as
older than `2026.12.1`. So Home Assistant shows no update when you change to `Incubator (EXPERIMENTAL)`.

1. In the configuration entities, set `Firmware channel` to `Incubator (EXPERIMENTAL)`.
2. Wait for some seconds. The device reads the version of the channel.
3. Push `Install firmware`.

After that, Home Assistant shows each new incubator firmware as an update. The beta releases have no incubator
firmware.

## Beta firmware in your own configuration

A device that you built yourself has no `Firmware channel` entity. The `respeaker_lite_ref` substitution in your
configuration selects the firmware. To use a beta release, set `respeaker_lite_ref` to its tag:

```yaml
substitutions:
  respeaker_lite_ref: 2026.12.2b1
```

To go back, set `respeaker_lite_ref` to the tag of a release, for example `2026.12.1`.

You can also set `respeaker_lite_ref` to the name of a branch, for example `beta`. A branch changes, but a tag does not.
ESPHome keeps a copy of the remote files for one day. So after a change on the branch, select **Clean Build Files** in
the ESPHome dashboard before you build.

## Incubator firmware in your own configuration

To build the incubator firmware yourself, include the incubator file of your device in your configuration instead of
the base file. For example, a Respeaker Lite configuration includes
`config/common/respeaker-satellite-incubator-base.yaml` instead of `config/common/respeaker-satellite-base.yaml`.
