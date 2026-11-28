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

== SDL이 계약의 원본

- GraphQL은 프엔과 백엔이 서로 하려는 일을 공통적으로 알고 있을 때 제일 효율적이며, 이를 표현하기 위한 언어로 `.graphql` SDL 이 존재한다.
- `cargo build` 중 `build.rs`: SDL 검증과 Rust 계약 생성

#v(1fr)

#let step(body) = box(
  stroke: 1pt + necrass-purple,
  inset: (x: .8em, y: .5em),
  body,
)
#align(center)[
  #step[`schema.graphql`]
  #h(.5em) → #h(.5em)
  #step[`build.rs`]
  #h(.5em) → #h(.5em)
  #step[Rust 계약 + 리졸버 구현]
]

#v(1fr)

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
    GraphQL 값 계산\ 파싱과 검증
  ]
]

== 서버에 붙이기

- Axum·Actix Web 어댑터를 지원하며, 실행 코어와 분리되어 있어 다른 백엔드 웹 프레임워크도 어댑터를 추가해 확장 가능
- OpenTelemetry로 GraphQL 실행 추적

== 데모

#align(center + horizon)[
  #text(size: 54pt)[#link("https://necrass.rs")[necrass.rs]]
]


== 시작하기

```sh
cargo install necrassrs-cli --locked
necrass init my-api
cd my-api && cargo run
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
    많은 관심 부탁드립니다!
    #v(.4em)
    #text(size: 28pt)[#link("https://necrass.rs")[necrass.rs]]
  ]
]
