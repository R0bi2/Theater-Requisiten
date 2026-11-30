# Requisiten · Hochschultheater

Responsive React/TypeScript-App mit maritimer Gestaltung, goldenen Plus-/Minus-Schaltern, Fotos, Priorität vor Status, mehreren Zuständigen und Links. Alle Felder sind editierbar, Requisiten können hinzugefügt und gelöscht werden. Der Demo-Modus enthält nur fünf illustrative Namen, keine vollständige Theaterliste.

## Lokal ausprobieren (PowerShell)

```powershell
npm install
npm run dev
```
Die App erwartet eine Supabase-Konfiguration in `.env.local` neben `package.json`. Ohne gültige Konfiguration erscheint eine Fehlermeldung. Für eine ausdrückliche Offline-Demo nur `VITE_DEMO_MODE=true` setzen und Supabase-Variablen weglassen.

## Supabase
1. Neues Projekt anlegen. Im SQL Editor `supabase/schema.sql` einmal vollständig ausführen.
2. In Authentication die öffentliche Registrierung deaktivieren. In Authentication > Users für jedes Mitglied einen Benutzer mit E-Mail und individuellem Passwort anlegen (Passwörter sicher übermitteln). Keine gemeinsamen Konten verwenden.
3. Für jeden Benutzer dessen UUID aus Authentication > Users übernehmen und im SQL Editor ausführen:
   ```sql
   insert into public.members(id,name) values ('UUID-DES-BENUTZERS','Anzeigename');
   ```
   Nur explizit eingetragene Mitglieder erhalten Zugriff auf Requisiten und Fotos. Zum Entziehen des Zugriffs den Mitgliedseintrag löschen und ggf. das Auth-Konto deaktivieren. Bereits ausgegebene Foto-URLs können bis zu einer Stunde gültig bleiben.
4. `.env.example` nach `.env.local` kopieren und Projekt-URL sowie öffentlichen anon/publishable API-Key eintragen. Niemals service_role oder secret key verwenden. `npm run dev` neu starten.
5. Mit zwei Konten in separaten Browsern testen: Erstellen, Bearbeiten, Foto hinzufügen/entfernen, Link, Mehrfachzuweisung, Selbstzuweisung, Löschen, Realtime, Zugriff mit Nichtmitglied und ohne Anmeldung. Gleichzeitige Änderungen sollen einen Konflikt melden. SQL und RLS vor dem produktiven Einsatz prüfen.

## GitHub Pages
1. Neues öffentliches Repository anlegen; Projektdateien (nicht `.env`, `node_modules` oder `dist`) committen und auf `main` pushen.
2. Repository Settings > Secrets and variables > Actions > Variables: `VITE_SUPABASE_URL` und `VITE_SUPABASE_PUBLISHABLE_KEY` (alternativ `VITE_SUPABASE_ANON_KEY`) setzen (nur öffentliche Client-Konfiguration).
3. Settings > Pages > Source: GitHub Actions. Workflow „Deploy GitHub Pages“ manuell starten oder erneut auf main pushen.
4. Pages-Adresse öffnen und mit Mitgliedskonto anmelden. Die Oberfläche ist öffentlich, die Daten sollen durch RLS und private Storage-Buckets geschützt bleiben.

## Hinweise
- Die komplette Originaltabelle wurde nicht bereitgestellt; echte Daten müssen ergänzt/importiert werden.
- Datenmodell: members, props, assignments (n:m), Links als JSONB je Requisite; Fotos privat im Storage. Speicherung der Felder und Zuweisungen per atomarer SQL-Funktion, mit Versionsprüfung.
- Kein eigener Server erforderlich. Mitgliedskonten werden zunächst administrativ gepflegt; Passwort-Reset-UI und Importfunktion sind nicht Teil dieses Grundprojekts.
- Kostenloser Betrieb hängt von den aktuellen Tarifgrenzen ab. Fotos werden clientseitig verkleinert.

## Supabase-Konfiguration prüfen

Vite liest `VITE_SUPABASE_URL` und `VITE_SUPABASE_PUBLISHABLE_KEY`; `NEXT_PUBLIC_` ist ein Next.js-Präfix und funktioniert hier nicht. Der bisherige öffentliche anon-JWT wird weiterhin über `VITE_SUPABASE_ANON_KEY` unterstützt. Keine Secret- oder service_role-Keys einsetzen. `.env.local` bleibt durch `.gitignore` ausgeschlossen. Nach Änderungen den Entwicklungsserver neu starten; veröffentlichte Apps neu bauen und bereitstellen.

Beim Start prüft die App den Auth-Endpunkt und zeigt Verbindungs- oder Key-Fehler an. Nach der Anmeldung ist weiterhin ein passender Eintrag in `public.members` erforderlich; RLS bleibt unverändert.

`npm test` prüft Konfiguration, Fehlerfälle und Anmeldung/Speichern mit simulierten API-Antworten (Node >=22.18). `npm run build` prüft TypeScript und erstellt den Produktionsbuild; ungültige Supabase-Konfiguration bricht den Build ab. Ein echter Login-/Speichertest erfordert einen erreichbaren Supabase-Server und ein Mitgliedskonto.
