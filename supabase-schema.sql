-- ============================================================
--  升云中国官网 · 账号表（Supabase）
--  用法：Supabase 控制台 → SQL Editor → New query → 粘贴全文 → Run
-- ============================================================

-- 1) 用户档案表：一个注册用户一行，初始等级 0、彩云点 0
create table if not exists public.profiles (
    id          uuid primary key references auth.users (id) on delete cascade,
    email       text,
    nickname    text,
    level       integer     not null default 0,   -- 0 烟岚卡 1 霓虹卡 2 彩霞卡 3 云端卡
    points      integer     not null default 0,   -- 彩云点
    created_at  timestamptz not null default now(),
    updated_at  timestamptz not null default now()
);

-- 2) 开启行级权限：每个人只能读、写自己那一行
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

-- 3) 列级授权：前端只能改昵称，等级和彩云点由后台（service_role）写入，
--    避免用户在浏览器里把自己的 points 改成 99999
revoke all on public.profiles from anon, authenticated;
grant select, insert on public.profiles to authenticated;
grant update (nickname) on public.profiles to authenticated;

-- 4) 注册即建档：新用户自动生成一条 level=0 / points=0 的记录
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

-- 5) 测试用：给自己的账号塞一点成长值，验证界面显示
--    （在 SQL Editor 里执行，service 身份不受上面的行级权限限制）
-- update public.profiles set points = 820, level = 2 where email = '你的邮箱@example.com';
