-- Supabase Database Schema & RLS Policies for ResumeCraft

create table profiles (
  user_id uuid references auth.users primary key,
  full_name text, 
  phone text, 
  email text, 
  address text,
  linkedin text, 
  website text, 
  summary text, 
  photo_url text,
  updated_at timestamptz default now()
);

create table profile_sections (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users not null,
  section_type text not null, -- education | experience | certification | achievement | skill | project | language
  data jsonb not null,        -- flexible per-type payload incl. dates
  sort_order int default 0,
  updated_at timestamptz default now()
);

create table resumes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users not null,
  title text, 
  format text, 
  template text,
  snapshot jsonb,             -- frozen copy of data used for this resume
  created_at timestamptz default now()
);

-- Enable Row Level Security (RLS)
alter table profiles enable row level security;
alter table profile_sections enable row level security;
alter table resumes enable row level security;

-- Row Level Security Policies (auth.uid() = user_id)
create policy "own profile" on profiles for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own sections" on profile_sections for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own resumes" on resumes for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
