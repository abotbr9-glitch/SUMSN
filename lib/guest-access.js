'use strict';
const crypto = require('node:crypto');

function hashGuestToken(token) {
    const value = String(token || '').trim();
    if (!value) return '';
    return crypto.createHash('sha256').update(value).digest('hex');
}

function createGuestToken() {
    return crypto.randomBytes(32).toString('base64url');
}

// Cookie holds up to 5 recent guest tokens (comma separated) so a guest
// who creates more than one shipment keeps access to earlier waybills.
function parseGuestTokens(cookieValue) {
    return String(cookieValue || '')
        .split(',')
        .map((part) => part.trim())
        .filter((part) => /^[A-Za-z0-9_-]{20,}$/.test(part))
        .slice(0, 5);
}

function appendGuestToken(cookieValue, token) {
    const tokens = parseGuestTokens(cookieValue)
        .filter((existing) => existing !== token);
    return [token, ...tokens].slice(0, 5).join(',');
}

function guestTokenMatchesHash(cookieValue, expectedHash) {
    const expected = String(expectedHash || '').trim();
    if (!expected) return false;
    const expectedBuffer = Buffer.from(expected);
    return parseGuestTokens(cookieValue).some((token) => {
        const actual = Buffer.from(hashGuestToken(token));
        return actual.length === expectedBuffer.length &&
            crypto.timingSafeEqual(actual, expectedBuffer);
    });
}

module.exports = {
    appendGuestToken,
    createGuestToken,
    guestTokenMatchesHash,
    hashGuestToken,
    parseGuestTokens
};
