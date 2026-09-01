-- JusticeConnect PostgreSQL Database Schema
-- Compatible with Supabase Auth and RLS

-- Drop existing tables and functions if they already exist to prevent "already exists" execution errors
drop table if exists public.complaints cascade;
drop table if exists public.feedback cascade;
drop table if exists public.notifications cascade;
drop table if exists public.ai_query cascade;
drop table if exists public.chat_messages cascade;
drop table if exists public.payments cascade;
drop table if exists public.appointments cascade;
drop table if exists public.documents cascade;
drop table if exists public.hearings cascade;
drop table if exists public.cases cascade;
drop table if exists public.lawyer_profile cascade;
drop table if exists public.users cascade;

drop function if exists public.handle_new_user() cascade;
drop function if exists public.update_updated_at_column() cascade;

-- Enable UUID extension
create extension if not exists "uuid-ossp";

--------------------------------------------------------------------------------
-- 1. USERS TABLE
--------------------------------------------------------------------------------
create table public.users (
    id uuid primary key references auth.users(id) on delete cascade,
    name text,
    email text unique,
    phone text,
    location text,
    profile_image text,
    role text not null default 'User', -- 'User', 'Lawyer', 'Clerk', 'Admin'
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

alter table public.users enable row level security;

-- Trigger to update updated_at timestamp
create or replace function update_updated_at_column()
returns trigger as $$
begin
   new.updated_at = now();
   return new;
end;
$$ language plpgsql;

create trigger update_users_modtime
before update on public.users
for each row execute function update_updated_at_column();

-- Trigger to automatically create a user profile when a new user signs up via Supabase Auth
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.users (id, email, name, role)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    'User' -- Default role must be User
  );
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

--------------------------------------------------------------------------------
-- 2. LAWYER PROFILE TABLE
--------------------------------------------------------------------------------
create table public.lawyer_profile (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.users(id) on delete cascade,
    bar_council_number text unique,
    specialization text,
    experience_years integer default 0,
    consultation_fee numeric default 0.0,
    location text,
    rating numeric default 5.0,
    total_reviews integer default 0,
    verification_status text not null default 'Pending', -- 'Pending', 'Verified', 'Rejected'
    bio text,
    languages text,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

alter table public.lawyer_profile enable row level security;

create trigger update_lawyer_profile_modtime
before update on public.lawyer_profile
for each row execute function update_updated_at_column();

--------------------------------------------------------------------------------
-- 3. CASES TABLE
--------------------------------------------------------------------------------
create table public.cases (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.users(id) on delete cascade,
    lawyer_id uuid references public.users(id) on delete set null,
    case_title text not null,
    case_id text unique not null, -- e.g. JC-CASE-1001
    category text not null, -- 'Family', 'Criminal', 'Corporate', 'Real Estate', 'Labor', 'Civil', 'Consumer', 'Other'
    description text,
    priority text not null default 'Medium', -- 'Low', 'Medium', 'High'
    status text not null default 'Pending', -- 'Pending', 'Accepted', 'In Progress', 'Resolved', 'Closed'
    opposite_party text,
    location text,
    registered_date timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

alter table public.cases enable row level security;

create trigger update_cases_modtime
before update on public.cases
for each row execute function update_updated_at_column();

--------------------------------------------------------------------------------
-- 4. HEARINGS TABLE
--------------------------------------------------------------------------------
create table public.hearings (
    id uuid primary key default gen_random_uuid(),
    case_id uuid not null references public.cases(id) on delete cascade,
    hearing_date date not null,
    hearing_time time not null,
    courtroom_number text,
    judge_name text,
    hearing_type text,
    status text not null default 'Upcoming', -- 'Upcoming', 'Completed', 'Cancelled'
    notes text,
    created_at timestamptz not null default now()
);

alter table public.hearings enable row level security;

--------------------------------------------------------------------------------
-- 5. DOCUMENTS TABLE
--------------------------------------------------------------------------------
create table public.documents (
    id uuid primary key default gen_random_uuid(),
    case_id uuid not null references public.cases(id) on delete cascade,
    uploaded_by uuid not null references public.users(id) on delete cascade,
    document_name text not null,
    document_type text,
    storage_path text not null,
    verification_status text not null default 'Pending', -- 'Pending', 'Verified', 'Rejected'
    uploaded_at timestamptz not null default now(),
    verified_at timestamptz
);

alter table public.documents enable row level security;

--------------------------------------------------------------------------------
-- 6. APPOINTMENTS TABLE
--------------------------------------------------------------------------------
create table public.appointments (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.users(id) on delete cascade,
    lawyer_id uuid not null references public.users(id) on delete cascade,
    appointment_date date not null,
    appointment_time time not null,
    appointment_type text not null default 'Online', -- 'Online', 'Offline'
    meeting_link text,
    consultation_fee numeric default 0.0,
    status text not null default 'Pending', -- 'Pending', 'Confirmed', 'Completed', 'Cancelled'
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

alter table public.appointments enable row level security;

create trigger update_appointments_modtime
before update on public.appointments
for each row execute function update_updated_at_column();

--------------------------------------------------------------------------------
-- 7. PAYMENTS TABLE
--------------------------------------------------------------------------------
create table public.payments (
    id uuid primary key default gen_random_uuid(),
    appointment_id uuid not null references public.appointments(id) on delete cascade,
    user_id uuid not null references public.users(id) on delete cascade,
    amount numeric not null,
    payment_method text not null, -- 'UPI', 'Card', 'Net Banking', 'Razorpay', 'Other'
    transaction_id text,
    status text not null default 'Pending', -- 'Pending', 'Success', 'Failed', 'Refunded'
    paid_at timestamptz,
    created_at timestamptz not null default now()
);

alter table public.payments enable row level security;

--------------------------------------------------------------------------------
-- 8. CHAT_MESSAGES TABLE
--------------------------------------------------------------------------------
create table public.chat_messages (
    id uuid primary key default gen_random_uuid(),
    case_id uuid not null references public.cases(id) on delete cascade,
    sender_id uuid not null references public.users(id) on delete cascade,
    receiver_id uuid not null references public.users(id) on delete cascade,
    message text not null,
    attachment_path text,
    is_read boolean not null default false,
    created_at timestamptz not null default now()
);

alter table public.chat_messages enable row level security;

-- Enable Realtime for chat_messages
alter publication supabase_realtime add table public.chat_messages;

--------------------------------------------------------------------------------
-- 9. AI_QUERY TABLE
--------------------------------------------------------------------------------
create table public.ai_query (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.users(id) on delete cascade,
    question text not null,
    category text, -- 'Family', 'Criminal', 'Corporate', 'Real Estate', 'Labor', 'Civil', 'Consumer', 'Other'
    response text not null,
    created_at timestamptz not null default now()
);

alter table public.ai_query enable row level security;

--------------------------------------------------------------------------------
-- 10. NOTIFICATIONS TABLE
--------------------------------------------------------------------------------
create table public.notifications (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.users(id) on delete cascade,
    title text not null,
    message text not null,
    type text not null, -- 'Case', 'Hearing', 'Appointment', 'Chat', 'Document', 'Payment', 'System'
    is_read boolean not null default false,
    related_case_id uuid references public.cases(id) on delete set null,
    created_at timestamptz not null default now()
);

alter table public.notifications enable row level security;

--------------------------------------------------------------------------------
-- 11. FEEDBACK TABLE
--------------------------------------------------------------------------------
create table public.feedback (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.users(id) on delete cascade,
    lawyer_id uuid not null references public.users(id) on delete cascade,
    appointment_id uuid references public.appointments(id) on delete set null,
    rating integer not null check (rating >= 1 and rating <= 5),
    comment text,
    created_at timestamptz not null default now()
);

alter table public.feedback enable row level security;

--------------------------------------------------------------------------------
-- 12. COMPLAINTS TABLE
--------------------------------------------------------------------------------
create table public.complaints (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.users(id) on delete cascade,
    complaint_id text unique not null,
    category text not null, -- 'Lawyer', 'Appointment', 'Payment', 'Case', 'Technical', 'Other'
    subject text not null,
    description text not null,
    status text not null default 'Open', -- 'Open', 'In Progress', 'Resolved', 'Closed'
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

alter table public.complaints enable row level security;

create trigger update_complaints_modtime
before update on public.complaints
for each row execute function update_updated_at_column();


--------------------------------------------------------------------------------
-- INDEXES
--------------------------------------------------------------------------------
create index if not exists idx_users_email on public.users(email);
create index if not exists idx_users_role on public.users(role);
create index if not exists idx_cases_user_id on public.cases(user_id);
create index if not exists idx_cases_lawyer_id on public.cases(lawyer_id);
create index if not exists idx_cases_status on public.cases(status);
create index if not exists idx_hearings_case_id on public.hearings(case_id);
create index if not exists idx_hearings_hearing_date on public.hearings(hearing_date);
create index if not exists idx_appointments_user_id on public.appointments(user_id);
create index if not exists idx_appointments_lawyer_id on public.appointments(lawyer_id);
create index if not exists idx_appointments_date on public.appointments(appointment_date);
create index if not exists idx_chat_messages_case_id on public.chat_messages(case_id);
create index if not exists idx_chat_messages_created_at on public.chat_messages(created_at);
create index if not exists idx_notifications_user_id on public.notifications(user_id);
create index if not exists idx_notifications_is_read on public.notifications(is_read);
create index if not exists idx_ai_query_user_id on public.ai_query(user_id);
create index if not exists idx_documents_case_id on public.documents(case_id);
create index if not exists idx_complaints_user_id on public.complaints(user_id);

--------------------------------------------------------------------------------
-- ROW LEVEL SECURITY (RLS) POLICIES
--------------------------------------------------------------------------------

-- 1. USERS POLICIES
create policy "Users can view their own profile" on public.users 
    for select using (auth.uid() = id);

create policy "Users can update their own profile" on public.users 
    for update using (auth.uid() = id) 
    with check (
        -- Do not allow users to update their role
        role = 'User' or role = (select role from public.users where id = auth.uid())
    );

create policy "Public can view lawyer users" on public.users 
    for select using (role = 'Lawyer');

-- 2. LAWYER PROFILE POLICIES
create policy "Anyone can view lawyer profiles" on public.lawyer_profile 
    for select using (true);

-- 3. CASES POLICIES
create policy "Users can view their own cases" on public.cases 
    for select using (auth.uid() = user_id);

create policy "Lawyers can view assigned cases" on public.cases 
    for select using (auth.uid() = lawyer_id);

create policy "Users can insert their own cases" on public.cases 
    for insert with check (auth.uid() = user_id);

create policy "Users can update their own cases" on public.cases 
    for update using (auth.uid() = user_id);

-- 4. HEARINGS POLICIES
create policy "Users can view hearings for their cases" on public.hearings 
    for select using (
        exists (
            select 1 from public.cases 
            where cases.id = hearings.case_id 
            and cases.user_id = auth.uid()
        )
    );

create policy "Lawyers can view hearings for assigned cases" on public.hearings 
    for select using (
        exists (
            select 1 from public.cases 
            where cases.id = hearings.case_id 
            and cases.lawyer_id = auth.uid()
        )
    );

-- 5. DOCUMENTS POLICIES
create policy "Users can view documents for their cases" on public.documents 
    for select using (
        exists (
            select 1 from public.cases 
            where cases.id = documents.case_id 
            and (cases.user_id = auth.uid() or cases.lawyer_id = auth.uid())
        )
    );

create policy "Users can upload own documents" on public.documents 
    for insert with check (uploaded_by = auth.uid());

create policy "Users can delete own documents" on public.documents 
    for delete using (uploaded_by = auth.uid());

-- 6. APPOINTMENTS POLICIES
create policy "Users can view their own appointments" on public.appointments 
    for select using (auth.uid() = user_id);

create policy "Lawyers can view assigned appointments" on public.appointments 
    for select using (auth.uid() = lawyer_id);

create policy "Users can create appointments" on public.appointments 
    for insert with check (auth.uid() = user_id);

create policy "Users can update their own appointments" on public.appointments 
    for update using (auth.uid() = user_id);

-- 7. PAYMENTS POLICIES
create policy "Users can view own payments" on public.payments 
    for select using (auth.uid() = user_id);

create policy "Users can create payments" on public.payments 
    for insert with check (auth.uid() = user_id);

-- 8. CHAT MESSAGES POLICIES
create policy "Users can view messages they are involved in" on public.chat_messages 
    for select using (
        auth.uid() = sender_id or 
        auth.uid() = receiver_id or
        exists (
            select 1 from public.cases 
            where cases.id = chat_messages.case_id 
            and (cases.user_id = auth.uid() or cases.lawyer_id = auth.uid())
        )
    );

create policy "Users can insert chat messages" on public.chat_messages 
    for insert with check (auth.uid() = sender_id);

-- 9. AI QUERY POLICIES
create policy "Users can view own AI queries" on public.ai_query 
    for select using (auth.uid() = user_id);

create policy "Users can insert own AI queries" on public.ai_query 
    for insert with check (auth.uid() = user_id);

-- 10. NOTIFICATIONS POLICIES
create policy "Users can view own notifications" on public.notifications 
    for select using (auth.uid() = user_id);

create policy "Users can update own notifications" on public.notifications 
    for update using (auth.uid() = user_id);

-- 11. FEEDBACK POLICIES
create policy "Users can view own feedback" on public.feedback 
    for select using (auth.uid() = user_id);

create policy "Users can insert own feedback" on public.feedback 
    for insert with check (auth.uid() = user_id);

-- 12. COMPLAINTS POLICIES
create policy "Users can view own complaints" on public.complaints 
    for select using (auth.uid() = user_id);

create policy "Users can insert own complaints" on public.complaints 
    for insert with check (auth.uid() = user_id);

--------------------------------------------------------------------------------
-- STORAGE SETUP (Informational/Run manually in Dashboard)
--------------------------------------------------------------------------------
-- Note: Storage buckets and policies should be created via the Supabase Dashboard,
-- or run the following if supported in your SQL Editor:

-- insert into storage.buckets (id, name, public) values ('case-documents', 'case-documents', false);

-- create policy "Users can view case-documents" on storage.objects for select using ( bucket_id = 'case-documents' and auth.uid()::text = (storage.foldername(name))[1] );
-- create policy "Users can upload case-documents" on storage.objects for insert with check ( bucket_id = 'case-documents' and auth.uid()::text = (storage.foldername(name))[1] );
-- create policy "Users can delete case-documents" on storage.objects for delete using ( bucket_id = 'case-documents' and auth.uid()::text = (storage.foldername(name))[1] );
