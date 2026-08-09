# Project Rewrite - Setup Checklist

## Pre-Setup Requirements
- [ ] Node.js 18+ installed
- [ ] npm or yarn available
- [ ] Supabase account created at https://supabase.com

## 1. Supabase Project Setup
- [ ] Create new Supabase project (https://app.supabase.com)
- [ ] Save database password securely
- [ ] Project initialization complete (~2 minutes)
- [ ] Navigate to Settings → API

## 2. Get Credentials
From Supabase Settings → API page, copy:
- [ ] Project URL (https://xxxxxxxxxxxxx.supabase.co)
- [ ] Anon public key (long string starting with eyJh...)

## 3. Configure Environment
- [ ] Create `.env.local` file in project-rewrite/
  ```bash
  cp .env.example .env.local
  ```
- [ ] Paste Supabase URL in VITE_SUPABASE_URL
- [ ] Paste Anon key in VITE_SUPABASE_ANON_KEY
- [ ] Verify no extra quotes or spaces
- [ ] **DO NOT** commit `.env.local`

## 4. Run Database Migration
In Supabase Dashboard → SQL Editor:
- [ ] Click "New Query"
- [ ] Copy entire `supabase/migrations/001_initial_schema.sql`
- [ ] Paste into SQL editor
- [ ] Click Run (or Ctrl+Enter)
- [ ] Confirm "Success. 15 rows affected" message

## 5. Verify Tables Created
In Supabase Dashboard → Table Editor, verify you see:
- [ ] profiles
- [ ] return_profiles
- [ ] return_standards
- [ ] identity_scans
- [ ] scan_responses
- [ ] category_scores
- [ ] return_index_history
- [ ] identity_gaps
- [ ] rewrites
- [ ] evidence
- [ ] next_seven_actions
- [ ] weekly_checkins
- [ ] timeline_events
- [ ] ai_analysis_logs
- [ ] user_preferences

## 6. Test Connection
```bash
npm run dev
```
- [ ] Dev server starts at http://localhost:5173
- [ ] Login page loads without errors
- [ ] Browser console has no red errors

## 7. Test Authentication
- [ ] Click "Don't have an account? Sign up"
- [ ] Create account with test email (e.g., test1@example.com)
- [ ] Verify email input and password
- [ ] Click "Create Account"
- [ ] Redirected to /dashboard (if no profile, shows placeholder)
- [ ] Logout button visible
- [ ] Login with same credentials works
- [ ] Cannot login with wrong password (error message shown)

## 8. Test Row Level Security (Important!)
Create two test accounts first:
- [ ] Account 1: `testuser1@example.com` / password
- [ ] Account 2: `testuser2@example.com` / password

Then test isolation:
- [ ] Login as testuser1
- [ ] Go to Supabase SQL Editor
- [ ] Run: `SELECT * FROM return_profiles;` → Returns empty
- [ ] Logout, login as testuser2
- [ ] Run same query → Returns empty (not testuser1's data)
- [ ] Each user only sees their own data ✅

## 9. Optional: Enable Email Confirmations
In Supabase → Authentication → Providers → Email:
- [ ] Toggle "Email confirmations" ON
- [ ] Users must verify email before signing in

## 10. Verify `.gitignore` Setup
- [ ] `.env.local` is NOT in Git history
- [ ] Run `git status` - no `.env.local` should appear
- [ ] `.gitignore` includes `*.local`

## Complete! Ready for Development

Next steps:
1. Build the **Meet Her** onboarding feature
2. Build the **Identity Scan** flow
3. Integrate AI for analysis (server-side)
4. Create dashboard visualizations

See README.md for development commands.

---

## Credentials Reference (Keep Secure!)

```
Project URL: ____________________________________
Anon Key: ____________________________________
Database Password: ____________________________________
```

⚠️ **Never share these with anyone**
⚠️ **Never commit to Git**
⚠️ **Rotate if exposed**

## Troubleshooting

### Dev server won't start
```bash
rm -rf node_modules package-lock.json
npm install
npm run dev
```

### Supabase connection error
- Check VITE_SUPABASE_URL format
- Check VITE_SUPABASE_ANON_KEY is complete
- Restart dev server after editing .env.local

### Can't create account
- Check browser console (F12) for errors
- Check Supabase Logs (Settings → Logs)
- Verify API key hasn't been revoked

### User data visible to other users (SECURITY ISSUE!)
- Stop dev server immediately
- Check Supabase RLS policies
- Verify migration ran completely
- Re-run migration or fix policies manually

## Help

- Setup guide: `docs/SUPABASE_SETUP.md`
- Architecture: `docs/ARCHITECTURE.md`
- Product spec: `docs/PROJECT_REWRITE_SPEC.md` (copy from spec doc)
- Supabase docs: https://supabase.com/docs
