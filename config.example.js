// 1) 이 파일을 config.js 로 복사한 뒤 Supabase 값을 넣으세요.
// 2) index.html 에서 config.js 를 로드합니다.
// Dashboard → Project Settings → API 에서 URL / anon key 확인
window.SUPABASE_CONFIG = {
  url: 'https://YOUR_PROJECT.supabase.co',
  anonKey: 'YOUR_ANON_KEY',
  // true 이면 Supabase에서 로드, false/미설정이면 nielsen_data.js 로컬 데이터 사용
  enabled: false
};