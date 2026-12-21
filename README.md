# Cubby 🗃️

A whimsical, Toot!-style iOS client for **[Memos](https://usememos.com)** — your self-hosted, Markdown-native note timeline. Native SwiftUI, no third-party dependencies.

A Memo is basically a toot: Markdown content, a visibility setting, tags, reactions, pins, and comments. So the Tweetbot/Toot! interaction model maps almost 1:1.

## What's in the box

- **Login** with server URL + a personal access token (Keychain-stored)
- **Home timeline** — pinned-first, newest-next, pull-to-refresh, infinite scroll
- **Compose** ("MEMO!") with a `Private / Protected / Public` visibility picker and Markdown
- **Per-memo actions** — react 👍, pin/unpin, delete (swipe or footer)
- **Detail view** — grouped reactions, comments thread, and a comment composer
- **Image attachments** rendered in a grid

## Requirements

- Xcode 26+, iOS 17+ target. App Store Connect uploads currently require Xcode 26 and the iOS 26 SDK.
- A running Memos instance (v0.24+ recommended; built against the v0.29 `/api/v1` schema)
- An Apple Developer Program membership to upload to TestFlight

## Setup

1. Open `Cubby.xcodeproj` in Xcode.
2. Select the **Cubby** target → **Signing & Capabilities**, choose your Team, and leave automatic signing on.
3. If `xyz.gramajo.cubby` is already taken, change the bundle identifier to one you control.
4. Build & run. On first launch:
   - **Server URL:** e.g. `memos.example.com` (https is assumed)
   - **Access token:** create one on your server under **Settings → My Account → Access Tokens**

That's it — no CocoaPods/SPM packages to add.

## TestFlight

1. In [App Store Connect](https://appstoreconnect.apple.com), create an app with the same bundle identifier.
2. In Xcode, set the run destination to **Any iOS Device**, then **Product → Archive**.
3. In the Organizer, **Validate App**, then **Distribute App → App Store Connect** and upload.
4. After processing finishes, open the app’s **TestFlight** tab and add internal testers. External testers need the TestFlight test information and a first beta review.
5. Bump **Build** (`CURRENT_PROJECT_VERSION`) before each later upload.

The project sets version `1.0`, build `1`, and `ITSAppUsesNonExemptEncryption = NO` because Cubby only uses standard HTTPS. Testers still need a reachable Memos server; prefer HTTPS via `tailscale serve`.

## Running behind Tailscale (recommended)

Tailscale sits at the OS network layer, so the app needs zero Tailscale code — it just hits your server's address and traffic routes over WireGuard. Keep Memos off the public internet entirely.

**Do this on the host** so Memos is served over real HTTPS:

```
tailscale serve https / http://localhost:5230
```

Now point Cubby at `https://<machine>.<your-tailnet>.ts.net`. You get a valid cert via MagicDNS, so **no App Transport Security exception is needed** — you can delete the `NSAppTransportSecurity` block from `Info.plist`.

If you'd rather stay on plain HTTP (`http://…ts.net:5230`), keep the bundled `Info.plist`:
- The Xcode project already points **Info.plist File** at `Cubby/Info.plist`.
- Use the **`.ts.net` hostname, not the raw `100.x` IP** — the CGNAT range and IP literals aren't covered by the ATS exception. WireGuard already encrypts the hop, so this is safe for a private instance; HTTPS via `serve` is just cleaner.

The app maps connection failures (off-tailnet, DNS, server down) to a friendly "Is Tailscale connected?" state with a Retry button, so you're not left staring at a spinner when the tailnet is down.

## Architecture

```
CubbyApp.swift        @main, injects AppState
Models.swift         Codable types mirroring the Memos API
MemosClient.swift    async REST wrapper (list/create/delete/pin/react/comment)
AccountStore.swift   Keychain persistence for {serverURL, token}
AppState.swift       @MainActor ObservableObject — single source of truth
Theme.swift          canvas, cards, accent, Markdown render, the MEMO! button
Views/
  RootView.swift     login gate + tab shell + floating compose button
  LoginView.swift    onboarding
  TimelineView.swift home feed
  MemoRow.swift      one memo cell
  ComposeView.swift  new memo sheet
  MemoDetailView.swift  reactions + comments
  SettingsView.swift server info + sign out
```

## Design decisions worth knowing

- **Token auth, not password.** `POST /auth/signin` returns a short-lived access token tied to an HttpOnly refresh cookie — awkward to keep alive on-device. Personal access tokens are what MoeMemos and other clients use, and they don't silently expire. Password sign-in with token refresh is a clean future addition (`AuthService.SignIn` + `RefreshToken`).
- **Markdown is inline-only for now.** Uses `AttributedString(markdown:)` with `.inlineOnlyPreservingWhitespace`, so bold/italic/links/inline-code and line breaks render, but block elements (headings, fenced code, task lists) are shown as plain text. Swap in a block renderer (e.g. a small custom parser, or `swift-markdown` + custom views) when you want full fidelity.
- **Reactions are optimistic + additive.** Tapping 👍 calls `UpsertMemoReaction` and appends locally. Toggling a reaction off (via `DeleteMemoReaction` using the reaction's own id) isn't wired up yet.
- **Attachment URLs** are built as `{server}/file/{attachment.name}/{filename}`. This route has shifted between Memos versions — if images 404, that's the first line to check (`Attachment.url(server:)` in `Models.swift`).

## Endpoints used

| Action | Call |
|---|---|
| Validate / list | `GET /api/v1/memos?pageSize=&orderBy=&pageToken=&filter=` |
| Create | `POST /api/v1/memos` `{content, visibility}` |
| Delete | `DELETE /api/v1/memos/{uid}` |
| Pin | `PATCH /api/v1/memos/{uid}?updateMask=pinned` `{pinned}` |
| React | `POST /api/v1/memos/{uid}/reactions` |
| Comments | `GET` / `POST /api/v1/memos/{uid}/comments` |

## Nice next steps

- Photo picker → `CreateAttachment` → `SetMemoAttachments` on compose
- Tag sidebar / filter (the API's `filter` param already supports `"work" in tags`)
- Edit memo (`UpdateMemo` with an `updateMask=content`)
- Archived tab (`state=ARCHIVED`), search (`content.contains(...)`)
- Full block-level Markdown rendering
- Multi-account switching (the Keychain store currently holds one)

---

Unofficial, MIT-spirited, built as a starting point. Not affiliated with the Memos project.
