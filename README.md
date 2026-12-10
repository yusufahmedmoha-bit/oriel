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

After changing any file, bump `VERSION` in `sw.js` (plain numbers: 3.1.4 → 3.1.5 …) so installed copies fetch the new files.
Live address: https://oriel.newezak.com (GitHub Pages, custom domain in `CNAME`).

## Accounts and sync (optional for readers)

- Sign-in is Clerk, app "Oriel": one-time email codes, no passwords. Production runs on `clerk.oriel.newezak.com`;
  `localhost` uses the Clerk development instance. Clerk is only loaded once someone signs in.
- Reading data is stored in Supabase, project "oriel" (its own free organization). Schema and security rules: `db/schema.sql`.
  Supabase trusts Clerk session tokens (Third-Party Auth); every row belongs to one reader and only they can read or change it.
- Synced: place, ribbons, highlights, looked-up words and settings. Never book files. A book is matched across devices by
  the fingerprint of its file, so adding the same file on another device brings the reader's place with it.
- "Delete My Account" (Account panel) deletes the reader's rows, then their Clerk account. `privacy.html` explains all of this.
- The app holds only public keys (Clerk publishable key, Supabase publishable key). Secret keys never go in this folder.

## Testing sign-in locally

Serve the folder at `http://localhost:8765` (for example `python3 -m http.server 8765 --bind localhost`).
On the development instance, Clerk's test addresses (any email containing `+clerk_test`) take the code `424242`
and no email is sent. Delete the test account from the Account panel afterwards.

## Notes

- The dictionary uses the free dictionaryapi.dev service and needs a connection. Everything else works offline.
- DRM-locked books cannot be opened.
