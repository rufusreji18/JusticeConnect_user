-- Supabase Schema for JusticeConnect

-- Note: Execute this in the Supabase SQL Editor.

-- Enable UUID extension (usually enabled by default in Supabase)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ========================================================
-- TABLES
-- ========================================================

-- 1. Profiles Table
CREATE TABLE profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT UNIQUE NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('user', 'lawyer', 'bench_clerk', 'admin')),
  full_name TEXT NOT NULL,
  phone_number TEXT,
  profile_image_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Lawyers Table
CREATE TABLE lawyers (
  id UUID PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
  bar_council_number TEXT UNIQUE NOT NULL,
  experience_years INTEGER NOT NULL,
  specialization TEXT,
  is_verified BOOLEAN DEFAULT FALSE,
  certificate_url TEXT
);

-- 3. Bench Clerks Table
CREATE TABLE bench_clerks (
  id UUID PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
  court_number TEXT NOT NULL,
  is_verified BOOLEAN DEFAULT FALSE,
  document_url TEXT
);

-- 4. Cases Table
CREATE TABLE cases (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  lawyer_id UUID REFERENCES lawyers(id) ON DELETE SET NULL,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'active', 'closed', 'dismissed')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 5. Case Requests Table
CREATE TABLE case_requests (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  case_id UUID NOT NULL REFERENCES cases(id) ON DELETE CASCADE,
  lawyer_id UUID NOT NULL REFERENCES lawyers(id) ON DELETE CASCADE,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'rejected')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 6. Documents Table
CREATE TABLE documents (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  case_id UUID NOT NULL REFERENCES cases(id) ON DELETE CASCADE,
  uploaded_by UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  file_url TEXT NOT NULL,
  file_name TEXT NOT NULL,
  is_verified BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 7. Hearings Table
CREATE TABLE hearings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  case_id UUID NOT NULL REFERENCES cases(id) ON DELETE CASCADE,
  bench_clerk_id UUID NOT NULL REFERENCES bench_clerks(id) ON DELETE CASCADE,
  hearing_date TIMESTAMP WITH TIME ZONE NOT NULL,
  court_number TEXT NOT NULL,
  status TEXT DEFAULT 'scheduled' CHECK (status IN ('scheduled', 'completed', 'cancelled')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 8. Messages Table (Real-time chat for cases)
CREATE TABLE messages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  case_id UUID NOT NULL REFERENCES cases(id) ON DELETE CASCADE,
  sender_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 9. Notifications Table
CREATE TABLE notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 10. Complaints Table
CREATE TABLE complaints (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'resolved', 'ignored')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ========================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ========================================================
-- To keep things simple while allowing specific roles access,
-- we'll create some basic policies. For a full production app,
-- these would need to be much more granular.

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE lawyers ENABLE ROW LEVEL SECURITY;
ALTER TABLE bench_clerks ENABLE ROW LEVEL SECURITY;
ALTER TABLE cases ENABLE ROW LEVEL SECURITY;
ALTER TABLE case_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE hearings ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE complaints ENABLE ROW LEVEL SECURITY;

-- Profiles: Anyone can view profiles, users can update their own
CREATE POLICY "Public profiles are viewable by everyone." ON profiles FOR SELECT USING (true);
CREATE POLICY "Users can insert their own profile." ON profiles FOR INSERT WITH CHECK (auth.uid() = id);
CREATE POLICY "Users can update own profile." ON profiles FOR UPDATE USING (auth.uid() = id);

-- Lawyers & Bench Clerks: Viewable by everyone, updateable by themselves or admin
CREATE POLICY "Public lawyers viewable." ON lawyers FOR SELECT USING (true);
CREATE POLICY "Lawyers can insert/update own." ON lawyers FOR ALL USING (auth.uid() = id);

CREATE POLICY "Public bench_clerks viewable." ON bench_clerks FOR SELECT USING (true);
CREATE POLICY "Bench clerks can insert/update own." ON bench_clerks FOR ALL USING (auth.uid() = id);

-- Cases: Viewable by the user, the assigned lawyer, or all admins/bench clerks.
CREATE POLICY "Cases access" ON cases FOR ALL USING (
  auth.uid() = user_id OR auth.uid() = lawyer_id OR 
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('admin', 'bench_clerk'))
);

-- Case Requests:
CREATE POLICY "Case requests access" ON case_requests FOR ALL USING (
  EXISTS (SELECT 1 FROM cases WHERE cases.id = case_id AND cases.user_id = auth.uid()) OR
  lawyer_id = auth.uid() OR
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin')
);

-- Documents:
CREATE POLICY "Documents access" ON documents FOR ALL USING (
  EXISTS (SELECT 1 FROM cases WHERE cases.id = case_id AND (cases.user_id = auth.uid() OR cases.lawyer_id = auth.uid())) OR
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role IN ('admin', 'bench_clerk'))
);

-- Hearings:
CREATE POLICY "Hearings access" ON hearings FOR ALL USING (true); -- Simplifying for now

-- Messages:
CREATE POLICY "Messages access" ON messages FOR ALL USING (
  EXISTS (SELECT 1 FROM cases WHERE cases.id = case_id AND (cases.user_id = auth.uid() OR cases.lawyer_id = auth.uid())) OR
  EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin')
);

-- Notifications:
CREATE POLICY "Notifications access" ON notifications FOR ALL USING (auth.uid() = user_id);

-- Complaints:
CREATE POLICY "Complaints access" ON complaints FOR ALL USING (auth.uid() = user_id OR EXISTS (SELECT 1 FROM profiles WHERE id = auth.uid() AND role = 'admin'));

-- ========================================================
-- STORAGE BUCKETS
-- ========================================================
-- You need to run these commands in the Supabase SQL editor as a superuser or create them via dashboard.

INSERT INTO storage.buckets (id, name, public) VALUES ('documents', 'documents', false) ON CONFLICT DO NOTHING;
INSERT INTO storage.buckets (id, name, public) VALUES ('lawyer-certificates', 'lawyer-certificates', false) ON CONFLICT DO NOTHING;
INSERT INTO storage.buckets (id, name, public) VALUES ('bench-clerk-documents', 'bench-clerk-documents', false) ON CONFLICT DO NOTHING;
INSERT INTO storage.buckets (id, name, public) VALUES ('profile-images', 'profile-images', true) ON CONFLICT DO NOTHING;

-- Storage RLS
CREATE POLICY "Public profile images" ON storage.objects FOR SELECT USING (bucket_id = 'profile-images');
CREATE POLICY "Authenticated uploads to profile-images" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'profile-images' AND auth.role() = 'authenticated');

-- We'll allow authenticated users to upload to other buckets for now
CREATE POLICY "Authenticated uploads to documents" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'documents' AND auth.role() = 'authenticated');
CREATE POLICY "Authenticated selects on documents" ON storage.objects FOR SELECT USING (bucket_id = 'documents' AND auth.role() = 'authenticated');

CREATE POLICY "Authenticated uploads to certificates" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'lawyer-certificates' AND auth.role() = 'authenticated');
CREATE POLICY "Authenticated selects on certificates" ON storage.objects FOR SELECT USING (bucket_id = 'lawyer-certificates' AND auth.role() = 'authenticated');

CREATE POLICY "Authenticated uploads to clerk docs" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'bench-clerk-documents' AND auth.role() = 'authenticated');
CREATE POLICY "Authenticated selects on clerk docs" ON storage.objects FOR SELECT USING (bucket_id = 'bench-clerk-documents' AND auth.role() = 'authenticated');

-- Enable real-time for messages and notifications
alter publication supabase_realtime add table messages;
alter publication supabase_realtime add table notifications;
alter publication supabase_realtime add table cases;
alter publication supabase_realtime add table case_requests;
