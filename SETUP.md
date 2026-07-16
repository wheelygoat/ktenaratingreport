# skyTV / ENA 시청률 대시보드 — 설정 & 배포 가이드

대시보드는 이미 **로컬 데이터(`nielsen_data.js`)** 로 바로 열 수 있습니다.  
아래는 **Supabase 연동**과 **웹 배포**를 위해 **직접 해주셔야 하는 단계**입니다.

---

## 지금 바로 확인 (구현 완료)

1. 폴더에서 `index.html`을 브라우저로 엽니다.  
   - 또는 터미널에서: `npx --yes serve .` 후 안내된 주소로 접속
2. 기본 날짜는 **2026-07-14(당일)**, 전일비는 **07-13** 대비입니다.
3. 상단 배지가 `로컬(nielsen_data.js)` 이면 로컬 데이터를 쓰는 중입니다.
4. 날짜를 07-13으로 바꾸면 전일 화면으로 전환됩니다.

---

## 1단계. Supabase 프로젝트 만들기 (직접)

1. [https://supabase.com](https://supabase.com) 가입 / 로그인
2. **New project** 생성 (리전: Northeast Asia / Seoul 권장)
3. DB 비밀번호를 안전한 곳에 저장
4. 프로젝트가 Ready 될 때까지 대기

---

## 2단계. 테이블 + 데이터 업로드 (직접)

1. Supabase 대시보드 → **SQL Editor** → **New query**
2. 로컬 파일 `supabase/seed_nielsen_0713_0714.sql` 전체 내용을 복사해 붙여넣기
3. **Run** 실행
4. 성공하면 Table Editor에서 아래 테이블이 보여야 합니다.
   - `nielsen_reports`
   - `nielsen_channel_daily` (6채널 × 2일)
   - `nielsen_prime_slots`
   - `nielsen_market_top`

> 같은 SQL을 다시 실행해도 해당 날짜 데이터를 지우고 다시 넣도록 되어 있습니다.

---

## 3단계. API 키를 대시보드에 연결 (직접)

1. Supabase → **Project Settings** → **API**
2. 복사할 값
   - **Project URL**
   - **anon public** key (service_role 키는 절대 프론트에 넣지 마세요)
3. 프로젝트 폴더에서 `config.example.js`를 `config.js`로 복사
4. `config.js`를 열어 아래처럼 수정:

```js
window.SUPABASE_CONFIG = {
  url: 'https://xxxxxxxx.supabase.co',   // Project URL
  anonKey: 'eyJhbGciOi...',              // anon public key
  enabled: true                          // false → 로컬만 사용
};
```

5. `index.html`을 새로고침하면 상단 배지가 **Supabase**로 바뀝니다.  
   - 안 바뀌면: 브라우저 개발자도구(F12) Console 오류 확인, `enabled: true` / URL / 키 재확인

---

## 4단계. 매일 새 닐슨 파일 넣는 방법

### A. 임시 (엑셀 업로드)

대시보드 하단 **Excel 업로드**로 `닐슨_채널시청률(YYMMDD).xls`를 올리면 당일 화면이 갱신됩니다.  
(브라우저 세션용 — 새로고침하면 로컬/DB 데이터로 돌아갑니다.)

### B. 정식 (Supabase에 적재) — 권장

1. 새 xls를 받으면 로컬에서 JSON/SQL을 다시 생성하거나, SQL Editor에 INSERT를 추가합니다.
2. **당일 + 전일**이 모두 DB에 있어야 전일비(Δ)가 정확합니다.
3. 배포된 사이트는 `config.js`의 Supabase만 보면 되므로, DB만 업데이트하면 됩니다.

---

## 5단계. Vercel 배포 (직접)

배포용 설정 파일은 이미 준비되어 있습니다 (`vercel.json`, `package.json`, `scripts/write-config.js`).

### A. GitHub에 올리기

1. GitHub에 새 저장소 생성
2. 이 폴더를 push  
   - `config.js`는 `.gitignore`라 **올라가지 않습니다** (정상)
   - `nielsen_data.js`, `index.html` 등은 포함되어야 합니다

```bash
git init
git add .
git commit -m "KT ENA daily briefing dashboard"
git branch -M main
git remote add origin https://github.com/YOUR_ID/YOUR_REPO.git
git push -u origin main
```

### B. Vercel 연결

1. [https://vercel.com](https://vercel.com) 로그인 (GitHub 연동)
2. **Add New… → Project** → 방금 올린 저장소 Import
3. Framework Preset: **Other** (자동이면 그대로)
4. Build Command: `npm run build` (vercel.json에 이미 있음)
5. Output Directory: `.`
6. **Environment Variables** 추가 후 Deploy:

| Name | Value |
|------|--------|
| `SUPABASE_URL` | `https://ahmhrbcdtluhjhzgqxgy.supabase.co` |
| `SUPABASE_ANON_KEY` | Supabase anon public 키 |
| `SUPABASE_ENABLED` | `true` |

7. Deploy 완료 후 나온 URL로 접속 → 배지가 **Supabase**이면 성공

### C. 이후 업데이트

- 코드 수정 후 `git push` → Vercel이 자동 재배포
- 닐슨 데이터만 바꿀 때: Supabase SQL만 업데이트하면 배포 사이트에 반영 (재배포 불필요)
- 로컬 `nielsen_data.js`만 바꾼 경우: push 후 재배포 필요

### (대안) Git 없이 바로 올리기

Vercel CLI:

```bash
npx vercel
```

로컬 `config.js`가 있으면 그대로 포함될 수 있습니다. 팀 공유·자동배포에는 GitHub 연동을 권장합니다.

---

## 구현이 끝난 것 / 직접 할 것 요약

| 구분 | 내용 |
|------|------|
| ✅ 구현됨 | 0713·0714 파싱, 전일비, KPI/채널/프라임 차트, 로컬 데이터 로드 |
| ✅ 구현됨 | Supabase 스키마·시드 SQL, 대시보드 DB 로드 코드 |
| ✅ 구현됨 | 엑셀 업로드 파서 (혼합지표: 2049 / 유료가구) |
| 👤 직접 | Supabase 프로젝트 생성 + SQL 실행 |
| 👤 직접 | `config.js`에 URL/anon 키 입력, `enabled: true` |
| 👤 직접 | Vercel/Netlify 등 배포 + 배포용 config 설정 |
| 👤 직접 | 이후 일자 닐슨 파일을 매일 DB에 추가 |

---

## 문제 해결

| 증상 | 확인 |
|------|------|
| 배지가 계속 로컬 | `config.js`의 `enabled`가 `true`인지, URL/키 오타 |
| Supabase 오류 | SQL 시드 실행 여부, RLS SELECT 정책 존재 여부 |
| CORS / 로드 실패 | `file://` 대신 `npx serve .` 로 HTTP 접속 |
| 전일비 0 | 전일(`report_date - 1일`) 행이 DB/로컬에 있는지 |
