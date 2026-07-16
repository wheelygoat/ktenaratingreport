-- skyTV / ENA Nielsen Daily Ratings — Supabase (PostgreSQL)
-- Dates: 2026-07-13 (prev), 2026-07-14 (current)
BEGIN;

CREATE TABLE IF NOT EXISTS nielsen_reports (
  report_date date PRIMARY KEY,
  source_file text,
  note text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS nielsen_channel_daily (
  id bigserial PRIMARY KEY,
  report_date date NOT NULL REFERENCES nielsen_reports(report_date) ON DELETE CASCADE,
  channel text NOT NULL,
  channel_rank int,
  rating numeric(12,5) NOT NULL DEFAULT 0,
  program_rating numeric(12,5),
  program text,
  slot text,
  metric text NOT NULL,
  rating_delta numeric(12,5),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (report_date, channel)
);

CREATE TABLE IF NOT EXISTS nielsen_prime_slots (
  id bigserial PRIMARY KEY,
  report_date date NOT NULL REFERENCES nielsen_reports(report_date) ON DELETE CASCADE,
  time_slot text NOT NULL,
  channel text NOT NULL,
  program text,
  rating numeric(12,5) NOT NULL DEFAULT 0,
  group_type text NOT NULL CHECK (group_type IN ('ENA','경쟁')),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS nielsen_market_top (
  report_date date PRIMARY KEY REFERENCES nielsen_reports(report_date) ON DELETE CASCADE,
  channel text NOT NULL,
  channel_rank int DEFAULT 1,
  channel_rating numeric(12,5),
  program text,
  program_rating numeric(12,5),
  slot text,
  metric text DEFAULT '개인2049',
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_ncd_date ON nielsen_channel_daily(report_date);
CREATE INDEX IF NOT EXISTS idx_nps_date_time ON nielsen_prime_slots(report_date, time_slot);

-- RLS: public read for dashboard (anon key)
ALTER TABLE nielsen_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE nielsen_channel_daily ENABLE ROW LEVEL SECURITY;
ALTER TABLE nielsen_prime_slots ENABLE ROW LEVEL SECURITY;
ALTER TABLE nielsen_market_top ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "public read reports" ON nielsen_reports;
CREATE POLICY "public read reports" ON nielsen_reports FOR SELECT USING (true);
DROP POLICY IF EXISTS "public read channel_daily" ON nielsen_channel_daily;
CREATE POLICY "public read channel_daily" ON nielsen_channel_daily FOR SELECT USING (true);
DROP POLICY IF EXISTS "public read prime_slots" ON nielsen_prime_slots;
CREATE POLICY "public read prime_slots" ON nielsen_prime_slots FOR SELECT USING (true);
DROP POLICY IF EXISTS "public read market_top" ON nielsen_market_top;
CREATE POLICY "public read market_top" ON nielsen_market_top FOR SELECT USING (true);

DELETE FROM nielsen_prime_slots WHERE report_date = '2026-07-13';
DELETE FROM nielsen_channel_daily WHERE report_date = '2026-07-13';
DELETE FROM nielsen_market_top WHERE report_date = '2026-07-13';
DELETE FROM nielsen_reports WHERE report_date = '2026-07-13';
INSERT INTO nielsen_reports (report_date, source_file, note) VALUES ('2026-07-13', '닐슨_채널시청률(260713).xls', 'Nielsen daily import');

DELETE FROM nielsen_prime_slots WHERE report_date = '2026-07-14';
DELETE FROM nielsen_channel_daily WHERE report_date = '2026-07-14';
DELETE FROM nielsen_market_top WHERE report_date = '2026-07-14';
DELETE FROM nielsen_reports WHERE report_date = '2026-07-14';
INSERT INTO nielsen_reports (report_date, source_file, note) VALUES ('2026-07-14', '닐슨_채널시청률(260714).xls', 'Nielsen daily import');

-- channels 2026-07-13
INSERT INTO nielsen_channel_daily (report_date, channel, channel_rank, rating, program_rating, program, slot, metric, rating_delta) VALUES
('2026-07-13', 'ENA', 8, 0.10475, 0.72055, '그대에게드림<본>', '21:59~23:00', '개인2049', NULL),
('2026-07-13', 'ENA Play', 33, 0.02173, 0.10152, '생고생먹바라지투어쯔양몇끼', '24:03~25:25', '개인2049', NULL),
('2026-07-13', 'ENA Drama', 37, 0.0159, 0.10127, '그대에게드림', '23:03~24:03', '개인2049', NULL),
('2026-07-13', 'ENA Story', 79, 0.00414, 0.06111, '인간극장', '20:08~20:41', '개인2049', NULL),
('2026-07-13', 'OLIFE', 37, 0.07907, 0.26035, '세계테마기행', '11:12~12:49', '유료가구', NULL),
('2026-07-13', 'ONCE', 93, 0.0267, 0.1667, '하나뿐인내편', '11:36~12:46', '유료가구', NULL);

INSERT INTO nielsen_market_top (report_date, channel, channel_rank, channel_rating, program, program_rating, slot, metric) VALUES ('2026-07-13', 'MBC', 1, 0.24155, 'MBC뉴스데스크', 1.67304, '19:42~20:47', '개인2049');

-- prime 2026-07-13
INSERT INTO nielsen_prime_slots (report_date, time_slot, channel, program, rating, group_type) VALUES
('2026-07-13', '21:00', 'ENA', '김부장', 0.34342, 'ENA'),
('2026-07-13', '21:00', 'OLIFE', '걸어서세계속으로', 0.2247, 'ENA'),
('2026-07-13', '21:00', 'ONCE', '벌거벗은세계사', 0.03945, 'ENA'),
('2026-07-13', '21:00', 'ENA Play', '나혼자산다', 0.02216, 'ENA'),
('2026-07-13', '21:00', 'ENA Drama', '벌거벗은세계사', 0.01322, 'ENA'),
('2026-07-13', '21:00', 'ENA Story', '안녕하세요', 0.00148, 'ENA'),
('2026-07-13', '21:00', 'tvN', 'TVN월화드라마(내일도출근<본>)', 1.10688, '경쟁'),
('2026-07-13', '21:00', 'MBC', '오은영리포트결혼지옥', 0.94674, '경쟁'),
('2026-07-13', '21:00', 'SBS', '생활의달인', 0.70763, '경쟁'),
('2026-07-13', '21:00', 'KBS1', 'KBS9시뉴스', 0.68305, '경쟁'),
('2026-07-13', '21:00', 'JTBC', '톡파원25시', 0.60752, '경쟁'),
('2026-07-13', '21:00', '채널S', '냉장고를부탁해SINCE2014', 0.42983, '경쟁'),
('2026-07-13', '21:30', 'ENA', '그대에게드림<본>', 0.72055, 'ENA'),
('2026-07-13', '21:30', 'OLIFE', '극한직업', 0.14627, 'ENA'),
('2026-07-13', '21:30', 'ENA Play', '나혼자산다', 0.02216, 'ENA'),
('2026-07-13', '21:30', 'ONCE', '월계수양복점신사들', 0.01233, 'ENA'),
('2026-07-13', '21:30', 'ENA Drama', '생고생먹바라지투어쯔양몇끼', 0.0049, 'ENA'),
('2026-07-13', '21:30', 'ENA Story', '안녕하세요', 0.00148, 'ENA'),
('2026-07-13', '21:30', 'tvN', 'TVN월화드라마(내일도출근<본>)', 1.10688, '경쟁'),
('2026-07-13', '21:30', 'MBC', '오은영리포트결혼지옥', 0.94674, '경쟁'),
('2026-07-13', '21:30', 'SBS', '생활의달인', 0.70763, '경쟁'),
('2026-07-13', '21:30', 'KBS1', 'KBS9시뉴스', 0.68305, '경쟁'),
('2026-07-13', '21:30', 'KBS2', '말자쇼', 0.67781, '경쟁'),
('2026-07-13', '21:30', 'JTBC', '톡파원25시', 0.60752, '경쟁'),
('2026-07-13', '22:00', 'ENA', '그대에게드림<본>', 0.72055, 'ENA'),
('2026-07-13', '22:00', 'OLIFE', '극한직업', 0.14627, 'ENA'),
('2026-07-13', '22:00', 'ENA Play', '나혼자산다', 0.02216, 'ENA'),
('2026-07-13', '22:00', 'ONCE', '월계수양복점신사들', 0.01233, 'ENA'),
('2026-07-13', '22:00', 'ENA Drama', '생고생먹바라지투어쯔양몇끼', 0.0049, 'ENA'),
('2026-07-13', '22:00', 'ENA Story', '안녕하세요', 0.00148, 'ENA'),
('2026-07-13', '22:00', 'MBC', '오은영리포트결혼지옥', 0.94674, '경쟁'),
('2026-07-13', '22:00', 'SBS', '아니근데진짜', 0.91002, '경쟁'),
('2026-07-13', '22:00', 'KBS2', '말자쇼', 0.67781, '경쟁'),
('2026-07-13', '22:00', 'JTBC', '톡파원25시', 0.60752, '경쟁'),
('2026-07-13', '22:00', '채널A', '탐정들의영업비밀', 0.56502, '경쟁'),
('2026-07-13', '22:00', 'KBS1', '여름기획가요무대추억의그룹사운드2', 0.48887, '경쟁'),
('2026-07-13', '22:30', 'ENA', '그대에게드림<본>', 0.72055, 'ENA'),
('2026-07-13', '22:30', 'OLIFE', '극한직업', 0.08191, 'ENA'),
('2026-07-13', '22:30', 'ENA Play', '무한도전', 0.02615, 'ENA'),
('2026-07-13', '22:30', 'ONCE', '월계수양복점신사들', 0.01233, 'ENA'),
('2026-07-13', '22:30', 'ENA Drama', '생고생먹바라지투어쯔양몇끼', 0.0049, 'ENA'),
('2026-07-13', '22:30', 'ENA Story', '부부클리닉사랑과전쟁2', 0, 'ENA'),
('2026-07-13', '22:30', 'MBC', '오은영리포트결혼지옥', 0.94674, '경쟁'),
('2026-07-13', '22:30', 'SBS', '아니근데진짜', 0.91002, '경쟁'),
('2026-07-13', '22:30', 'KBS2', '말자쇼', 0.67781, '경쟁'),
('2026-07-13', '22:30', 'JTBC', '톡파원25시', 0.60752, '경쟁'),
('2026-07-13', '22:30', '채널A', '탐정들의영업비밀', 0.56502, '경쟁'),
('2026-07-13', '22:30', 'KBS1', '여름기획가요무대추억의그룹사운드2', 0.48887, '경쟁'),
('2026-07-13', '23:00', 'ENA', '생고생먹바라지투어쯔양몇끼', 0.15634, 'ENA'),
('2026-07-13', '23:00', 'ENA Drama', '그대에게드림', 0.10127, 'ENA'),
('2026-07-13', '23:00', 'OLIFE', '극한직업', 0.08191, 'ENA'),
('2026-07-13', '23:00', 'ONCE', '월계수양복점신사들', 0.06027, 'ENA'),
('2026-07-13', '23:00', 'ENA Play', '무한도전', 0.02615, 'ENA'),
('2026-07-13', '23:00', 'ENA Story', '부부클리닉사랑과전쟁2', 0, 'ENA'),
('2026-07-13', '23:00', 'SBS', '아니근데진짜', 0.91002, '경쟁'),
('2026-07-13', '23:00', 'KBS2', '말자쇼', 0.67781, '경쟁'),
('2026-07-13', '23:00', 'MBC', '심야괴담회6', 0.61533, '경쟁'),
('2026-07-13', '23:00', '채널A', '탐정들의영업비밀', 0.56502, '경쟁'),
('2026-07-13', '23:00', 'JTBC', 'JTBC토일드라마(아파트<재>)', 0.37377, '경쟁'),
('2026-07-13', '23:00', 'tvN', '벌거벗은세계사<본>', 0.33064, '경쟁');

-- channels 2026-07-14
INSERT INTO nielsen_channel_daily (report_date, channel, channel_rank, rating, program_rating, program, slot, metric, rating_delta) VALUES
('2026-07-14', 'ENA', 9, 0.09224, 0.66933, '그대에게드림<본>', '21:59~23:04', '개인2049', -0.01251),
('2026-07-14', 'ENA Play', 39, 0.02066, 0.13384, '생고생먹바라지투어쯔양몇끼', '18:09~19:30', '개인2049', -0.00107),
('2026-07-14', 'ENA Drama', 28, 0.03783, 0.15194, '무한도전', '18:12~19:34', '개인2049', 0.02193),
('2026-07-14', 'ENA Story', 70, 0.00623, 0.05031, '기막힌이야기실제상황', '16:30~17:38', '개인2049', 0.00209),
('2026-07-14', 'OLIFE', 57, 0.04798, 0.27709, '걸어서세계속으로', '20:28~21:17', '유료가구', -0.03109),
('2026-07-14', 'ONCE', 96, 0.02519, 0.14486, '하나뿐인내편', '18:46~19:56', '유료가구', -0.00151);

INSERT INTO nielsen_market_top (report_date, channel, channel_rank, channel_rating, program, program_rating, slot, metric) VALUES ('2026-07-14', 'SBS', 1, 0.26531, '동상이몽2너는내운명', 1.25426, '22:44~24:06', '개인2049');

-- prime 2026-07-14
INSERT INTO nielsen_prime_slots (report_date, time_slot, channel, program, rating, group_type) VALUES
('2026-07-14', '21:00', 'OLIFE', '걸어서세계속으로', 0.27709, 'ENA'),
('2026-07-14', '21:00', 'ENA', '그대에게드림', 0.16334, 'ENA'),
('2026-07-14', '21:00', 'ONCE', '벌거벗은세계사', 0.06058, 'ENA'),
('2026-07-14', '21:00', 'ENA Play', '황금어장라디오스타', 0.06002, 'ENA'),
('2026-07-14', '21:00', 'ENA Drama', '생고생먹바라지투어쯔양몇끼', 0.03799, 'ENA'),
('2026-07-14', '21:00', 'ENA Story', '안녕하세요', 0.00049, 'ENA'),
('2026-07-14', '21:00', 'KBS1', 'KBS9시뉴스', 1.43065, '경쟁'),
('2026-07-14', '21:00', 'tvN', 'TVN월화드라마(내일도출근<본>)', 1.41583, '경쟁'),
('2026-07-14', '21:00', 'SBS', '산골총각영웅', 1.0617, '경쟁'),
('2026-07-14', '21:00', 'JTBC', '연애전쟁', 0.78401, '경쟁'),
('2026-07-14', '21:00', 'MBC every1', '위대한가이드3', 0.69942, '경쟁'),
('2026-07-14', '21:00', 'MBC', '놀면뭐하니스페셜', 0.60221, '경쟁'),
('2026-07-14', '21:30', 'ENA', '그대에게드림<본>', 0.66933, 'ENA'),
('2026-07-14', '21:30', 'OLIFE', '극한직업', 0.12584, 'ENA'),
('2026-07-14', '21:30', 'ONCE', '벌거벗은세계사', 0.06058, 'ENA'),
('2026-07-14', '21:30', 'ENA Play', '나혼자산다', 0.04716, 'ENA'),
('2026-07-14', '21:30', 'ENA Drama', '벌거벗은세계사', 0.02102, 'ENA'),
('2026-07-14', '21:30', 'ENA Story', '안녕하세요', 0.00049, 'ENA'),
('2026-07-14', '21:30', 'KBS1', 'KBS9시뉴스', 1.43065, '경쟁'),
('2026-07-14', '21:30', 'tvN', 'TVN월화드라마(내일도출근<본>)', 1.41583, '경쟁'),
('2026-07-14', '21:30', 'SBS', '산골총각영웅', 1.0617, '경쟁'),
('2026-07-14', '21:30', 'JTBC', '연애전쟁', 0.78401, '경쟁'),
('2026-07-14', '21:30', 'MBC every1', '위대한가이드3', 0.69942, '경쟁'),
('2026-07-14', '21:30', 'MBC', '놀면뭐하니스페셜', 0.60221, '경쟁'),
('2026-07-14', '22:00', 'ENA', '그대에게드림<본>', 0.66933, 'ENA'),
('2026-07-14', '22:00', 'OLIFE', '극한직업', 0.23541, 'ENA'),
('2026-07-14', '22:00', 'ONCE', '월계수양복점신사들', 0.0512, 'ENA'),
('2026-07-14', '22:00', 'ENA Play', '나혼자산다', 0.04716, 'ENA'),
('2026-07-14', '22:00', 'ENA Drama', '벌거벗은세계사', 0.02102, 'ENA'),
('2026-07-14', '22:00', 'ENA Story', '안녕하세요', 0.00049, 'ENA'),
('2026-07-14', '22:00', 'MBC', 'PD수첩', 1.4356, '경쟁'),
('2026-07-14', '22:00', 'SBS', '산골총각영웅', 1.0617, '경쟁'),
('2026-07-14', '22:00', 'JTBC', '연애전쟁', 0.78401, '경쟁'),
('2026-07-14', '22:00', 'KBS2', '스모킹건', 0.55804, '경쟁'),
('2026-07-14', '22:00', 'tvN', '킬잇스타일크리에이터대전쟁<본>', 0.53467, '경쟁'),
('2026-07-14', '22:00', 'MBC every1', '위대한가이드3<재>', 0.28832, '경쟁'),
('2026-07-14', '22:30', 'ENA', '그대에게드림<본>', 0.66933, 'ENA'),
('2026-07-14', '22:30', 'OLIFE', '극한직업', 0.23541, 'ENA'),
('2026-07-14', '22:30', 'ONCE', '월계수양복점신사들', 0.0512, 'ENA'),
('2026-07-14', '22:30', 'ENA Play', '나혼자산다', 0.04716, 'ENA'),
('2026-07-14', '22:30', 'ENA Drama', '벌거벗은세계사', 0.02102, 'ENA'),
('2026-07-14', '22:30', 'ENA Story', '안녕하세요', 0, 'ENA'),
('2026-07-14', '22:30', 'MBC', 'PD수첩', 1.4356, '경쟁'),
('2026-07-14', '22:30', 'SBS', '동상이몽2너는내운명', 1.25426, '경쟁'),
('2026-07-14', '22:30', 'JTBC', '연애전쟁', 0.78401, '경쟁'),
('2026-07-14', '22:30', 'KBS2', '스모킹건', 0.55804, '경쟁'),
('2026-07-14', '22:30', 'tvN', '킬잇스타일크리에이터대전쟁<본>', 0.53467, '경쟁'),
('2026-07-14', '22:30', 'KBS1', '뉴스라인W', 0.3501, '경쟁'),
('2026-07-14', '23:00', 'ENA', '그대에게드림<본>', 0.66933, 'ENA'),
('2026-07-14', '23:00', 'OLIFE', '극한직업', 0.23541, 'ENA'),
('2026-07-14', '23:00', 'ONCE', '월계수양복점신사들', 0.05219, 'ENA'),
('2026-07-14', '23:00', 'ENA Play', '생고생먹바라지투어쯔양몇끼', 0.0324, 'ENA'),
('2026-07-14', '23:00', 'ENA Drama', '그대에게드림', 0.00856, 'ENA'),
('2026-07-14', '23:00', 'ENA Story', '안녕하세요', 0, 'ENA'),
('2026-07-14', '23:00', 'MBC', 'PD수첩', 1.4356, '경쟁'),
('2026-07-14', '23:00', 'SBS', '동상이몽2너는내운명', 1.25426, '경쟁'),
('2026-07-14', '23:00', 'tvN', '킬잇스타일크리에이터대전쟁<본>', 0.53467, '경쟁'),
('2026-07-14', '23:00', 'JTBC', '냉장고를부탁해SINCE2014<재>', 0.39275, '경쟁'),
('2026-07-14', '23:00', 'KBS1', '뉴스라인W', 0.3501, '경쟁'),
('2026-07-14', '23:00', 'MBC every1', '위대한가이드3<재>', 0.28832, '경쟁');

COMMIT;

SELECT 'channel_daily' t, count(*) FROM nielsen_channel_daily UNION ALL SELECT 'prime', count(*) FROM nielsen_prime_slots UNION ALL SELECT 'market_top', count(*) FROM nielsen_market_top;
