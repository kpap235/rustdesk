# Exelixisnet IT Support — change log

Versions follow `MAJOR.MINOR.PATCH`:
**MAJOR** for big changes that need customers to reinstall, **MINOR** for new features,
**PATCH** for fixes only. Every build publishes a GitHub release `vX.Y.Z` whose notes are
the matching section below.

**How to release a new version:** add a new section at the top of this file, change
`exelixis/VERSION` to the same number, push, then run the
"Exelixisnet IT Support - build (Windows + Android)" workflow. The build stops if that
version was already released, so every release has its own number and notes.

Based on RustDesk (AGPL-3.0); the RustDesk version each release is built on is shown in brackets.

## 1.7.2 — 2026-12-09 (RustDesk 1.5.5)

### App (Windows and Android)
- **The right version number everywhere.** The Windows file properties and the Android app
  info now show "Exelixisnet IT Support 1.7.2" instead of "RustDesk 1.5.5" (the RustDesk
  version it is built on is still shown in brackets on the home screen).
- Complete, release-signed Android downloads (1.7.1 was published for Windows only because
  the Android signing step failed). A release is now published only when every download
  was built, so the download links never point at a missing file.

## 1.7.1 — 2026-12-09 (RustDesk 1.5.5)

### App (Android)
- **Release-signed APK.** The Android app is now signed with Exelixis Net's own key, which
  removes the Google Play Protect block on the debug-signed build. Because the signature
  changes, customers who have an older build must uninstall it once before installing this one.
- Complete set of downloads again (1.7.0 was published without the universal and armv7 APK).

## 1.7.0 — 2026-12-09 (RustDesk 1.5.5)

### App (Windows and Android)
- **Rebuilt on RustDesk 1.5.5** (was 1.5.1): all upstream fixes and security updates from
  1.5.2 – 1.5.5 are included. Everything from 1.6.0 below is included too.

## 1.6.0 — 2026-12-09 (RustDesk 1.5.1)

### exQuickSupport (Windows and Android)
- **The customer approves the connection.** When a technician connects, the customer sees
  the request and presses **Accept**. Next to it there is a tick box — *"Να μην ερωτηθώ ξανά ·
  Do not ask again"*. Ticked once, technicians connect automatically from then on.
- A switch on the home screen shows the current choice and lets the customer turn
  "connect without asking" on or off at any time.
- Computers that were already set up before this version keep connecting without a question,
  so nothing changes for existing customers until they flip the switch. New installs ask.
- The panel (2.4.0 or newer) shows an **Asks first** badge on computers that need approval.

### Security
- **The access password is no longer kept in readable form on the customer's computer.**
  Older versions saved a copy in the app's settings; it is deleted on first start. Only a
  salted hash remains, and the panel receives the password once, at registration.
- Whenever a computer has to register again it now makes a **new** access password
  (24 characters instead of 14), so an old or leaked one stops working.
- The update prompt only opens secure (`https://`) download links.
- Android: app data is excluded from device/cloud backups.

## 1.5.1 — 2026-11-12 (RustDesk 1.5.1)

### App (Android)
- **Release-signed APK.** The Android app is now signed with Exelixis Net's own release key
  instead of the shared Android debug key. Debug-signed sideloaded apps are hard-blocked by
  Google Play Protect ("η εφαρμογή αποκλείστηκε"), which stopped customers installing it; a
  stable release signature fixes that. Requires the signing secrets to be set on the repo
  (`ANDROID_SIGNING_KEY`, `ANDROID_ALIAS`, `ANDROID_KEY_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD`).
  Because the signature changes, customers with the old build must uninstall it before installing
  this one.

## 1.5.0 — 2026-11-08 (RustDesk 1.5.1)

### App (Windows and Android)
- **Call for help:** exQuickSupport now has a red "Κλήση για βοήθεια · Call for help" button. The
  customer taps it (with an optional note) and the request appears instantly on the support panel
  for a technician to pick up and connect — no phone call or code needed.

## 1.4.0 — 2026-11-07 (RustDesk 1.5.1)

### App (Windows and Android)
- **exQuickSupport now has its own icon** (the Exelixisnet atom with a red X), so the customer
  build is easy to tell apart from the full exSupport program in the taskbar.
- The app now reports its **Windows version**, total **RAM** and main **disk size** to the panel,
  shown in a computer's details.

## 1.3.0 — 2026-11-07 (RustDesk 1.5.1)

### App (Windows and Android)
- The app now reports to the support panel when a technician connects and disconnects, so the
  panel can measure how long each support session lasts. This powers the new panel **Dashboard**
  and the per-customer time and billing. Only enrolled QuickSupport computers report; the
  technician build (exSupport) does not. The session password is never sent.
- **Update check:** on start the app asks the panel for the latest version and, if a newer one
  exists, shows a prompt (Greek and English) with a one-click **Update** button that opens the
  right download. Works on Windows (exSupport and exQuickSupport) and Android.

## 1.1.0 — 2026-11-07 (RustDesk 1.5.1)

**Important:** the app was renamed, so existing test installs must be uninstalled and the new
file installed. One Windows download now comes in two forms, by file name:

### exSupport — the full program for you and your technicians (Windows)
- All features, for connecting out to customers. Does not register itself with the panel and
  asks no questions on first run. Its links use the `exsupport://` scheme.

### exQuickSupport — the locked customer build (Windows and Android)
- Runs without installing, incoming connections only, with all settings locked.
- Registers itself with the panel automatically — no name question. It stores a hidden random
  access password (which the customer can never see or change) and reports the computer name,
  local network address, signed-in user and system. The customer can only refresh the one-time
  code shown on screen.
- **Install** button: keeps the app on the computer and starts the service automatically, with
  no further questions.
- An **Instructions** panel (Greek and English) explains how to get help, what happens when we
  connect, what Install does and how privacy is handled.
- Android: a **Guide** tab walks the customer through granting every permission (screen sharing,
  control/accessibility, files, notifications, display-over-apps, battery, start on boot), each
  with a green tick when done. No more folder prompt on every start. WebSocket stays off.

### Panel
- Each computer shows a **Quick / Full** badge, its **local network address** and the
  **signed-in Windows user**; search matches these too.
- **Downloads** page has three links (exSupport, exQuickSupport Windows, exQuickSupport Android)
  with stable short links `/get/exsupport`, `/get/quick`, `/get/android`.
- Updated setup guide (PDF, Greek and English) for the new names and the customer flow.

## 1.0.2 — 2026-11-07 (RustDesk 1.5.1)

### App (Windows and Android)
- Removed the wrong tip "For faster connection, please set up your own server": the app now
  knows rustdesk.exelixisnet.gr is our own server (connections already went through it).
- Account and address-book requests now go to our server instead of RustDesk's public site,
  as in any standard self-hosted setup.
- Exelixisnet colours: red buttons, links and switches, logo-blue ID number and information messages.
- "IT Support", phone, e-mail and version are now centred under the logo.

## 1.0.1 — 2026-11-07 (RustDesk 1.5.1)

### App (Windows)
- Fixed: installation stopped with "Windows cannot find ...\\ExelixisnetITSupport.exe" and
  "install failed with elevated exit code 9059". The installer package now contains the
  program as ExelixisnetITSupport.exe, so nothing has to be renamed while installing.

## 1.0.0 — 2026-11-06 (RustDesk 1.5.1)

### App (Windows and Android)
- Named **Exelixisnet IT Support**, with the Exelixisnet icon and logo.
- Server `rustdesk.exelixisnet.gr` and its key built in: nothing to configure.
- Support phone 2615 00 2000 and info@exelixisnet.gr on the home screen.
- After installation on Windows, asks the customer's name or company (and optional phone),
  sets a random permanent password and registers the computer with the support panel.
- Reports to the panel every minute, so technicians see who is online; registers again by
  itself if the panel was offline or the computer's ID changed.
- Automatic updates from the stock RustDesk are switched off.
- Android app installs next to the stock RustDesk (package `eu.exelixisnet.itsupport`).
- Fixed: installing on Windows stopped with "Windows cannot find ...ExelixisnetITSupport.exe"
  (the test build before 1.0.0 did not rename the program file during installation).

### Support panel (rustdesk.exelixisnet.gr)
- Customer list with search, online/offline filter and one-click **Connect**.
- Customer details: name, phone, notes, view access password.
- Technician accounts with Administrator/Technician roles and two-factor sign-in.
- Activity log of sign-ins, connections and changes.
- API for ExelixisHub and the MikroTik VPN Monitoring site, each with its own key.
- New design: side menu, large search (Enter connects to the first result), light and dark mode.
