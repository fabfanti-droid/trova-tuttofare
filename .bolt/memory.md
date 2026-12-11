# Project memory

## Product intent & audience

- Italian-language handyman directory (TrovaTuttofare) connecting qualified handymen with potential clients; responsive, modern web directory on Supabase.
- Two user types: public visitors searching/filtering professionals, and handymen managing their profiles behind password-protected auth.
- No public registration; admin-created accounts only.
- Platform is strictly a showcase/vetrina: no commissions, no liability for handymen's work.

## Brand personality & voice

- Professional, clean, trustworthy directory tone; all UI text in Italian (e.g. "Diventa un Tuttofare", "Area Tuttofare", "Contatta [nome]").

## Visual design & UX direction

- Header: logo/title left, two CTAs right ("Diventa un Tuttofare", "Area Tuttofare").
- Hero with search bar (service/keyword input + city dropdown populated dynamically, includes "Tutte le città").
- Professional cards grid: avatar with elegant fallback, name, city with location icon, colored service badges, description, "Contatta [nome]" button. Email never shown publicly.
- Contact: modal popup with client fields; green success confirmation; auto-close on success. Contact form fields: nome, email, messaggio — **no phone field** (removed per user request; phone is not collected anywhere in client contact flows).
- Privacy disclaimer under "Invia richiesta" in both the quick contact modal and profile detail page. Current copy states collected data as nome, email, descrizione lavoro; link to [informativa sulla privacy]; vetrina-only role, no fees, not liable for handymen's work; liability rests with the chosen tuttofare; problem reports go to **info@iltuttofarefabrizio.it**.
- Auth area: minimal login screen (email/password + "Password dimenticata?"); post-login shows only "Il Mio Profilo" — no other navigation except home/logout.
- Profile form: live photo preview, clean field layout, success save alert; red warning banner when `stato` ≠ "Attivo" with form disabled.
- Icons from lucide-react; `@/` path alias for imports.

## Decisions, constraints & rationale

- Supabase client (`@supabase/supabase-js`); DB table `profili_tuttofare` — id (uuid), email, nome, citta, servizi, descrizione, foto_url, stato.
- Public listing filters `stato = 'Attivo'` AND `nome` not empty.
- Contact webhook: POST JSON to `https://hook.eu1.make.com/1rm8txdh64dhfb6u3uxy55rw95xomse4` with nome_tuttofare, email_tuttofare, nome_cliente, email_cliente, messaggio. **telefono_cliente removed** from payload and forms (both quick modal and detail page) — phone no longer collected.
- Privacy disclaimer updated accordingly: only nome, email, descrizione lavoro declared as collected; privacy link currently plain text (no URL provided); site name rendered as "Trovatuttofare" per user text.
- Auth: `signInWithPassword`; password reset via `resetPasswordForEmail`; no public signup UI.
- Profile edit scope: only nome, citta, servizi, descrizione, foto_url; email/stato not user-editable; editability gated by `stato === 'Attivo'`.

## Open questions & assumptions

- Privacy policy link target still missing (inserted as text in disclaimer) — need URL.
- "Diventa un Tuttofare" is a placeholder link — destination TBD.
- Supabase RLS assumed: public SELECT on active profiles; authenticated UPDATE of own row.
- Webhook assumed always reachable; no retry/fallback.
- City dropdown sourced from distinct `citta` values of active profiles — assumes data consistency.
- New support email info@iltuttofarefabrizio.it suggests a possible domain rebrand (iltuttofarefabrizio.it vs trovatuttofare.it) — unconfirmed.