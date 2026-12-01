-- 졸업요건 테이블. 지금은 24학번 이후 임시값 1행만 넣는다(규성 님 데이터 도착 시 교체).
-- 코드 쪽은 src/data/graduation.ts 의 getGraduationRequirement 만 이 테이블로 바꾸면 된다.
create table if not exists public.graduation_requirements (
  entry_year_from     smallint primary key,      -- 적용 시작 학번 (예: 24)
  entry_year_to       smallint,                  -- 적용 끝 학번, null 이면 상한 없음
  core_required       smallint not null,         -- 전공코어 이수 과목 수 (기초필수 포함)
  foundation_included boolean not null default true, -- 기초필수 4개가 core_required 에 포함되는지
  -- 자유 선택 코어 수는 계산값이라 컬럼으로 두지 않는다: core_required - 4(기초필수)  (24학번 이후 7-4=3)
  advanced_required   smallint not null,         -- 전공심화 이수 과목 수
  internship_required text,                      -- 인턴십 요건 (미정이면 null)
  source              text not null,
  notes               text
);

-- 읽기만 허용: 정책은 select 하나뿐이라 insert/update/delete 는 서비스 키로만 가능
alter table public.graduation_requirements enable row level security;

drop policy if exists "graduation_requirements: 읽기" on public.graduation_requirements;
create policy "graduation_requirements: 읽기" on public.graduation_requirements
  for select using (true);

insert into public.graduation_requirements (entry_year_from, entry_year_to, core_required, foundation_included, advanced_required, internship_required, source, notes)
values (24, null, 7, true, 11, null, 'temporary: 규성 님 데이터 도착 시 교체', '24학번 이후 기본값. 코어 7 = 기초필수 4 + 자유 선택 3.')
on conflict (entry_year_from) do nothing;
