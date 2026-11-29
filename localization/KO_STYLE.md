# 한국어 번역 기준 (초안)

KJournal 한국어판에서 뽑아낸 문체·용어를 Piru에 맞춘 기준입니다. `ko_translations.py`의 모든 항목은 이 기준을 따릅니다.

## 문체

| 구분 | 기준 | 예 |
|---|---|---|
| 버튼·라벨·탭 | 명사형 | 추가 · 취소 · 저장 · 삭제 · 완료 · 수정 · 닫기 · 발현 · 정점 |
| 설명·경고·오류 | 합니다체 | 복용량은 기록되지 않았습니다. · 이 백업은 이 버전의 Piru가 읽지 못하는 형식입니다. |
| 안내·권유 | -하세요 | 메스꺼우면 옆으로 누우세요. · 믿는 사람과 이야기하세요. |
| 수치·단위 | 숫자 + 단위 붙여 쓰기 | 3시간 · 15분 · 2일마다 · 500 mg |
| 인용 부호 | 한국어 “ ” | “요즘 어때요?” · “다시 묻기” |

- 반말은 쓰지 않습니다.
- Piru의 하우스 보이스(죄책감을 주지 않는 기록·모델)를 유지하고, **"위해 감소"라는 표현은 쓰지 않습니다**. 영어 원문이 harm reduction을 언급하는 문장은 뜻을 살려 풀어 씁니다.
- 의학적 조언이 아님을 밝히는 문장은 그대로 살립니다: "의학적 조언이 아닙니다."
- 문장부호는 원문을 따르되, 한국어 문장에는 마침표를 붙입니다. 라벨에는 붙이지 않습니다.

## 용어집

| English | 한국어 | 비고 |
|---|---|---|
| dose / dosage | 복용량 | KJournal 용어 교정표 기준 |
| dose (v.) / log | 기록하다 | |
| entry | 기록 | 개수는 "기록 N개" |
| session | 세션 | |
| experience | 경험 | |
| journal | 저널 | |
| substance | 물질 | |
| library | 라이브러리 | |
| timeline | 타임라인 | |
| onset / come-up / peak / offset / afterglow | 발현 / 상승 / 정점 / 감소 / 잔여 효과 | KJournal 최종 표기 |
| total | 총 지속 시간 | |
| half-life | 반감기 | |
| redose | 재복용 | |
| tolerance | 내성 | |
| cross-tolerance | 교차 내성 | |
| withdrawal | 금단 | |
| interaction | 상호작용 | |
| combination | 조합 | |
| check-in | 체크인 | |
| comedown | 다운 | |
| adherence | 복약 이행 | |
| regimen | 복용 요법 | |
| route | 투여 경로 | |
| oral / sublingual / buccal / intranasal / insufflated / smoked / inhaled / rectal / transdermal / subcutaneous / intramuscular / intravenous | 경구 / 설하 / 볼 점막 / 비강 / 비강 흡입 / 흡연 / 흡입 / 직장 / 경피 / 피하주사 / 근육주사 / 정맥주사 | |
| med / medication | 약 | |
| supplement | 보충제 | |
| inventory / stock | 재고 | |
| skin (UI theme) | 테마 | 앱 꾸미기 |
| tablet / pill / capsule | 정제 / 알약 / 캡슐 | |
| vial / reconstitution | 바이알 / 재구성 | |
| agonist / antagonist / modulator | 작용제 / 길항제 / 조절제 | |
| receptor | 수용체 | |
| potency / binding affinity | 효력 / 결합 친화도 | |
| CNS depressant | 중추신경 억제제 | |
| opioid | 오피오이드 | |
| settings | 설정 | |
| Not medical advice | 의학적 조언이 아닙니다 | |

SSRI, SNRI, MAOI, CYP2D6, GABA-A, NMDA, 5-HT2A 같은 약리 약어는 영문 그대로 둡니다.

## 서식 지정자

- `%@`, `%lld`, `%%`는 원문 개수·순서를 그대로 유지합니다.
- 어순 때문에 순서를 바꿔야 하는 문자열은 `%1$@`, `%2$lld` 위치 지정 형식으로 바꿉니다.
- 한국어에는 복수 변화가 없으므로 `^[%lld dose](inflect: true)` 같은 어형 표시는 값에서 떼고 "복용 %lld회"로 씁니다.
- 영어가 복수 접미사로 쓰는 `%@`("%lld interaction%@ detected")는 한국어에서 붙일 수 없어 값에서 뺍니다.

## 검토용 표본

| English | 한국어 |
|---|---|
| Add | 추가 |
| Done | 완료 |
| Quick Log | 빠른 기록 |
| Journal | 저널 |
| Onset | 발현 |
| Peak | 정점 |
| Offset | 감소 |
| Afterglow | 잔여 효과 |
| Cross-tolerance | 교차 내성 |
| Threshold / Light / Common / Strong / Heavy | 역치 / 낮음 / 보통 / 강함 / 매우 강함 |
| Dose & Duration | 복용량 및 지속 시간 |
| Tolerance is shared by receptor, not by name | 내성은 이름이 아니라 수용체를 따라 공유됩니다 |
| This curve is an estimate, not a measurement | 이 곡선은 측정치가 아니라 추정치입니다 |
| A reminder to have some water if you can. | 가능하면 물을 좀 마시라는 알림입니다. |
| After a break or in a new setting, tolerance drops. A dose that felt fine before can stop your breathing. | 휴지기를 가졌거나 새 환경에 있으면 내성이 떨어집니다. 예전엔 괜찮던 복용량이 호흡을 멈추게 할 수 있습니다. |
| If someone is hard to wake or breathing slowly, call emergency services. | 누군가 깨우기 어렵거나 호흡이 느리다면 응급 서비스에 연락하세요. |
| A record and a model, not medical advice. | 기록이자 모델이며, 의학적 조언이 아닙니다. |
| You don't have to do this alone. Help is one tap away. | 혼자 할 필요 없습니다. 도움은 한 번의 탭 거리에 있습니다. |
| What's happening | 무슨 일이 일어나는지 |
| Nothing active now | 지금 활성인 것 없음 |
| Due now | 지금 복용 |
| Restock · %@ | 재입고 · %@ |
| Range: %@ – %@ %@ | 범위: %@ – %@ %@ |
| Both active %@–%@ (%@ overlap) | 둘 다 활성 %@–%@ (겹침 %@) |

## 남은 것

숫자·기호만 있는 문자열(예: `%@`, `·`, `--`)과 단위(예: `mg`, `mL`, `bpm`), 화학 약어(예: `Cmax`, `LogP`, `SMILES`), 그리고 해외 위기상담·중독상담 기관 이름(예: `Samaritans`, `Giftnotruf`, `Línea de la Vida`)과 데이터 출처 도메인은 번역하지 않고 원문을 둡니다. 카탈로그별로 본앱 156개·위젯 7개·라이브 액티비티 5개·워치 1개가 여기에 해당하며, 한국어 문장이 필요한 키는 남아 있지 않습니다.
