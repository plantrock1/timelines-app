# Timelines

Hallwood's menu bar app for artist release timelines: singles on a cadence,
focus track, music videos, events and when deliverables are due, laid out by
week, then the release dates copied ready to send.

## Install

Someone on the team sends you a one-line invite (Settings > Invite a teammate).
Open **Terminal** (press ⌘ Space, type "Terminal", press Return), paste the
line, and press Return. Timelines appears in your menu bar.

Without an invite:

```
curl -fsSL https://raw.githubusercontent.com/plantrock1/timelines-app/main/install.sh | bash
```

## Update

Settings > Update in the app, or `timelines update`. Updates replace the app only;
your saved timelines and settings (in `~/Library/Application Support/Timelines`)
are kept.

## Command

`timelines start | stop | restart | status | update | logs | version`

This repo holds only the installer and the ready-built app (in Releases).
