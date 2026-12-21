# Fluff

> **make it yours, make it fluffy!**   
> 갤러리 속 최애 사진을 솜인형으로 만들고, 나만의 3D 방에서 함께 지내는 iOS 앱

[**App Store Download**](https://apps.apple.com/kr/app/fluff/id6819594466)

iPhone · iOS 26.4+ · SwiftUI · RealityKit · Vision · 2026 SMVD 사용자경험디자인 II · Team fluff

## AI 활용

### 앱 안의 AI

| 기능 | 기술 | 설명 |
| --- | --- | --- |
| 자동 배경 제거 | Apple Vision `VNGenerateForegroundInstanceMaskRequest` | 사진에서 피사체를 분리해 인형의 윤곽과 앞면으로 사용 |

- 배경 제거는 **기기 안에서** 처리하며, 이를 위해 사진을 서버로 보내지 않습니다.
- 자동 결과가 어긋나면 직접 지우거나 복원할 수 있고, 실패하면 **사진 그대로 쓰기**로 이어갑니다.
- 앱 실행 중에는 생성형 AI나 외부 AI API를 사용하지 않습니다. 인형의 입체 형태는 AI 생성이 아니라 윤곽을 바탕으로 코드가 만드는 메시입니다.

### 제작에 활용한 AI

| 도구 | 맡긴 일 |
| --- | --- |
| Claude Code | 초기 기획·규칙 정리, SwiftUI·RealityKit 구현, 디버깅 |
| Codex | Figma 수정 요청 반영, 화면·동작 개선, 빌드·시뮬레이터 검증, 문서 정리 |
| Figma MCP | 원본 프레임의 문구·치수·상태 확인 |
| 이미지 생성 (imagegen) | 초기 앱 아이콘·스플래시 시안 제작, 현재 아이콘은 이후 교체 ([당시 프롬프트 명세](docs/design-proposals/approved-brand.md)) |

**AI와 작업한 방식**

1. **규칙 먼저 기록하기**: 색상·간격·금지 사항, 실패·권한 거부 상태를 [CLAUDE.md](CLAUDE.md)와 [DESIGN.md](DESIGN.md)에 고정
2. **Figma 링크와 구현 범위를 함께 전달하기**: 원본 화면을 기준으로 작업하고 임시 에셋은 명시
3. **증상을 구체적으로 전달하기**: 실행 환경과 재현 상황을 함께 설명
4. **단계별로 검증하기**: 생성·배치·가구 동작을 나눠 구현하고 실제 화면과 저장 결과 확인

## 핵심 구현

### 디자인 토큰 자동화

Figma의 색상 변수·그라데이션·서체 값과 화면·3D 재질에서 지정한 색상을 [design-tokens.json](design-tokens.json) 한 곳에 정리하고, 스크립트로 Xcode 리소스와 Swift 코드를 생성합니다.

```text
Figma 값 + 화면·3D 색상 → design-tokens.json → sync_color_tokens.py → 색상 에셋 + Swift 코드
```

| 생성 결과 | 내용 |
| --- | --- |
| Asset Catalog | 원본 색상 35개와 호환용 색상을 `colorset`으로 생성 |
| [ColorTokens.swift](Malrang/DesignSystem/ColorTokens.swift) | `Color.rep4.c01`처럼 코드에서 쓰는 색상 접근자 |
| [RepresentativeTokens.swift](Malrang/DesignSystem/RepresentativeTokens.swift) | 그라데이션 9종, 서체 스타일 25종 |
| [AppColorTokens.swift](Malrang/DesignSystem/AppColorTokens.swift) | `AppColor.furniture.headboard`처럼 화면·3D 재질에서 쓰는 색상 288개 |

```sh
python3 scripts/sync_color_tokens.py
```

- 색상 토큰에는 Figma 변수 ID와 사용처를 함께 남겨 원본과 대조할 수 있습니다.
- 생성된 Swift 파일은 직접 고치지 않고 JSON을 수정해 다시 만듭니다.
- 화면·3D 색상도 `appColors`에서 값을 바꾸고 스크립트를 실행하면 코드에 반영됩니다.
- 조명 세기처럼 수치로 계산하는 색과 검수·내보내기 도구의 색은 토큰에 넣지 않았습니다.

### 사진 한 장을 입체 인형으로

```text
사진 선택 → Vision 배경 제거 → 알파 윤곽 추출 → 거리장으로 부풀리기 → 앞·뒤·옆 메시 → RealityKit 인형
```

- 긴 변을 2048px 이하로 줄여 처리합니다.
- 알파값 0.5를 경계로 삼각형을 잘라 사진의 윤곽을 그대로 따라갑니다.
- 가장자리에서 멀수록 두껍게 만들고, 거리값을 부드럽게 다듬어 천에 각진 능선이 생기지 않게 합니다.
- 앞면은 사진, 뒷면과 옆 솔기는 천 재질을 입혀 어느 각도에서도 닫힌 인형으로 보입니다.

관련 코드: [CutoutService](Malrang/Services/CutoutService.swift) · [CutoutSurface](Malrang/Features/Create/CutoutSurface.swift) · [PlushCutoutModel](Malrang/Features/Create/PlushCutoutModel.swift)

### 가구를 피해 걷는 인형

회전한 가구의 외곽을 장애물로 두고, 모서리를 잇는 가시성 그래프에서 침대까지의 최단 경로를 찾습니다. 의자 위처럼 높은 곳에 있는 인형은 먼저 옆으로 내려온 뒤 이동합니다.

관련 코드: [DollWalkArea](Malrang/Features/Room/DollWalkArea.swift) · [DollBedRoute](Malrang/Features/Room/DollBedRoute.swift)

### 시간과 날씨를 따르는 창밖 풍경

시각별 하늘색·햇빛·따뜻함을 연속으로 보간해 새벽부터 밤까지 자연스럽게 바뀝니다. 위치를 허용하면 Open-Meteo의 날씨 코드로 맑음·흐림·비·눈·안개를 반영합니다.

관련 코드: [WindowDayCycle](Malrang/Features/Room/WindowDayCycle.swift) · [WindowWeather](Malrang/Features/Room/WindowWeather.swift)

### 렌더링 성능

- `RealityRenderer`와 `MTKView`로 홈의 프레임 속도를 직접 조절합니다. 대기 30fps, 조작 60fps, 제약 상황에서는 15fps입니다.
- 같은 형상과 재질의 가구 부품은 `MeshInstancesComponent`로 인스턴싱합니다.
- 만들어 둔 3D 모델은 개수와 용량 상한이 있는 캐시에서 복제해 씁니다.
- 빛 번짐 효과는 Metal 컴퓨트 셰이더로 처리합니다.

실제 iPhone 11분 측정(2026-11-10)에서 **CPU 사용량 중앙값이 약 39.8% 감소**했습니다. 발열 상태는 개선 전후 모두 `serious`였습니다. ([측정 리포트](docs/performance-report-2026-11-10.md))

관련 코드: [RoomRenderView](Malrang/Services/RoomRenderView.swift) · [FurnitureInstances](Malrang/Features/Room/FurnitureInstances.swift) · [EntityTemplateCache](Malrang/Features/Room/EntityTemplateCache.swift)

## 기술 구성

| 영역 | 사용 기술 |
| --- | --- |
| 화면·상태 | SwiftUI, Observation, 필요한 곳의 UIKit 래퍼 |
| 3D·AR | RealityKit, ARKit, 절차적 메시, Metal 셰이더 |
| 사진 | PhotosUI, Vision, Core Image |
| 데이터 | SwiftData, UserDefaults, Keychain |
| 계정·영상 | Sign in with Apple, Google Sign-In, YouTube 임베드 플레이어 |
| 날씨 | Core Location, Open-Meteo |
| 소리·햅틱 | AVFoundation, SwiftUI 감각 피드백 |

```text
Malrang/
├── App/            # 진입점, 탭, 앱 상태, 검증 도구
├── DesignSystem/   # 토큰, 서체, 공용 UI
├── Models/         # 인형, 가구, 배치 규칙
├── Features/       # Onboarding, Create, Doll, Squishy, Room,
│                   # Focus, Couch, Ambient, Profile
├── Services/       # 배경 제거, Apple 계정, 렌더링 관리
└── Resources/      # 3D 리소스, 폰트, 효과음
```

## 주요 기능

| 기능 | 내용 |
| --- | --- |
| 인형 만들기 | 토끼·곰·고양이 프리셋 또는 사진 모양 인형, 속재료 4종(샤베트·왁스·슬라임·크런치) |
| 인형과 놀기 | 누르기·쓰다듬기, 햅틱·효과음, 춤 4종, AR 촬영, 공유 |
| 내 방 | 인형 배치, 가구·벽지·바닥재·러그·장식 꾸미기, 가구에 사진 붙이기 |
| 함께하기 | 집중 타이머, YouTube 같이 보기, 재우기, ASMR, 창밖 구경 |
| 인형 성장 | 활동 횟수에 따라 지능·감수성·체력 상승 |

## 기획과 디자인

반복되는 일상과 SNS 피로 속에서, 좋아하는 대상을 가까이 두고 함께 시간을 보내는 작은 즐거움을 제안합니다.

- **대상**: 좋아하는 것들로 일상을 채우는 사람들 (수집 · 꾸미기 · 교감)
- **유저테스트 후 개선**: 조작 방법이 잘 전달되지 않는 문제를 발견해 접근 경로와 상태 표시, 레이아웃을 정리
- **서비스 확장**: 가구를 인형과의 상호작용 요소로 넓히고, 2D 방을 3D로 전환
- **디자인 시스템**: Pretendard, Primary 블루와 Grayscale, 공용 버튼·탭바·다이얼로그·입력창

## 실행 방법

1. iOS 26.4 SDK를 지원하는 Xcode에서 `Malrang.xcodeproj`를 엽니다.
2. Swift Package(GoogleSignIn) 내려받기가 끝날 때까지 기다립니다.
3. 실기기에서는 **Signing & Capabilities → Team**을 본인 계정으로 바꿉니다.
4. iOS 26.4 이상 iPhone 또는 시뮬레이터를 선택하고 **Run**을 누릅니다.

자동 배경 제거와 AR 촬영은 실제 iPhone에서 확인해야 합니다. 로그인 설정은 [Apple 로그인](docs/Apple-sign-in-setup.md), [YouTube 연동](docs/YouTube-setup.md) 문서를 참고하세요.

## 데이터와 권한

- **사진**: 사용자가 고른 사진만 가져오며 전체 앨범 접근을 요청하지 않습니다.
- **카메라**: AR 촬영에만 사용합니다.
- **위치**: 창밖 날씨에만 사용합니다. 위도·경도를 소수점 두 자리로 줄여 Open-Meteo에 전달합니다.
- **저장**: 인형·방은 기기의 SwiftData, 집중 기록은 UserDefaults에 저장합니다.
- **YouTube**: `youtube-nocookie.com` 플레이어를 사용합니다. 재생 시 Google/YouTube와 통신합니다.

## 문서

- [DESIGN.md](DESIGN.md): 색상·서체·간격·컴포넌트 규칙
- [DESIGN-spec.md](DESIGN-spec.md): Figma 상세 치수와 예외
- [ASMR 음원 출처](Malrang/Resources/AmbientAudioSources.md): CC0 녹음과 자체 생성 음원

## Team fluff

| 이름 | 역할 |
| --- | --- |
| 강민서 | UI/UX Design · Visual Design |
| 김지인 | UI/UX Design · Visual Design |
| 김혜지 | UI/UX Design · Visual Design |
| 이나연 | UI/UX Design · App Development |

<img width="1920" height="1080" alt="slide01" src="https://github.com/user-attachments/assets/5ecd0cd3-f10a-4af1-a0ce-9dd79332b48e" />
<img width="1920" height="1080" alt="slide02" src="https://github.com/user-attachments/assets/b9d2d031-650d-4f73-821a-06197c9d6065" />
<img width="1920" height="1080" alt="slide03" src="https://github.com/user-attachments/assets/c3a89340-61fe-40cc-a646-d6837d610e54" />
<img width="1920" height="1080" alt="slide04" src="https://github.com/user-attachments/assets/cd7c3247-7aba-4048-9915-906a6fd7d44e" />
<img width="1920" height="1080" alt="slide05" src="https://github.com/user-attachments/assets/1a0edafa-74fd-4da9-bcbc-d68ad431c77e" />
<img width="1920" height="1080" alt="slide06" src="https://github.com/user-attachments/assets/f04642fd-cccc-46ed-9869-3ae994482fc1" />
<img width="1920" height="1080" alt="slide07" src="https://github.com/user-attachments/assets/56dd58f7-3e70-4ab1-bce6-a56b879710aa" />
<img width="1920" height="1080" alt="slide08" src="https://github.com/user-attachments/assets/0d134f87-1246-4e2a-af4a-813fb25f3954" />
<img width="1920" height="1080" alt="slide09" src="https://github.com/user-attachments/assets/a449f34a-0cb7-44ab-ba60-cfba3505ed69" />
<img width="1920" height="1080" alt="slide10" src="https://github.com/user-attachments/assets/75010812-dec4-4c39-b251-46e477d687a8" />
<img width="1920" height="1080" alt="slide11" src="https://github.com/user-attachments/assets/4f52a87f-e322-440a-958b-40c31ee206f6" />
<img width="1920" height="1080" alt="slide12" src="https://github.com/user-attachments/assets/ede0f441-9bcf-4e04-9bcf-9d70d7f6cb90" />
<img width="1920" height="1080" alt="slide13" src="https://github.com/user-attachments/assets/6cd0d968-611e-4982-a927-db0b38ff32f1" />
<img width="1920" height="1080" alt="slide14" src="https://github.com/user-attachments/assets/462d2ebb-eb59-4553-8aed-266240d44ae0" />
<img width="1920" height="1080" alt="slide15" src="https://github.com/user-attachments/assets/fcb7a6ef-36a9-4561-a8f8-c92bdd480805" />
<img width="1920" height="1080" alt="slide16" src="https://github.com/user-attachments/assets/2f8defc0-3ba6-41e3-b9bd-ecc4ea10faf2" />
<img width="1920" height="1080" alt="slide17" src="https://github.com/user-attachments/assets/bc583534-a806-4ab0-90ab-30aa029b4eec" />
<img width="1920" height="1080" alt="slide18" src="https://github.com/user-attachments/assets/e317ed56-66c2-4272-b1c7-274354b5f107" />
<img width="1920" height="1080" alt="slide19" src="https://github.com/user-attachments/assets/6c19c7f8-07d4-49a4-b124-c9cf57dcde6c" />
<img width="1920" height="1080" alt="slide20" src="https://github.com/user-attachments/assets/192880de-36dd-4e16-a2ee-ff9c706a67e0" />
<img width="1920" height="1080" alt="slide21" src="https://github.com/user-attachments/assets/6886686d-853c-44e0-a877-e978ce2679a9" />
<img width="1920" height="1080" alt="slide22" src="https://github.com/user-attachments/assets/0ca8ecc1-f04c-4bbf-8671-d3b597efe75c" />
<img width="1920" height="1080" alt="slide23" src="https://github.com/user-attachments/assets/442f977f-e2f9-4425-9c35-34d5c6baf27f" />
<img width="1920" height="1080" alt="slide24" src="https://github.com/user-attachments/assets/0f842ba8-8fc4-4cba-a1e7-af5f4284e52c" />
<img width="1920" height="1080" alt="slide25" src="https://github.com/user-attachments/assets/6bc8c7d1-a8db-4b5a-85b0-7134210b032a" />
<img width="1920" height="1080" alt="slide26" src="https://github.com/user-attachments/assets/bf19b6a4-e63b-42a7-9603-1de948c373c3" />
<img width="1920" height="1080" alt="slide27" src="https://github.com/user-attachments/assets/d4d7bf11-a151-4e52-b8a9-a9c1cafdc762" />


