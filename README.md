# Little Sips – baby feed & weight tracker

A single-page app that logs bottles, nursing and weigh-ins, and suggests the next bottle amount. Data is stored in Supabase, so it stays in sync on every device you sign in on.

## Files

| File                                                         | What it is                                      |
| ------------------------------------------------------------ | ----------------------------------------------- |
| `index.html`                                                 | The whole app (HTML, CSS, JavaScript)           |
| `schema.sql`                                                 | Database tables and security rules for Supabase |
| `manifest.webmanifest`, `icon-*.png`, `apple-touch-icon.png` | Lets you add it to your home screen like an app |
| `netlify.toml`                                               | Netlify settings (no build step)                |

## Setup (about 15 minutes)

### 1. Create a Supabase project

1. Sign up at [supabase.com](https://supabase.com) and create a new project (the free plan is fine).
2. Wait for it to finish setting up.

### 2. Create the database

1. In your project, open **SQL Editor → New query**.
2. Paste the whole of `schema.sql` and click **Run**. You should see "Success".

This creates three tables (`profiles`, `feeds`, `weights`) with row-level security, so each account can only ever read or change its own rows.

For an existing installation, also run `migrations/001_profile_growth_fields.sql` in the Supabase SQL Editor. This adds the profile fields used by the WHO weight-for-age chart.

To enable the optional rolling bottle-intake card on an existing installation, also run `migrations/002_rolling_bottle_intake_goal.sql`. The card appears after a clinician-set goal and time window are entered in Baby details.

### 3. Connect the app to your project

1. In Supabase, open **Project Settings → API Keys** (or **Data API**) and copy:
    - the **Project URL** (looks like `https://abcd1234.supabase.co`)
    - the **publishable key** (starts with `sb_publishable_`). On older projects, use the **anon public** key instead.
2. Open `index.html`, find these two lines near the top of the script and paste your values:
    ```js
    const SUPABASE_URL = "https://YOUR-PROJECT.supabase.co";
    const SUPABASE_KEY = "YOUR-PUBLISHABLE-KEY";
    ```
    The publishable key is meant to be public; row-level security protects the data. **Never** paste the secret or `service_role` key here.

### 4. Deploy to Netlify

Either:

- **Drag and drop:** go to [app.netlify.com/drop](https://app.netlify.com/drop) and drop the whole folder, or
- **GitHub:** push the folder to a repository, then in Netlify choose **Add new site → Import an existing project**. There's no build command; the publish directory is the repo root.

Note your site's address, e.g. `https://little-sips.netlify.app`.

### 5. Tell Supabase your site's address

In Supabase, open **Authentication → URL Configuration**:

- **Site URL:** your Netlify address
- **Redirect URLs:** add your Netlify address too (e.g. `https://little-sips.netlify.app/**`)

This makes confirmation and password-reset emails link back to your app.

### 6. Create your account

Open your site, choose **Create account**, confirm the email Supabase sends, then sign in.

## Good to know

- **Email confirmation:** Supabase's built-in email sender only allows a few emails per hour. That's fine for a family, but if emails stop arriving, wait a while, or set up your own email provider under **Authentication → Emails → SMTP settings**. If only you and your partner will use it, you can also turn off **Confirm email** under **Authentication → Sign In / Providers → Email**.
- **Sharing with a partner:** sign in with the same account on both phones, and you'll see one shared history.
- **Home screen:** on iPhone, open the site in Safari → Share → **Add to Home Screen**. On Android, Chrome → menu → **Add to Home screen**.
- **Offline:** the last loaded data is cached on the device, so the app opens without a connection, but new entries need a connection to save.
- **Free plan pausing:** Supabase may pause free projects after a period of no activity. Regular use keeps it awake; if it's paused, restore it from the Supabase dashboard.
- **Refreshing:** the app re-syncs every 30 seconds and whenever you switch back to it, so entries from another device show up quickly.
- **Growth chart:** the Growth tab plots recorded weights against sex-specific WHO weight-for-age percentile curves. Baby details ask which reference to use and the gestational age at birth; for babies born before 37 weeks, the chart corrects age through 2 years. It is a visual aid, not a diagnosis or feeding plan—review growth with your pediatrician.
- **Rolling bottle intake:** optionally enter a clinician-provided bottle-volume goal and time window in Baby details. The Feeds tab then compares bottle volume logged in that rolling window with the goal. Nursing volume is not measured, and the comparison is for tracking only—not a recommendation to feed the difference.

## About the feed suggestion

The suggestion is a general estimate, not medical advice. It starts from typical bottle sizes for the baby's age, then (from one week old) uses roughly 150 mL per kg per day, capped at 900 mL, split over how often the baby has been feeding. It blends in the last few bottles and adds a little if the last bottle was finished with hunger cues. Always follow your baby's cues and your pediatrician's advice.

The growth-chart reference data in `data/who-weight-for-age.js` is based on the WHO Child Growth Standards weight-for-age LMS tables for 0–5 years: [girls](https://cdn.who.int/media/docs/default-source/child-growth/child-growth-standards/indicators/weight-for-age/wfa_girls_0-to-5-years_zscores.xlsx) and [boys](https://cdn.who.int/media/docs/default-source/child-growth/child-growth-standards/indicators/weight-for-age/wfa_boys_0-to-5-years_zscores.xlsx). Percentile curves are calculated from the published L, M and S parameters.
