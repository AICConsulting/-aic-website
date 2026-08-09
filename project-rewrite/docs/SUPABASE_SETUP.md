# Supabase Setup Guide for Project Rewrite

## Step 1: Create Supabase Project

1. Go to [supabase.com](https://supabase.com)
2. Sign in or create an account
3. Click "New Project"
4. Fill in:
   - **Name**: `project-rewrite` (or your preferred name)
   - **Database Password**: Generate a strong password (save it!)
   - **Region**: Choose closest to your users (e.g., us-east-1)
5. Click "Create new project"
6. Wait for project initialization (~2 minutes)

## Step 2: Get Your Credentials

Once the project is created:

1. Go to **Settings** → **API** (in left sidebar)
2. Copy the following:
   - **Project URL** (under API settings)
   - **anon public** key (under API keys)

Example values (replace with yours):
```
Project URL: https://xxxxxxxxxxxxx.supabase.co
Anon Key: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

## Step 3: Configure Environment Variables

1. Navigate to the project-rewrite directory
2. Create `.env.local` file:
   ```bash
   cp .env.example .env.local
   ```
3. Edit `.env.local` and add your credentials:
   ```
   VITE_SUPABASE_URL=https://xxxxxxxxxxxxx.supabase.co
   VITE_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
   VITE_APP_ENVIRONMENT=development
   ```

⚠️ **IMPORTANT**: Never commit `.env.local` to Git (already in `.gitignore`)

## Step 4: Run Database Migration

1. In Supabase dashboard, go to **SQL Editor** (left sidebar)
2. Click **New Query**
3. Copy the entire contents of `supabase/migrations/001_initial_schema.sql`
4. Paste into the SQL editor
5. Click **Run** (or Ctrl+Enter)
6. Wait for success message

You should see:
```
✓ Success. 15 rows affected
```

### What the Migration Creates:
- ✅ 15 tables (profiles, return_profiles, identity_scans, etc.)
- ✅ Row Level Security enabled on all tables
- ✅ RLS policies for user data isolation
- ✅ Indexes for query performance
- ✅ Foreign key relationships with CASCADE delete

## Step 5: Verify Setup

### In Supabase Dashboard:
1. Go to **Table Editor**
2. You should see all 15 tables listed:
   - profiles
   - return_profiles
   - return_standards
   - identity_scans
   - scan_responses
   - category_scores
   - return_index_history
   - identity_gaps
   - rewrites
   - evidence
   - next_seven_actions
   - weekly_checkins
   - timeline_events
   - ai_analysis_logs
   - user_preferences

### Test in Terminal:
```bash
npm run dev
```

The dev server should start at `http://localhost:5173`

## Step 6: Test Authentication

1. Go to `http://localhost:5173`
2. You should see the **Login** page
3. Click "Don't have an account? Sign up"
4. Create a test account with email and password
5. You should be redirected to `/dashboard`

### What's Happening:
- Supabase Auth creates the user in `auth.users` table
- The `profiles` table will be populated via a future trigger (currently empty)
- Your JWT token is stored in browser localStorage

## Step 7: Verify RLS Security

Test that Row Level Security is working:

1. Create two test accounts (testuser1@example.com, testuser2@example.com)
2. Login as testuser1
3. Go to Supabase → **SQL Editor**
4. Run this query as testuser1:
   ```sql
   SELECT * FROM return_profiles;
   ```
   Expected: No results (they haven't created any yet)

5. As admin, insert a profile for testuser1:
   ```sql
   INSERT INTO return_profiles (user_id, overview)
   VALUES (
     (SELECT id FROM auth.users WHERE email = 'testuser1@example.com'),
     'Test overview'
   );
   ```

6. As testuser1, query again - should see their data
7. Logout testuser1, login as testuser2
8. Run same query - should get **zero results** (RLS prevents access to testuser1's data)

✅ **If testuser2 sees nothing**: Security is working correctly!

## Step 8: Enable Additional Security (Optional for MVP)

### Enable Email Confirmations (Recommended)
1. Go to **Authentication** → **Providers** → **Email**
2. Under "Email confirmations", toggle on
3. Users must confirm email before signing in

### Enable Secure Password Reset
1. Email settings are pre-configured
2. Users can click "Forgot Password" on login

### Monitor Auth Events
1. Go to **Authentication** → **Users**
2. See all registered users and their last login

## Troubleshooting

### Issue: "Invalid API key" on login

**Solution**: 
- Verify `VITE_SUPABASE_URL` is correct (should be `https://...supabase.co`)
- Verify `VITE_SUPABASE_ANON_KEY` is the full key (long string)
- Check `.env.local` has no extra quotes or spaces
- Restart dev server after changing `.env.local`

### Issue: Tables not appearing

**Solution**:
- Check SQL Editor for errors (red text)
- Verify the entire migration file was pasted
- Try running each section separately
- Check database hasn't hit storage limits

### Issue: Can create account but data not saving

**Solution**:
- Check browser console for errors (F12 → Console)
- Verify RLS policies aren't blocking writes
- Ensure user_id matches authenticated user
- Check Supabase logs (Settings → Logs)

### Issue: Can see other users' data

**Solution**:
- ⚠️ **CRITICAL**: Your RLS policies failed
- Go to **Authentication** → **Policies**
- Verify all policies use `auth.uid() = user_id`
- Re-run the migration or manually fix policies
- Test with fresh accounts

## Next Steps After Setup

1. **Frontend Setup**: 
   ```bash
   npm run dev
   ```

2. **Test the login flow** with test accounts

3. **Create a profile** after sign-up (currently manual - will automate)

4. **Build Meet Her onboarding** feature next

5. **Add AI integration** for analysis (requires API key setup)

## Useful Supabase Features

### Supabase CLI (Optional)
```bash
npm install -g supabase
supabase link --project-ref xxxxxxxxxxxxx
supabase db pull  # Pull schema locally
supabase db push  # Push local schema
```

### Monitor Database
- **SQL Editor**: Run custom queries
- **Logs**: View recent queries (Settings → Logs)
- **Statistics**: Database usage and performance
- **Backups**: Automatic daily backups (Settings → Backups)

### Edge Functions (Future)
- Deploy serverless functions alongside database
- Run AI API calls server-side
- Build custom business logic

## Security Checklist

- [ ] `.env.local` created with real credentials
- [ ] `.env.local` is in `.gitignore` (already configured)
- [ ] Database migration ran successfully (15 tables created)
- [ ] RLS policies are active on all tables
- [ ] Tested cross-account access prevention (testuser1 ≠ testuser2)
- [ ] Email confirmations enabled (optional)
- [ ] Used strong database password
- [ ] No credentials in version control

## Quick Reference: API Endpoints

All requests go through Supabase client:

```typescript
import { supabase } from './services/supabaseClient'

// Sign up
supabase.auth.signUp({ email, password })

// Sign in
supabase.auth.signInWithPassword({ email, password })

// Sign out
supabase.auth.signOut()

// Query data (RLS automatic)
supabase
  .from('return_standards')
  .select('*')
  .then(({ data, error }) => {...})

// Insert data
supabase
  .from('return_standards')
  .insert({ user_id, category, description })

// Update data
supabase
  .from('return_standards')
  .update({ description })
  .eq('id', id)

// Delete data
supabase
  .from('return_standards')
  .delete()
  .eq('id', id)
```

## Questions?

Check:
1. Supabase docs: https://supabase.com/docs
2. Project's ARCHITECTURE.md for data model
3. Type definitions in `src/types/index.ts`
