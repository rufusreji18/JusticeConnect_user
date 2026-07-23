-- JusticeConnect PostgreSQL Database Schema
-- Compatible with Supabase Auth and RLS

-- Enable UUID extension
create extension if not exists "uuid-ossp";

--------------------------------------------------------------------------------
-- 1. USERS TABLE
--------------------------------------------------------------------------------
create table public.users (
    user_id uuid primary key, -- references auth.users(id) in Supabase
    full_name text not null,
    email text not null unique,
    phone text,
    gender text,
    dob date,
    address text,
    profile_photo text,
    role text not null default 'User', -- 'User', 'Lawyer', 'Clerk', 'Admin'
    account_status text not null default 'Active', -- 'Active', 'Pending', 'Suspended'
    email_verified boolean not null default false,
    last_login timestamptz,
    created_at timestamptz not null default now()
);

-- Enable RLS
alter table public.users enable row level security;

--------------------------------------------------------------------------------
-- 2. LAWYER PROFILE TABLE
--------------------------------------------------------------------------------
create table public.lawyer_profile (
    lawyer_id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.users(user_id) on delete cascade,
    bar_council_no text not null unique,
    specialization text[] not null default '{}', -- e.g. {'Criminal', 'Family', 'Corporate'}
    experience integer not null default 0,
    qualification text,
    consultation_fee numeric not null default 0.00,
    office_address text,
    city text,
    state text,
    availability_status text not null default 'Available', -- 'Available', 'Unavailable'
    verification_status text not null default 'Pending', -- 'Pending', 'Verified', 'Rejected'
    rating numeric not null default 5.0
);

alter table public.lawyer_profile enable row level security;

--------------------------------------------------------------------------------
-- 3. CASES TABLE
--------------------------------------------------------------------------------
create table public.cases (
    case_id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.users(user_id) on delete cascade,
    lawyer_id uuid references public.lawyer_profile(lawyer_id) on delete set null,
    assigned_clerk_id uuid, -- For future Clerk dashboard
    case_title text not null,
    category text not null, -- e.g., 'Criminal', 'Civil', 'Corporate'
    description text,
    priority text not null default 'Medium', -- 'Low', 'Medium', 'High'
    court_name text,
    court_number text,
    status text not null default 'Pending', -- 'Pending', 'Accepted', 'In Progress', 'Resolved', 'Closed'
    created_date timestamptz not null default now(),
    closed_date timestamptz
);

alter table public.cases enable row level security;

--------------------------------------------------------------------------------
-- 4. HEARINGS TABLE
--------------------------------------------------------------------------------
create table public.hearings (
    hearing_id uuid primary key default gen_random_uuid(),
    case_id uuid not null references public.cases(case_id) on delete cascade,
    clerk_id uuid,
    hearing_date date not null,
    hearing_time time not null,
    courtroom text not null,
    judge_name text,
    proceedings text,
    hearing_status text not null default 'Scheduled', -- 'Scheduled', 'Completed', 'Adjourned', 'Cancelled'
    next_hearing_date date
);

alter table public.hearings enable row level security;

--------------------------------------------------------------------------------
-- 5. DOCUMENTS TABLE
--------------------------------------------------------------------------------
create table public.documents (
    document_id uuid primary key default gen_random_uuid(),
    case_id uuid references public.cases(case_id) on delete cascade,
    uploaded_by uuid not null references public.users(user_id),
    verified_by uuid,
    document_name text not null,
    document_type text, -- e.g. 'Identity', 'Evidence', 'Affidavit'
    file_path text not null, -- Supabase Storage file path
    upload_date timestamptz not null default now(),
    verification_status text not null default 'Pending', -- 'Pending', 'Verified', 'Rejected'
    remarks text
);

alter table public.documents enable row level security;

--------------------------------------------------------------------------------
-- 6. APPOINTMENTS TABLE
--------------------------------------------------------------------------------
create table public.appointments (
    appointment_id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.users(user_id) on delete cascade,
    lawyer_id uuid not null references public.lawyer_profile(lawyer_id) on delete cascade,
    case_id uuid references public.cases(case_id) on delete set null,
    appointment_date date not null,
    appointment_time time not null,
    meeting_type text not null default 'Online', -- 'Online', 'Offline'
    meeting_link text,
    status text not null default 'Pending', -- 'Pending', 'Confirmed', 'Cancelled', 'Completed'
    cancellation_reason text
);

alter table public.appointments enable row level security;

--------------------------------------------------------------------------------
-- 7. PAYMENTS TABLE
--------------------------------------------------------------------------------
create table public.payments (
    payment_id uuid primary key default gen_random_uuid(),
    appointment_id uuid not null references public.appointments(appointment_id) on delete cascade,
    user_id uuid not null references public.users(user_id) on delete cascade,
    lawyer_id uuid not null references public.lawyer_profile(lawyer_id) on delete cascade,
    amount numeric not null default 0.00,
    payment_method text not null, -- e.g. 'Razorpay', 'Card', 'UPI'
    transaction_id text not null unique,
    payment_status text not null default 'Pending', -- 'Pending', 'Success', 'Failed', 'Refunded'
    payment_date timestamptz not null default now()
);

alter table public.payments enable row level security;

--------------------------------------------------------------------------------
-- 8. CHAT_MESSAGES TABLE
--------------------------------------------------------------------------------
create table public.chat_messages (
    message_id uuid primary key default gen_random_uuid(),
    sender_id uuid not null references public.users(user_id) on delete cascade,
    receiver_id uuid not null references public.users(user_id) on delete cascade,
    case_id uuid not null references public.cases(case_id) on delete cascade,
    message text,
    file_attachment text,
    sent_time timestamptz not null default now(),
    message_status text not null default 'sent' -- 'sent', 'delivered', 'read'
);

alter table public.chat_messages enable row level security;

--------------------------------------------------------------------------------
-- 9. AI_QUERY TABLE
--------------------------------------------------------------------------------
create table public.ai_query (
    query_id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.users(user_id) on delete cascade,
    user_question text not null,
    predicted_category text,
    suggested_documents text[] default '{}',
    ai_response text not null,
    confidence_score numeric default 0.0,
    language text default 'en',
    query_time timestamptz not null default now()
);

alter table public.ai_query enable row level security;

--------------------------------------------------------------------------------
-- 10. NOTIFICATIONS TABLE
--------------------------------------------------------------------------------
create table public.notifications (
    notification_id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.users(user_id) on delete cascade,
    sender_id uuid,
    related_case_id uuid references public.cases(case_id) on delete set null,
    title text not null,
    message text not null,
    notification_type text not null, -- e.g. 'Request', 'Chat', 'Hearing', 'Document', 'Payment', 'Appointment'
    status text not null default 'unread', -- 'unread', 'read'
    created_at timestamptz not null default now()
);

alter table public.notifications enable row level security;

--------------------------------------------------------------------------------
-- 11. FEEDBACK TABLE
--------------------------------------------------------------------------------
create table public.feedback (
    feedback_id uuid primary key default gen_random_uuid(),
    case_id uuid not null references public.cases(case_id) on delete cascade,
    user_id uuid not null references public.users(user_id) on delete cascade,
    lawyer_id uuid not null references public.lawyer_profile(lawyer_id) on delete cascade,
    rating integer not null check (rating >= 1 and rating <= 5),
    comments text,
    feedback_date timestamptz not null default now()
);

alter table public.feedback enable row level security;

--------------------------------------------------------------------------------
-- 12. COMPLAINTS TABLE
--------------------------------------------------------------------------------
create table public.complaints (
    complaint_id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.users(user_id) on delete cascade,
    subject text not null,
    description text not null,
    status text not null default 'Open', -- 'Open', 'In Progress', 'Resolved', 'Closed'
    assigned_admin uuid,
    created_at timestamptz not null default now(),
    resolved_at timestamptz
);

alter table public.complaints enable row level security;


--------------------------------------------------------------------------------
-- RLS POLICIES FOR USER/CITIZEN ACCESS
--------------------------------------------------------------------------------

-- USERS policies
create policy "Users can view own profile" on public.users 
    for select using (auth.uid() = user_id);

create policy "Users can update own profile" on public.users 
    for update using (auth.uid() = user_id);

-- LAWYER_PROFILE policies
create policy "Users can view verified lawyer profiles" on public.lawyer_profile 
    for select using (verification_status = 'Verified');

-- CASES policies
create policy "Users can view own cases" on public.cases 
    for select using (auth.uid() = user_id);

create policy "Users can insert own cases" on public.cases 
    for insert with check (auth.uid() = user_id);

-- HEARINGS policies
create policy "Users can view hearings for own cases" on public.hearings 
    for select using (
        exists (
            select 1 from public.cases 
            where cases.case_id = hearings.case_id 
            and cases.user_id = auth.uid()
        )
    );

-- DOCUMENTS policies
create policy "Users can view own documents" on public.documents 
    for select using (uploaded_by = auth.uid());

create policy "Users can insert own documents" on public.documents 
    for insert with check (uploaded_by = auth.uid());

create policy "Users can delete own documents" on public.documents 
    for delete using (uploaded_by = auth.uid());

-- APPOINTMENTS policies
create policy "Users can view own appointments" on public.appointments 
    for select using (user_id = auth.uid());

create policy "Users can insert own appointments" on public.appointments 
    for insert with check (user_id = auth.uid());

create policy "Users can update own appointments" on public.appointments 
    for update using (user_id = auth.uid());

-- PAYMENTS policies
create policy "Users can view own payments" on public.payments 
    for select using (user_id = auth.uid());

create policy "Users can insert own payments" on public.payments 
    for insert with check (user_id = auth.uid());

-- CHAT_MESSAGES policies
create policy "Users can view own chat messages" on public.chat_messages 
    for select using (sender_id = auth.uid() or receiver_id = auth.uid());

create policy "Users can insert own chat messages" on public.chat_messages 
    for insert with check (sender_id = auth.uid());

-- AI_QUERY policies
create policy "Users can view own AI queries" on public.ai_query 
    for select using (user_id = auth.uid());

create policy "Users can insert own AI queries" on public.ai_query 
    for insert with check (user_id = auth.uid());

-- NOTIFICATIONS policies
create policy "Users can view own notifications" on public.notifications 
    for select using (user_id = auth.uid());

create policy "Users can update own notifications" on public.notifications 
    for update using (user_id = auth.uid());

-- FEEDBACK policies
create policy "Users can view own feedback" on public.feedback 
    for select using (user_id = auth.uid());

create policy "Users can insert own feedback" on public.feedback 
    for insert with check (user_id = auth.uid());

-- COMPLAINTS policies
create policy "Users can view own complaints" on public.complaints 
    for select using (user_id = auth.uid());

create policy "Users can insert own complaints" on public.complaints 
    for insert with check (user_id = auth.uid());


--------------------------------------------------------------------------------
-- SEED MOCK VERIFIED LAWYERS FUNCTION
--------------------------------------------------------------------------------
create or replace function public.seed_mock_lawyers(
    lawyer_user_id uuid,
    lawyer_name text,
    lawyer_email text,
    bar_no text,
    specs text[],
    exp integer,
    qual text,
    fee numeric,
    city text,
    state text
) returns void as $$
begin
    -- Ensure user profile exists
    insert into public.users (user_id, full_name, email, role, account_status)
    values (lawyer_user_id, lawyer_name, lawyer_email, 'Lawyer', 'Active')
    on conflict (user_id) do nothing;
    
    -- Insert lawyer profile
    insert into public.lawyer_profile (user_id, bar_council_no, specialization, experience, qualification, consultation_fee, city, state, verification_status, rating)
    values (lawyer_user_id, bar_no, specs, exp, qual, fee, city, state, 'Verified', 4.8)
    on conflict (bar_council_no) do nothing;
end;
$$ language plpgsql;
