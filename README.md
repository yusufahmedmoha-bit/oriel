# Oriel

A quiet reading room for your own books: EPUB, PDF, comics (CBZ), FB2, HTML and plain text.
It is a static web app with no server and no build step. Book files stay in the reader's browser.

## Deploy

Upload this folder as it is to any static host that serves HTTPS (Netlify, Cloudflare Pages, GitHub Pages, Vercel).
All paths are relative, so it also works from a sub-folder such as `username.github.io/oriel/`.

## Install on a device

- iPhone or iPad: open the address in Safari, tap Share, then "Add to Home Screen".
- Android: open it in Chrome, tap the menu, then "Install app" or "Add to Home screen".
- Mac: in Chrome or Edge use the install icon in the address bar; in Safari use File > Add to Dock.

## Updating

After changing any file, bump `VERSION` in `sw.js` so installed copies fetch the new files.

## Notes

- The dictionary uses the free dictionaryapi.dev service and needs a connection. Everything else works offline.
- DRM-locked books cannot be opened.
