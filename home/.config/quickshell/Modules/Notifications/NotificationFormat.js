.pragma library

function relativeTime(timestamp) {
    const mins = Math.floor((Date.now() - timestamp) / 60000);
    if (mins < 1)
        return "now";
    if (mins < 60)
        return mins + "m";
    const hours = Math.floor(mins / 60);
    if (hours < 24)
        return hours + "h";
    return Math.floor(hours / 24) + "d";
}

function shortUrl(url) {
    const match = url.match(/^[a-z]+:\/\/(?:www\.)?([^\/?#]+)([^?#]*)/i);
    if (!match)
        return url;
    const path = match[2].replace(/\/$/, "");
    return match[1] + (path.length > 24 ? path.slice(0, 23) + "…" : path);
}

function decodeCharacters(text) {
    return text.replace(/&(?:quot|apos|#\d+|#x[\da-f]+);/gi, entity => {
        const name = entity.slice(1, -1).toLowerCase();
        if (name === "quot")
            return '"';
        if (name === "apos")
            return "'";
        const code = name[1] === "x" ? parseInt(name.slice(2), 16) : parseInt(name.slice(1), 10);
        if (code === 0 || code > 0x10ffff)
            return entity;
        const character = String.fromCodePoint(code);
        return { "<": "&lt;", ">": "&gt;", "&": "&amp;" }[character] ?? character;
    });
}

function plainBody(text) {
    return decodeCharacters(text.replace(/<\/?[a-z][^>]*>/gi, "")).replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&amp;/g, "&");
}

function styledBody(text, linkColor) {
    const anchors = [];
    const untagged = text.replace(/<a\s[^>]*>.*?<\/a>|<\/?[a-z][^>]*>/gi, tag => {
        anchors.push(tag);
        return "\u0000" + (anchors.length - 1) + "\u0000";
    });
    const linked = decodeCharacters(untagged).replace(/</g, "&lt;").replace(/\r?\n/g, "<br>").replace(/\bhttps?:\/\/[^\s<>"']*[^\s<>"'.,;:!?)\]]/gi, url => `<a href="${url}">${shortUrl(url)}</a>`).replace(/\u0000(\d+)\u0000/g, (_, index) => anchors[index]);
    return linked.replace(/<a\s+href="([^"]*)"[^>]*>(.*?)<\/a>/gi, `<a href="$1"><font color="${linkColor}">$2</font></a>`);
}

function openBodyLink(link) {
    const scheme = String(link).split(":", 1)[0].toLowerCase();
    if (scheme === "http" || scheme === "https" || scheme === "mailto")
        Qt.openUrlExternally(link);
}
