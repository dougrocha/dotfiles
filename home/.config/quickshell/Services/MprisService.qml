pragma Singleton
import QtQml
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    function isBrowser(identity) {
        return (identity || "").toLowerCase().includes("chromium");
    }

    function isProxy(player) {
        return (player.dbusName || "").endsWith(".playerctld");
    }

    function hasTrack(player) {
        return (player?.trackTitle || "") !== "";
    }

    readonly property list<MprisPlayer> availablePlayers: Mpris.players.values.filter(p => !isBrowser(p.identity) && !isProxy(p))

    readonly property MprisPlayer playingPlayer: availablePlayers.find(p => p.isPlaying && hasTrack(p)) ?? null

    property MprisPlayer lastPlayer: null
    onPlayingPlayerChanged: if (playingPlayer)
        lastPlayer = playingPlayer

    readonly property MprisPlayer musicPlayer: playingPlayer ?? (hasTrack(lastPlayer) ? lastPlayer : null) ?? availablePlayers.find(p => hasTrack(p)) ?? null
}
