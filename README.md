# fylr-plugin-tray-activitystatistic

Activity statistics plugin for [fylr](https://docs.fylr.io/).

This plugin displays activity statistics in the tray icon, showing the number of events and active users from the last hour. Clicking the tray icon opens a detailed popup with statistics for the last 1h and 24h, categorized by event type (updates, inserts, deletes, detail views, searches).

The plugin automatically refreshes the statistics every 10 seconds.

> **Note:** This plugin is only visible to system users.

## Installation

Download the latest plugin ZIP from [releases/latest/download/fylr-plugin-tray-activitystatistic.zip](https://github.com/programmfabrik/fylr-plugin-tray-activitystatistic/releases/latest/download/fylr-plugin-tray-activitystatistic.zip) and install it using the plugin manager in the fylr admin interface.

**Alternatively**, you can build it yourself:

```bash
make build
```

The compiled plugin will be in the `build/` directory.

## Features

- **Tray Icon Display**: Shows activity count from the last hour and number of active users
- **Detailed Popup**: Click the tray icon to view statistics for different time ranges (1h, 24h)
- **Event Categorization**: Track updates, inserts, deletes, detail views, and searches
- **Auto-Refresh**: Statistics update automatically every 10 seconds
- **Multi-language Support**: Available in German (DE) and English (EN)

## Requirements

- fylr with TrayApp support
- System user permissions

## Technical Details

The plugin uses the fylr Event API (`/api/v1/event/list`) to fetch activity data and displays it using the CUI (CoffeeScript UI) framework.
