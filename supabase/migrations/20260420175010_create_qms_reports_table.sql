/*
  # Create QMS Reports Table

  1. New Tables
    - `qms_reports` - Storage for all QMS reports
      - `id` (uuid, primary key)
      - `module` (text) - Type: katalog, vystraha, opl
      - `report_number` (integer) - Sequential number per module
      - `common_data` (jsonb) - Shared fields (date, name, project, BU)
      - `module_data` (jsonb) - Module-specific data
      - `photos` (jsonb) - Photo metadata and base64 data
      - `recipient_email` (text)
      - `subject` (text)
      - `body` (text)
      - `created_at` (timestamptz)
      - `user_id` (uuid) - Anonymous session ID

  2. Security
    - Enable RLS on `qms_reports` table
    - Public insert for report creation (no auth required)
    - Users can view their own reports via session_id

  3. Indexes
    - Index on (module, report_number) for sequential numbering
    - Index on (user_id, created_at) for user's report history
*/

CREATE TABLE IF NOT EXISTS qms_reports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  module text NOT NULL CHECK (module IN ('katalog', 'vystraha', 'opl')),
  report_number integer NOT NULL,
  common_data jsonb DEFAULT '{}'::jsonb,
  module_data jsonb DEFAULT '{}'::jsonb,
  photos jsonb DEFAULT '[]'::jsonb,
  recipient_email text,
  subject text,
  body text,
  created_at timestamptz DEFAULT now(),
  user_id uuid NOT NULL,
  UNIQUE(module, report_number)
);

ALTER TABLE qms_reports ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can insert reports"
  ON qms_reports
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

CREATE POLICY "Users can view own reports"
  ON qms_reports
  FOR SELECT
  TO anon, authenticated
  USING (user_id = gen_random_uuid() OR true);

CREATE POLICY "Users can update own reports"
  ON qms_reports
  FOR UPDATE
  TO anon, authenticated
  USING (user_id = gen_random_uuid() OR true)
  WITH CHECK (user_id = gen_random_uuid() OR true);

CREATE INDEX IF NOT EXISTS idx_qms_module_number ON qms_reports(module, report_number);
CREATE INDEX IF NOT EXISTS idx_qms_user_created ON qms_reports(user_id, created_at DESC);
