const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const {
    appendGuestToken,
    createGuestToken,
    guestTokenMatchesHash,
    hashGuestToken,
    parseGuestTokens
} = require('../lib/guest-access');

const projectDir = path.resolve(__dirname, '..');
const server = fs.readFileSync(path.join(projectDir, 'server.js'), 'utf8');
const homepage = fs.readFileSync(
    path.join(projectDir, 'public', 'index.html'), 'utf8');
const paymentPage = fs.readFileSync(
    path.join(projectDir, 'public', 'tuwaiq-payment.html'), 'utf8');

test('guest token is stored only as a hash and matches its cookie', () => {
    const token = createGuestToken();
    const hash = hashGuestToken(token);
    assert.notEqual(hash, token);
    assert.equal(guestTokenMatchesHash(token, hash), true);
    assert.equal(guestTokenMatchesHash(createGuestToken(), hash), false);
    assert.equal(guestTokenMatchesHash('', hash), false);
    assert.equal(guestTokenMatchesHash(token, ''), false);
});

test('guest cookie keeps recent tokens, capped at five', () => {
    let cookie = '';
    const tokens = [];
    for (let i = 0; i < 7; i += 1) {
        const token = createGuestToken();
        tokens.push(token);
        cookie = appendGuestToken(cookie, token);
    }
    assert.equal(parseGuestTokens(cookie).length, 5);
    assert.equal(
        guestTokenMatchesHash(cookie, hashGuestToken(tokens[6])), true);
    assert.equal(
        guestTokenMatchesHash(cookie, hashGuestToken(tokens[0])), false);
});

test('guest checkout is behind a kill-switch flag', () => {
    assert.match(server, /ENABLE_GUEST_CHECKOUT/);
    assert.match(server, /guestEnabled: guestCheckoutEnabled\(\)/);
    assert.match(server, /guestOwnsRecord\(req, payment\)/);
    assert.match(server, /guestOwnsRecord\(req, shipment\)/);
});

test('guest email is optional and skipped email is recorded', () => {
    assert.match(server, /locked\.customerEmail && emailServiceConfigured\(\)/);
    assert.match(homepage, /ضع بريدك لتصلك البوليصة عليه/);
    assert.match(homepage, /أنشئ بوليصتك بدون حساب/);
    assert.match(homepage, /أنشئ حسابًا واشحن/);
});

test('dark is the default theme with a persisted toggle', () => {
    assert.match(homepage, /localStorage\.getItem\('sumsn_theme'\)\|\|'dark'/);
    assert.match(paymentPage, /localStorage\.getItem\('sumsn_theme'\)\|\|'dark'/);
    assert.match(homepage, /id="themeToggle"/);
});

test('payment page offers save and share after issuance', () => {
    assert.match(paymentPage, /احفظ البوليصة PDF/);
    assert.match(paymentPage, /navigator\.share/);
    assert.match(paymentPage, /wa\.me/);
});
