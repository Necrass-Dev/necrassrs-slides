#import "@preview/ling:0.1.0": *
#import "@preview/touying:0.7.4": *

#let mode = sys.inputs.at("mode", default: "serif")
#let handout = sys.inputs.at("handout", default: "false") == "true"

#let necrass-purple = rgb("#603BE4")
#let reed-orange = rgb("#F5A33D")

#show: ling-theme.with(
  mode: mode,
  accent: necrass-purple,
  title: [NecrassRs를 소개합니다],
  author: [김현서(개발곰, dodok8)],
  institution: [FOSS for All Conference 2026],
  date: datetime(year: 2026, month: 11, day: 28),
  logo: image("assets/necrassrs.svg", width: 4.5cm),
  config-common(
    handout: handout,
    zero-margin-header: false,
    zero-margin-footer: false,
  ),
  config-page(margin: (top: 5.5em, bottom: 1.8em, x: 2.2em)),
)

#show raw.where(block: false): set text(size: 1.25em)
#show raw.where(block: true): set text(size: 1.5em)

#title-slide()

== 구성

#slide(composer: (1fr, 1fr))[
  #align(center)[
    #image("assets/necrassrs.svg", width: 5cm)
    #text(size: 30pt, fill: necrass-purple)[*NecrassRs*]
    #v(.3em)
    GraphQL 실행과\ 네트워크 레이어
  ]
][
  #align(center)[
    #image("assets/reed.svg", width: 5cm)
    #text(size: 30pt, fill: reed-orange.darken(25%))[*Reed*]
    #v(.3em)
    GraphQL 파싱과 검증
  ]
]

== SDL이 계약의 원본

- GraphQL API의 계약을 Rust 코드가 아닌 SDL(`.graphql`)로 먼저 정의하고, Rust는 그 계약을 구현
- `cargo build` 한 번으로 SDL 검증과 Rust 계약 생성: 코드 생성에 별도 명령이나 CLI가 필요 없음

#v(1fr)

#let step(body) = box(
  stroke: 1pt + necrass-purple,
  inset: (x: .8em, y: .5em),
  body,
)
#align(center)[
  #step[`schema.graphql`]
  #h(.5em) → #h(.5em)
  #step[`cargo build`]
  #h(.5em) → #h(.5em)
  #step[Rust 계약 + 리졸버 구현]
]

#v(1fr)

== 서버에 붙이기

- GraphQL over HTTP 요청 처리와 GraphiQL 제공
- OpenTelemetry로 GraphQL 실행 추적
- Axum·Actix Web 어댑터를 지원하며, 실행 코어와 분리되어 있어 다른 백엔드 웹 프레임워크도 어댑터를 추가해 확장 가능

== 데모

#align(center + horizon)[
  #text(size: 54pt)[#link("https://necrass.rs")[necrass.rs]]
]


== 시작하기

```sh
cargo install necrassrs-cli --locked
necrass init examples
cd examples && cargo run
```


#focus-slide[
  #align(center)[
    #stack(
      dir: ltr,
      spacing: 1.5cm,
      image("assets/necrassrs.svg", width: 4.5cm),
      image("assets/reed.svg", width: 4.5cm),
    )
    #v(.6em)
    많은 관심과 기여, 사용 부탁드립니다!
    #v(.4em)
    #text(size: 28pt)[#link("https://necrass.rs")[necrass.rs]]
  ]
]
