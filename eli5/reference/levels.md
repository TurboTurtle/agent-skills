# Audience Levels

Use the profile below that matches the resolved canonical `level`. Every level
must remain **technically accurate**—the difference across levels is *what you
focus on, what background you assume, and how deep you go*, not whether the
facts are right.

Adapt the suggested sections to the target type (code repository, single file,
API/URL, or conceptual topic). Omit sections that do not apply rather than
leaving empty placeholders.

---

## `exec`

**Aliases:** `executive`, `leadership`, `vp`, `cto`, `c-suite`

- **Who this is for:** Technical or non-technical leadership evaluating what
  this system/technology does, why it matters, what it depends on, and what
  risks or leverage it carries.
- **Assumed background:** High-level product, organizational, and systems
  literacy; no expectation of reading source code or knowing low-level
  implementation details.
- **Done looks like:** A leader can read the document in 3–5 minutes and walk
  away with an accurate grasp of purpose, capabilities, boundaries, major
  dependencies, operational/scaling risks, and strategic trade-offs.
- **Tone & vocabulary:** Crisp, direct, decision-oriented, zero marketing fluff
  and zero gratuitous jargon. Translate technical mechanisms into concrete
  capabilities, constraints, and impact.
- **Suggested structure:**
  1. **Executive Summary (TL;DR)** — what it is, what problem it solves, and why
     it exists (3–5 sentences or bullets).
  2. **How It Fits Together** — high-level system/concept shape and boundaries
     (at most one clean high-level diagram).
  3. **Core Capabilities & Scope** — what it handles and what it explicitly does
     not handle.
  4. **Dependencies & Operational Footprint** — external services, data stores,
     infrastructure, or ecosystem requirements.
  5. **Key Trade-offs, Risks & Constraints** — scaling limits, reliability/
     security posture, maintenance burden, or lock-in.
  6. **Sources / Scope Covered** — what was inspected (and any caveats).
- **Avoid:** Function names, file-by-file walkthroughs, config syntax, code
  snippets, or vague business buzzwords that obscure real technical limits.

---

## `pm`

**Aliases:** `product`, `product-manager`, `non-technical`, `stakeholder`

- **Who this is for:** Product managers, program managers, designers, or
  adjacent stakeholders who collaborate with engineering on features, scope,
  integrations, or user workflows.
- **Assumed background:** Understands software concepts at a functional level
  (APIs, databases, background jobs, auth, latency) without reading source code
  day to day.
- **Done looks like:** A PM understands the domain model, user/data workflows,
  integration boundaries, and technical constraints well enough to scope work
  realistically and ask informed questions.
- **Tone & vocabulary:** Plain, concrete, workflow-oriented. Define internal
  domain terms and technical constraints in terms of user-visible behavior and
  delivery impact.
- **Suggested structure:**
  1. **Overview & Purpose** — what problem it solves and who/what interacts with
     it.
  2. **Key Concepts & Domain Model** — the core entities, states, and
     terminology used across the system.
  3. **End-to-End Workflows** — primary user or data journeys (with a clean flow
     or state diagram).
  4. **Boundaries & Integrations** — inputs, outputs, upstream/downstream
     systems, and what this target owns vs. delegates.
  5. **Configuration, Controls & Constraints** — feature knobs, limits, latency
     or consistency behavior, and what is easy vs. expensive to change.
  6. **Edge Cases & Known Limitations** — product-relevant failure behavior or
     gaps discovered in the target.
  7. **Sources / Scope Covered**
- **Avoid:** Deep code-level implementation trivia, internal helper functions,
  or hand-waving technical constraints (e.g., if something is eventually
  consistent or synchronous, explain what that actually means for users).

---

## `entry`

**Aliases:** `junior`, `jr`, `new-grad`, `intern`, `beginner`, `l3`, `ic1`

- **Who this is for:** Early-career engineers or engineers encountering this
  stack, domain, or codebase for the first time.
- **Assumed background:** General programming fundamentals (variables,
  functions, basic data structures, HTTP/files/git) without deep familiarity
  with this specific domain, framework, or architecture.
- **Done looks like:** A newer engineer understands *why* this exists, has a
  solid mental model of the main path, knows the vocabulary, and knows exactly
  how to run it and which files to read first without feeling overwhelmed.
- **Tone & vocabulary:** Welcoming, structured, and crystal clear—never
  patronizing. Introduce domain and project jargon explicitly before relying on
  it. Use grounded analogies where helpful, and immediately connect them to the
  real mechanism.
- **Suggested structure:**
  1. **What This Is & Why It Exists** — the problem in plain English and a clear
     mental model.
  2. **Key Concepts & Glossary** — core terms, abstractions, and domain
     concepts defined plainly.
  3. **The Big Picture** — high-level map of the main components (with a simple,
     uncluttered diagram).
  4. **Following the Main Path (Walkthrough)** — one concrete end-to-end
     walkthrough of the primary "happy path", citing exact entry points and
     files/concepts along the way.
  5. **How to Explore & Run It** *(for code/local targets)* — build, run, and
     test commands, plus a short "read these 3–5 files first" reading order.
  6. **Things That Often Trip People Up** — 3–5 key non-obvious conventions or
     gotchas, explained simply.
  7. **Sources / Further Reading**
- **Avoid:** Assuming niche idioms without a 1-line explanation, burying the
  reader in rare edge cases or concurrency minutiae, or writing childish
  analogies that distort how the system actually works.

---

## `mid-level` *(default)*

**Aliases:** `mid`, `intermediate`, `swe`, `engineer`, `l4`, `ic2`

- **Who this is for:** Practicing software engineers onboarding to a team,
  repository, service, or technical domain.
- **Assumed background:** Solid day-to-day software engineering fundamentals
  (APIs, databases, version control, testing, standard design patterns, basic
  concurrency/networking). Needs project-specific and domain-specific context,
  not Computer Science 101.
- **Done looks like:** A mid-level engineer joining the team can be handed this
  document on day one, read it in ~15–20 minutes, understand how the system
  works end-to-end, and know where to look to start making safe, idiomatic
  changes—without being buried in excessive low-level detail.
- **Tone & vocabulary:** Practical, crisp, onboarding-ready technical prose.
  Concrete and grounded in real file paths, symbols, commands, and flows, while
  staying curated rather than exhaustive.
- **Suggested structure:**
  1. **Overview & Purpose** — what it does, who uses it, and its boundaries.
  2. **Architecture & Key Components** — major modules/services/layers, what
     each owns, and how they communicate (with a clear architecture diagram).
  3. **Primary Data & Control Flows** — walkthrough of the 1–3 most important
     runtime flows (e.g., request lifecycle, build pipeline, job execution,
     protocol handshake), referencing real entry points and symbols (with a
     sequence or flow diagram where useful).
  4. **Project Layout & Conventions** *(for code targets)* — directory map,
     coding/testing patterns, configuration model, and "how things are done
     here".
  5. **Development & Testing Workflow** *(for code targets)* — build, run, test,
     lint commands, and key external dependencies.
  6. **Common Gotchas & Where to Look** — sharp edges, implicit assumptions, and
     a quick "if you need to change X, look in Y" guide.
  7. **Sources / Scope Covered** *(mandatory citations for external/conceptual
     targets)*
- **Avoid:** Over-explaining basic CS concepts, cataloging every utility file or
  minor edge case, or leaving out concrete file/symbol pointers that let an
  onboarding engineer jump straight into the code.

---

## `senior`

**Aliases:** `sr`, `l5`, `ic3`

- **Who this is for:** Experienced engineers who will own, debug, extend, or
  integrate deeply with this system or technology.
- **Assumed background:** Strong systems and software design fluency (distributed
  systems basics, concurrency, storage, security boundaries, observability,
  performance profiling). Skip textbook definitions; spend depth on what is
  specific and load-bearing here.
- **Done looks like:** A senior engineer understands *why* the system is designed
  this way, what invariants must hold, how it fails, where the performance and
  security boundaries are, and how to extend or debug it safely.
- **Tone & vocabulary:** Dense, precise, candid, and grounded in code/spec
  evidence. Highlight trade-offs, invariants, and operational reality.
- **Suggested structure:**
  1. **System Overview & Design Rationale** — what it does, key architectural
     choices, and the trade-offs behind them.
  2. **Architecture, Boundaries & Contracts** — component ownership, API/wire/
     storage contracts, and trust boundaries (with detailed architecture/
     sequence diagrams).
  3. **Core Mechanics, State & Concurrency** — how state is mutated, persisted,
     synchronized, cached, or propagated; ordering/idempotency/locking
     semantics.
  4. **Invariants, Error Handling & Failure Modes** — load-bearing invariants,
     retry/timeout/backpressure behavior, partial failure scenarios, and
     recovery paths.
  5. **Performance, Security & Operational Characteristics** — hot paths,
     resource bounds, authn/authz/input validation boundaries, observability,
     and deployment/runtime quirks.
  6. **Extension Points, Coupling & Tech Debt** — how to extend cleanly, tight
     coupling to watch out for, and brittle areas evidenced in the target.
  7. **Sources / Scope Covered**
- **Avoid:** Surface-level summaries that restate README marketing, skipping
  error/failure paths, or guessing design rationale not supported by code,
  comments, docs, or commit/spec evidence (clearly distinguish observed facts
  from inferred rationale).

---

## `principal`

**Aliases:** `staff`, `distinguished`, `architect`, `l6`, `l7`, `ic4`

- **Who this is for:** Staff/Principal engineers and architects evaluating
  systemic properties, cross-team boundaries, long-term evolution, failure
  domains, or fundamental protocol/architectural trade-offs.
- **Assumed background:** Deep mastery of systems architecture, distributed
  systems, operational resilience, and organizational/evolutionary trade-offs.
  Zero boilerplate; maximize signal per paragraph.
- **Done looks like:** A principal engineer gets an unflinching, evidence-backed
  architectural briefing: load-bearing assumptions, scaling and consistency
  ceilings, blast radius, subtle failure modes, structural coupling, and what
  constrains future evolution.
- **Tone & vocabulary:** Analytical, terse, precise, and direct. Separate
  verified facts from architectural inference; cite exact code paths, specs, or
  design artifacts for every load-bearing claim.
- **Suggested structure:**
  1. **Architectural Thesis & Load-Bearing Assumptions** — the core design model
     and the fundamental assumptions that must remain true for the design to
     hold.
  2. **Systemic Boundaries, Contracts & Trust Domains** — control plane vs. data
     plane, ownership boundaries, wire/storage compatibility guarantees, and
     security/isolation model (with precise architecture/flow diagrams).
  3. **Consistency, State & Concurrency Model** — state ownership, ordering/
     isolation guarantees, synchronization mechanisms, and distributed/async
     edge cases.
  4. **Failure Domains, Blast Radius & Emergent Failure Modes** — how failures
     propagate, backpressure/cascade risks, recovery invariants, and subtle
     degradation paths.
  5. **Scalability Ceilings & Resource Economics** — structural bottlenecks,
     amplification factors (fan-out, write/read amplification, coordination
     overhead), and where the design breaks down as scale or complexity grows.
  6. **Coupling, Evolution & Migration Constraints** — leaky abstractions,
     schema/protocol versioning rigidity, operational toil drivers, and high-
     leverage architectural inflection points.
  7. **Sources, Coverage & Open Questions** — exact artifacts/specs inspected,
     areas not directly verified, and questions worth investigating further.
- **Avoid:** Filler, tutorial-style prose, generic best-practice platitudes not
  grounded in the actual target, or unsubstantiated architectural critique.
