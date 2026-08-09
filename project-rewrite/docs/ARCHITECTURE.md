# Project Rewrite Architecture

## Overview

Project Rewrite is a personal identity intelligence platform built with React, TypeScript, Tailwind CSS, and Supabase. The architecture prioritizes security, scalability, and mobile-first user experience.

## Tech Stack Decision

### Frontend: React + TypeScript + Vite
- **Why React**: Component reusability, ecosystem maturity, state management
- **Why TypeScript**: Type safety, better developer experience, catches errors at compile time
- **Why Vite**: Fast development server, optimized build process, modern tooling
- **Why Tailwind CSS**: Utility-first CSS, mobile-first, consistent design system

### Backend: Supabase
- **Why Supabase**: 
  - PostgreSQL for reliability and complex queries
  - Built-in authentication (Auth)
  - Row Level Security for data protection
  - Edge Functions for server-side logic
  - Real-time capabilities (future)
  - Generous free tier for MVP

### Deployment: Lovable Cloud
- Seamless integration with Supabase
- Built-in CI/CD
- Zero-config deployment

## Architecture Layers

### 1. Authentication Layer
**File**: `src/context/AuthContext.tsx`

Handles user authentication using Supabase Auth:
- Sign up / Sign in / Sign out
- Session management
- Protected route wrapping
- Loading states

```
User Login → Supabase Auth → JWT Token → Protected Routes
```

### 2. Data Layer
**Files**: `src/services/supabaseClient.ts`, `src/types/index.ts`

Manages all Supabase interactions:
- Client initialization with environment variables
- TypeScript types for all entities
- Server-side API call management (Edge Functions - future)

**Security Model:**
- All user data owned by authenticated user
- Row Level Security policies prevent cross-account access
- AI API keys stored server-side only

### 3. Component Layer
**Directory**: `src/pages/`

Page-level components for each major feature:
- `Login.tsx` - Authentication UI
- `Dashboard.tsx` - Main application hub
- `MeetHer.tsx` - Return identity definition
- `IdentityScan.tsx` - Main assessment tool

Future components in `src/components/`:
- Reusable UI components
- Form components
- Result visualizations

### 4. Styling Layer
**Files**: `tailwind.config.js`, `src/index.css`

Tailwind CSS configuration with Project Rewrite brand:
- Color system defined in tailwind.config.js
- Global styles in index.css
- Mobile-first responsive design

## Data Model

### Core Entities

```
User (auth.users)
├── profile (profiles)
├── return_profile (return_profiles)
├── return_standards (return_standards) [Multiple]
├── identity_scans (identity_scans) [Multiple]
│   ├── scan_responses (scan_responses)
│   ├── category_scores (category_scores)
│   └── return_index_history
├── identity_gaps (identity_gaps)
├── rewrites (rewrites)
├── evidence (evidence)
├── next_seven_actions (next_seven_actions)
├── weekly_checkins (weekly_checkins)
├── timeline_events (timeline_events)
└── user_preferences (user_preferences)
```

### Key Relationships

- **One-to-One**: User → Profile, Profile → Return Profile, User → Preferences
- **One-to-Many**: User → Return Standards, User → Evidence, User → Scans
- **Many-to-One**: Return Standards ← User, Evidence ← User
- **Foreign Keys**: All tables reference auth.users(id) with ON DELETE CASCADE

## Security Architecture

### Authentication
- ✅ Supabase Auth handles JWT token management
- ✅ Protected routes require authenticated user
- ✅ Session persists across browser refreshes

### Data Access Control (RLS)
- ✅ Every table has Row Level Security enabled
- ✅ Policies enforce `auth.uid() = user_id` for all CRUD operations
- ✅ Users can ONLY access their own data
- ✅ No exceptions or backdoors

### API Security
- ✅ Supabase client uses public anon key (limited permissions)
- ✅ AI API calls will run server-side via Edge Functions
- ✅ Private API keys stored in Supabase secrets (environment)
- ✅ No credentials exposed in frontend code

### Environment Variables
```
VITE_SUPABASE_URL         # Public - used by frontend
VITE_SUPABASE_ANON_KEY    # Public - limited permissions
VITE_APP_ENVIRONMENT      # Public - deployment indicator

# Server-only (not in frontend)
SUPABASE_SERVICE_ROLE_KEY # Private - full database access
ANTHROPIC_API_KEY         # Private - AI service access
```

## State Management

### Current Approach: Context + Props
**Rationale**: MVP simplicity, small state tree

```
<AuthProvider>
  <App>
    <Routes>
      <ProtectedRoute>
        <Dashboard /> (uses useAuth context)
      </ProtectedRoute>
    </Routes>
  </App>
</AuthProvider>
```

### Future Options
- Redux Toolkit (if state complexity grows)
- Zustand (lightweight alternative)
- React Query (for server state)

## Component Organization

```
src/
├── pages/
│   ├── Login.tsx           # Auth page
│   ├── Dashboard.tsx       # Main hub
│   ├── MeetHer.tsx         # Onboarding
│   └── IdentityScan.tsx    # Scan UI
├── components/             # Reusable components (empty, to be built)
├── context/
│   └── AuthContext.tsx     # Authentication state
├── services/
│   └── supabaseClient.ts   # Supabase initialization
├── types/
│   └── index.ts            # TypeScript definitions
├── utils/                  # Helper functions (future)
├── hooks/                  # Custom hooks (future)
└── styles/
    └── (Tailwind CSS only)
```

## Database Schema Highlights

### Important Design Decisions

1. **UUID Primary Keys**: Distributed across potential shards/regions
2. **Timestamps**: `created_at`, `updated_at` for audit trail
3. **Indexes**: On common query patterns (user_id, scan_id, etc.)
4. **Soft Deletes**: Not used in MVP (hard delete with CASCADE)
5. **Enum Checks**: Using CHECK constraints for categories and types

### Sample Security Policy

```sql
CREATE POLICY "Users can view own return standards"
  ON return_standards FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own return standards"
  ON return_standards FOR INSERT
  WITH CHECK (auth.uid() = user_id);
```

## Data Flow

### User Registration & First Login

```
1. User fills Login form (email, password)
2. Supabase Auth processes signup/signin
3. JWT token issued and stored in browser localStorage
4. useAuth hook detects session
5. User redirected to /dashboard
6. Profile created via trigger (future) or on-demand
```

### Taking an Identity Scan

```
1. User navigates to /identity-scan
2. Selects a category
3. Reads and answers 5-7 questions
4. Saves responses to scan_responses table
5. AI analyzes responses (server-side Edge Function)
6. Category scores calculated and stored
7. Return Index recalculated
8. UI updates to show new score
9. User can continue to next category or see results
```

### Adding Evidence

```
1. User clicks "+ Add Evidence"
2. Modal/form appears
3. Selects evidence type (text, voice, decision, etc.)
4. Enters content
5. Submits to evidence table
6. AI analyzes connection to Return Standards
7. User approves/edits classification
8. Evidence linked to category and timeline
9. Return Index recalculated if applicable
```

## Development Workflow

### Local Development
```bash
npm install
cp .env.example .env.local
# Add Supabase credentials
npm run dev
```

### Building for Production
```bash
npm run build  # TypeScript + Vite build
npm run preview  # Test production build locally
```

### Code Quality
```bash
npm run lint  # Oxlint (not enabled yet, TODO)
npm run type-check  # tsc (enabled in build)
```

## Scalability Considerations

### Current MVP (100-1000 users)
- Single Supabase project
- Shared database
- No caching needed

### Future Scaling (10k+ users)
- Consider database connection pooling (PgBouncer)
- Implement Redis caching (auth, frequently accessed data)
- Deploy Edge Functions globally (Supabase regions)
- Implement rate limiting for API endpoints
- Archive old timeline events to cold storage

## Performance Optimization

### Frontend
- Code splitting with Vite (automatic)
- Lazy route loading (React Router)
- Tailwind CSS purging (production build)
- Image optimization (if added)

### Backend (Supabase)
- Database indexes on query columns
- Connection pooling for high concurrency
- Efficient RLS policies (no N+1 queries)

### Monitoring
- TODO: Error tracking (Sentry)
- TODO: Performance monitoring (Vercel Analytics)
- TODO: Database query logging (Supabase dashboard)

## Known Limitations

1. **No Real-Time**: Supabase real-time not enabled (MVP doesn't need it)
2. **Single Region**: Deployed to single region (lowest latency matters)
3. **No Caching**: Every query hits the database
4. **No Queuing**: Synchronous operations only
5. **No Webhooks**: No external system integrations yet

## Security Checklist

- [ ] All Supabase RLS policies enabled and tested
- [ ] Cross-account access test (User A cannot see User B data)
- [ ] AI credentials stored server-side only
- [ ] Environment variables not logged
- [ ] HTTPS enforced in production
- [ ] CORS configured correctly
- [ ] No SQL injection vectors (Supabase parameterized queries)
- [ ] No XSS vectors (React escapes by default)
- [ ] Account deletion fully removes user data
- [ ] Privacy policy published
- [ ] AI disclosure visible to users

## Future Enhancements

1. **Real-Time Sync**: Supabase Realtime for collaborative features
2. **Search**: Full-text search for evidence and analysis
3. **Webhooks**: Slack notifications, IFTTT integration
4. **Export**: PDF reports, data download
5. **Mobile Apps**: Native iOS/Android with React Native
6. **Internationalization**: Multi-language support
7. **Analytics**: Usage patterns, retention metrics
8. **AI Improvements**: Better gap analysis, personalized recommendations
