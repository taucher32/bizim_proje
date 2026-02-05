-- Migration script for new_rpg_tables
-- Created at: 2026-02-05 01:11:07

-- Kullanıcı profilleri (XP ve Seviye)
create table profiles (
  id uuid references auth.users not null primary key,
  username text unique,
  level integer default 1,
  xp integer default 0
);

-- Alışkanlık tanımları
create table habits (
  id bigint generated always as identity primary key,
  user_id uuid references auth.users not null,
  habit_name text not null,
  habit_type text, -- örn: 'reading', 'coding'
  target_minutes integer
);

-- Doğrulama logları
create table logs (
  id bigint generated always as identity primary key,
  user_id uuid references auth.users not null,
  habit_id bigint references habits not null,
  completed_at timestamptz default now(),
  earned_xp integer
);
