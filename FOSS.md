---
제출자: 김현서
세션 유형: 라이트닝 토크
트랙: 개발 언어 및 툴체인(Programming Languages & Tooling)
언어: 한국어
소요 시간: 00:05
행사: FOSS for All Conference 2026 (2026-11-28)
---

# NecrassRs를 소개합니다

## 발표 요약

SDL을 고치면 Rust 코드가 따라오는 스키마 퍼스트 Rust GraphQL 프레임워크 [NecrassRs](https://necrass.rs)로 무엇을 할 수 있는지 5분 안에 보여 드립니다.

## 발표 개요

### 1. NecrassRs로 할 수 있는 것 — 2분 30초

- GraphQL API의 계약을 Rust 코드가 아닌 SDL(`.graphql`)로 먼저 정의하고, Rust는 그 계약을 구현
- `cargo build` 한 번으로 SDL 검증과 Rust 계약 생성: 코드 생성에 별도 명령이나 CLI가 필요 없음
- GraphQL over HTTP 요청 처리와 GraphiQL 제공
- OpenTelemetry로 GraphQL 실행 추적
- Axum·Actix Web 어댑터를 지원하며, 실행 코어와 분리되어 있어 다른 백엔드 웹 프레임워크도 어댑터를 추가해 확장 가능
- 구성: GraphQL 실행과 네트워크 레이어를 맡는 NecrassRs, GraphQL 파싱과 검증을 맡는 Reed

### 2. 데모: necrass.rs 스크롤 시연 — 1분

[necrass.rs](https://necrass.rs)를 열어 둔 상태에서 "Scroll to see it happen" 섹션을 스크롤하며 시연합니다.

1. Define: `schema.graphql`의 `hello(name: String!)`와 이를 구현한 `resolvers.rs`
2. Evolve: SDL에 `version: String!` 필드 추가
3. Build: `cargo build` 뒤 기존 `hello` 구현은 그대로 남고, `version`에는 `unimplemented!()` 골격이 새로 생김

→ 생성기가 소유하는 계약 코드는 매번 다시 생성되고, 사용자가 쓴 리졸버 구현은 보존됨

### 3. 시작하기 — 30초

```sh
cargo install necrassrs-cli --locked
necrass init examples
cd examples && cargo run
```

- `necrass init examples`는 `examples` 디렉터리에 네크라스 프로젝트를 만듦.
- `necrass init`은 새 프로젝트를 만들 때만 쓰는 도구이고, 이후 코드 생성은 `cargo`가 맡음

### 4. 마무리 — 30초

- 많은 관심과 기여, 사용 부탁드립니다!
- 홈페이지: [necrass.rs](https://necrass.rs)
