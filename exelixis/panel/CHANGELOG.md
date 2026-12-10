# Support panel — change log

The newest version is at the top; its number is the panel's version.
To release a panel change: add a section here, then update the VPS.

## 2.4.2 — 2026-12-10
- The old customer link **/get/windows** works again (it leads to exQuickSupport for
  Windows, like /get/quick).

## 2.4.1 — 2026-12-10
- **Search box no longer shows your sign-in name after login.** The browser's password
  manager used to drop the saved username (for example "admin") into the Computers search
  box, which also hid most of the list. The box now keeps only what you type, and the
  password forms tell the browser where the username belongs.

## 2.4.0 — 2026-12-09
- **"Asks first" badge.** exQuickSupport 1.6.0 lets the customer approve each connection
  (or tick "do not ask again"). Computers that still need the customer to press Accept
  show an **Asks first** badge in the list, so you know somebody has to be at the screen.
- The panel accepts the new access password a computer creates each time it registers
  again (app 1.6.0 no longer keeps a readable copy of it).

## 2.3.0 — 2026-11-30
- **Strict code and security review — hardening release.** No setup changes; existing
  sign-ins, passwords and two-factor keep working.
- **Accounts**
  - An administrator can no longer reset the password or two-factor of the **platform
    owner** (that was a way to take the owner account over). A workspace can no longer be
    left without an active administrator, and nobody can change their own role.
  - **Two-factor secrets are stored encrypted** (existing ones are encrypted at start-up).
    Setting up two-factor now asks for your password, an existing two-factor cannot be
    silently replaced from an open session, and a code cannot be used twice.
  - New workspace rule (Technicians page, admins): **"Require two-factor sign-in for
    everyone"** — accounts without it can only reach the set-up screen.
  - **Sign out really ends the session** on the server (a copied cookie stops working).
    Changing only a display name no longer signs that person out.
  - Sign-in throttling can no longer be dodged with a forged address header; there is also
    a per-account limit, and an unknown username takes as long as a wrong password.
    Passwords are hashed with a stronger setting (old hashes upgrade at next sign-in).
- **Computers**
  - A registered computer can no longer **replace or delete another computer's entry** by
    reporting a different ID; a real ID change keeps its session history.
  - Re-registering keeps the name and phone a technician typed. Registrations and wrong
    enrollment tokens are rate-limited; IDs must look like IDs.
  - **Showing access passwords** is limited to 15 per 10 minutes per account (logged when
    blocked), and a shown password disappears after 30 seconds or when the dialog closes.
- **Roles and figures**
  - Technicians can no longer move a computer to another customer (that changes billing).
  - Supervisors no longer see sessions or activity of computers hidden from them.
  - **Removing a computer no longer erases its hours and charges** from the dashboard and
    statistics. Extreme dates no longer break the statistics export.
- **Platform**
  - Enrollment tokens are no longer sent with the workspace list (only in a workspace's
    build config). Inactive workspaces are refused by the app endpoints.
  - The GitHub "latest app version" lookup no longer runs while the database is locked and
    its failures are cached, so a slow GitHub cannot stall the panel.
  - Request size limits, two more security headers, no server banner; the container runs
    with all Linux capabilities dropped and the data folder is private to the panel user.
  - All Python dependencies updated (the old pins had 26 published vulnerabilities; now 0).

## 2.2.0 — 2026-11-19
- **"Trust this device" for two-factor sign-in.** On the 2FA step there's now a
  checkbox — *"Don't ask for a code on this device for 30 days"*. Tick it once and
  that browser skips the authenticator code for 30 days (username + password are
  still required every time). The trust is per device and is automatically forgotten
  when the password, role or 2FA is changed. Length is configurable with
  `PANEL_TRUST_DAYS` (default 30).

## 2.1.1 — 2026-11-14
- **Security hardening** (full audit — XSS, SQL injection and more):
  - Fixed a **stored XSS**: a computer registered with a `"` in its ID or name could
    break out of an HTML attribute and run script in a technician's session. Output
    escaping now encodes quotes and backticks, so every rendered field is inert.
  - **Content-Security-Policy** tightened: the page's inline script now runs only with a
    per-request **nonce** (no more `'unsafe-inline'` for scripts), so any injected script
    is blocked as defence-in-depth.
  - **CSV export** now neutralises spreadsheet formula injection (a name like `=…` can no
    longer run as a formula when the export is opened in Excel).
  - **Logo images** are served sandboxed, so a malicious SVG logo can't execute in the panel.
  - Workspace **colours** are validated as hex values (no CSS injection).
  - Confirmed: all SQL is parameterised (no injection), tenants stay fully isolated, public
    pages leak no tokens/keys, and sign-in cookies stay HttpOnly/Secure/SameSite=strict.

## 2.1.0 — 2026-11-09
- **Statistics page** (admins & supervisors): pick any period — this/last month, this
  quarter, this year, all-time or a custom date range — and see totals (sessions, hours,
  billable hours, amount charged) with breakdowns **by customer, by computer and by
  technician**, a per-month hours chart, and a one-click **CSV export**. € amounts stay
  admin-only.
- **Fixed sessions stuck "in progress".** If a customer force-closes, crashes or powers
  off the app, its disconnect report never arrives and the session used to stay open
  forever. Open sessions are now auto-closed once the computer stops heart-beating
  (goes offline) or runs past a 12-hour cap, with the end time estimated from the last
  heartbeat — so the "In session" badge clears and billed time stays accurate. No app
  update needed; existing stuck sessions close on the next read.
- **exUpdates connection** (optional): set `EXUPDATES_URL` (+ `EXUPDATES_KEY`) and the
  panel registers itself with your central updates manager — reporting its version and
  status and learning when a newer panel version is available (shown on the Platform
  page). Unset = off, nothing changes.

## 2.0.0 — 2026-11-08
- **Multi-tenant.** The panel now hosts many separate support businesses (tenants),
  each fully isolated — its own brand, RustDesk server, customers, technicians and
  computers. A technician only ever sees and connects to computers in their own
  tenant; two tenants can share the same RustDesk ID with no collision.
- **Platform console** (for the platform owner): add and manage workspaces — name,
  URL slug, logo, contact info, consent & GDPR text, RustDesk server/relay/key,
  hourly rate, download links and colours. Rotate a workspace's enrollment token and
  copy its app **build config**. Your own Exelixisnet workspace is the first tenant.
- **Branded sign-in** at `/t/<slug>`: each tenant's own logo, colours, support
  downloads and consent/GDPR text; the panel chrome is branded once signed in.
- Each tenant has its own **enrollment token**, so a customer's app registers into
  the right workspace; the client, session, request and Hub APIs are all tenant-scoped.
- Existing single-tenant data migrates automatically into the **exelixis** tenant on
  first start; the old enrollment token, logins, computers, customers, sessions and
  billing are preserved. The Hub/Monitor API keys map to your own workspace.

## 1.9.0 — 2026-11-08
- **Support requests ("Call for help"):** when a customer asks for help from the app, it shows as
  a banner at the top of Computers with Claim / Connect / Done, and a counter on the menu.
- **Connect by customer:** a "Group by customer" toggle, and search now matches the customer name.
- **"Needs update" filter** flags computers running an app older than the latest release.
- **"In session" indicator** shows which computers a technician is connected to right now.
- **Sessions page:** the full time log — add a note per session and untick one to exclude it from
  billing (the dashboard then charges only billable time). Visible to supervisors and admins.
- Each computer row now shows its **Windows version, RAM and disk** at a glance (not only in Details).
- A **Refresh** button on Computers to update the list instantly (it still auto-refreshes every 30s).

## 1.8.0 — 2026-11-07
- New **Supervisor** role between Administrator and Technician: supervisors manage technicians and
  customers and can hide computers from technicians, but do not see rates or € amounts (billing
  stays admin-only). Administrators can also **hide a computer from supervisors**.
- Redesigned the **computer row**: name on top, then local IP and WAN IP, then the ID; the
  customer and the app version now show in the row, and Online sits next to Connect.
- A computer's details now show the reported **Windows version, RAM and disk size** (from app 1.4.0).
- **Security hardening:** Content-Security-Policy, HSTS (over HTTPS), Permissions-Policy and
  `Cache-Control: no-store` on the API, on top of the existing strict/secure cookies, login
  rate-limiting, scrypt passwords and 2FA. The whole panel is confirmed responsive on phones.

## 1.7.0 — 2026-11-07
- New **Dashboard** with this month's figures: computers online, sessions in progress, hours
  worked, amount charged (admins), and a six-month hours chart, plus **time and charges per
  customer** and **per computer**.
- New **Customers** page: add clients, set a per-customer hourly rate (or use a global default),
  and see how many computers each has. Each computer can be **assigned to a customer** from its
  details, so support time rolls up per customer.
- **Billing** is admin-only: technicians see hours and stats but not rates or € amounts.
- Support time is measured automatically from the app (needs app 1.3.0 or newer on the customer's
  computer); the computer list was renamed **Computers**.
- New `/api/appversion` endpoint so the apps can check for a newer version and offer to update;
  the latest version is read from the newest GitHub release (cached), overridable via an
  `app_version` setting.

## 1.6.0 — 2026-11-07
- **Hide computers from technicians:** in a computer's details an administrator can tick
  "Hide this computer from technicians". Hidden computers (and their passwords) are visible and
  connectable only to administrators; they carry a **Hidden** badge in the admin's list.
- **Add a computer by hand:** a new **+ Add computer** button (admins) lets you register a
  machine that didn't enrol itself — a plain RustDesk, a server, or one set up manually — by its
  ID and password. The dialog explains where to find the ID and how to set a permanent password.
  Such entries show a **Manual** badge.

## 1.5.0 — 2026-11-07
- **Sign-in page** now shows customers how to get the app: download buttons (with icons) for
  **exQuickSupport** on Windows and Android, and links to the setup guide (Greek and English).
- Added a **consent statement** — by downloading and installing the app the customer agrees to
  be supported remotely by ExelixisNet — and a short **GDPR notice** about what is processed.

## 1.4.0 — 2026-11-07
- Each computer now shows a **Quick / Full** badge, its **local network address** and the
  **signed-in Windows user**, so you can tell machines apart at a glance. Search matches these too.
- **Downloads** page now has three links: exSupport (technicians), exQuickSupport for Windows and
  exQuickSupport for Android. Short links: `/get/exsupport`, `/get/quick`, `/get/android`.
- Connect links use the `exsupport://` scheme to match the renamed technician app.

## 1.3.0 — 2026-11-07
- Short links for customers that never change: `/get/windows`, `/get/android` (they lead to the
  links set on the Downloads page) and the setup guide `/guide/el`, `/guide/en`.
- Illustrated setup guide (PDF, Greek and English) for Windows and Android, with QR codes.

## 1.2.0 — 2026-11-07
- New **Downloads** page with the links to the Windows and Android app, ready to copy and send
  to customers. Administrators can change the links when a new version is released.

## 1.1.0 — 2026-11-07
- New **What's new** page with this change log, so everyone can see what changed and when.
- The panel version is shown on the sign-in page and at the bottom of the side menu.

## 1.0.0 — 2026-11-06
- Customer list with search, Online/Offline filter and one-click **Connect** (Enter connects to the first result).
- Customer details: name, phone, notes, and the access password on request.
- Technician accounts with Administrator and Technician roles, and two-factor sign-in.
- Activity log of sign-ins, connections, viewed passwords and changes.
- API for ExelixisHub and MikroTik VPN Monitoring, each with its own key.
- Exelixisnet design with light and dark mode, works on phones.
