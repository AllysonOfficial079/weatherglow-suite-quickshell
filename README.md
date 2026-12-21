# WeatherGlow Suite for Quickshell (Niri / Wayland)

A unified, draggable glassmorphism desktop widget combining **WeatherGlow-style weather** with **live system telemetry graphs (CPU, RAM, Network)** — built for **Quickshell** (`noctalia-qs` or `quickshell`) on **Niri**.

## Preview

<!-- Drop screenshots into an assets/ folder and uncomment the line below -->
<!-- ![WeatherGlow Suite Preview](assets/preview.png) -->

## Features

### Weather
- **Current conditions** with temperature, feels-like, humidity, wind speed, and dynamic weather-reactive glow colors
- **6-hour forecast strip** with icons, temperatures, and precipitation probability
- **UV Index & US AQI badges** with color-coded status levels
- **Outfit suggestion pill** based on current feels-like temperature
- **Automatic location detection** via [ipwho.is](https://ipwho.is/) (zero API keys required), with manual override

### System Telemetry
- **Live CPU, RAM, and Network sparkline graphs** rendered with smooth QML `Canvas` area gradients
- **Load-reactive coloring** for CPU usage (emerald → amber → coral red)
- **Auto-scaling network graph** with live download/upload rates (`KB/s` / `MB/s`)
- **Zero extra daemons or root access** — reads directly from `/proc/stat`, `/proc/meminfo`, and `/proc/net/dev` every 1.5 seconds

### Wayland / Niri Experience
- **Draggable anywhere on desktop** using a click-through `wlr-layer-shell` input mask (`Region { item: card }`)
- **Persistent position memory** saved to `~/.cache/weatherglow-suite-pos.json` across logouts and reboots
- **Modular QML architecture** — easy to tweak and live-reload in Zed

## File Structure

```text
weatherglow-suite-quickshell/
├── shell.qml              # Niri layer-shell window, click-through mask, drag & persistence
├── UnifiedCard.qml        # Combined Weather + System Monitor glassmorphism card
├── WeatherService.qml     # Singleton: Auto-location + Open-Meteo weather & UV/AQI
├── SystemService.qml      # Singleton: /proc poller for CPU, RAM, and Network
├── Sparkline.qml          # Reusable QML Canvas area graph component
└── README.md


Credits
Weather & Air Quality data by Open-Meteo (CC BY 4.0)
IP geolocation by ipwho.is
License

MIT
## Preview

![WeatherGlow Suite Preview](assets/weathersuite.png)
