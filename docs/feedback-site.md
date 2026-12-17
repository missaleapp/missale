# The feedback site: a prompt to build it

**Built instead as `missale-feedback`** (a repository of its own: FastAPI and SQLite on the family's
Raspberry Pi 5, behind the Cloudflare Tunnel, at `https://missale-feedback.olenscki.com`; its README
says how to set it up). Live since 2026-12-17, and the app's `feedbackUrl`. It follows this specification but for the hosting, and keeps the report's
format, the kinds and areas, and the digest's JSON. The prompt below is kept as the specification.

The app's Settings › "Report a problem or suggest an improvement" copies the app's details to the
clipboard and opens a form (`feedbackUrl` in `app/lib/features/feedback/feedback.dart`; where no
browser opens it, an e-reader's, the app gives the e-mail address instead). This file was the prompt
for whoever built that site: everything below the line, given to an LLM (Claude Code works well).

---

## Prompt

Build a small website that collects bug reports and suggestions for **Missale Romanum**, a free,
open-source, offline Android app: a missal of the Traditional Latin Mass (Missale Romanum 1962),
Latin beside English, Portuguese, Spanish, French or German. Its users are often older, non-technical
people, and many read on **e-ink readers** (Boox, PocketBook, Kobo running Android) with slow, old
browsers. The site has two jobs:

1. **A form** where a person reports a problem or suggests an improvement. The app opens it with
   the app's technical details already attached.
2. **A weekly digest**: once a week, e-mail everything new to `missale.app@gmail.com`, sorted by
   type, in a form a person can read and a program can parse (the maintainer will later have an AI
   agent work through the reports automatically).

Plus protection against spam and abuse (a CAPTCHA and more).

### Recommended stack (free tier, no server to maintain)

Unless you have a good reason to choose otherwise, use **Cloudflare**:

- **Cloudflare Workers** (TypeScript) serving the page and the API, with static assets.
- **Cloudflare D1** (SQLite) for the submissions.
- **Cloudflare Turnstile** as the CAPTCHA (free, privacy-friendly, usually invisible: no puzzles
  for the elderly to solve). Verify every token on the server (`siteverify`), never trust the
  client.
- **Cron Triggers** for the weekly digest.
- **Resend** (or another transactional e-mail API with a free tier) to send the digest, with a JSON
  attachment. Keep the e-mail sending behind one small module so the provider can be swapped.
- `wrangler` for local development and deploys; secrets with `wrangler secret put`.

Deliver: a Git repository with the code, a `README.md` (setup from zero: create the D1 database,
Turnstile site, e-mail API key, secrets, deploy; how to run it locally; how to trigger the digest by
hand), the SQL migrations, and tests (Vitest with Cloudflare's Workers pool, or similar) for the
parsing, validation, rate limiting and the digest.

### How the app opens the form

The app opens:

```
https://<your-site>/<path>?lang=pt#r=<data>
```

- `lang`: the app's language, one of `en`, `pt`, `es`, `fr`, `de`. The page is shown in it (fall back
  to the browser's language, then English).
- `#r=<data>`: the **app report**, JSON encoded as UTF-8 then **base64url without padding**. It is in
  the fragment, after `#`, so the browser never sends it to any server: the page's own script reads
  it (`location.hash`), decodes it (add the `=` padding back, base64url → bytes → UTF-8 → JSON) and
  attaches it to the form.
- The app **also copies the same report to the clipboard**, as text:

  ```
  Missale Romanum — report details
  { ...the same JSON, indented... }
  ```

  So the form must also have a field "App details" where the person can paste it (for a browser that
  dropped the fragment, or someone who opened the site by hand). Parse the pasted text by taking
  everything from the first `{` to the last `}`. If it is not valid JSON, keep the raw text anyway
  (truncated to 10 KB) and mark it as unparsed; never reject a report for that.
- Someone can also arrive with no report at all (from a link on a web page): the form still works.

### The app report (format 1)

Show it to the person before sending, read-only and collapsed under "Technical details that will be
sent" (with a short note: no personal data, only the app's settings and device model). An example:

```json
{
  "format": 1,
  "app": { "version": "0.1.0", "build": 1 },
  "created": "2026-12-11T12:03:51.204Z",
  "today": "2026-12-11",
  "device": { "platform": "android", "manufacturer": "Onyx", "model": "Note Air3", "android": "12", "sdk": 32 },
  "screen": { "width": 702, "height": 936, "pixelRatio": 2.0, "pxPerCm": 89.5, "uiScale": 1.3 },
  "settings": {
    "appLanguage": "pt", "showTranslation": true, "rubricsOnly": false, "layout": "auto",
    "theme": "eink", "font": "EB Garamond", "textScale": 1.2, "uiScale": 0, "justifyText": false,
    "pageMode": true, "massForm": "dialogue", "chantMode": "links", "hideChantText": false,
    "showRubrics": true, "showActions": true, "hideSilent": false, "showExplanations": false,
    "boldResponses": false, "compactText": false, "propersOnly": false
  },
  "reading": {
    "screen": "dayMass",
    "date": "2026-12-08",
    "mass": { "file": "Sancti/12-08", "title": "In Conceptione Immaculata Beatæ Mariæ Virginis",
              "rank": "Duplex I classis", "color": "white" },
    "form": "dialogue",
    "position": "Graduale|Benedícta es tu",
    "page": 14
  }
}
```

Every field may be missing except `format`; unknown fields must be kept, not dropped (later versions
of the app will add some). `reading` is there only when the report was sent from a Mass being read.
Store the report whole, and also copy a few fields into their own columns for sorting:
`app.version`, `device.model`, `settings.appLanguage`, `reading.date`, `reading.mass.file`.

### The form

One page, mobile first, in the five languages (`en`, `pt`, `es`, `fr`, `de`; write good, natural
translations, formal address: "você" in Brazilian Portuguese, "usted", "vous", "Sie").

Fields:

1. **What is it about?** (required, radio buttons, not a dropdown: easier on e-ink) — the **kind**:
   - `bug` — Something is wrong (a mistake or a problem in the app)
   - `suggestion` — An idea or an improvement
   - `question` — A question
2. **Where?** (required, radio buttons) — the **area**:
   - `text` — A text of the Mass: a prayer, a reading, a translation, a typo
   - `calendar` — The day's Mass: wrong feast, date, commemoration or colour
   - `chant` — The chant scores
   - `guide` — The people's guide: postures, explanations
   - `display` — Reading and display: layout, size, page mode, e-ink, themes
   - `app` — The app in general: it closed, it is slow, the widget, the settings
   - `other` — Something else
3. **Describe it** (required, textarea, 10–5000 characters). For `bug`, a hint below: "What did you
   expect, and what did you see instead? If it is about a text, which words?"
4. **Which Mass or date?** (optional, free text, 200 characters): prefilled from `reading.date` and
   `reading.mass.title` when the report has them, editable.
5. **Your e-mail** (optional), with: "Only if you want an answer. It is used for nothing else." And a
   checkbox, shown only when an e-mail is given: "You may write to me about this report."
6. **App details** (the pasted or attached report, see above).
7. The Turnstile widget, and a hidden **honeypot** field (a plausible name such as `website`,
   hidden with CSS, not `type=hidden`): a submission that fills it is dropped silently (answer as if
   accepted).

After sending, show a thank-you page with the report's reference (`MR-` and a number, e.g.
`MR-0042`), and a link to send another. Keep what was typed if sending fails (network, CAPTCHA),
with a clear message in the person's language.

Design: quiet and legible, like a printed missal. Background `#F8F3E8`, text `#2A211A`, headings
and the button in the rubric red `#A3201C`, borders `#9A7B3A`; a serif font for headings (EB
Garamond from Google Fonts, or a system serif), system fonts elsewhere; large tap targets (at least
48 px), text at least 18 px. **E-ink**: no animations or transitions, no grey-on-grey, no
information by colour alone, works with `prefers-reduced-motion`; also a dark scheme by
`prefers-color-scheme`. Little JavaScript and no framework needed on the page (plain HTML, CSS and a
small script; the form should still submit without the script, apart from the CAPTCHA). No
cookies, no analytics, no third-party scripts but Turnstile's (and the font). A short privacy note
at the foot: what is stored (the message, the optional e-mail, the technical details), why (to fix
the app), for how long (one year, then deleted: implement that in the cron job), and the contact
address `missale.app@gmail.com`.

### The API

`POST /api/report` (JSON or form-encoded), answering JSON `{ "ok": true, "ref": "MR-0042" }` or
`{ "ok": false, "error": "<code>" }` with a message key the page translates.

Server-side checks, in order:

1. Body size at most 32 KB; content type JSON or form.
2. Honeypot empty (else answer `ok` and store nothing).
3. Turnstile token valid (`siteverify`, with the remote IP). The secret is a Worker secret.
4. **Rate limit**: at most 5 submissions per IP per hour and 20 per day. Do not store IP addresses:
   store a keyed hash (HMAC-SHA-256 of the IP with a secret, rotated by date) only for counting, and
   delete counters older than two days. Also a global cap (e.g. 300 a day) so a flood cannot fill
   the database or the mailbox.
5. Validation: `kind` and `area` among the listed values, description 10–5000 characters, the Mass
   or date ≤ 200, e-mail syntactically valid if present, report ≤ 10 KB.
6. Light spam filtering: more than 3 links in the description → reject with a polite message; the
   same description already received in the last 24 hours → store once (answer with the first
   one's reference).

Store with: `id` (integer), `ref`, `created_at` (UTC), `kind`, `area`, `lang` (the page's), `description`,
`mass_or_date`, `contact_email` (null if none or if the box was not ticked), `report_json` (raw),
`report_parsed` (boolean), the copied columns listed above, `user_agent` (truncated to 300),
`digest_id` (null until sent), and `status` (`new`, later used by the maintainer: `triaged`,
`fixed`, `wontfix`, `duplicate`).

Escape everything that is shown again (the thank-you page, the e-mail's HTML): reports are untrusted
input. The e-mail and the export must never contain anything that runs as code.

### The weekly digest

A Cron Trigger every **Monday at 06:00 UTC** sends one e-mail to `missale.app@gmail.com` (the
address a Worker variable, so it can change) with every submission not yet in a digest. If there
are none, send nothing. Mark the submissions as sent only after the e-mail API accepts the message,
so a failure is retried the next time (make the job safe to run twice). Also an endpoint to run it by
hand, protected by a secret token: `POST /admin/digest` with `Authorization: Bearer <ADMIN_TOKEN>`.

The e-mail:

- **Subject**: `Missale feedback — 2026-12-07 to 2026-12-13 — 9 new (5 bugs, 3 suggestions, 1 question)`
- **Body** (plain text and simple HTML), grouped by **kind**, then by **area**, newest first in each
  group; for each: the reference, the date, the language, the Mass or date given, the app version,
  device model and app language, the full description, the contact e-mail if any, and the app
  report as indented JSON (in the HTML, inside a collapsed `<details>` or at least a `<pre>`).
  At the top, a summary table: count per kind × area.
- **Attachment** `missale-feedback-2026-12-13.json`, for machines:

  ```json
  {
    "format": 1,
    "digest": { "id": 12, "from": "2026-12-07T06:00:00Z", "to": "2026-12-14T06:00:00Z", "count": 9 },
    "items": [
      {
        "ref": "MR-0042",
        "created": "2026-12-11T12:05:10Z",
        "kind": "bug",
        "area": "text",
        "lang": "pt",
        "description": "...",
        "massOrDate": "8 de dezembro",
        "contactEmail": null,
        "report": { "format": 1, "...": "the app report, as received, or null" },
        "reportRaw": "only when it could not be parsed"
      }
    ]
  }
  ```

  Sorted by kind (`bug`, `question`, `suggestion`), then area, then date. Keep this shape stable:
  an automation will read it.

Also `GET /admin/export?since=<ISO date>&status=<status>` (same Bearer token) returning the same JSON
shape for any range, so an agent can pull reports directly instead of reading e-mail, and
`POST /admin/status` with `{ "ref": "MR-0042", "status": "fixed" }` to record what became of one.
These admin routes must answer 404 without the token (not 401), and compare the token in constant
time.

### Secrets and settings

`TURNSTILE_SITE_KEY` (public), `TURNSTILE_SECRET`, `EMAIL_API_KEY`, `DIGEST_TO`
(`missale.app@gmail.com`), `DIGEST_FROM` (an address of the site's domain, verified with the e-mail
provider), `ADMIN_TOKEN` (long, random), `IP_HASH_SECRET`. Document each in the README. Nothing secret
in the repository.

### Done when

- The form works in the five languages, on a phone and in an old Android WebView, with and without
  the `#r=` data, with a pasted report, and with nothing.
- A submission without a valid Turnstile token, with the honeypot filled, or over the rate limit is
  refused (tests show it).
- Running the digest by hand sends the e-mail with the summary, the grouped reports and the JSON
  attachment, and running it again sends nothing new.
- The README says how to deploy it from zero, and the final address of the form is given to the app's
  maintainer to put in the app (`feedbackUrl`).
