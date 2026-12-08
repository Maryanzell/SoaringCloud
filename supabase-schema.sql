-- ============================================================
--  升云中国官网 · 账号表（Supabase）
--  用法：Supabase 控制台 → SQL Editor → New query → 粘贴全文 → Run
--  可重复执行，不会报错、不会清空已有数据
-- ============================================================

-- 1) 用户档案表：一个注册用户一行，彩云点默认 0
create table if not exists public.profiles (
    id          uuid primary key references auth.users (id) on delete cascade,
    email       text,
    nickname    text,
    phone       text,
    gender      text not null default 'undisclosed',   -- male / female / other / undisclosed
    birthday    date,
    points      integer not null default 0,            -- 彩云点（等级由它换算，不入库）
    created_at  timestamptz not null default now(),
    updated_at  timestamptz not null default now()
);

-- 老表升级：补齐后加的字段
alter table public.profiles add column if not exists nickname text;
alter table public.profiles add column if not exists phone    text;
alter table public.profiles add column if not exists gender   text not null default 'undisclosed';
alter table public.profiles add column if not exists birthday date;

-- 2) 行级权限：每个人只能读写自己那一行
alter table public.profiles enable row level security;

drop policy if exists "read own profile"   on public.profiles;
drop policy if exists "insert own profile" on public.profiles;
drop policy if exists "update own profile" on public.profiles;

create policy "read own profile"
    on public.profiles for select
    using (auth.uid() = id);

create policy "insert own profile"
    on public.profiles for insert
    with check (auth.uid() = id);

create policy "update own profile"
    on public.profiles for update
    using (auth.uid() = id)
    with check (auth.uid() = id);

-- 3) 列级授权：前端只能改资料，改不了彩云点
revoke all on public.profiles from anon, authenticated;
grant select, insert on public.profiles to authenticated;
grant update (nickname, phone, gender, birthday) on public.profiles to authenticated;

-- 4) 注册即建档
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
    insert into public.profiles (id, email)
    values (new.id, new.email)
    on conflict (id) do nothing;
    return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
    after insert on auth.users
    for each row execute function public.handle_new_user();

-- 5) 注销账号：前端调 rpc('delete_my_account')，只删自己
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
    if auth.uid() is null then
        raise exception 'not signed in';
    end if;
    delete from auth.users where id = auth.uid();
end;
$$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;

-- 6) 测试用：给自己加彩云点，看等级变化
--    （SQL Editor 以 service 身份执行，不受行级权限限制）
-- update public.profiles set points = 1300 where email = '你的邮箱@example.com';
