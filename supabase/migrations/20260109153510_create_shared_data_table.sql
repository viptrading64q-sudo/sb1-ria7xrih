/*
  # Create Shared Data Table for Two Users

  1. New Tables
    - `shared_data`
      - `id` (uuid, primary key) - Unique identifier for each data entry
      - `user_id` (uuid) - Reference to the user who created the entry
      - `title` (text) - Title or label for the data entry
      - `content` (text) - The actual data content
      - `created_at` (timestamptz) - Timestamp when data was created
  
  2. Security
    - Enable RLS on `shared_data` table
    - Add policy for authenticated users to view all data
    - Add policy for authenticated users to insert their own data
    - Add policy for authenticated users to update their own data
    - Add policy for authenticated users to delete their own data
*/

CREATE TABLE IF NOT EXISTS shared_data (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  title text NOT NULL DEFAULT '',
  content text NOT NULL DEFAULT '',
  created_at timestamptz DEFAULT now() NOT NULL
);

ALTER TABLE shared_data ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Authenticated users can view all shared data"
  ON shared_data
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Users can insert their own data"
  ON shared_data
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own data"
  ON shared_data
  FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own data"
  ON shared_data
  FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);

CREATE INDEX IF NOT EXISTS shared_data_user_id_idx ON shared_data(user_id);
CREATE INDEX IF NOT EXISTS shared_data_created_at_idx ON shared_data(created_at DESC);