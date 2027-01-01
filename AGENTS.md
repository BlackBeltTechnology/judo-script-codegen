# judo-script-codegen — module agent doctrine

## Module purpose

`judo-script-codegen` is the JUDO platform's script-to-Java transpiler: it walks
an in-memory EMF Script model (JCL — Judo Class Language — statements bound to an
ASM operation, carrying JQL expression trees and measure/unit metadata) and emits,
per `OperationBinding`, the Java source text of one `public class <Operation>
extends hu.blackbelt.judo.operation.utils.AbstractGeneratedScript` whose
`doApply(Payload exchange, Holder<Payload> outputHolder)` body replays the script's
statements against the runtime DAO.

The transpiler is a **library, not a build-phase mojo** — nothing in this reactor
runs it over user models. `Script2JavaGenerator.generate(Script, OperationBinding)`
returns a `String`; the caller (the JUDO toolchain / Eclipse tooling that consumes
the OSGi bundle) decides when and where that source is written and compiled. What
this reactor's build phases do is compile the transpiler itself: `xtend-maven-plugin`
turns `.xtend` into Java under `xtend-gen/` at `compile`/`test-compile`, Tycho packages
the result as an Eclipse plugin, and `tycho-p2-plugin` attaches P2 metadata at `package`.

- **Repository:** BlackBeltTechnology/judo-script-codegen
- **Artifact:** `hu.blackbelt.judo.script:hu.blackbelt.judo.script.codegen`, packaging `pom`, version `${revision}` (currently `1.1.0-SNAPSHOT`)
- **License:** Eclipse Public License 2.0 (EPL-2.0) · **Java:** 21 · **Build:** Maven + Tycho 4.0.13
- **Main branch:** `develop`

## Reactor map

`pom.xml` declares its `<modules>` inside the `modules` profile, which is active
unless `-DskipModules=true` is passed. Four modules, in reactor order:

<modules>
  <module>generator</module>
  <module>feature</module>
  <module>site</module>
  <module>generator-test</module>
</modules>

| Module | Artifact / packaging | What it contributes |
|---|---|---|
| `generator` | `…codegen.generator`, `eclipse-plugin` | The transpiler itself. `Script2JavaGenerator.xtend` (~1800 lines) uses Xtend `dispatch def` to fold every JCL statement and JQL expression node into Java text via `'''…«expr»…'''` templates. Bundle `hu.blackbelt.judo.script.codegen.generator` (singleton, lazy activation, JavaSE-21) exports exactly that one package. `build-helper-maven-plugin` adds `src/main/xtext-gen` as a source root; `maven-clean-plugin` wipes both `xtext-gen/` and `xtend-gen/`. |
| `feature` | `…codegen.feature`, `eclipse-feature` | Eclipse feature `hu.blackbelt.judo.script.codegen.feature` ("Judo Script Code Generator", `1.1.0.qualifier`), the installable unit that bundles the generator plugin for Eclipse/P2 consumers. |
| `site` | `…codegen.site`, `eclipse-repository` | P2 update site. `category.xml` publishes the feature under category `judo_script_codegen_generator` and its `.source` sibling under `judo_script_codegen_generator_source`. This is the artifact other judo-ng POMs resolve as `mvn:…:zip` with `<layout>p2</layout>`. |
| `generator-test` | `…codegen.generator.test`, plain `jar` | The behavioural contract. `JclGeneratorTest.xtend` builds ASM / JCL-Script / JQL-Expression models programmatically with fluent builders, runs the generator, and asserts the emitted Java. Deliberately **not** a Tycho module: its dependencies are ordinary Maven `<dependency>` entries, not OSGi imports. |

The parent POM itself contributes no code — it is the aggregator: it pins every
version, declares the eight P2 `<repositories>` the target platform resolves from,
and holds the shared `pluginManagement` (Xtend, Tycho, Surefire, flatten) and
`dependencyManagement` (`eclipse-platform-dependencies` 4.18 BOM, `junit-bom`,
`xtext-dev-bom`).

## Build commands

```bash
# Full build (compile + test + package all modules)
mvn clean install

# Run all tests
mvn clean test

# Run a single test class
mvn clean test -pl generator-test -Dtest=JclGeneratorTest

# Run a single test method
mvn clean test -pl generator-test -Dtest=JclGeneratorTest#testIntegerAssignment

# Skip non-core modules (feature, site)
mvn clean install -DskipModules=true

# Build using Maven wrapper
./mvnw clean install
```

### Maven profiles

| Profile | Purpose |
|---------|---------|
| `modules` | Active by default; includes generator, feature, site, generator-test modules. Deactivate with `-DskipModules=true` |
| `sign-artifacts` | Signs artifacts using `sign-maven-plugin` for release distribution |
| `release-dummy` | Deploys to local `/tmp/` directory for testing the release process |
| `release-judong` | Deploys snapshots to the JuDong Nexus repository |
| `release-central` | Deploys to Maven Central via Sonatype OSSRH |
| `generate-github-asciidoc-diagrams` | Generates PNG diagrams from AsciiDoc sources using AsciidoctorJ and PlantUML |
| `update-source-code-license` | Updates EPL-2.0 license headers in source files |

## Technology stack

### Core technologies
- **Xtend 2.39.0** — Primary implementation language; compiles to Java via xtend-maven-plugin; output in `xtend-gen/` directories
- **Eclipse EMF (Ecore)** — Metamodel framework; all input models are EMF-based
- **Eclipse Tycho 4.0.13** — Maven integration for building Eclipse plugins, features, and P2 sites
- **OSGi** — Bundle packaging; the generator exports `hu.blackbelt.judo.script.codegen.generator`

### EMF model dependencies
- **judo-meta-asm** — Abstract Semantic Model (core type system, class/attribute/reference navigation)
- **judo-meta-expression** — Expression tree model (JQL expressions: arithmetic, logical, string, temporal, collection)
- **judo-meta-script** — Script model (JCL statements: assign, new, delete, if/while/for, operations, queries)
- **judo-meta-measure** — Unit and measure support for numeric types
- **judo-meta-psm** — Platform-Specific Model (used in test fixtures via Northwind sample model)

### Build & quality
- **Maven 3.8.7+** with `mvnw` wrapper included
- **JUnit 5.7.1** (Jupiter) for testing
- **Maven Surefire 3.5.1** for test execution
- **Logback 1.5.12** for test logging (shared `logback-test.xml` at project root)
- **Lombok 1.18.48** for boilerplate reduction
- **Guava 30.0-jre** and **Guice 5.1.0** as utility libraries
- **flatten-maven-plugin 1.3.0** for CI-friendly `${revision}` version resolution

## Directory layout

```
judo-script-codegen/
├── generator/           # Core code generator (eclipse-plugin)
│   ├── META-INF/        # OSGi bundle manifest
│   └── src/main/java/   # Script2JavaGenerator.xtend
├── generator-test/      # JUnit 5 test suite (standard jar)
│   └── src/test/java/   # JclGeneratorTest.xtend
├── feature/             # Eclipse feature descriptor
├── site/                # P2 update site (eclipse-repository)
├── .github/             # CI/CD workflows, issue templates
├── .mvn/                # Maven wrapper configuration
├── pom.xml              # Parent POM (module aggregator)
├── logback-test.xml     # Shared test logging configuration
└── mvnw / mvnw.cmd      # Maven wrapper scripts
```

**Configuration entry points.** The parent `pom.xml` defines modules, dependency
versions, plugin management and profiles. `generator/META-INF/MANIFEST.MF` is the
OSGi bundle manifest (exported packages, imported dependencies);
`generator/plugin.xml` is the Eclipse plugin descriptor; `feature/feature.xml` is
the Eclipse feature descriptor bundling the generator. `logback-test.xml` at the
project root is the shared Logback configuration for test logging across all
modules, wired in via the `logback-test-config` property. `.mvn/extensions.xml`
declares the Maven build extensions (Tycho, Wagon).

## Development environment

**Required:**
- Java 21 JDK
- Maven 3.8.7+ (or use included `./mvnw` wrapper)

**Xtend language notes:**
- `.xtend` files compile to Java; generated sources land in `xtend-gen/` directories
- Key syntax: `def` for methods, `dispatch def` for polymorphic dispatch, `'''...«expr»...'''` for template strings
- `=>` for lambda with implicit `it`, `?.` for null-safe navigation
- IDE support: Eclipse with Xtend plugin, or IntelliJ with Xtend support

## Code instructions

1. First think through the problem, read the codebase for relevant files.
2. Before you make any major changes, check in with me and I will verify the plan.
3. Please every step of the way just give me a high level explanation of what changes you made.
4. Make every task and code change you do as simple as possible. We want to avoid making any massive or complex changes. Every change should impact as little code as possible. Everything is about simplicity.
5. Maintain a documentation file that describes how the architecture of the app works inside and out.
6. Never speculate about code you have not opened. If the user references a specific file, you MUST read the file before answering. Make sure to investigate and read relevant files BEFORE answering questions about the codebase. Never make any claims about code before investigating unless you are certain of the correct answer - give grounded and hallucination-free answers.
7. For implementation use TDD (Test-Driven Development): write or update tests first to define the expected behaviour, verify they fail, then write the minimal implementation to make them pass.
8. Use DRY (Don't Repeat Yourself): extract reusable logic into separate classes, utilities, or components. If the same pattern appears in multiple places, refactor it into a shared helper.

## Git workflow

- **Main Branch:** `develop`
- **Versioning:** CI-friendly `${revision}` property, currently `1.1.0-SNAPSHOT`
- **Branch naming:** `feature/JNG-NNN_summary`, `bugfix/JNG-NNN_summary`, `release/X.Y.Z`
- **Commit rule:** Every commit must reference a JIRA ticket (`JNG-xxx`)
- See [CIFLOW.md](.github/CIFLOW.md) for full branching strategy and CI/CD pipeline details

## Important notes

1. The entire code generation logic lives in a single file: `generator/src/main/java/hu/blackbelt/judo/script/codegen/generator/Script2JavaGenerator.xtend` (~1800 lines). It uses Xtend `dispatch def` methods to handle each expression/statement type polymorphically.
2. Tests construct EMF models programmatically using fluent builders — there are no `.xmi` or `.ecore` fixture files to maintain. Each test method builds its own minimal model, invokes the generator, and asserts the Java output.
3. The `generator` module uses Tycho (eclipse-plugin packaging) while `generator-test` uses standard Maven jar packaging. This means test dependencies are managed via regular Maven `<dependency>` entries, not OSGi.
4. `xtend-gen/` directories are git-ignored and regenerated during build. Never edit files in `xtend-gen/` directly.
5. The Surefire plugin is configured with `--add-opens` JVM flags for Java 21 module access. If tests fail with `IllegalAccessError`, check the `<argLine>` configuration in the parent POM.

## Related documentation

- [CONTRIBUTING.md](CONTRIBUTING.md) — Development setup and PR submission guidelines
- [.github/CIFLOW.md](.github/CIFLOW.md) — Branching strategy, version numbering, and CI/CD pipeline
- [LICENSE.txt](LICENSE.txt) — Eclipse Public License 2.0

<!-- dox-doctrine -->
## Documentation Update Protocol (WRITE discipline)

Per-directory `AGENTS.md` files form a tree. Each directory `AGENTS.md` is the
per-file record for the files in that directory. This module-root `AGENTS.md`
holds doctrine + architecture pointers only — never a per-file index.

**Keep the root lean.** This file loads into every agent turn — every byte costs
tokens on every turn. A verbose root file buries the rules the model must follow
(signal dilution) and measurably degrades adherence; a lean file keeps doctrine
salient. Default assumption: your update does NOT belong in the root — route it
by the table below.

**Route every doc update by kind:**

| Kind of update | Goes in |
|---|---|
| New file in a directory, or its per-file detail / change history | Nearest directory `AGENTS.md`. Add a `` | `<basename>` | <purpose> | `` row, path-alphabetical. |
| Data flow, protocol, architecture rationale | `docs/architecture.md` or a `docs/<topic>.md` |
| End-user / developer setup | `README.md` |
| Cross-cutting rule every agent needs every turn (rare) | this module-root `AGENTS.md` |

**Read before editing (chain walk).** Before editing a file, read the nearest
`AGENTS.md` chain root→leaf so you know the file's recorded purpose, contracts,
and change history. Do not edit blind.

**Update after editing (closeout pass).** After changing a file, update its row
in the nearest directory `AGENTS.md`: find the file's row, update its purpose in
place; if absent, add it in path-alphabetical order. New directory → scaffold
its `AGENTS.md`. One row per file. The purpose carries a one-line summary, key
exported symbols, contracts/invariants, and `See change: <id>` history.

**Row style (caveman).** Short declarative fragments. Drop articles. Subject →
verb → object, present tense. One fact per row. Prefer concrete tokens (paths,
symbols, env vars) over prose. Keep identifiers verbatim.

**Size rule — split an over-large directory `AGENTS.md` file-based.** pi
auto-injects a directory `AGENTS.md` on every turn when cwd sits at/below it, so
an over-large directory `AGENTS.md` is not supported. Split it file-based: a row
exceeding the length threshold promotes to a per-file `<File>.AGENTS.md`
sidecar carrying that file's full detail (including every `See change:`). The
sidecar is pull-only — its name is not `AGENTS.md`, so pi never auto-injects it
— yet it stays search-indexed (`agents` doc_type). The directory `AGENTS.md`
keeps a one-line summary plus a `→ see `<File>.AGENTS.md`` pointer. Rows within
the threshold stay verbatim (lossless).

## Finding docs (READ discipline)

`kb_*` tools are faster and cheaper than raw search — they return a one-line
purpose + key exports per file, not raw bytes. **This fires on the ACTION, not
the intent** — before you `grep`/`rg` for a symbol, `cat`/read a file to learn
what it does, or chase an import, the kb call goes first. It fires **even
mid-task when you already know the file**; knowing the file does not exempt you.
When your reflex is the left column, run the right column instead:

| You're about to… | Do this FIRST instead |
|---|---|
| `grep -rn "SymbolName" src/` — find where a fn / type / const lives | `kb_search --doc-type agents "SymbolName"` — tree indexes key exports per file |
| `grep -rn "feature\|topic" src/` — how does X work / where's X handled | `kb_search "feature topic"` |
| `cat` / read a file just to learn its purpose before editing | `kb agents <path>` — one-line purpose + exports + change history |
| chase imports / callers across files | `kb_neighbors <path\|heading>` |
| read one doc section in full | `kb_get <path> <section>` |

**Fall-through (explicit):** if the kb call returns nothing relevant, `rg` /
source read is allowed — then add the missing directory `AGENTS.md` row per the
WRITE discipline. kb does NOT replace grep; it goes first.

<!-- dox-check -->
## Pull request check for `AGENTS.md` rows

Which files need a row: files in a directory that has an `AGENTS.md`. Files in the repository root need none, and files
in an existing directory without an `AGENTS.md` need none until it gets one; never add them to this file. A new source
directory gets its own `AGENTS.md`. Without the `kb_*` tools, search with `rg` and read the files directly.

`.github/workflows/dox.yml` reports on a pull request: a changed file whose row was not updated, a deleted file that still
has a row, and in `src/` also a new file without a row, a new directory without an `AGENTS.md`, and a new row that
names a missing file. It does not ask for changes to `pom.xml` rows. With `--mode warn` in the workflow it only reports, with `--mode fail` it fails the pull request.
Run it before you push: `python3 .github/scripts/check-dox.py --base origin/develop` (`origin/master` in a repository
without `develop`).

Rows still right after the change? End a commit message with an empty line and then this line:
`Dox-Unchanged: <reason>`
It counts for every unchanged row of the pull request, so read them all first.
