-- ============================================
-- ComplianceReader Database Schema
-- Run this in your Supabase SQL Editor
-- ============================================

-- 1. DOCUMENTS TABLE
-- Stores metadata about uploaded compliance documents
CREATE TABLE IF NOT EXISTS public.documents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug TEXT UNIQUE NOT NULL,
  title TEXT NOT NULL,
  category TEXT,
  pdf_url TEXT NOT NULL,
  total_pages INTEGER NOT NULL,
  user_id UUID NOT NULL,
  uploaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  ocr_processed BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Add indexes for performance
CREATE INDEX IF NOT EXISTS idx_documents_user_id ON public.documents(user_id);
CREATE INDEX IF NOT EXISTS idx_documents_slug ON public.documents(slug);
CREATE INDEX IF NOT EXISTS idx_documents_uploaded_at ON public.documents(uploaded_at DESC);

-- 2. PAGE ANALYTICS TABLE
-- Tracks when users view specific pages (for compliance tracking)
CREATE TABLE IF NOT EXISTS public.page_analytics (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL,
  document_slug TEXT NOT NULL,
  page_number INTEGER NOT NULL,
  viewed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  session_id TEXT,
  time_spent_seconds INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Add indexes for performance
CREATE INDEX IF NOT EXISTS idx_analytics_user_id ON public.page_analytics(user_id);
CREATE INDEX IF NOT EXISTS idx_analytics_document ON public.page_analytics(document_slug);
CREATE INDEX IF NOT EXISTS idx_analytics_user_doc ON public.page_analytics(user_id, document_slug);
CREATE INDEX IF NOT EXISTS idx_analytics_viewed_at ON public.page_analytics(viewed_at DESC);

-- 3. DOCUMENT ASSIGNMENTS TABLE (Optional - for assigning docs to specific users)
CREATE TABLE IF NOT EXISTS public.document_assignments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  document_slug TEXT NOT NULL,
  assigned_to_user_id UUID NOT NULL,
  assigned_by_user_id UUID NOT NULL,
  due_date TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  completion_percentage INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(document_slug, assigned_to_user_id)
);

CREATE INDEX IF NOT EXISTS idx_assignments_assigned_to ON public.document_assignments(assigned_to_user_id);
CREATE INDEX IF NOT EXISTS idx_assignments_document ON public.document_assignments(document_slug);

-- ============================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================

-- Enable RLS on all tables
ALTER TABLE public.documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.page_analytics ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.document_assignments ENABLE ROW LEVEL SECURITY;

-- DOCUMENTS POLICIES
-- Users can view all documents (for now - adjust based on your needs)
CREATE POLICY "Anyone can view documents" 
  ON public.documents FOR SELECT 
  USING (true);

-- Only document owner can insert
CREATE POLICY "Users can insert own documents" 
  ON public.documents FOR INSERT 
  WITH CHECK (auth.uid() = user_id);

-- Only document owner can update
CREATE POLICY "Users can update own documents" 
  ON public.documents FOR UPDATE 
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Only document owner can delete
CREATE POLICY "Users can delete own documents" 
  ON public.documents FOR DELETE 
  USING (auth.uid() = user_id);

-- PAGE ANALYTICS POLICIES
-- Users can view their own analytics
CREATE POLICY "Users can view own analytics" 
  ON public.page_analytics FOR SELECT 
  USING (auth.uid() = user_id);

-- Users can insert their own analytics
CREATE POLICY "Users can insert own analytics" 
  ON public.page_analytics FOR INSERT 
  WITH CHECK (auth.uid() = user_id);

-- Document owners can view all analytics for their documents
CREATE POLICY "Document owners can view analytics" 
  ON public.page_analytics FOR SELECT 
  USING (
    EXISTS (
      SELECT 1 FROM public.documents 
      WHERE documents.slug = page_analytics.document_slug 
      AND documents.user_id = auth.uid()
    )
  );

-- DOCUMENT ASSIGNMENTS POLICIES
-- Users can view documents assigned to them
CREATE POLICY "Users can view own assignments" 
  ON public.document_assignments FOR SELECT 
  USING (
    auth.uid() = assigned_to_user_id 
    OR auth.uid() = assigned_by_user_id
  );

-- Users can update their own assignment completion
CREATE POLICY "Users can update own assignment completion" 
  ON public.document_assignments FOR UPDATE 
  USING (auth.uid() = assigned_to_user_id)
  WITH CHECK (auth.uid() = assigned_to_user_id);

-- Document owners can assign documents
CREATE POLICY "Document owners can create assignments" 
  ON public.document_assignments FOR INSERT 
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.documents 
      WHERE documents.slug = document_assignments.document_slug 
      AND documents.user_id = auth.uid()
    )
  );

-- ============================================
-- STORAGE BUCKET SETUP
-- ============================================

-- Create 'documents' bucket if it doesn't exist
-- Run this in Supabase Storage settings or via SQL:
INSERT INTO storage.buckets (id, name, public) 
VALUES ('documents', 'documents', true)
ON CONFLICT (id) DO NOTHING;

-- Storage policies for documents bucket
CREATE POLICY "Anyone can view documents" 
  ON storage.objects FOR SELECT 
  USING (bucket_id = 'documents');

CREATE POLICY "Authenticated users can upload documents" 
  ON storage.objects FOR INSERT 
  WITH CHECK (bucket_id = 'documents' AND auth.role() = 'authenticated');

CREATE POLICY "Users can update own documents" 
  ON storage.objects FOR UPDATE 
  USING (bucket_id = 'documents' AND auth.uid()::text = (storage.foldername(name))[1])
  WITH CHECK (bucket_id = 'documents');

-- ============================================
-- USEFUL VIEWS FOR REPORTING
-- ============================================

-- View: Document completion summary
CREATE OR REPLACE VIEW public.document_completion_summary AS
SELECT 
  d.slug,
  d.title,
  d.category,
  d.total_pages,
  d.uploaded_at,
  COUNT(DISTINCT pa.user_id) as unique_readers,
  COUNT(DISTINCT pa.page_number) as unique_pages_viewed,
  COUNT(*) as total_page_views,
  ROUND(
    (COUNT(DISTINCT pa.page_number)::NUMERIC / NULLIF(d.total_pages, 0)) * 100, 
    2
  ) as completion_percentage
FROM public.documents d
LEFT JOIN public.page_analytics pa ON d.slug = pa.document_slug
GROUP BY d.id, d.slug, d.title, d.category, d.total_pages, d.uploaded_at;

-- View: User reading progress
CREATE OR REPLACE VIEW public.user_reading_progress AS
SELECT 
  pa.user_id,
  pa.document_slug,
  d.title as document_title,
  d.total_pages,
  COUNT(DISTINCT pa.page_number) as pages_read,
  ROUND(
    (COUNT(DISTINCT pa.page_number)::NUMERIC / NULLIF(d.total_pages, 0)) * 100, 
    2
  ) as completion_percentage,
  MIN(pa.viewed_at) as first_view,
  MAX(pa.viewed_at) as last_view,
  SUM(pa.time_spent_seconds) as total_time_seconds
FROM public.page_analytics pa
JOIN public.documents d ON pa.document_slug = d.slug
GROUP BY pa.user_id, pa.document_slug, d.title, d.total_pages;

-- ============================================
-- FUNCTIONS
-- ============================================

-- Function: Get compliance report for a document
CREATE OR REPLACE FUNCTION public.get_compliance_report(doc_slug TEXT)
RETURNS TABLE (
  user_email TEXT,
  pages_read INTEGER,
  total_pages INTEGER,
  completion_percentage NUMERIC,
  first_viewed_at TIMESTAMPTZ,
  last_viewed_at TIMESTAMPTZ,
  total_time_spent_seconds INTEGER
) 
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  RETURN QUERY
  SELECT 
    auth.email() as user_email,
    COUNT(DISTINCT pa.page_number)::INTEGER as pages_read,
    d.total_pages,
    ROUND(
      (COUNT(DISTINCT pa.page_number)::NUMERIC / NULLIF(d.total_pages, 0)) * 100, 
      2
    ) as completion_percentage,
    MIN(pa.viewed_at) as first_viewed_at,
    MAX(pa.viewed_at) as last_viewed_at,
    COALESCE(SUM(pa.time_spent_seconds), 0)::INTEGER as total_time_spent_seconds
  FROM public.page_analytics pa
  JOIN public.documents d ON pa.document_slug = d.slug
  WHERE d.slug = doc_slug
  GROUP BY pa.user_id, d.total_pages, auth.email();
END;
$$;

-- ============================================
-- SAMPLE DATA (OPTIONAL - FOR TESTING)
-- ============================================

-- Uncomment to insert sample data for testing
/*
-- Insert sample document (replace user_id with your actual user ID)
INSERT INTO public.documents (slug, title, category, pdf_url, total_pages, user_id)
VALUES (
  'safety-policy-2025',
  'Workplace Safety Policy 2025',
  'Safety',
  'safety-policy-2025/policy.pdf',
  15,
  'YOUR_USER_ID_HERE'
);

-- Insert sample analytics
INSERT INTO public.page_analytics (user_id, document_slug, page_number, time_spent_seconds)
VALUES 
  ('YOUR_USER_ID_HERE', 'safety-policy-2025', 1, 45),
  ('YOUR_USER_ID_HERE', 'safety-policy-2025', 2, 60),
  ('YOUR_USER_ID_HERE', 'safety-policy-2025', 3, 30);
*/

-- ============================================
-- VERIFICATION QUERIES
-- ============================================

-- Check if tables were created successfully
SELECT 
  table_name, 
  (SELECT COUNT(*) FROM information_schema.columns WHERE table_name = t.table_name) as column_count
FROM information_schema.tables t
WHERE table_schema = 'public' 
  AND table_name IN ('documents', 'page_analytics', 'document_assignments')
ORDER BY table_name;

-- Check if RLS is enabled
SELECT 
  tablename, 
  rowsecurity
FROM pg_tables 
WHERE schemaname = 'public' 
  AND tablename IN ('documents', 'page_analytics', 'document_assignments');

COMMENT ON TABLE public.documents IS 'Stores compliance document metadata';
COMMENT ON TABLE public.page_analytics IS 'Tracks page views for compliance reporting';
COMMENT ON TABLE public.document_assignments IS 'Assigns documents to specific users with due dates';
