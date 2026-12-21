pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // --- Public Configuration ---
    property bool useAutoLocation: true
    property double manualLat: 38.3547
    property double manualLon: -104.7261
    property string manualCity: "Pueblo West"
    property bool useFahrenheit: true // false for Celsius

    // --- Reactive State ---
    property bool loading: true
    property string errorMessage: ""
    property string city: manualCity
    property double lat: manualLat
    property double lon: manualLon

    property double temperature: 0
    property double feelsLike: 0
    property int humidity: 0
    property double windSpeed: 0
    property int weatherCode: 0
    property bool isDay: true
    property string conditionText: "Loading..."

    property int uvIndex: 0
    property int aqi: 0
    property string aqiLabel: "Good"
    property var hourlyForecast: [] // [{ time, temp, precip, code }]

    Timer {
        interval: 900000 // 15 minutes
        running: true
        repeat: true
        triggeredOnStart: false
        onTriggered: fetchAll()
    }

    Component.onCompleted: {
        if (useAutoLocation) {
            geoProc.running = true
        } else {
            fetchAll()
        }
    }

    function fetchAll() {
        weatherProc.command = [
            "curl", "-s",
            `https://api.open-meteo.com/v1/forecast?latitude=${root.lat}&longitude=${root.lon}` +
            `&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,wind_speed_10m` +
            `&hourly=temperature_2m,precipitation_probability,weather_code` +
            `&temperature_unit=${root.useFahrenheit ? "fahrenheit" : "celsius"}` +
            `&wind_speed_unit=${root.useFahrenheit ? "mph" : "kmh"}` +
            `&timezone=auto&forecast_days=2`
        ]
        weatherProc.running = true

        aqiProc.command = [
            "curl", "-s",
            `https://air-quality-api.open-meteo.com/v1/air-quality?latitude=${root.lat}&longitude=${root.lon}` +
            `&current=us_aqi,uv_index&timezone=auto`
        ]
        aqiProc.running = true
    }

    Process {
        id: geoProc
        command: ["curl", "-s", "https://ipwho.is/"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(this.text)
                    if (data && data.success !== false && data.latitude && data.longitude) {
                        root.lat = data.latitude
                        root.lon = data.longitude
                        root.city = data.city || "Local"
                    }
                } catch (e) {
                    console.log("Geo lookup failed, using fallback:", e)
                }
                root.fetchAll()
            }
        }
    }

    Process {
        id: weatherProc
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(this.text)
                    if (!d.current) return

                    root.temperature = Math.round(d.current.temperature_2m)
                    root.feelsLike = Math.round(d.current.apparent_temperature)
                    root.humidity = d.current.relative_humidity_2m
                    root.windSpeed = Math.round(d.current.wind_speed_10m)
                    root.weatherCode = d.current.weather_code
                    root.isDay = d.current.is_day === 1
                    root.conditionText = decodeWmo(root.weatherCode)

                    const nowHour = new Date().getHours()
                    const times = d.hourly.time
                    let startIdx = 0
                    for (let i = 0; i < times.length; i++) {
                        if (new Date(times[i]).getHours() === nowHour) {
                            startIdx = i
                            break
                        }
                    }

                    let list = []
                    for (let i = startIdx; i < startIdx + 6 && i < times.length; i++) {
                        const h = new Date(times[i]).getHours()
                        const label = i === startIdx ? "Now" : (h === 0 ? "12a" : h > 12 ? (h - 12) + "p" : h === 12 ? "12p" : h + "a")
                        list.push({
                            time: label,
                            temp: Math.round(d.hourly.temperature_2m[i]),
                            precip: d.hourly.precipitation_probability[i] || 0,
                            code: d.hourly.weather_code[i]
                        })
                    }
                    root.hourlyForecast = list
                    root.loading = false
                } catch (e) {
                    root.errorMessage = "Weather parse error"
                    console.log(e)
                }
            }
        }
    }

    Process {
        id: aqiProc
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(this.text)
                    if (!d.current) return
                    root.aqi = Math.round(d.current.us_aqi || 0)
                    root.uvIndex = Math.round(d.current.uv_index || 0)
                    root.aqiLabel = root.aqi <= 50 ? "Good" : root.aqi <= 100 ? "Moderate" : "Unhealthy"
                } catch (e) {
                    console.log("AQI parse error:", e)
                }
            }
        }
    }

    function decodeWmo(code) {
        if (code === 0) return "Clear"
        if (code <= 2) return "Partly Cloudy"
        if (code === 3) return "Overcast"
        if (code <= 48) return "Foggy"
        if (code <= 57) return "Drizzle"
        if (code <= 67) return "Rain"
        if (code <= 77) return "Snow"
        if (code <= 82) return "Showers"
        if (code <= 86) return "Snow Showers"
        if (code >= 95) return "Thunderstorm"
        return "Cloudy"
    }

    function weatherIcon(code, isDay) {
        if (code === 0) return isDay ? "󰖙" : "󰖔"
        if (code <= 2) return isDay ? "󰖕" : "󰼱"
        if (code === 3) return "󰖐"
        if (code <= 48) return "󰖑"
        if (code <= 67 || (code >= 80 && code <= 82)) return "󰖗"
        if (code <= 77 || (code >= 85 && code <= 86)) return "󰖘"
        if (code >= 95) return "󰖓"
        return "󰖐"
    }

    function outfitAdvice() {
        const f = root.useFahrenheit ? root.feelsLike : (root.feelsLike * 9/5 + 32)
        if (f <= 32) return "Heavy coat, gloves & warm layers."
        if (f <= 48) return "Jacket or hoodie recommended."
        if (f <= 62) return "Light layer or flannel weather."
        if (f <= 78) return "Comfortable — t-shirt works great."
        return "Hot out — stay light & hydrated."
    }

    function glowColor() {
        if (!root.isDay) return "#8b5cf6"
        if (root.weatherCode === 0) return "#f59e0b"
        if (root.weatherCode <= 2) return "#38bdf8"
        if (root.weatherCode <= 67) return "#6366f1"
        return "#c084fc"
    }
}
