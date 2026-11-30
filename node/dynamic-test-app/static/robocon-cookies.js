(() => {
    if (/(?:^|;\s*)cookie_consent=accepted/.test(document.cookie)) {
        return;
    }
    const style = document.createElement('style');
    style.textContent = `
        #cookie-banner {
            position: fixed; inset: auto 0 0 0; z-index: 1000;
            display: flex; align-items: center; justify-content: space-between; gap: 24px;
            padding: 18px 40px;
            background: var(--chrome, #333); color: var(--ink, #fff);
            border-top: 2px solid var(--teal, teal);
            font-size: 17px;
        }
        #cookie-banner button { padding: 10px 26px; font-size: 15px; }`;
    document.head.append(style);
    const banner = document.createElement('div');
    banner.id = 'cookie-banner';
    banner.innerHTML = `
        <span>&#127850; We use cookies to keep you logged in and to remember your choices.</span>
        <button type="submit" id="accept-cookies">Accept cookies</button>`;
    banner.querySelector('button').addEventListener('click', () => {
        document.cookie = 'cookie_consent=accepted; path=/; max-age=31536000; samesite=lax';
        banner.remove();
    });
    document.body.append(banner);
})();
