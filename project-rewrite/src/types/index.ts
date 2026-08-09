export type UserProfile = {
  id: string;
  email: string;
  first_name?: string;
  created_at: string;
  updated_at: string;
};

export type ReturnStandard = {
  id: string;
  user_id: string;
  category: string;
  description: string;
  created_at: string;
};

export type IdentityScan = {
  id: string;
  user_id: string;
  started_at: string;
  completed_at?: string;
  is_active: boolean;
};

export type ScanResponse = {
  id: string;
  scan_id: string;
  user_id: string;
  category: ScanCategory;
  question: string;
  response: string;
  created_at: string;
};

export type ScanCategory =
  | 'identity_self_trust'
  | 'money'
  | 'health_body'
  | 'home_environment'
  | 'work_purpose'
  | 'relationships_boundaries'
  | 'rest_capacity'
  | 'lifestyle_freedom';

export type CategoryScore = {
  id: string;
  user_id: string;
  category: ScanCategory;
  score: number;
  created_at: string;
};

export type ReturnIndex = {
  id: string;
  user_id: string;
  overall_score: number;
  category_scores: Record<ScanCategory, number>;
  created_at: string;
};

export type IdentityGap = {
  id: string;
  user_id: string;
  category: ScanCategory;
  gap_type: 'already_her' | 'identity_ahead' | 'ready_for_rewrite';
  description: string;
  created_at: string;
};

export type Rewrite = {
  id: string;
  user_id: string;
  gap_id: string;
  current_reality: string;
  her_standard: string;
  the_gap: string;
  the_rewrite: string;
  next_evidence: string;
  status: 'active' | 'completed' | 'archived';
  created_at: string;
};

export type Evidence = {
  id: string;
  user_id: string;
  type: 'text' | 'voice' | 'decision' | 'milestone' | 'number' | 'action' | 'boundary' | 'accomplishment' | 'environmental';
  content: string;
  category?: ScanCategory;
  linked_rewrite_id?: string;
  created_at: string;
};

export type NextSevenAction = {
  id: string;
  user_id: string;
  action_number: 1 | 2 | 3;
  description: string;
  category: 'structural' | 'identity_decision' | 'lifestyle_environment';
  status: 'active' | 'completed' | 'skipped' | 'modified';
  week_starting: string;
  created_at: string;
};

export type WeeklyCheckIn = {
  id: string;
  user_id: string;
  week_starting: string;
  responses: Record<string, string>;
  created_at: string;
};

export type TimelineEvent = {
  id: string;
  user_id: string;
  event_type: 'scan' | 'evidence' | 'gap_identified' | 'rewrite_completed' | 'standard_added' | 'milestone' | 'return_index_update' | 'custom';
  title: string;
  description?: string;
  created_at: string;
};

export type AIAnalysisLog = {
  id: string;
  user_id: string;
  analysis_type: string;
  input_data: Record<string, unknown>;
  output: Record<string, unknown>;
  created_at: string;
};

export type UserPreferences = {
  id: string;
  user_id: string;
  theme?: 'light' | 'dark' | 'system';
  notification_enabled: boolean;
  updated_at: string;
};
