# Hangul-fixer 기여 가이드

기여에 관심을 가져주셔서 감사합니다! 🎉

## 기여 방법

### 1. 호환성 데이터 제보

가장 가치 있는 기여는 환경/앱 호환성 데이터를 추가하는 것입니다.

#### 수집 스크립트 사용

```bash
curl -fsSL https://raw.githubusercontent.com/kernalix7/Hangul-fixer/main/scripts/collect-env-info.sh | bash
```

이 스크립트는 다음 정보를 출력합니다:
- OS, 커널, 디스플레이 서버
- 데스크톱 환경 (DE), GTK/Qt 버전
- 설치된 입력기 및 환경변수
- Wayland 프로토콜 지원 여부

#### 데이터 제출

1. 스크립트를 실행하고 출력을 복사
2. [Issue](../../issues)를 열어 다음 내용 작성:
   - **제목:** `[호환성] 앱이름 - 등급`
   - **본문:** 스크립트 출력 + 앱 정보

예시:
```
앱: Firefox
버전: 135.0
등급: 🏆 Native
비고: text-input-v3로 바로 동작

--- 환경 정보 ---
(스크립트 출력 붙여넣기)
```

### 2. 앱 호환성 테스트 및 제보

앱에서 한글 입력을 테스트하고 다음을 제보해주세요:

| 항목 | 설명 |
|-----|------|
| 앱 이름 | 애플리케이션 이름 |
| 버전 | 테스트한 정확한 버전 |
| 등급 | 🏆 Native / 🥇 Gold / 🥈 Silver / 🥉 Bronze |
| 환경 | OS, 커널, DE |
| 비고 | 문제점이나 우회 방법 |

> 📊 등급 정의와 전체 호환성 테이블은 [COMPATIBILITY.md](COMPATIBILITY.md)를 참조하세요.

### 3. 문서 개선

- 오타 수정, 명확성 개선
- 누락된 정보 추가
- 번역 작업

### 4. 코드 제출

- 스크립트 버그 수정
- `collect-env-info.sh` 개선
- 새로운 유틸리티 스크립트

## Pull Request 가이드라인

1. 저장소 Fork
2. 브랜치 생성: `git checkout -b feature/기능명`
3. 변경사항 작성
4. 충분히 테스트
5. 명확한 커밋 메시지 작성
6. Push 후 Pull Request 생성

## 코드 스타일

### 쉘 스크립트

- `set -euo pipefail` 사용 (strict mode)
- 실패할 수 있는 명령에 `|| true` 추가
- `shellcheck`로 린팅
- 복잡한 로직에 주석 추가

### 마크다운

- 일관된 헤딩 레벨 사용
- 코드 블록에 언어 힌트 포함
- 적절한 줄 길이 유지 (~100자)

## 질문이 있으신가요?

`question` 라벨로 [Issue](../../issues)를 열어주세요.

---

Thank you! 🙏
