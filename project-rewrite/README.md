# PROJECT REWRITE
## Personal Identity Intelligence Platform (Tester MVP v1)

An AI-powered platform designed to help women analyze the compatibility between their emerging identity and current life structures.

### 🎯 Core Question

**"Does the life I am currently living have the capacity to support the woman I am returning to?"**

### 🏗️ Tech Stack

- **Frontend**: React 18 + TypeScript + Vite
- **Styling**: Tailwind CSS
- **Backend**: Supabase (PostgreSQL + Edge Functions)
- **Authentication**: Supabase Auth
- **Deployment**: Lovable Cloud

### 📋 MVP Features

1. **Meet Her Onboarding** - Define returning identity and standards
2. **Identity Scan™** - 8-category compatibility assessment
3. **Return Index™** - Overall + category compatibility scores
4. **Identity Gap Analysis™** - ALREADY HER | IDENTITY AHEAD | READY FOR REWRITE
5. **Rewrites** - Actionable transformation proposals
6. **Her Next 7™** - Weekly 3-action plan
7. **Evidence of Her™** - Track transformation progress
8. **Weekly Check-In** - Adaptive reflection prompts
9. **Return Timeline™** - Transformation journey visualization

### 🚀 Getting Started

#### Prerequisites
- Node.js 18+
- npm or yarn
- Supabase account

#### Installation

```bash
cd project-rewrite
npm install
```

#### Environment Setup

1. Copy `.env.example` to `.env.local`
2. Add your Supabase URL and anon key:
   ```
   VITE_SUPABASE_URL=your_supabase_url
   VITE_SUPABASE_ANON_KEY=your_supabase_anon_key
   ```

#### Database Setup

1. Create a new Supabase project
2. Run the migration in `supabase/migrations/001_initial_schema.sql`
3. Enable Row Level Security on all tables (already configured in migration)

#### Development

```bash
npm run dev
```

The app will start at `http://localhost:5173`

### 📁 Project Structure

```
src/
├── components/      # Reusable UI components
├── pages/          # Route pages
├── services/       # API & external services
├── context/        # React context (Auth, etc.)
├── types/          # TypeScript type definitions
├── hooks/          # Custom React hooks
├── utils/          # Helper functions
└── styles/         # Global styles
```

### 🔐 Security

- ✅ Row Level Security on all user data
- ✅ Server-side AI API calls only
- ✅ Environment variables for secrets
- ✅ Authentication required for private features
- ✅ Cross-account data access prevented
- ⚠️ TODO: Account/data deletion capability

### 🎨 Brand System

**Color Palette:**
- Warm Ivory: `#F5F3F0`
- Deep Espresso: `#1a1a1a`
- Champagne: `#E8DCC8`
- Deep Wine/Plum: `#6B4C5C`

**Typography:**
- Headlines: Playfair Display (serif)
- UI/Forms: Inter (sans-serif)

### 📱 Mobile-First

Primary design focus on smartphone experience.
Desktop fully supported but mobile is the priority.

### ⚠️ MVP Scope Exclusions

❌ Community/social features
❌ Courses or coaching portal
❌ Wearable/bank/medical integrations
❌ Complex budgeting or calorie tracking
❌ Gamification or streaks
❌ Native mobile apps

### 🧪 Testing

```bash
npm run build
npm run preview
```

Test data deletion and cross-account access security before inviting testers.

### 📝 Documentation

- [Product Spec](./docs/PROJECT_REWRITE_SPEC.md)
- [Database Schema](./supabase/migrations/001_initial_schema.sql)
- [Architecture](./docs/ARCHITECTURE.md) - Coming soon

### 🔄 Deployment

For Lovable Cloud deployment:
1. Connect GitHub repository
2. Configure Supabase connection
3. Deploy via Lovable dashboard

### 📞 Support

This is a private beta. For technical issues, check the spec and code comments.

### 📄 License

Private beta - all rights reserved.
