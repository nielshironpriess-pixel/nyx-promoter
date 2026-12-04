# Niels Bordbog

Din egen app som promoter: bordkort fra Nyx, bookinger pr. aften, gæsteliste, statistik over forventet og solgt, fødselsdage, opfølgning og noter.
Kan lægges på hjemmeskærmen som en app og opdateres live mellem telefon og computer.

- **Frontend:** almindelig HTML/CSS/JavaScript (ingen build), hostes gratis på Vercel.
- **Backend:** samme Supabase-projekt som Goon. Du logger ind med din Goon-konto, og kun du kan se dine tal.

Står `js/config.js` tom, kører appen i **demo-tilstand** med eksempeldata i browseren.

## Kør lokalt

```bash
npm run dev
# åbn http://localhost:3000
```

## Sæt den op (ca. 5 min.)

### 1. Supabase
1. Åbn Goon-projektet på [supabase.com](https://supabase.com).
2. Gå til **SQL Editor → New query**, indsæt hele [`supabase/nyx.sql`](supabase/nyx.sql) og tryk **Run**.

### 2. Vercel
1. På [vercel.com](https://vercel.com): **Add New → Project**, vælg repoet `nyx-promoter`, lad *Framework Preset* stå på **Other**, og tryk **Deploy**.
2. Åbn adressen (fx `nyx-promoter.vercel.app`) på telefonen og log ind med din Goon-email og adgangskode.

### 3. Hjemmeskærm
- **iPhone:** åbn siden i Safari → Del → **Føj til hjemmeskærm**.
- **Android:** menuen ⋮ → **Installer app**.

## Data
Alt ligger i én tabel, `nyx_docs` (bookinger, aftener, noter og indstillinger som JSON), låst så kun du kan se dine egne rækker.

## Scan fra Nyx

Knappen "Scan screenshots fra Nyx" sender op til 5 screenshots til `api/scan.js`, som lader Claude læse dato, bord, kunde, gæster og beløb. Du godkender rækkerne, før de gemmes.
Det kræver en Anthropic API-nøgle: opret den på console.anthropic.com, og læg den i Vercel → Settings → Environment Variables som `ANTHROPIC_API_KEY`. Redeploy bagefter.

## Hold og fælles pulje

Kør `supabase/hold.sql` i Supabase (efter `nyx.sql`). Under Statistik → Hold kan du oprette et hold og give din ven koden.
Hver ser kun sine egne borde, undtagen borde der er sat til "Del med holdet" (Hive-borde deles som standard). Statistik viser holdets fælles pulje, og Events viser "Nyt fra holdet", når nogen deler et bord eller skriver tal ind.

## Find kunder (kun Niels)

Under Mere → **Find kunder**: en liste over hoteller, polterabend-firmaer, bookingsider og expat-netværk med kontaktinfo, færdige beskeder på dansk og engelsk, status og påmindelse om at følge op. Kun Niels' konto kan se siden, ikke underpromotere.

Kør `supabase/kunder.sql` i Supabase for at slå **booking-siden** til: under Find kunder → Henvendelser laver du din adresse, fx `/b/niels`. Kunder vælger klub, dato og antal, og henvendelsen lander i appen. Hver partner får sit eget link (`/b/niels?ref=kong-arthur`), så du kan se, hvem der sender kunder. På hvert bord kan du skrive "Hvor kom kunden fra".
