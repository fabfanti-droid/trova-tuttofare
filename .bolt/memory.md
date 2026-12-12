# Project memory

## Product intent & audience

- Italian-language handyman directory (Trovatuttofare) connecting qualified handymen with potential clients; responsive web directory on Supabase.
- Two user types: public visitors searching/filtering professionals, and handymen managing profiles behind password-protected auth.
- No public registration; admin-created accounts only.
- Platform is strictly a showcase/vetrina: no commissions, no liability for handymen's work.
- Review system: handymen generate a one-time review link per contact request; one review per request; multiple separate requests may yield multiple reviews.
- Contact flow: client submits a request; handyman replies **only by phone call** to the client's mobile number — no email reply option (removed). Phone is now a required field in the contact form.
- Email automation: transactional emails (contact notifications, review links) sent directly from the system, without opening the professional's mail client.

## Brand personality & voice

- Professional, clean, trustworthy directory tone; all UI text in Italian.

## Visual design & UX direction

- Header: logo/title left, two CTAs ("Diventa un Tuttofare", "Area Tuttofare").
- Hero with search bar (keyword input + dynamic city dropdown, includes "Tutte le città").
- Professional cards grid: avatar with elegant fallback, name, city with location icon, colored service badges, description, "Contatta [nome]" button. Handyman email never shown publicly.
- Contact: modal with nome, email, **telefono (obbligatorio)**, messaggio. Green success confirmation; auto-close on success.
- Privacy disclaimer under "Invia richiesta" (modal and profile page): only nome/email/telefono/descrizione collected; link to [informativa sulla privacy]; vetrina-only role; problem reports to **info@iltuttofarefabrizio.it**.
- Auth area: minimal login (email/password + "Password dimenticata?"); post-login shows only "Il Mio Profilo".
- Profile form: live photo preview, success save alert; red warning banner when `stato` ≠ "Attivo" with form disabled.
- Requests list in Area Tuttofare: "Chiama il cliente" button (tel: link, opens phone/dialer) instead of email reply; "Telefono non disponibile" for legacy requests without number; client email shown as read-only info (not clickable); "Segna risposto"/"Risposto" toggle preserved.
- Icons from lucide-react; `@/` path alias (per `.bolt/prompt`).

## Decisions, constraints & rationale

- Supabase client (`@supabase/supabase-js`); DB table `profili_tuttofare` — id (uuid), email, nome, citta, servizi, descrizione, foto_url, stato.
- Public listing filters `stato = 'Attivo'` AND `nome` not empty.
- Contact webhook: POST JSON to Make.com endpoint (EU1): nome_tuttofare, email_tuttofare, nome_cliente, email_cliente, **telefono_cliente**, messaggio. Phone mandatory in form → new requests always carry a number; legacy rows may lack it.
- Handyman reply channel decision: **phone-only** — email reply button (Gmail flow) fully removed; clients' email kept as informational only. Rationale: direct, faster contact via the mobile number the client provides.
- Auth: `signInWithPassword`; reset via `resetPasswordForEmail`; no public signup.
- Profile edit scope: nome, citta, servizi, descrizione, foto_url only; email/stato not user-editable; gated by `stato === 'Attivo'`.
- Email sending (system-generated only, e.g. review links, contact notifications): provider **Resend** (free tier ~3,000 emails/month with daily limit). Secrets must never live in the browser — sending via secure server-side function (e.g. Supabase Edge Function); no Resend API key client-side. Requires verified sender address (proposed `info@iltuttofarefabrizio.it`) and authorized sending domain.
- Sender identity: emails sent from the verified system address, not from the handyman's personal email (spoofing blocked by providers; per-handyman verification infeasible on free plan). Handyman email set as "Reply-To" where relevant.

## Open questions & assumptions

- Privacy policy link target still missing — need URL (disclaimer text now includes phone as collected field).
- "Diventa un Tuttofare" is a placeholder link — destination TBD.
- Supabase RLS assumed: public SELECT on active profiles; authenticated UPDATE of own row.
- Make.com webhook assumed always reachable; no retry/fallback. No retry/fallback defined for Resend failures.
- City dropdown sourced from distinct `citta` of active profiles — assumes data consistency.
- Whether clients should be limited to one review per handyman — unconfirmed (currently multiple allowed).
- Possible domain rebrand (iltuttofarefabrizio.it vs trovatuttofare.it) — unconfirmed; affects sender address choice.
- Pending from user: Resend API key, sender address confirmation, domain verification — needed before email flow can go live.
- Deployment: site published on Cloudflare Pages; user must republish to see changes online.