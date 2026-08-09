-- Project Rewrite Initial Database Schema
-- Create initial tables with Row Level Security

-- User profiles table (extends auth.users)
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT UNIQUE NOT NULL,
  first_name TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Return Profile - high-level identity definition
CREATE TABLE IF NOT EXISTS return_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  overview TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  UNIQUE(user_id)
);

-- Return Standards - specific identity markers extracted from Meet Her
CREATE TABLE IF NOT EXISTS return_standards (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  category TEXT NOT NULL,
  description TEXT NOT NULL,
  is_approved BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Identity Scans - main scan sessions
CREATE TABLE IF NOT EXISTS identity_scans (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  started_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  completed_at TIMESTAMP WITH TIME ZONE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Scan Responses - individual question responses
CREATE TABLE IF NOT EXISTS scan_responses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  scan_id UUID NOT NULL REFERENCES identity_scans(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  category TEXT NOT NULL CHECK (category IN (
    'identity_self_trust', 'money', 'health_body', 'home_environment',
    'work_purpose', 'relationships_boundaries', 'rest_capacity', 'lifestyle_freedom'
  )),
  question TEXT NOT NULL,
  response TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Category Scores - calculated scores per category
CREATE TABLE IF NOT EXISTS category_scores (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  scan_id UUID REFERENCES identity_scans(id) ON DELETE CASCADE,
  category TEXT NOT NULL CHECK (category IN (
    'identity_self_trust', 'money', 'health_body', 'home_environment',
    'work_purpose', 'relationships_boundaries', 'rest_capacity', 'lifestyle_freedom'
  )),
  score INTEGER NOT NULL CHECK (score >= 0 AND score <= 100),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  UNIQUE(user_id, scan_id, category)
);

-- Return Index - overall and category compatibility
CREATE TABLE IF NOT EXISTS return_index_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  scan_id UUID NOT NULL REFERENCES identity_scans(id) ON DELETE CASCADE,
  overall_score INTEGER NOT NULL CHECK (overall_score >= 0 AND overall_score <= 100),
  category_scores JSONB NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Identity Gaps - gap analysis results
CREATE TABLE IF NOT EXISTS identity_gaps (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  category TEXT NOT NULL,
  gap_type TEXT NOT NULL CHECK (gap_type IN ('already_her', 'identity_ahead', 'ready_for_rewrite')),
  description TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Rewrites - actionable transformation proposals
CREATE TABLE IF NOT EXISTS rewrites (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  gap_id UUID REFERENCES identity_gaps(id) ON DELETE SET NULL,
  current_reality TEXT NOT NULL,
  her_standard TEXT NOT NULL,
  the_gap TEXT NOT NULL,
  the_rewrite TEXT NOT NULL,
  next_evidence TEXT NOT NULL,
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'completed', 'archived')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Evidence of Her - user-submitted evidence of transformation
CREATE TABLE IF NOT EXISTS evidence (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  type TEXT NOT NULL CHECK (type IN (
    'text', 'voice', 'decision', 'milestone', 'number', 'action', 'boundary', 'accomplishment', 'environmental'
  )),
  content TEXT NOT NULL,
  category TEXT CHECK (category IN (
    'identity_self_trust', 'money', 'health_body', 'home_environment',
    'work_purpose', 'relationships_boundaries', 'rest_capacity', 'lifestyle_freedom'
  )),
  linked_rewrite_id UUID REFERENCES rewrites(id) ON DELETE SET NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Her Next 7 - weekly action items
CREATE TABLE IF NOT EXISTS next_seven_actions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  action_number INTEGER NOT NULL CHECK (action_number BETWEEN 1 AND 3),
  description TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('structural', 'identity_decision', 'lifestyle_environment')),
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'completed', 'skipped', 'modified')),
  week_starting DATE NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Weekly Check-ins - recurring reflection prompts
CREATE TABLE IF NOT EXISTS weekly_checkins (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  week_starting DATE NOT NULL,
  responses JSONB NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
  UNIQUE(user_id, week_starting)
);

-- Timeline Events - transformation journey visualization
CREATE TABLE IF NOT EXISTS timeline_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  event_type TEXT NOT NULL CHECK (event_type IN (
    'scan', 'evidence', 'gap_identified', 'rewrite_completed', 'standard_added', 'milestone', 'return_index_update', 'custom'
  )),
  title TEXT NOT NULL,
  description TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- AI Analysis Logs - audit trail for AI operations
CREATE TABLE IF NOT EXISTS ai_analysis_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  analysis_type TEXT NOT NULL,
  input_data JSONB NOT NULL,
  output JSONB NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- User Preferences
CREATE TABLE IF NOT EXISTS user_preferences (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE UNIQUE,
  theme TEXT DEFAULT 'system' CHECK (theme IN ('light', 'dark', 'system')),
  notification_enabled BOOLEAN DEFAULT TRUE,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- Row Level Security Policies

-- Enable RLS on all tables
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE return_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE return_standards ENABLE ROW LEVEL SECURITY;
ALTER TABLE identity_scans ENABLE ROW LEVEL SECURITY;
ALTER TABLE scan_responses ENABLE ROW LEVEL SECURITY;
ALTER TABLE category_scores ENABLE ROW LEVEL SECURITY;
ALTER TABLE return_index_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE identity_gaps ENABLE ROW LEVEL SECURITY;
ALTER TABLE rewrites ENABLE ROW LEVEL SECURITY;
ALTER TABLE evidence ENABLE ROW LEVEL SECURITY;
ALTER TABLE next_seven_actions ENABLE ROW LEVEL SECURITY;
ALTER TABLE weekly_checkins ENABLE ROW LEVEL SECURITY;
ALTER TABLE timeline_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE ai_analysis_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_preferences ENABLE ROW LEVEL SECURITY;

-- Profiles RLS Policies
CREATE POLICY "Users can view own profile"
  ON profiles FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON profiles FOR UPDATE
  USING (auth.uid() = id);

-- Return Profiles RLS Policies
CREATE POLICY "Users can view own return profile"
  ON return_profiles FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own return profile"
  ON return_profiles FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own return profile"
  ON return_profiles FOR UPDATE
  USING (auth.uid() = user_id);

-- Return Standards RLS Policies
CREATE POLICY "Users can view own return standards"
  ON return_standards FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own return standards"
  ON return_standards FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own return standards"
  ON return_standards FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own return standards"
  ON return_standards FOR DELETE
  USING (auth.uid() = user_id);

-- Identity Scans RLS Policies
CREATE POLICY "Users can view own scans"
  ON identity_scans FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own scans"
  ON identity_scans FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own scans"
  ON identity_scans FOR UPDATE
  USING (auth.uid() = user_id);

-- Scan Responses RLS Policies
CREATE POLICY "Users can view own scan responses"
  ON scan_responses FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own scan responses"
  ON scan_responses FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own scan responses"
  ON scan_responses FOR UPDATE
  USING (auth.uid() = user_id);

-- Category Scores RLS Policies
CREATE POLICY "Users can view own category scores"
  ON category_scores FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own category scores"
  ON category_scores FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Return Index History RLS Policies
CREATE POLICY "Users can view own return index history"
  ON return_index_history FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own return index"
  ON return_index_history FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Identity Gaps RLS Policies
CREATE POLICY "Users can view own identity gaps"
  ON identity_gaps FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own identity gaps"
  ON identity_gaps FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own identity gaps"
  ON identity_gaps FOR UPDATE
  USING (auth.uid() = user_id);

-- Rewrites RLS Policies
CREATE POLICY "Users can view own rewrites"
  ON rewrites FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own rewrites"
  ON rewrites FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own rewrites"
  ON rewrites FOR UPDATE
  USING (auth.uid() = user_id);

-- Evidence RLS Policies
CREATE POLICY "Users can view own evidence"
  ON evidence FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own evidence"
  ON evidence FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own evidence"
  ON evidence FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own evidence"
  ON evidence FOR DELETE
  USING (auth.uid() = user_id);

-- Next Seven Actions RLS Policies
CREATE POLICY "Users can view own actions"
  ON next_seven_actions FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own actions"
  ON next_seven_actions FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own actions"
  ON next_seven_actions FOR UPDATE
  USING (auth.uid() = user_id);

-- Weekly Checkins RLS Policies
CREATE POLICY "Users can view own checkins"
  ON weekly_checkins FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own checkins"
  ON weekly_checkins FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own checkins"
  ON weekly_checkins FOR UPDATE
  USING (auth.uid() = user_id);

-- Timeline Events RLS Policies
CREATE POLICY "Users can view own timeline"
  ON timeline_events FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own timeline events"
  ON timeline_events FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- AI Analysis Logs RLS Policies
CREATE POLICY "Users can view own analysis logs"
  ON ai_analysis_logs FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "System can insert analysis logs"
  ON ai_analysis_logs FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- User Preferences RLS Policies
CREATE POLICY "Users can view own preferences"
  ON user_preferences FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own preferences"
  ON user_preferences FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own preferences"
  ON user_preferences FOR UPDATE
  USING (auth.uid() = user_id);

-- Create indexes for common queries
CREATE INDEX idx_profiles_email ON profiles(email);
CREATE INDEX idx_return_profiles_user ON return_profiles(user_id);
CREATE INDEX idx_return_standards_user ON return_standards(user_id);
CREATE INDEX idx_identity_scans_user ON identity_scans(user_id);
CREATE INDEX idx_identity_scans_active ON identity_scans(user_id, is_active);
CREATE INDEX idx_scan_responses_scan ON scan_responses(scan_id);
CREATE INDEX idx_category_scores_user ON category_scores(user_id);
CREATE INDEX idx_category_scores_scan ON category_scores(scan_id);
CREATE INDEX idx_identity_gaps_user ON identity_gaps(user_id);
CREATE INDEX idx_rewrites_user ON rewrites(user_id);
CREATE INDEX idx_rewrites_gap ON rewrites(gap_id);
CREATE INDEX idx_evidence_user ON evidence(user_id);
CREATE INDEX idx_next_seven_user ON next_seven_actions(user_id);
CREATE INDEX idx_weekly_checkins_user ON weekly_checkins(user_id);
CREATE INDEX idx_timeline_events_user ON timeline_events(user_id);
CREATE INDEX idx_ai_logs_user ON ai_analysis_logs(user_id);
