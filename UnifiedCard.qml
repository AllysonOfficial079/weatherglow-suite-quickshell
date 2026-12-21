import QtQuick
import QtQuick.Layouts

Item {
    id: card
    width: 356
    height: 556

    // Main glassmorphism container with dynamic weather-reactive glow border
    Rectangle {
        id: bg
        anchors.fill: parent
        radius: 22
        color: "#CC12101B"
        border.width: 1.5
        border.color: Qt.rgba(
            Qt.color(WeatherService.glowColor()).r,
            Qt.color(WeatherService.glowColor()).g,
            Qt.color(WeatherService.glowColor()).b,
            0.45
        )
        clip: true

        // Top-right soft ambient glow
        Rectangle {
            width: 190
            height: 190
            radius: 95
            x: parent.width - 115
            y: -65
            opacity: 0.18
            color: WeatherService.glowColor()
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 11

            // --- Header: City + Condition + Weather Icon ---
            RowLayout {
                Layout.fillWidth: true

                ColumnLayout {
                    spacing: 2
                    Text {
                        text: WeatherService.city
                        color: "#F8FAFC"
                        font.pixelSize: 16
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: WeatherService.conditionText
                        color: "#B4A8D1"
                        font.pixelSize: 12
                    }
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: WeatherService.weatherIcon(WeatherService.weatherCode, WeatherService.isDay)
                    color: WeatherService.glowColor()
                    font.pixelSize: 32
                }
            }

            // --- Main Temp + Feels Like ---
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: WeatherService.loading ? "--°" : `${WeatherService.temperature}°`
                    color: "#FFFFFF"
                    font.pixelSize: 50
                    font.weight: Font.Bold
                }

                ColumnLayout {
                    spacing: 2
                    Text {
                        text: `Feels like ${WeatherService.feelsLike}°`
                        color: "#CBD5E1"
                        font.pixelSize: 13
                    }
                    Text {
                        text: `Humidity ${WeatherService.humidity}%  •  Wind ${WeatherService.windSpeed}${WeatherService.useFahrenheit ? " mph" : " km/h"}`
                        color: "#94A3B8"
                        font.pixelSize: 11
                    }
                }
            }

            // --- Outfit Suggestion Pill ---
            Rectangle {
                Layout.fillWidth: true
                height: 28
                radius: 10
                color: "#1FFFFFFF"
                border.width: 1
                border.color: "#1AFFFFFF"

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    text: WeatherService.outfitAdvice()
                    color: "#E2E8F0"
                    font.pixelSize: 11
                }
            }

            // --- Hourly Trend Row (Next 6 Hours) ---
            Rectangle {
                Layout.fillWidth: true
                height: 76
                radius: 14
                color: "#14FFFFFF"

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 4

                    Repeater {
                        model: WeatherService.hourlyForecast
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignCenter
                            spacing: 3

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.time
                                color: "#94A3B8"
                                font.pixelSize: 10
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: WeatherService.weatherIcon(modelData.code, true)
                                color: WeatherService.glowColor()
                                font.pixelSize: 15
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: `${modelData.temp}°`
                                color: "#F8FAFC"
                                font.pixelSize: 11
                                font.weight: Font.Medium
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: modelData.precip > 0 ? `${modelData.precip}%` : " "
                                color: "#38BDF8"
                                font.pixelSize: 9
                            }
                        }
                    }
                }
            }

            // --- UV Index & US AQI Badges ---
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    Layout.fillWidth: true
                    height: 40
                    radius: 12
                    color: "#18FFFFFF"
                    border.width: 1
                    border.color: "#22FFFFFF"

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 0
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "UV INDEX"
                            color: "#94A3B8"
                            font.pixelSize: 9
                            font.weight: Font.Bold
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: `${WeatherService.uvIndex} ${WeatherService.uvIndex <= 2 ? "Low" : WeatherService.uvIndex <= 5 ? "Mod" : "High"}`
                            color: WeatherService.uvIndex <= 2 ? "#4ADE80" : WeatherService.uvIndex <= 5 ? "#FACC15" : "#F87171"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 40
                    radius: 12
                    color: "#18FFFFFF"
                    border.width: 1
                    border.color: "#22FFFFFF"

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 0
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "US AQI"
                            color: "#94A3B8"
                            font.pixelSize: 9
                            font.weight: Font.Bold
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: `${WeatherService.aqi} • ${WeatherService.aqiLabel}`
                            color: WeatherService.aqi <= 50 ? "#4ADE80" : WeatherService.aqi <= 100 ? "#FACC15" : "#F87171"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }

            // --- Divider ---
            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#1FFFFFFF"
            }

            // --- System Monitor Section Header ---
            Text {
                text: "SYSTEM TELEMETRY"
                color: "#94A3B8"
                font.pixelSize: 9
                font.weight: Font.Bold
                font.letterSpacing: 1.2
            }

            // --- CPU Graph Row ---
            Rectangle {
                Layout.fillWidth: true
                height: 52
                radius: 12
                color: "#14FFFFFF"
                border.width: 1
                border.color: "#1AFFFFFF"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 2

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "CPU"
                            color: "#CBD5E1"
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: `${SystemService.cpuPercent}%`
                            color: SystemService.loadColor(SystemService.cpuPercent)
                            font.pixelSize: 11
                            font.weight: Font.Bold
                        }
                    }

                    Sparkline {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        values: SystemService.cpuHistory
                        maxValue: 100
                        strokeColor: SystemService.loadColor(SystemService.cpuPercent)
                    }
                }
            }

            // --- RAM Graph Row ---
            Rectangle {
                Layout.fillWidth: true
                height: 52
                radius: 12
                color: "#14FFFFFF"
                border.width: 1
                border.color: "#1AFFFFFF"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 2

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "RAM"
                            color: "#CBD5E1"
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                        }
                        Text {
                            text: SystemService.ramText
                            color: "#94A3B8"
                            font.pixelSize: 9
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: `${SystemService.ramPercent}%`
                            color: "#c084fc"
                            font.pixelSize: 11
                            font.weight: Font.Bold
                        }
                    }

                    Sparkline {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        values: SystemService.ramHistory
                        maxValue: 100
                        strokeColor: "#c084fc"
                    }
                }
            }

            // --- Network Graph Row ---
            Rectangle {
                Layout.fillWidth: true
                height: 52
                radius: 12
                color: "#14FFFFFF"
                border.width: 1
                border.color: "#1AFFFFFF"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 2

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "NET"
                            color: "#CBD5E1"
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: `↓ ${SystemService.netDownText}   ↑ ${SystemService.netUpText}`
                            color: "#38BDF8"
                            font.pixelSize: 10
                            font.weight: Font.Medium
                        }
                    }

                    Sparkline {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        values: SystemService.netHistory
                        maxValue: SystemService.netGraphMax
                        strokeColor: "#38BDF8"
                    }
                }
            }
        }
    }
}
