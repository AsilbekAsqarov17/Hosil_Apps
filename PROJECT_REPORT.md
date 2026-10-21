# Hosil Ecosystem — Project Scan Report (v2)

**Repository:** `Hosil` (`origin` → `https://github.com/AsilbekAsqarov17/Hosil_Apps.git`)
**Version:** `0.1.0-SNAPSHOT`
**Scan date:** 2026-10-17 21:10
**VCS state:** branch `master`, **0 commits** — everything remains untracked working-tree content.

> **v2** — supersedes the initial scan of the same day. 51 files changed in the two hours between scans (326 files / 43,523 lines, up from 295 / 39,874). The most severe findings from v1 have been remediated. See §13 for the full delta.

---

## 1. Executive Summary

Hosil is an **agribusiness platform for Uzbekistan** unifying farm operations, produce commerce and freight logistics on one shared identity + data platform. It is a polyglot monorepo: a **Java 21 / Spring Boot 3.3.4 modular monolith** (the substantive asset), three Flutter clients, a shared Flutter design system, local PostgreSQL 16 infrastructure, a documented-but-unbuilt Python AI boundary, and a documentation tree that remains far more thorough than the code.

**Headline assessment:**

| Dimension | Status | Δ |
| :--- | :--- | :--- |
| Documentation & architecture | **Excellent** — ~11.4k lines, ADRs, decision register, ERDs, OpenAPI | ↑ |
| Backend implementation | **Strong** — 193 classes, 28 entities, 69 endpoints, real concurrency control | ↑ |
| Test coverage | **Good** — 184 backend tests, 22 Dart tests; **default `mvn test` now green** | ↑↑ |
| Module discipline | **Very good** — Modulith boundaries declared *and machine-verified* | = |
| Security posture | **Much improved** — admin locked down, TTL fixed, secrets decoupled + validated | ↑↑ |
| Delivery / CI | **Good** — GitHub Actions with 3 jobs; **but 2 known CI-breaking defects** | ↑↑ |
| Flutter apps | **Early but real** — one app genuinely wired to the live backend; 0 auth | ↑ |
| Payments / reputation / AI | **Not implemented** — deliberately, blocked on unresolved decisions | = |
| Git hygiene | **Unchanged and still the top risk** — 0 commits, no LICENSE | ↓ |

**Biggest remaining risk:** the repository still has **never been committed**. All 326 files live in one working tree with no history, no remote backup, and no LICENSE — even though CI is now configured that nothing has yet run.

**Second-biggest:** the new `flutter-verify` CI job will fail on its first run for two concrete, verified reasons (§11.1).

---

## 2. Repository Shape & Size

```
Hosil/
├── README.md                       104 lines
├── verify_links.ps1                  37 lines   Markdown link checker (passes)
├── .gitignore                        46 lines
├── PROJECT_REPORT.md                          ← this file
├── .github/workflows/ci.yml         120 lines   ← NEW
├── apps/
│   ├── hosil_bozor/                 6 src + 2 test files   ← RESTRUCTURED
│   ├── hosil_farm/                  4 src files            ← RESTRUCTURED
│   └── hosil_logistika/             4 src files            ← RESTRUCTURED
├── packages/flutter/
│   ├── hosil_design_system/         11 src files            ← +4 components
│   ├── hosil_api_client/            1 src (409 L) + 1 test  ← hardened
│   └── hosil_shared_models/         8 src + 1 test         ← +5 models
├── backend/
│   ├── pom.xml                      187 lines   ← +surefire excludes, postgres-it profile
│   ├── src/main/java               193 files / 12,260 lines
│   ├── src/test/java                23 files /  8,613 lines ← +3 test classes
│   └── src/main/resources/db/migration/  15 SQL files / 30 tables  ← +V15
├── infra/                           docker-compose.yml, .env.example
├── services/farm_ai/README.md       26 lines   documented-only boundary
└── docs/                            28 .md + 1 .yaml + 10 .svg
```

### Metrics (excluding `.git/`, `backend/target/`)

| Metric | v2 | v1 | Δ |
| :--- | ---: | ---: | ---: |
| Total files | 326 | 295 | +31 |
| Total lines | 43,523 | 39,874 | +3,649 |
| Java main | 193 / 12,260 | 192 / 12,128 | +1 |
| Java test | 23 / 8,613 | 20 / 8,273 | +3 |
| Dart | **40 / 3,857** | 16 / 1,262 | **+24 / +2,595** |
| SQL | 15 / 1,043 | 14 / 1,008 | +1 |
| Markdown | 28 / 11,388 | 27 / 10,970 | +1 |
| Backend tests (surefire) | **184** | 166 | +18 |
| Dart tests | **22** | 0 | +22 |
| CI workflows | 1 | 0 | +1 |

---

## 3. Architecture

### 3.1 Module graph (Spring Modulith, machine-verified)

```
admin ────────► reputation ──► logistics ──► marketplace ──► farm ──► identity
                                       └────────────┴──────────┘
all modules ──► common::error, common::security   (@NamedInterface)
```

| Module | Files | domain | repo | service | web | LOC |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: |
| `marketplace` | 72 | 13 | 13 | 10 | 31 | 5,999 |
| `farm` | 48 | 6 | 6 | 7 | 25 | 2,704 |
| `identity` | 32 | 7 | 7 | 3 | 10 | 1,638 |
| `logistics` | 18 | 2 | 2 | 1 | 12 | 1,228 |
| `common` | 19 | – | – | – | – | ~575 |
| `admin` | 2 | 0 | 0 | 0 | 1 | 29 |
| `reputation` | 1 | 0 | 0 | 0 | 0 | 0 |
| root | 1 | – | – | – | – | 30 |

`common` grew by one class (`SecuritySecretValidator`). **Module isolation remains genuinely clean** — no module touches another module's entity; communication is via `FarmHarvestBridge`, `MarketplaceOrderBridge`, and the `IdentityLookupService` record-returning facade.

### 3.2 Business flows

The marketplace hosts **two flows over one `orders` table**, discriminated by `order_flow_type`:

1. **Harvest** (`HARVEST_PURCHASE_REQUEST`): batch → allocation ledger → listing → RFQ inquiry → counter-offers → agreement → order → reservation
2. **Agricultural input** (`INPUT_DIRECT_CHECKOUT`): admin catalog → category-scoped allowed units → supplier offers → direct checkout → reservation

Both share `InventoryReservationEntity` (XOR DB CHECK between `harvest_listing_id` and `seller_offer_id`) and are drained by one expiry worker.

### 3.3 Persistence

28 JPA entities → 28 tables; 30 `CREATE TABLE` across **15** migrations. Conservation invariants enforced at three layers: row-level DB `CHECK`, pessimistic `SELECT … FOR UPDATE` across 5 repositories with a documented 4-level lock hierarchy, and CAS transitions for exactly-once reservation release.

---

## 4. Backend

### 4.1 API surface

16 `@RestController` + 1 `@Controller`, **69 endpoint mappings** under `/api/v1`. The `docs/api/openapi-v1.yaml` spec (52 paths / 69 operationIds) still matches the implementation **path-for-path**.

### 4.2 Security — substantially hardened

| v1 finding | v2 status |
| :--- | :--- |
| 🔴 `/admin/** permitAll`, chain ends `anyRequest().permitAll()` | ✅ **Fixed.** `SecurityConfig:92` → `.requestMatchers("/admin", "/admin/**").hasAnyRole("ADMIN","ADMINISTRATOR","ADMIN_OPERATOR","ADMIN_SUPERVISOR")`; `:93` → `.anyRequest().denyAll()`; JWT filter added to chain #2 |
| 🔴 Admin served at site root `/` | ✅ **Fixed.** Now `@GetMapping({"/admin","/admin/dashboard"})` only |
| 🟠 JWT default TTL 86400 s | ✅ **Fixed.** `application.yml:43` now `900`; `.env.example` too |
| 🟠 OTP secret defaults to JWT secret | ✅ **Fixed.** OTP secret has its own default; new `SecuritySecretValidator` **fails startup in prod** if either secret is blank, default, <32 chars, or the two are equal |
| 🟠 `resendAfterSeconds` never enforced | ✅ **Fixed.** `OtpService:84` enforces the 60 s cooldown and returns a computed `Retry-After` |
| 🟠 No CORS | ❌ **Still absent** — 0 `@CrossOrigin` / `CorsConfigurationSource` / `addCorsMappings` |
| 🟠 No method security | ❌ **Still absent** — 0 `@PreAuthorize` / `@Secured`; controllers still call `principal.hasRole("…")` with 5 different admin role vocabularies |
| 🟠 Malformed JSON → 500 | ✅ **Fixed.** `HttpMessageNotReadableException` now handled → 400 |
| 🟠 Constraint violation → 500 | ❌ **Still open.** `DataIntegrityViolationException` unhandled → 500 instead of 409 |
| `traceId` always null | ❌ Still null; `correlationId` also dropped by the Dart client |

**New test coverage for security:** `AdminSecurityIntegrationTests` (6 cases — unauthenticated 401 on `/admin` and `/admin/dashboard`, non-admin 403, admin 200), `SecuritySecretValidatorTests` (6 cases), `ErrorEnvelopeContractTests` (5 cases).

### 4.3 Error envelope — resolved with a dual-shape design

`ErrorEnvelope` is now a record emitting **both** shapes simultaneously (`@JsonInclude(NON_NULL)`):

```json
{ "code":"...", "message":"...", "details":[...], "timestamp":"...", "path":"...",
  "error": { "code":"...", "message":"...", "details":[...], "timestamp":"...",
             "path":"...", "correlationId":null } }
```

`ErrorEnvelopeContractTests` asserts both `$.code` and `$.error.code` for 400/401/403/409. `hosil_api_client.dart` parses with correct precedence: nested `$.error.*` first, flat `$.*` second, defaults third — applied per field, so a partial nested object degrades gracefully.

This closes the v1 "error-envelope contract drift" finding. Two residual gaps: `correlationId`/`traceId` are never populated server-side nor read client-side, and `details` stays `List<String>` rather than the spec's `[{field, rejectedValue, message}]`.

### 4.4 ⚠️ JPA ↔ DDL divergences — still open

No `V16` reconciliation migration was added. Hibernate's `validate` does not compare `VARCHAR` widths, so these still pass startup and fail at runtime:

| Column | Entity | DDL |
| :--- | :--- | :--- |
| `harvest_listings.region` | `length = 100` (`HarvestListingEntity:78`) | `VARCHAR(50)` (V3:63, never altered) |
| `harvest_batches.quality_grade` | `length = 30` | `VARCHAR(25)` (V2:137) |
| `farm_activities.activity_type` | `length = 50` | `VARCHAR(30)` (V2:107) |

### 4.5 Bootstrap gap — closed ✅

v1's 🔴 "`category_allowed_units` is never seeded ⇒ every offer/product creation fails on a fresh DB" is fixed by **`V15__seed_category_allowed_units_and_harvest.sql`**, which idempotently seeds 4 root categories (HARVEST: KG/TON/PIECE/BAG_50KG; FERTILIZER: KG/TON/BAG_50KG/LITER; SEEDS: KG/TON/BAG_50KG/PIECE; MACHINERY: PIECE) with `ON CONFLICT DO NOTHING`. `LocalPostgresFlywayValidationTests:259-285` asserts the resulting counts.

### 4.6 ⚠️ Still empty / unreachable

| Area | Status |
| :--- | :--- |
| `reputation` module | **Still empty** — `package-info.java` only, zero classes/tables/endpoints/tests |
| Admin panel | Counters still **hard-coded** (`4 / 12 / 3 / 2`); no moderation queues, no audit log, no login form (JWT via header instead) |
| Payments | Still absent by design (`DEC-007` unresolved); `PICKED_UP` still fail-closed for order-linked shipments |
| Order fulfillment tail | `orders.completed_at` still never written; no transition *into* `READY_FOR_DISPATCH`/`IN_TRANSIT`/`COMPLETED`/`DISPUTED` |
| `units_of_measure` | Table seeded but **still no JPA mapping**; unit codes remain hard-coded string literals |
| `crop_catalog` | Still orphaned |
| Carrier quotes / delivery proofs | Still advertised in `backend/README.md:17` but do not exist |
| `harvest_allocations.status` | Still always `ACTIVE`; `RELEASED`/`FULFILLED` unreachable |
| `IdentityLookupService.upsertCarrierProfile` | Still dead code that *would* permit self-granting `VERIFIED` |
| Zero `enum` declarations in the entire Java codebase | Unchanged — ~60 state-machine string literals remain |

### 4.7 Code-quality debt (carried forward, unaddressed)

- `WholesaleOrderService` — 676 lines, 9 collaborators, `@Value` **field** injection (unlike every other service), `cancelOrder` contains a 60-line structural clone with mismatched indentation
- `LogisticsShipmentService.createShipmentRequest` — a single 210-line method
- `InventoryReservationExpiryService.processSingleExpiredReservation` — a 180-line lambda with two ~90-line near-duplicate branches; its lock-order comment contradicts the code
- N+1 / full-table-load defects: `CatalogDiscoveryService.listProducts` (3 queries per row + `categoryRepository.findAll()`), `SellerOfferService.getMyOffers` (loads whole catalog), `WholesaleOrderService.listMyOrders` (N+1). Still **zero** `@EntityGraph`, `JOIN FETCH`, or `@Index` declarations.
- 3 duplicate `PageEnvelope` records + 2 hand-rolled inline constructions; 3 copies of `maskPhoneNumber`; 3 of `generateOrderNumber`; 3 copies of the 8-value `qualityGrade` allow-list (plus the SQL CHECK)
- `micrometer-registry-prometheus` still not declared, though `application.yml` exposes the `prometheus` endpoint

---

## 5. Testing

### 5.1 Backend results (fresh surefire reports, 21:03)

| | Full run | Default `mvn test` (per new pom) |
| :--- | ---: | ---: |
| Tests | 184 | **181** |
| Failures | 0 | **0** |
| Errors | 2 | **0** ✅ |
| Skipped | 1 | **0** ✅ |
| Wall time | 53.0 s | — |

**`mvn test` is now green on a clean machine.** `pom.xml:178-181` excludes `**/LocalPostgres*Test*.java` and `**/FlywayPostgresIntegrationTests.java` by default; the new `postgres-it` profile (`:188-202`) clears the excludes via `<excludes combine.self="override"/>` for the PostgreSQL run. The 2 errors and 1 skip in the full report are exactly the excluded tests (connection refused / no Docker locally).

`FlywayPostgresIntegrationTests` was corrected from "expects 3 migrations" to `assertEquals(15, applied)` / `assertEquals("15", …)`.

### 5.2 New test classes

| Class | Tests | Covers |
| :--- | ---: | :--- |
| `AdminSecurityIntegrationTests` | 6 | 401 unauthenticated on `/admin` + `/admin/dashboard`, 403 for non-admin role, 200 for admin, role-vocabulary matrix |
| `SecuritySecretValidatorTests` | 6 | prod rejects blank/default/short/identical secrets; non-prod only warns |
| `ErrorEnvelopeContractTests` | 5 | Both `$.code` and `$.error.code` present for 400/401/403/409 |

`AuthControllerIntegrationTests` grew 12 → 13 (resend cooldown coverage).

### 5.3 Structural testing gap — still open

The 181 default tests run against **H2 in PostgreSQL mode with `ddl-auto: create-drop` and `flyway.enabled: false`**. The Flyway migrations are therefore still exercised only by the 3 excluded tests. The new `postgres-it` CI job closes this on CI, but locally a developer running `mvn test` alone still gets zero migration coverage.

**Still zero:** `@DataJpaTest`, `@WebMvcTest`, `@ParameterizedTest`, Mockito/`@MockBean`, JaCoCo coverage, performance tests.

### 5.4 Dart tests — new, and above-average in assertion quality

22 cases across 4 files (was 0):

| File | Cases | Quality |
| :--- | ---: | :--- |
| `hosil_api_client/test/hosil_api_client_test.dart` | 11 | **Best in repo.** Real `MockClient` boundary. Covers 204→empty map, conditional auth header, `Idempotency-Key`, **both envelope shapes**, 401 vs 403 typing, HTML-502 fallback, timeout typing |
| `hosil_bozor/test/catalog_notifier_test.dart` | 4 | Asserts the intermediate `loading` state synchronously — genuinely tests the state machine |
| `hosil_bozor/test/catalog_repository_test.dart` | 3 | Integration-shaped: real client + real repository + `MockClient`; asserts path and query params |
| `hosil_shared_models/test/models_test.dart` | 4 | Real behaviour assertions incl. digit-grouping in `formatPriceRange()` |

Nits: async `expect(... throwsA)` without `await` in 3 cases; `PublicSellerOffer` is untested (which is why §7.3 slipped through); pagination/`loadNextPage` untested; **zero widget tests**; `hosil_design_system`, `hosil_farm`, `hosil_logistika` have no tests at all.

---

## 6. Flutter / Mobile

### 6.1 Progress

| App | Structure | Real screens | Backed by live API |
| :--- | :--- | ---: | :--- |
| `hosil_bozor` | `core/`, `data/repositories/`, `features/catalog/{state,screens}/` | 2 | ✅ 4 real endpoints |
| `hosil_farm` | `core/`, `data/repositories/`, `screens/` | 1 | ❌ port + zero-state stub |
| `hosil_logistika` | `core/`, `data/repositories/`, `screens/` | 1 | ❌ port + zero-state stub |

**4 of 49 mobile screens (~8%)** specified in `docs/design/`, up from ~3 static mocks. `hosil_bozor` is now a genuine vertical slice: `HttpCatalogRepository` (hexagonal port/adapter split) → `CatalogNotifier extends ChangeNotifier` with a 5-state enum and 3-tier error taxonomy → `ListenableBuilder` screens with infinite scroll, pull-to-refresh, category chips, and search.

### 6.2 Layer readiness

| Layer | Ready | Notes |
| :--- | :--- | :--- |
| Design system | ~55% | 11 files (4 token + 7 component). Missing the design doc's quantity stepper, badge component, and the specified `ThemeExtension` pattern. **0 tests.** |
| Shared models | ~70% | 8 types. `CategoryModel`, `CatalogProductSummary`, `CatalogProductDetail`, `PageEnvelope` verified **field-exact** vs their Java records. **1 of 5 has a contract break** (§7.3). |
| API client | ~60% | Genuinely hardened: dual-shape envelope, 401/403 discrimination, 204 handling, timeout/socket/client-exception typing, `Idempotency-Key`, injectable `http.Client`. Gaps: no PUT/PATCH/DELETE/multipart, no refresh flow, no `SessionManagerPort` impl, `dart:io` (no web). |
| Offline engine | ~5% | Port + honest zero-state only. No Drift, no SQLite, no outbox, no conflict resolution — Phase 7 per `docs/07_offline_strategy.md`. |
| **Auth** | **0%** | No OTP UI, no login screen, no token persistence, no `flutter_secure_storage`, no route guards. `main.dart` opens the catalog with an unauthenticated client, which will 401 on secured endpoints. |
| Routing | ~10% | One `MaterialPageRoute`. No `go_router`, no deep links, no guards. |
| State management | ~15% | One `ChangeNotifier` for one feature; raw `setState` in all three other screens. Three inconsistent patterns. |
| Localisation | ~5% | Hard-coded Uzbek literals; `localizedName(lang)` exists on 3 models but is called from nowhere; no `intl`/ARB despite DEC-002. |

### 6.3 Hygiene gaps

- **0 `analysis_options.yaml`** across all 6 packages/apps ⇒ CI's `dart analyze --fatal-infos` runs with **zero lint rules**. All 6 `flutter_lints`/`lints` dev-dependencies are dead. This is simultaneously why CI is green and why the lints do no work.
- **0 `pubspec.lock`** ⇒ non-reproducible dependency resolution on every CI run; `subosito/flutter-action`'s `cache: true` hashes a constant.
- **0 platform folders** (`android/`, `ios/`, `web/`, …) and no `.metadata` ⇒ the apps **cannot be built or run at all**. `android/` additionally matters for the `INTERNET` permission and cleartext HTTP to localhost.
- Architectural layout not propagated: only bozor has `features/<f>/{state,screens}/`.
- `hosil_api_client` declared but never imported in farm/logistika; `hosil_shared_models` declared but unused in logistika.

---

## 7. 🔴 Verified defects that will break CI or data

### 7.1 Two confirmed CI failures in `flutter-verify`

**(A) `HosilSpacing.s2` does not exist.**
`apps/hosil_bozor/lib/features/catalog/screens/bozor_catalog_screen.dart:287` uses `HosilSpacing.s2`. `hosil_spacing.dart:3-10` defines only `s4, s8, s12, s16, s24, s32, s48, s64`. → compile error → `flutter analyze --fatal-infos` fails at `ci.yml:107`.
*(Verified: `s2` is the only referenced-but-undefined token across the whole Dart tree.)*

**(B) `package:test` imported but not a dependency of `hosil_bozor`.**
`test/catalog_notifier_test.dart:1` and `test/catalog_repository_test.dart:4` import `package:test/test.dart`. `apps/hosil_bozor/pubspec.yaml` dev-depends only on `flutter_test` + `flutter_lints`; `flutter_test` does **not** provide `test`. → `Target of URI doesn't exist` → analyze and `flutter test` both fail.
*(`hosil_api_client` and `hosil_shared_models` correctly declare `test: ^1.24.0`; only the app is broken.)*
*Related: `catalog_repository_test.dart:2-3` imports `package:http` and `package:http/testing.dart` — resolves only as a transitive dep of `hosil_api_client`. Works today, fragile tomorrow.*

### 7.2 Two dead UI branches

- `apps/hosil_farm/lib/screens/farm_dashboard_screen.dart:161-190` — `if (_cropCycles.isEmpty) HosilCard(...)` with **no `else`**, and the `Column` ends immediately after. The populated crop-cycle list does not exist.
- `apps/hosil_logistika/lib/screens/logistika_home_screen.dart:113-158` — identical bug for `_shipments.isEmpty`.

### 7.3 🔴 Contract break: `PublicSellerOffer` (9 of 14 field names wrong)

| Dart field | Java `PublicSellerOfferDto` | |
| :--- | :--- | :--- |
| `sellerId` | `sellerUserId` | 🔴 |
| `sellerCompanyName` | `sellerBusinessName` | 🔴 |
| `price` | `unitPrice` | 🔴 |
| `orderStepQuantity` | `stepQuantity` | 🔴 |
| `sellerRegion` | `region` | 🔴 |
| `sellerDistrict` | `district` | 🔴 |
| — | `catalogProductId`, `notes`, `updatedAt` | 🔴 missing |

`sellerId: json['sellerId'] as String` is a **non-nullable hard cast** ⇒ guaranteed `TypeError` on every real payload. It stays invisible because `bozor_product_detail_screen.dart:48` wraps the offers fetch in a bare `catch (_)`, so the screen permanently shows "Hozircha sotuvchi takliflari yoʻq". No test covers this model. The Dart doc comment at `seller_offer.dart:2` claims it matches `PublicSellerOfferDto` — it does not.

### 7.4 Other frontend defects

| Issue | Location |
| :--- | :--- |
| `HosilSearchBar` has no `didUpdateWidget` ⇒ search field desyncs from state after "Filtrni tozalash" | `hosil_search_bar.dart:30-37` |
| Clear button is 24×24 dp, violating the mandated 48×48 dp touch target | `hosil_search_bar.dart:88` |
| Global `elevatedButtonTheme.minimumSize = Size(infinity, 48)` makes every `HosilButton` greedy inside a `Row` | `hosil_theme.dart:33` |
| `_formatPriceRange` / `_formatNumber` duplicated verbatim between model and screen | `catalog_product.dart:74-97` ↔ `bozor_product_detail_screen.dart:308-328` |
| 3-way network catch block duplicated verbatim between `get` and `post` | `hosil_api_client.dart:280-298` ↔ `317-335` |
| Raw exception text interpolated into user-facing strings | `catalog_notifier.dart:63,108`; `bozor_product_detail_screen.dart:70` |
| `PageEnvelope.fromJson`'s `isLast` fallback re-reads the key it just tested (dead logic) | `page_envelope.dart:35` |
| `correlationId` never read; `details` objects stringified lossily | `hosil_api_client.dart:26-60` |
| `docs/05_api_contract.md §2.2` mandates decimal *strings*; Java emits JSON numbers; Dart casts `as num?` — a spec-compliant backend would crash the client | `catalog_product.dart:46-47` |
| `HosilCard(onTap:)` wraps an opaque `Container` in an `InkWell` ⇒ invisible splash | `hosil_card.dart:24-40` |
| `logistics_repository_port.dart:2` claims "Matches backend endpoints under `/api/v1/logistics/`" — false; no quote endpoint exists | — |
| `SessionManagerPort` declared, zero implementations; no `flutter_secure_storage` | `hosil_api_client.dart:138-143` |
| `HosilApiClient` created in `main()` and never disposed | `bozor_bozor/lib/main.dart:12-15` |

---

## 8. Infrastructure & CI

`infra/docker-compose.yml` — unchanged (23 lines, `postgres:16-alpine`, localhost-bound, healthcheck, named volume). `infra/.env.example` — **fixed**: `POSTGRES_PORT` now `5433` (was `5432`), plus a new `HOSIL_OTP_SECRET` and corrected `HOSIL_JWT_EXPIRATION_SECONDS=900`.

`.github/workflows/ci.yml` — **new, 120 lines, 3 jobs**:

| Job | Runs | Verifies |
| :--- | :--- | :--- |
| `backend-in-memory` | JDK 21, maven cache | `mvn clean test` (181 tests) |
| `postgres-integration` | + `postgres:16-alpine` service on host port 5433 | `mvn test -Ppostgres-it` — re-runs all 184 including the 3 Postgres-dependent tests |
| `flutter-verify` | Flutter 3.24.x stable, cache | `pub get` + `analyze --fatal-infos` (+ `test` where tests exist) across all 6 packages |

**CI gaps:** no `dart format` gate; no coverage on either ecosystem; no `flutter build` step (so "apps can't build" stays invisible); `cache: maven` without `cache-dependency-path: backend/pom.xml`; no `permissions:` or `concurrency:` block; the `postgres-it` job redundantly re-runs the entire H2 suite.

---

## 9. Documentation

Unchanged in substance: 28 files / ~11.4k lines. `00_documentation_index.md`, `decision_register.md`, and `13_payment_integration_blueprint.md` were touched; `verify_links.ps1` still reports 0 broken links.

**Still-open documentation defects (carried forward):**
- `06_security_privacy.md`, `14_testing_strategy.md`, `integration_checklist.md`, `docs/decisions/ADR-003*.md`, `AGENTS.md`, `.github/workflows/` (now exists), `hosil_auth` package — all referenced, none/now present
- The `12_testing_strategy.md` vs `14_testing_strategy.md` numbering conflict (three docs reference the wrong one)
- `07_offline_strategy.md:548` → `04_api_contract.md` (file is `05_`)
- `10_admin_and_api_versioning.md:436,439` → archived filename and wrong ADR filename
- Machine-specific `file:///c:/Users/Oliya/Desktop/Hosil/…` links in `03_user_journeys_and_permissions.md`
- Stale counts: "9-role × 50-operation" vs 58 vs ~66 actual rows; "39 tables across 7 bounded contexts" vs 8 internal contexts
- `DEC-007`, `DEC-013`, `DEC-017` remain **UNRESOLVED**; 11 decisions still "Proposed"

**Open decisions unchanged:** payments (DEC-007), finance partner (DEC-013), data residency (DEC-017). These remain the only true external blockers.

---

## 10. Repository Hygiene

| Check | Status |
| :--- | :--- |
| Commits | 🔴 **0** — `master` has no commits; 326 files untracked |
| Remote | `origin` configured, **never pushed to** |
| `LICENSE` | 🔴 absent |
| `CONTRIBUTING.md` | absent |
| `.github/workflows/ci.yml` | ✅ new |
| `mvnw` wrapper | absent (README assumes system Maven 3.9+) |
| `Dockerfile` | absent |
| `pubspec.lock` (×6) | 🔴 absent |
| `analysis_options.yaml` (×6) | 🔴 absent |
| Platform folders (android/ios/…) | 🔴 absent |
| Encoding integrity | ✅ 0 files with U+FFFD replacement characters |

---

## 11. Prioritized Findings

### 🔴 Critical — blocks CI or corrupts data

1. **0 git commits.** Still the top risk. CI exists but has never run; there is no history and no remote backup.
2. **`HosilSpacing.s2` undefined** → `flutter analyze` fails → `flutter-verify` job is red on first run.
3. **`package:test` not a dependency of `hosil_bozor`** → both bozor test files fail to compile → `flutter-verify` job red.
4. **`PublicSellerOffer` field-name contract break** (9/14) with a non-nullable `as String` cast, masked by a bare `catch (_)` — silently yields an empty offers list forever.
5. `pubspec.lock` absent (×6) ⇒ non-reproducible CI builds.
6. No `android/`/`ios/` folders ⇒ apps cannot be built or run.

### 🟠 High

7. `analysis_options.yaml` absent everywhere ⇒ every `flutter_lints`/`lints` dev-dep is dead and `--fatal-infos` lints nothing.
8. 3 `VARCHAR` width divergences between entities and DDL, no `V16` reconciliation.
9. `DataIntegrityViolationException` unhandled ⇒ constraint violations return 500 not 409.
10. No CORS configuration.
11. `traceId`/`correlationId` never populated or consumed.
12. Zero Flutter widget tests; `hosil_design_system`, `hosil_farm`, `hosil_logistika` have zero tests.
13. Two dead UI branches (missing `else`) in farm and logistika dashboards.
14. No `LICENSE`; no `flutter build` step in CI; no coverage gate; no format gate.

### 🟡 Medium

15. ~60 state-machine string literals and still **zero** `enum` declarations in Java.
16. 3 duplicate `PageEnvelope` + 3 `maskPhoneNumber` + 3 `generateOrderNumber` + 3 `qualityGrade` allow-lists.
17. N+1 / full-table-load defects in `CatalogDiscoveryService`, `SellerOfferService`, `WholesaleOrderService`; zero `@EntityGraph` / `@Index`.
18. Largest methods still 180–210 lines with structural clones; `@Value` field injection in `WholesaleOrderService`.
19. `micrometer-registry-prometheus` not declared though the endpoint is exposed.
20. Layout/state-management inconsistency across the three apps (3 different state patterns, 2 directory conventions).
21. Duplicated base-URL literal ×4; unused dev-deps (`flutter_test` ×3, `meta` ×2, `hosil_api_client` ×2).
22. Documentation defects and stale counts (§9).

### 🟢 Low

23. Raw exception text surfaced in user-facing strings; `#FDE68A`/`#FCA5A5` hard-coded instead of tokens; `HosilCard` invisible ink splash; `PageEnvelope` dead fallback logic; `HosilApiClient` never disposed.

### ✅ Closed since v1

| v1 finding | Resolution |
| :--- | :--- |
| 🔴 `/admin/**` fully unauthenticated | `hasAnyRole(...)` + `denyAll()`, 6 new tests |
| 🔴 Admin served at `/` | Root mapping removed |
| 🔴 `category_allowed_units` never seeded | `V15` migration + assertions |
| 🔴 Error-envelope contract drift | Dual-shape envelope + `ErrorEnvelopeContractTests` + client parsing |
| 🟠 `mvn test` failed by default | Surefire excludes; 181/0/0/0 |
| 🟠 Stale Testcontainers assertion (3 vs 14) | Now 15 |
| 🟠 JWT default TTL 86400 s | Now 900 s |
| 🟠 OTP secret = JWT secret | Decoupled + `SecuritySecretValidator` fails prod startup |
| 🟠 Resend cooldown unenforced | Enforced with computed `Retry-After` |
| 🟠 Malformed JSON → 500 | `HttpMessageNotReadableException` → 400 |
| 🟠 `POSTGRES_PORT` 5432 vs 5433 | Aligned to 5433 |
| 🟠 Zero Dart tests | 22 cases across 4 files |
| 🟠 No CI | 3-job GitHub Actions workflow |
| 🟠 204/empty-body client crash | Returns empty map |

---

## 12. Recommendations

### Immediate — make CI green (≈30 minutes)

1. **Fix `HosilSpacing.s2`** — either add the token to `hosil_spacing.dart` or use `s4` at `bozor_catalog_screen.dart:287`.
2. **Add `test: ^1.24.0`** to `apps/hosil_bozor/pubspec.yaml` dev-deps, **or** switch both bozor test files to `package:flutter_test/flutter_test.dart`. Also declare `http` explicitly.
3. **Commit the repository.** `git add -A && git commit && git push`. Then let CI run for the first time.

### This sprint

4. **Fix `PublicSellerOffer`** to match `PublicSellerOfferDto` (`sellerUserId`, `sellerBusinessName`, `unitPrice`, `stepQuantity`, `region`, `district`, + `catalogProductId`/`notes`/`updatedAt`), remove the bare `catch (_)`, and add a `fromJson` fixture test. **Best long-term fix: generate the Dart models from `openapi-v1.yaml` rather than hand-transcribing them.**
5. **Add `analysis_options.yaml` to all 6 packages** including `flutter_lints`/`lints`, then re-run `analyze --fatal-infos` and fix what surfaces.
6. **Commit `pubspec.lock` ×6** for reproducible builds.
7. **Add `V16`** widening `harvest_listings.region` to 100, `harvest_batches.quality_grade` to 30, `farm_activities.activity_type` to 50.
8. **Handle `DataIntegrityViolationException`** → 409 in `GlobalExceptionHandler`.
9. **Add CORS** restricted to admin/dev origins.
10. **Run `flutter create --platforms=android,ios .`** in each app so they can actually build; add a `flutter build apk --debug` CI step.

### Medium term

11. Populate the two missing `else` branches (farm crop-cycle list, logistika shipment list).
12. Add `didUpdateWidget` to `HosilSearchBar`; raise its clear button to 48×48; override `minimumSize` in `HosilButton` so it is not greedy inside `Row`.
13. Extract shared formatters (`formatPriceRange`) and the network catch block; extract the 3× duplicated `PageEnvelope` into a `common::web` `@NamedInterface`.
14. Introduce Java `enum`s for the 5 hottest state machines — this collapses ~60 magic strings and lets the DB CHECKs and Java transitions share one definition.
15. Add `@EntityGraph`/`JOIN FETCH` on the order-item, catalog-offer and seller-offer read paths.
16. Propagate bozor's `features/<f>/{state,screens}/` layout and settle on one state-management approach (Riverpod recommended over raw `setState`).
17. Implement **mobile auth** — the apps currently open against secured endpoints with no token. This is the next real vertical slice after catalog.
18. Write the missing docs (`06_security_privacy.md`, `14_testing_strategy.md`, `integration_checklist.md`, `ADR-003`), fix the `12_`/`14_` numbering, and replace `file:///c:/Users/...` links.
19. Resolve **DEC-007 / DEC-013 / DEC-017** — the only true external blockers.
20. Add `LICENSE`.

---

## 13. Delta from Report v1

**+31 files, +3,649 lines** in ~2 hours, concentrated on exactly the issues v1 flagged:

**Backend** (+1 main class, +3 test classes, +1 migration, +29 pom lines)
- `SecurityConfig` chain #2 rewritten to `hasAnyRole` + `denyAll`
- `AdminDashboardController` root mapping removed
- `SecuritySecretValidator` added (prod fail-fast on weak/duplicate secrets)
- `ErrorEnvelope` converted to dual-shape; `GlobalExceptionHandler` gained `HttpMessageNotReadableException`
- `OtpService` gained server-side resend cooldown
- `application.yml` JWT TTL 86400 → 900; OTP secret decoupled
- `V15` seeds `category_allowed_units` for all 4 root categories
- `pom.xml`: surefire excludes + `postgres-it` profile
- `FlywayPostgresIntegrationTests` corrected to 15 migrations
- 3 new test classes (17 tests) + 1 added to auth tests

**Flutter** (+24 files, +2,595 lines)
- `hosil_bozor` restructured into `core/data/features` with a working catalog vertical slice (repository → ChangeNotifier → 2 screens) + 2 test files
- `hosil_farm` / `hosil_logistika`: `AppConfig`, repository ports with honest zero-state baselines, extracted dashboard/home screens
- `hosil_shared_models`: +5 model files (`CategoryModel`, `CatalogProductSummary`/`Detail`, `PublicSellerOffer`, `PageEnvelope`, `UserSession`/`AuthStatus`) + test
- `hosil_api_client`: 126 → 409 lines (typed exceptions, dual-shape envelope, 204 handling, timeouts) + 11 tests
- `hosil_design_system`: +4 components (loading, empty, error, search)

**Delivery**
- `.github/workflows/ci.yml` created (3 jobs)
- `infra/.env.example` corrected (port + new secret)

**Deliberately not addressed:** git commits, `LICENSE`, `VARCHAR` reconciliation, `DataIntegrityViolationException`, CORS, Java enums, N+1 fixes, `PageEnvelope` deduplication, documentation defects, DEC-007/013/017.

---

## 14. Bottom Line

The gap between v1 and v2 is real and targeted: **every Critical and most High security/bootstrap findings from the first scan were fixed within two hours**, and the fixes came with tests (`AdminSecurityIntegrationTests`, `SecuritySecretValidatorTests`, `ErrorEnvelopeContractTests`) rather than assertions of intent. `mvn test` is green out of the box. `hosil_bozor` is now a working vertical slice against the live catalog API rather than a mockup. CI exists.

What has not changed is the two things that most determine whether this survives contact with reality:

1. **Nothing is committed.** 326 files, 11,388 lines of documentation, and a CI workflow that has never executed all sit untracked in one working tree. This is a single `rm -rf` from total loss.
2. **The mobile layer cannot compile, run, or authenticate.** No lockfiles, no lint config, no platform folders, no auth flow, and three hand-transcribed Dart models — one of which silently mis-parses the API. Two verified defects will make `flutter-verify` red on its first run.

The next hour is worth spending on: **fix the two CI-blocking Dart defects, fix `PublicSellerOffer`, then commit and push.**