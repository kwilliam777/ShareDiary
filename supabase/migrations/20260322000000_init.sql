-- Up Migration

-- Enable pgcrypto for UUID generation
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Profiles table (extends auth.users)
CREATE TABLE profiles (
    user_id UUID REFERENCES auth.users(id) PRIMARY KEY,
    pseudonym TEXT NOT NULL UNIQUE,
    bio TEXT,
    avatar_url TEXT,
    birth_date DATE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Diary Entries
CREATE TABLE diary_entries (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES profiles(user_id) NOT NULL,
    content TEXT NOT NULL,
    image_url TEXT,
    mood TEXT,
    is_shared BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

CREATE INDEX idx_diary_entries_created_at ON diary_entries(created_at DESC);
CREATE INDEX idx_diary_entries_is_shared ON diary_entries(is_shared);

-- Shared Visibility (stats for shared diaries)
CREATE TABLE shared_visibility (
    diary_id UUID REFERENCES diary_entries(id) PRIMARY KEY,
    view_count INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT true
);

-- Reactions
CREATE TYPE reaction_type AS ENUM ('empathize', 'hug');
CREATE TABLE reactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    diary_id UUID REFERENCES diary_entries(id) NOT NULL,
    user_id UUID REFERENCES profiles(user_id) NOT NULL,
    type reaction_type NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    UNIQUE(diary_id, user_id)
);

-- Comments
CREATE TABLE comments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    diary_id UUID REFERENCES diary_entries(id) NOT NULL,
    user_id UUID REFERENCES profiles(user_id) NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Connection Requests
CREATE TYPE request_status AS ENUM ('pending', 'accepted', 'rejected');
CREATE TABLE connection_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sender_id UUID REFERENCES profiles(user_id) NOT NULL,
    receiver_id UUID REFERENCES profiles(user_id) NOT NULL,
    source_diary_id UUID REFERENCES diary_entries(id) NOT NULL,
    message TEXT NOT NULL,
    status request_status DEFAULT 'pending',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    UNIQUE(sender_id, receiver_id)
);

-- Matches
CREATE TABLE matches (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user1_id UUID REFERENCES profiles(user_id) NOT NULL,
    user2_id UUID REFERENCES profiles(user_id) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    UNIQUE(user1_id, user2_id)
);

-- Chat Rooms
CREATE TABLE chat_rooms (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    match_id UUID REFERENCES matches(id) NOT NULL
);

-- Chat Messages
CREATE TABLE chat_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    room_id UUID REFERENCES chat_rooms(id) NOT NULL,
    sender_id UUID REFERENCES profiles(user_id) NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Blocks
CREATE TABLE blocks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    blocker_id UUID REFERENCES profiles(user_id) NOT NULL,
    blocked_id UUID REFERENCES profiles(user_id) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    UNIQUE(blocker_id, blocked_id)
);

-- Reports
CREATE TYPE report_status AS ENUM ('pending', 'reviewed', 'resolved');
CREATE TABLE reports (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reporter_id UUID REFERENCES profiles(user_id) NOT NULL,
    reported_id UUID REFERENCES profiles(user_id) NOT NULL,
    target_type TEXT NOT NULL, -- 'diary', 'comment', 'profile'
    target_id UUID NOT NULL,
    reason TEXT NOT NULL,
    status report_status DEFAULT 'pending',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Push Notifications
CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES profiles(user_id) NOT NULL,
    type TEXT NOT NULL,
    reference_id UUID,
    is_read BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Daily Prompts
CREATE TABLE daily_prompts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    date DATE UNIQUE NOT NULL,
    question TEXT NOT NULL
);

-- Row Level Security Setup (RLS)

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public profiles are viewable by everyone." 
    ON profiles FOR SELECT USING (true);
CREATE POLICY "Users can insert their own profile." 
    ON profiles FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own profile." 
    ON profiles FOR UPDATE USING (auth.uid() = user_id);

ALTER TABLE diary_entries ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view their own private diaries." 
    ON diary_entries FOR SELECT 
    USING (auth.uid() = user_id);
CREATE POLICY "Users can view shared diaries." 
    ON diary_entries FOR SELECT 
    USING (is_shared = true);
CREATE POLICY "Users can insert their own diaries." 
    ON diary_entries FOR INSERT 
    WITH CHECK (auth.uid() = user_id);

-- Simple policy for connection requests
ALTER TABLE connection_requests ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view requests they sent or received." 
    ON connection_requests FOR SELECT 
    USING (auth.uid() = sender_id OR auth.uid() = receiver_id);
CREATE POLICY "Users can insert requests." 
    ON connection_requests FOR INSERT 
    WITH CHECK (auth.uid() = sender_id);
