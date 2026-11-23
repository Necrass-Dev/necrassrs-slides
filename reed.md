# Reed: Apollo Compiler가 어긴 GraphQL 스펙과 바로잡은 방식

이 문서는 NecrassRs의 [PR #72](https://github.com/Necrass-Dev/NecrassRs/pull/72), [#73](https://github.com/Necrass-Dev/NecrassRs/pull/73), [#75](https://github.com/Necrass-Dev/NecrassRs/pull/75), [#77](https://github.com/Necrass-Dev/NecrassRs/pull/77)을 바탕으로, Apollo Compiler 1.33.0과 Apollo Parser 0.8.6이 GraphQL 스펙과 어긋났던 부분과 Reed에서 이를 바로잡은 방식을 정리합니다.

## 기준

- Apollo 기준 버전: Apollo Compiler 1.33.0, Apollo Parser 0.8.6
- 릴리스 스펙: [GraphQL September 2025](https://spec.graphql.org/September2025/) (graphql-spec 커밋 `89d93eb`)
- Working Draft: graphql-spec 커밋 [`59bc70a`](https://github.com/graphql/graphql-spec/tree/59bc70ac974b0d5d1e00869f41c06bb3bfc756da)로 고정
- 프로젝트 방침: 릴리스 스펙과 Draft가 다르면 Draft를 따르며, 둘 사이를 전환하는 실행 모드는 두지 않습니다.

## PR별 역할

스펙 수정의 본체는 PR #72~#77 이전에 Apollo 위에 얹어 관리하던 패치입니다. 이 패치는 이슈 [#23](https://github.com/Necrass-Dev/NecrassRs/issues/23), [#24](https://github.com/Necrass-Dev/NecrassRs/issues/24), [#28](https://github.com/Necrass-Dev/NecrassRs/issues/28)에서 만들어졌습니다. 네 PR은 이 패치를 독립 패키지로 옮기고 Apollo 의존을 없앴습니다.

| PR | 내용 |
| --- | --- |
| #72 | 패치된 Apollo Parser 소스로 `reed-parser` 0.1.0을 만들었습니다. 이름 있는 operation의 description을 에러로 처리하거나 빈 selection set을 거부하던 upstream fixture는 스펙에 맞게 기대값을 바꿨습니다. |
| #73 | 패치된 Apollo Compiler 소스로 `reed-compiler` 0.1.0을 만들고 `reed-parser`에 연결했습니다. 순환 기본값 거부는 서브프로세스로 격리해 테스트합니다. |
| #75 | upstream 컴파일러 테스트와 fixture 534개를 되살렸습니다. GraphQL 언어·검증 규칙 테스트는 Reed로 옮겼고, NecrassRs에는 Reed의 검증 에러가 resolver 호출 전에 에러 응답으로 바뀌는지만 확인하는 통합 테스트를 남겼습니다. |
| #77 | NecrassRs 런타임, 빌드 도구, CLI 템플릿, 생성된 consumer를 Reed로 전환했습니다. Apollo vendor 디렉터리와 `[patch.crates-io]` 설정을 지우고, 기존 패치는 출처 기록으로만 보관했습니다. |

## 1. 릴리스 스펙(September 2025) 위반

### 1.1 입력 기본값 순환 (§3.10, InputObjectDefaultValueHasCycle)

Apollo는 다음과 같은 스키마를 유효한 스키마로 받아들였습니다.

```graphql
input Recursive {
  next: Recursive = {}
}

type Query {
  hello(input: Recursive): String
}
```

스펙은 이런 스키마를 검증 단계에서 거부하도록 요구합니다. Apollo에서는 요청을 처리할 때 기본값이 끝없이 펼쳐지다가 프로세스가 abort될 수 있었고, NecrassRs는 `active_defaults` 가드로 이를 따로 막고 있었습니다.

Reed는 필드 기본값 사이의 의존 관계를 그래프로 만들고, 재귀 대신 반복문으로 순회합니다(`validation/input_default.rs`). 순환을 찾으면 스키마 검증 단계에서 필드 위치를 담은 진단을 냅니다. null과 빈 리스트에서는 경로가 끝나고, 유한한 재귀 입력은 계속 유효합니다. 이 검사는 타입 재귀 검사와 별도로 돌아갑니다. Reed로 옮긴 뒤 NecrassRs의 `active_defaults` 가드는 삭제했습니다.

### 1.2 중첩 변수 기본값과 리스트 coercion (§3.10 Input Coercion, §3.11, §6.1.2)

Apollo의 변수 coercion은 변수 기본값 안에 든 입력 필드의 기본값을 적용하지 않았고, 단일 값을 리스트로 감싸는 coercion도 하지 않았습니다. 그래서 NecrassRs가 coercion 결과를 받은 뒤 따로 보정했습니다.

Reed는 변수 기본값과 입력 필드 기본값에도 Apollo에 원래 있던 coercion 경로를 그대로 적용하고, 검증된 scalar 리터럴의 표현은 보존합니다(`resolvers/input_coercion.rs`). 직접 넘긴 JSON 값과 검증된 기본값은 계속 구분해서 처리합니다. NecrassRs 쪽 보정 코드는 지웠고, executor의 필드 인자 coercion은 스펙이 요구하는 부분이라 남겼습니다.

### 1.3 ID와 숫자 (§3.5)

Apollo는 정수 ID 리터럴을 JSON 숫자를 거쳐 처리했기 때문에, 큰 값은 정밀도를 잃을 수 있었습니다. Reed는 검증된 ID 정수 리터럴을 AST 텍스트에서 곧바로 문자열로 바꿉니다. 테스트는 400자리 정수가 변수 기본값, 중첩 입력 필드 기본값, 리스트 안에서 반올림 없이 유지되는지 확인합니다.

이와 함께 JSON 변수로 들어온 `1.0`처럼 소수부가 비어 있는 숫자를 Int로 받는 정규화도 넣었습니다. 이 부분은 스펙 위반을 고쳤다기보다, 정수와 실수를 구분하지 않는 JSON의 특성을 고려한 해석에 가깝습니다. GraphQL 리터럴에서 실수를 Int나 ID 자리에 쓰면 이전과 마찬가지로 에러입니다.

### 1.4 OneOf 입력 객체 (§3.10.1, §4.2)

Apollo 1.33.0에서 빠진 부분은 다음과 같습니다.

- `@oneOf`가 built-in directive로 등록되어 있지 않았습니다.
- OneOf의 필드가 non-null이거나 기본값을 가져도 거부하지 않았습니다.
- 문서 검증과 변수 coercion에서 "non-null 값을 가진 필드가 정확히 하나"라는 조건을 검사하지 않았습니다.
- introspection에 `__Type.isOneOf`가 없었습니다.

Reed는 `@oneOf`를 반복할 수 없는 built-in directive로 등록하고 `INPUT_OBJECT`에만 붙일 수 있게 했습니다. non-null 필드와 모든 기본값(명시적 null 포함)은 스키마 검증에서 거부합니다. 문서 검증은 변수 coercion보다 먼저 중첩 객체와 리스트 원소까지 확인합니다. 그래서 두 번째 필드가 null이거나 정의되지 않은 변수여도 개수 검사에 걸립니다. nullable 변수는 non-null 기본값이 있어도 OneOf 멤버 값으로 쓸 수 없습니다. 변수 coercion에서도 개수와 non-null 여부를 확인한 뒤 선택된 필드를 coercion하고, `isOneOf`를 introspection에 노출합니다.

### 1.5 `@deprecated` (§3.13.3)

Apollo의 built-in 정의에서 `reason`은 `String`이었지만, 스펙은 `String!`입니다. Apollo는 필수 필드 인자, 필수 입력 필드, 필수 directive 인자에 `@deprecated`를 붙여도 받아들였습니다.

Reed는 `reason: String! = "No longer supported"`로 바꾸고, 기본값 없이 필수인 인자와 입력 필드에 붙은 deprecation을 거부합니다. PR #75에서는 이 규칙을 어기던 upstream introspection 샘플도 고쳤습니다.

### 1.6 introspection의 `includeDeprecated`

Apollo의 built-in 스키마에는 `fields(includeDeprecated: Boolean = false)`처럼 nullable 선언이 들어 있었습니다. 릴리스 스펙 §4.2 본문도 이미 non-null로 선언하고 있고, Draft는 부록까지 `Boolean! = false`로 맞췄습니다. Reed는 모든 `includeDeprecated`를 `Boolean! = false`로 바꾸고, null이 들어오면 거부합니다.

### 1.7 실행 정의의 description (§2.3–2.4, §2.8)

Apollo Parser는 이름 있는 operation과 fragment 앞에 붙은 description을 파싱 에러로 처리했습니다. Reed는 파서 문법을 `Description? OperationType Name? ...`으로 넓혔습니다. shorthand operation(`{ ... }`)에 붙은 description은 스펙대로 계속 에러입니다.

### 1.8 유니코드 이스케이프 (§2.10.4)

Apollo는 올바른 surrogate pair와 가변 길이 이스케이프 `\u{...}`를 제대로 해석하지 못했고, lexer가 받아들이는 규칙과 CST가 문자열을 디코딩하는 규칙도 서로 달랐습니다. Reed에서는 lexer와 CST가 같은 디코더를 씁니다. 잘못된 유니코드 scalar 값은 lexical error로 남습니다.

### 1.9 입력 객체 리터럴의 필드 중복 (§5.6.3)

Apollo는 중첩된 custom scalar 리터럴 안이나 스키마 기본값 안에서 같은 필드가 두 번 나오는 경우를 놓쳤습니다. Reed는 리터럴을 재귀적으로 검사합니다.

## 2. Working Draft에서 바뀌었지만 Apollo가 아직 따라가지 못한 부분

아래 항목은 엄밀히 말해 스펙 위반이 아니라 Draft를 아직 구현하지 않은 부분입니다. 프로젝트가 Draft를 우선하기로 했기 때문에 Reed에서 함께 구현했습니다.

### 2.1 빈 selection set (§2.5, §3.12, §5.3.3)

Draft에서는 selection set에 selection이 하나도 없어도 됩니다. Apollo Parser는 이 경우 `expected at least one Selection in Selection Set` 에러를 냈습니다. Reed는 `{}`를 받아들이고, AST에서 빈 selection set과 selection set이 아예 없는 경우를 구분합니다. 객체 타입 필드에는 `{}`라도 selection set이 있어야 하고, scalar와 enum 필드에는 없어야 합니다. PR #75에서는 빈 selection set과 무시되는 쉼표를 함께 담아 에러로 분류되던 upstream fixture를 정상 fixture `0122_empty_selection_set`으로 옮겼습니다.

### 2.2 InputObjectHasUnbreakableCycle (§3.10)

Draft는 "필수 단수 필드만 따지는 순환 규칙"을 OneOf까지 포함하는 `InputObjectHasUnbreakableCycle`로 바꿨습니다. Reed는 경로상의 모든 조상을 따라가며 검사합니다. 일반 입력 객체는 필수 단수 필드가 모두 끝나야 하고, OneOf는 유한하게 끝나는 대안이 하나만 있으면 됩니다. scalar, enum, 리스트, 선택 필드를 지나는 간선에서는 경로가 끝날 수 있습니다. 이 규칙은 1.1의 기본값 순환 규칙과 별개입니다.

### 2.3 directive 정의와 확장 (§3.13, §3.13.6)

Reed는 Draft에 맞춰 다음을 지원합니다.

- directive 정의 자체에 상수 directive를 붙이는 문법
- `DIRECTIVE_DEFINITION` 위치
- 이미 정의된 directive만 대상으로 하는 directive extension. 반복할 수 없는 directive가 중복해서 붙거나, directive끼리 직접 또는 간접으로 순환하면 거부합니다.

### 2.4 directive deprecation (§3.13.3, §4.2.1, §4.2.6)

Reed에서는 directive에 `@deprecated`를 붙일 수 있습니다. `__Schema.directives(includeDeprecated: Boolean! = false)`가 deprecated directive를 걸러내고, `__Directive`는 `isDeprecated`와 `deprecationReason`을 노출합니다. introspection의 위치 목록에는 `DIRECTIVE_DEFINITION`이 들어갑니다.

### 2.5 기본값의 타입 호환성 (§3.6)

Apollo는 인자 타입과 맞지 않는 기본값을 받아들였습니다. Reed는 필드 인자의 기본값을 Draft 규칙대로 검사하고, 입력 필드와 directive 인자의 기본값에도 같은 검사를 적용합니다. 비어 있는 OneOf 기본값도 이 단계에서 거부합니다.

## 3. 테스트 소유권

PR #75 이후 GraphQL 언어, 파싱, 스키마와 문서 검증, introspection, 입력·변수 coercion 테스트는 Reed가 맡습니다. NecrassRs는 요청 선택, 에러 응답 변환, resolver를 호출하지 않는 것, 실행, 생성된 consumer, Cargo 연동, 파일 시스템 동작만 테스트합니다. 진단 메시지와 위치를 정확히 확인하는 일은 Reed가 맡고, NecrassRs는 응답의 형태만 확인합니다.

## 근거와 한계

- 이 문서는 PR #77 머지 커밋 `5215e2f` 시점의 `archives/apollo-compiler.md`, `archives/specs.md`, `archives/patches/apollo-compiler-1.33.0.patch`, `archives/patches/apollo-parser-0.8.6.patch`를 근거로 합니다. 현재 main 브랜치에서는 `archives` 기록이 삭제되었습니다.
- built-in 스키마 변경(`includeDeprecated`, `isOneOf`, `@deprecated(reason: String!)`, `DIRECTIVE_DEFINITION`, `@oneOf`)과 파서 문법 변경(operation description, 빈 selection set)은 패치 diff에서 직접 확인했습니다. 나머지 항목은 프로젝트 기록과 기록된 테스트 이름에 기대고 있습니다.
- 수정 전 Apollo 1.33.0에서 각 위반을 다시 재현해 보지는 않았습니다. 1.33.0 이후 upstream Apollo가 일부를 고쳤는지도 확인하지 않았으므로, 발표에서는 "Apollo Compiler 1.33.0 기준"이라고 밝혀야 합니다.
