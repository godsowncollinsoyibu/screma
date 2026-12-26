-- Run once in the Supabase SQL Editor
create table students (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null default auth.uid() references auth.users on delete cascade,
  name text not null,
  class_name text not null
);
create table scores (
  student_id uuid not null references students on delete cascade,
  session text not null,
  term text not null,
  subject text not null,
  ca int not null check (ca between 0 and 40),
  exam int not null check (exam between 0 and 60),
  primary key (student_id, session, term, subject)
);
create table remarks (
  student_id uuid not null references students on delete cascade,
  session text not null,
  term text not null,
  remark text not null,
  primary key (student_id, session, term)
);

-- Row Level Security: a teacher only reaches their own students
alter table students enable row level security;
alter table scores enable row level security;
alter table remarks enable row level security;

create policy "own students" on students for all to authenticated
  using (teacher_id = auth.uid()) with check (teacher_id = auth.uid());
create policy "own scores" on scores for all to authenticated
  using (exists (select 1 from students s where s.id = student_id and s.teacher_id = auth.uid()))
  with check (exists (select 1 from students s where s.id = student_id and s.teacher_id = auth.uid()));
create policy "own remarks" on remarks for all to authenticated
  using (exists (select 1 from students s where s.id = student_id and s.teacher_id = auth.uid()))
  with check (exists (select 1 from students s where s.id = student_id and s.teacher_id = auth.uid()));

grant select, insert, update, delete on students, scores, remarks to authenticated;
