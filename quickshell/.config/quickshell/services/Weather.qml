pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// current weather from open-meteo (no api key) refreshed every 15 minutes
// set NEO_WEATHER_CITY in hypr/envs.lua to pick a city, otherwise it guesses from your ip once
Singleton {
    id: root

    readonly property string city: Quickshell.env("NEO_WEATHER_CITY") || ""
    property string place: city
    property real latitude: NaN
    property real longitude: NaN

    property bool ready: false
    property int temp: 0
    property int humidity: 0
    property int wind: 0
    property bool isDay: true
    property int code: 0
    readonly property string condition: describe(code)[0]
    readonly property string icon: isDay || code > 2 ? describe(code)[1] : ""

    // wmo weather codes to [text, nerd font glyph]
    function describe(c: int): var {
        if (c === 0)
            return ["Clear sky", ""];
        if (c <= 2)
            return ["Partly cloudy", ""];
        if (c === 3)
            return ["Overcast", ""];
        if (c <= 48)
            return ["Fog", ""];
        if (c <= 57)
            return ["Drizzle", ""];
        if (c <= 67)
            return ["Rain", ""];
        if (c <= 77)
            return ["Snow", ""];
        if (c <= 82)
            return ["Showers", ""];
        if (c <= 86)
            return ["Snow showers", ""];
        return ["Thunderstorm", ""];
    }

    // turns the city name (or your ip) into coordinates before the first fetch
    Process {
        id: locate
        command: root.city !== ""
            ? ["curl", "-sfG", "--max-time", "10", "--data-urlencode", "name=" + root.city, "-d", "count=1", "https://geocoding-api.open-meteo.com/v1/search"]
            : ["curl", "-sf", "--max-time", "10", "https://ipinfo.io/json"]
        stdout: StdioCollector {
            id: loc
            onStreamFinished: {
                try {
                    const j = JSON.parse(loc.text);
                    if (root.city !== "") {
                        const r = j.results[0];
                        root.latitude = r.latitude;
                        root.longitude = r.longitude;
                        root.place = r.name;
                    } else {
                        const [lat, lon] = j.loc.split(",");
                        root.latitude = Number(lat);
                        root.longitude = Number(lon);
                        root.place = j.city;
                    }
                    fetch.running = true;
                } catch (e) {}
            }
        }
    }

    Process {
        id: fetch
        command: ["curl", "-sf", "--max-time", "10", "https://api.open-meteo.com/v1/forecast?latitude=" + root.latitude + "&longitude=" + root.longitude + "&current=temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code,is_day&timezone=auto"]
        stdout: StdioCollector {
            id: out
            onStreamFinished: {
                try {
                    const c = JSON.parse(out.text).current;
                    root.temp = Math.round(c.temperature_2m);
                    root.humidity = Math.round(c.relative_humidity_2m);
                    root.wind = Math.round(c.wind_speed_10m);
                    root.code = c.weather_code;
                    root.isDay = c.is_day === 1;
                    root.ready = true;
                } catch (e) {}
            }
        }
    }

    Timer {
        interval: 15 * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (isNaN(root.latitude))
                locate.running = true;
            else
                fetch.running = true;
        }
    }
}
