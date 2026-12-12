pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property int topBarHeight: 36
    readonly property int topBarCompactHeight: 30

    property var paletteOverrides: ({})

    function loadPalette(source) {
        try {
            const parsed = JSON.parse(source);
            if (!parsed || typeof parsed !== "object" || Array.isArray(parsed))
                throw new Error("expected an object");
            const valid = {};
            for (const key of Object.keys(parsed)) {
                if (typeof parsed[key] !== "string" || !/^#[0-9a-fA-F]{6}$/.test(parsed[key]))
                    throw new Error("expected #RRGGBB for " + key);
                valid[key] = parsed[key];
            }
            paletteOverrides = valid;
        } catch (error) {
            console.warn("Ignoring invalid palette:", error.message);
        }
    }

    function paletteColor(name, fallback) {
        return paletteOverrides[name] ?? fallback;
    }

    function separateHue(c, from, minDegrees) {
        c = Qt.color(c);
        from = Qt.color(from);
        if (c.hslHue < 0 || from.hslHue < 0)
            return c;
        const delta = ((c.hslHue - from.hslHue) * 360 + 540) % 360 - 180;
        if (Math.abs(delta) >= minDegrees)
            return c;
        const hue = (from.hslHue * 360 + (delta < 0 ? -minDegrees : minDegrees) + 360) % 360;
        return Qt.hsla(hue / 360, c.hslSaturation, c.hslLightness, c.a);
    }

    FileView {
        id: paletteFile
        path: Quickshell.shellDir + "/palette.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.loadPalette(text())
        onLoadFailed: error => console.warn("Unable to load palette; retaining current colors:", error)
    }

    readonly property QtObject palette: QtObject {
        readonly property color bg: root.paletteColor("bg", "#121913")
        readonly property color surface: root.paletteColor("surface", "#1b251c")
        readonly property color raised: root.paletteColor("raised", "#233125")
        readonly property color overlay: root.paletteColor("overlay", "#2c3d2e")
        readonly property color text: root.paletteColor("text", "#e9ede9")
        readonly property color subtext: root.paletteColor("subtext", "#abbaad")
        readonly property color muted: root.paletteColor("muted", "#738c76")
        readonly property color accent: root.paletteColor("accent", "#9bd4a2")
        readonly property color accentText: root.readableOn(accent, root.paletteColor("accentText", "#0c1f12"))
        readonly property color danger: root.separateHue("#ff5f57", accent, 15)
        readonly property color caution: root.separateHue("#ffcc40", accent, 25)
    }

    function withAlpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    function _lin(ch) {
        return ch <= 0.04045 ? ch / 12.92 : Math.pow((ch + 0.055) / 1.055, 2.4);
    }
    function _lum(c) {
        return 0.2126 * _lin(c.r) + 0.7152 * _lin(c.g) + 0.0722 * _lin(c.b);
    }
    function _contrast(a, b) {
        const hi = Math.max(_lum(a), _lum(b));
        const lo = Math.min(_lum(a), _lum(b));
        return (hi + 0.05) / (lo + 0.05);
    }
    function readableOn(bg, preferred) {
        return _contrast(bg, Qt.color(preferred)) >= 4.5 ? Qt.color(preferred) : foregroundFor(bg);
    }
    function foregroundFor(bg) {
        return _contrast(bg, Qt.color("#0c1512")) >= _contrast(bg, Qt.color("#ffffff")) ? Qt.color("#0c1512") : Qt.color("#ffffff");
    }

    readonly property QtObject colors: QtObject {
        readonly property color bg: root.palette.bg
        readonly property color surface: root.palette.surface
        readonly property color raised: root.palette.raised
        readonly property color overlay: root.palette.overlay
    }

    readonly property QtObject text: QtObject {
        readonly property color primary: root.palette.text
        readonly property color secondary: root.palette.subtext
        readonly property color tertiary: root.palette.muted
    }

    readonly property color accent: root.palette.accent
    readonly property color accentText: root.palette.accentText
    readonly property color danger: root.palette.danger
    readonly property color dangerText: root.foregroundFor(root.danger)
    readonly property color caution: root.palette.caution
    readonly property color shadow: "#000000"
    readonly property color knob: "#ffffff"
    readonly property list<color> markupInks: ["#e53935", "#ffcc00", "#007aff", "#ffffff", "#111111"]

    readonly property QtObject fill: QtObject {
        readonly property color hover: root.withAlpha(root.text.primary, 0.05)
        readonly property color press: root.withAlpha(root.text.primary, 0.10)
        readonly property color strong: root.withAlpha(root.text.primary, 0.16)
        readonly property color selected: root.withAlpha(root.text.primary, 0.10)
    }

    readonly property QtObject stroke: QtObject {
        readonly property color hairline: root.withAlpha(root.text.primary, 0.10)
        readonly property color strong: root.withAlpha(root.text.primary, 0.16)
        readonly property color accent: root.accent
    }

    readonly property QtObject bar: QtObject {
        readonly property int plateHeight: 24
        readonly property int plateRadius: root.radius.small
        readonly property int platePadding: root.space.sm
        readonly property int edgeMargin: root.space.md
        readonly property real tintTop: 0.25
        readonly property real tintMid: 0.12
    }

    readonly property QtObject panel: QtObject {
        readonly property int width: 360
        readonly property int padding: root.space.xl
        readonly property int rowBleed: padding - root.row.inset
        readonly property int menuWidth: 240
        readonly property real visibleRows: 4.5
    }

    readonly property QtObject toast: QtObject {
        readonly property int width: 372
    }

    readonly property QtObject dialog: QtObject {
        readonly property int width: 400
    }

    readonly property QtObject screensaver: QtObject {
        readonly property int clockSize: 96
        readonly property int clockWeight: Font.Light
        readonly property int dateSize: 17
        readonly property real dim: 0.35
        readonly property real zoom: 1.12
        readonly property int driftDuration: 60000
        readonly property int wakeDistance: 12
    }

    readonly property QtObject island: QtObject {
        readonly property int top: 4
        readonly property int compactHeight: root.topBarHeight - 8
        readonly property int compactPadding: 28
        readonly property int lineHeight: 20
        readonly property int inset: root.space.xl
        readonly property int detailsPadding: 12
        readonly property int noticeWidth: 380
        readonly property int panelWidth: 380
        readonly property int artSize: 72
        readonly property int titleMaxWidth: 360
        readonly property int alertTextMaxWidth: 320
        readonly property int osdTrackWidth: 120
        readonly property int alertTrackWidth: 80
        readonly property int dot: 8
        readonly property int stopHeight: 24
        readonly property int stopPadding: 24
        readonly property int noticeBlur: 48
        readonly property int glowBlur: 40
    }

    readonly property QtObject row: QtObject {
        readonly property int tile: 44
        readonly property int menu: 36
        readonly property int action: 32
        readonly property int separator: 17
        readonly property int control: 28
        readonly property int compact: 26
        readonly property int badge: 20
        readonly property int button: 36
        readonly property int inset: 6
        readonly property int gap: 10
    }

    readonly property QtObject control: QtObject {
        readonly property int switchWidth: 34
        readonly property int switchHeight: 18
        readonly property int track: 4
        readonly property int volumeHeight: 22
    }

    readonly property QtObject radius: QtObject {
        readonly property int island: 24
        readonly property int surface: 16
        readonly property int hud: 12
        readonly property int row: 10
        readonly property int control: 8
        readonly property int small: 6
        readonly property int track: 2
    }

    readonly property QtObject space: QtObject {
        readonly property int xxs: 2
        readonly property int xs: 4
        readonly property int sm: 6
        readonly property int md: 8
        readonly property int lg: 12
        readonly property int xl: 16
        readonly property int xxl: 24
    }

    readonly property QtObject icon: QtObject {
        readonly property int xxs: 12
        readonly property int xs: 14
        readonly property int sm: 16
        readonly property int md: 18
        readonly property int lg: 20
        readonly property int xl: 28
        readonly property int xxl: 40
    }

    readonly property QtObject motion: QtObject {
        readonly property int instant: 90
        readonly property int fast: 140
        readonly property int normal: 200
        readonly property int slow: 320
        readonly property int pulse: 800
        readonly property int marqueePause: 2000
        readonly property int easeStandard: Easing.OutCubic
        readonly property int easeExit: Easing.InCubic
        readonly property int easeSmooth: Easing.InOutQuad
        readonly property int easeSoft: Easing.OutQuad
        readonly property list<real> curveOut: [0.23, 1, 0.32, 1, 1, 1]
        readonly property int enterDelay: 70
        readonly property int nudge: 4
        readonly property real scaleFrom: 0.95
        readonly property real pressScale: 0.94
        readonly property int shakeDistance: 8
        readonly property int shakeCycles: 3
        readonly property real springStiffness: 4.5
        readonly property real springDamping: 0.36
        readonly property real springEpsilon: 0.25
    }

    readonly property QtObject type: QtObject {
        readonly property QtObject display: QtObject {
            readonly property int size: 21
            readonly property int weight: Font.Medium
        }
        readonly property QtObject heading: QtObject {
            readonly property int size: 17
            readonly property int weight: Font.Medium
        }
        readonly property QtObject title: QtObject {
            readonly property int size: 14
            readonly property int weight: Font.Medium
        }
        readonly property QtObject body: QtObject {
            readonly property int size: 13
            readonly property int weight: Font.Normal
        }
        readonly property QtObject label: QtObject {
            readonly property int size: 12
            readonly property int weight: Font.Medium
            readonly property real tracking: 0
        }
        readonly property QtObject caption: QtObject {
            readonly property int size: 12
            readonly property int weight: Font.Normal
        }
        readonly property QtObject mono: QtObject {
            readonly property int size: 13
            readonly property int weight: Font.Normal
            readonly property real tracking: 0
        }
    }

    FontLoader {
        id: iconFont
        source: Quickshell.shellDir + "/assets/Phosphor.ttf"
    }

    FontLoader {
        id: filledIconFont
        source: Quickshell.shellDir + "/assets/Phosphor-Fill.ttf"
    }

    readonly property QtObject font: QtObject {
        readonly property string ui: "JetBrainsMono Nerd Font Propo"
        readonly property string mono: "JetBrainsMono Nerd Font"
        readonly property string icon: iconFont.name
        readonly property string iconFill: filledIconFont.name
    }
}
