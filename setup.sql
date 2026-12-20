-- Supabase > SQL Editor mein poora paste karke RUN karein
create table students(
 id uuid default gen_random_uuid() primary key,
 roll text unique not null, name text not null, mobile text, email text,
 course text, duration text, grade text, cert_date text,
 fees text, fee_status text, cert_path text, created_at timestamptz default now());
alter table students enable row level security;
grant select,insert,update,delete on public.students to authenticated;
create policy admin_all on students for all to authenticated using(true) with check(true);

create function student_login(p_name text, p_id text) returns setof students
language sql security definer set search_path=public as $$
 select * from students
 where lower(regexp_replace(trim(name),'\s+',' ','g'))=lower(regexp_replace(trim(p_name),'\s+',' ','g'))
 and (mobile=p_id or lower(email)=lower(p_id)) limit 1 $$;

create function cert_lookup(p_roll text)
returns table(roll text,name text,course text,duration text,grade text,cert_date text,cert_path text)
language sql security definer set search_path=public as $$
 select roll,name,course,duration,grade,cert_date,cert_path from students
 where upper(roll)=upper(trim(p_roll)) limit 1 $$;
grant execute on function student_login(text,text), cert_lookup(text) to anon, authenticated;

insert into storage.buckets(id,name,public) values('certificates','certificates',true);
create policy cert_admin on storage.objects for all to authenticated
 using(bucket_id='certificates') with check(bucket_id='certificates');
