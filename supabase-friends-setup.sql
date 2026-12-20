-- IG Biology Quiz — 好友系统建表 SQL
-- 用法：https://supabase.com/dashboard → 项目 shbrzimzhoqremvxhzib → SQL Editor → 粘贴全部 → Run
-- 背景：1v1 PK 好友功能（好友码加好友 / 战后互加 / 好友邀请对战）

-- 好友关系表：一条记录代表一次请求；双方互点（对方也加我）即自动 accepted
create table if not exists friends (
  id bigint generated always as identity primary key,
  requester_id text not null,            -- 'sid_学号'
  addressee_id text not null,            -- 'sid_学号'
  status text not null default 'pending', -- pending | accepted
  created_at timestamptz not null default now(),
  unique (requester_id, addressee_id)
);

-- 好友对战邀请表：挑战好友时插入，对方接受/拒绝
create table if not exists pk_invites (
  id bigint generated always as identity primary key,
  from_id text not null,
  from_name text not null,               -- 邀请时邀请方显示名（快照）
  to_id text not null,
  room_code text not null,               -- 关联 pk_rooms.code
  status text not null default 'pending', -- pending | accepted | declined | cancelled | expired
  created_at timestamptz not null default now()
);
create index if not exists pk_invites_to_status_idx on pk_invites (to_id, status, created_at desc);

-- RLS：与 pk_rooms 同款公开读写模型（房间码/学号即凭据，无敏感数据）
alter table friends enable row level security;
drop policy if exists "friends all" on friends;
create policy "friends all" on friends for all using (true) with check (true);

alter table pk_invites enable row level security;
drop policy if exists "pk_invites all" on pk_invites;
create policy "pk_invites all" on pk_invites for all using (true) with check (true);
