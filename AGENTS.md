# Judo Script Codegen - Project Documentation

## Project Overview


**Repository:** BlackBeltTechnology/judo-script-codegen
**License:** Eclipse Public License 2.0 (EPL-2.0)
**Java Version:** 21
**Build System:** Maven with Tycho 4.0.13 (Eclipse plugin build support)

1. Transpiles Judo Script (JCL — Judo Class Language) into executable Java source code
2. Consumes EMF-based metamodels (ASM, Expression, Script, Measure) to navigate type systems, expression trees, and script statements
3. Uses Xtend dispatch methods and template expressions to map each JCL AST node to its Java equivalent
4. Packages the generator as an Eclipse/OSGi plugin for integration with the JUDO platform toolchain
5. Provides a comprehensive JUnit 5 test suite that programmatically constructs EMF models and asserts generated Java output

## Code Instructions

1. First think through the problem, read the codebase for relevant files.
2. Before you make any major changes, check in with me and I will verify the plan.
3. Please every step of the way just give me a high level explanation of what changes you made.
4. Make every task and code change you do as simple as possible. We want to avoid making any massive or complex changes. Every change should impact as little code as possible. Everything is about simplicity.
5. Maintain a documentation file that describes how the architecture of the app works inside and out.
6. Never speculate about code you have not opened. If the user references a specific file, you MUST read the file before answering. Make sure to investigate and read relevant files BEFORE answering questions about the codebase. Never make any claims about code before investigating unless you are certain of the correct answer - give grounded and hallucination-free answers.
7. For implementation use TDD (Test-Driven Development): write or update tests first to define the expected behaviour, verify they fail, then write the minimal implementation to make them pass.
8. Use DRY (Don't Repeat Yourself): extract reusable logic into separate classes, utilities, or components. If the same pattern appears in multiple places, refactor it into a shared helper.

## Directory Structure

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

## Core Modules

### Code Generation

| Module | Type | Purpose |
|--------|------|---------|
| `generator/` | eclipse-plugin | Contains `Script2JavaGenerator.xtend` (~1800 lines) — the core transpiler that converts JCL scripts to Java using Xtend dispatch methods and template expressions |

### Testing

| Module | Type | Purpose |
|--------|------|---------|
| `generator-test/` | jar | `JclGeneratorTest.xtend` — builds EMF models programmatically using fluent builders (ASM, JCL Script, JQL Expression) and asserts generated Java output |

### Eclipse Distribution

| Module | Type | Purpose |
|--------|------|---------|
| `feature/` | eclipse-feature | Eclipse feature descriptor bundling the generator plugin |
| `site/` | eclipse-repository | P2 update site for Eclipse-based distribution |

## Technology Stack

### Core Technologies
- **Xtend 2.39.0** — Primary implementation language; compiles to Java via xtend-maven-plugin; output in `xtend-gen/` directories
- **Eclipse EMF (Ecore)** — Metamodel framework; all input models are EMF-based
- **Eclipse Tycho 4.0.13** — Maven integration for building Eclipse plugins, features, and P2 sites
- **OSGi** — Bundle packaging; the generator exports `hu.blackbelt.judo.script.codegen.generator`

### EMF Model Dependencies
- **judo-meta-asm** — Abstract Semantic Model (core type system, class/attribute/reference navigation)
- **judo-meta-expression** — Expression tree model (JQL expressions: arithmetic, logical, string, temporal, collection)
- **judo-meta-script** — Script model (JCL statements: assign, new, delete, if/while/for, operations, queries)
- **judo-meta-measure** — Unit and measure support for numeric types
- **judo-meta-psm** — Platform-Specific Model (used in test fixtures via Northwind sample model)

### Build & Quality
- **Maven 3.8.7+** with `mvnw` wrapper included
- **JUnit 5.7.1** (Jupiter) for testing
- **Maven Surefire 3.5.1** for test execution
- **Logback 1.5.12** for test logging (shared `logback-test.xml` at project root)
- **Lombok 1.18.34** for boilerplate reduction
- **Guava 30.0-jre** and **Guice 5.1.0** as utility libraries
- **flatten-maven-plugin 1.3.0** for CI-friendly `${revision}` version resolution

## Build Commands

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

### Maven Profiles

| Profile | Purpose |
|---------|---------|
| `modules` | Active by default; includes generator, feature, site, generator-test modules. Deactivate with `-DskipModules=true` |
| `sign-artifacts` | Signs artifacts using `sign-maven-plugin` for release distribution |
| `release-dummy` | Deploys to local `/tmp/` directory for testing the release process |
| `release-judong` | Deploys snapshots to the JuDong Nexus repository |
| `release-central` | Deploys to Maven Central via Sonatype OSSRH |
| `generate-github-asciidoc-diagrams` | Generates PNG diagrams from AsciiDoc sources using AsciidoctorJ and PlantUML |
| `update-source-code-license` | Updates EPL-2.0 license headers in source files |

## Key Configuration Files

| File | Purpose |
|------|---------|
| `pom.xml` | Parent POM — defines modules, dependency versions, plugin management, and profiles |
| `generator/META-INF/MANIFEST.MF` | OSGi bundle manifest — declares exported packages and imported dependencies |
| `generator/plugin.xml` | Eclipse plugin descriptor |
| `feature/feature.xml` | Eclipse feature descriptor bundling the generator |
| `logback-test.xml` | Shared Logback configuration for test logging across all modules |
| `.mvn/extensions.xml` | Maven build extensions (Tycho, Wagon) |

## Development Environment

**Required:**
- Java 21 JDK
- Maven 3.8.7+ (or use included `./mvnw` wrapper)

**Xtend language notes:**
- `.xtend` files compile to Java; generated sources land in `xtend-gen/` directories
- Key syntax: `def` for methods, `dispatch def` for polymorphic dispatch, `'''...«expr»...'''` for template strings
- `=>` for lambda with implicit `it`, `?.` for null-safe navigation
- IDE support: Eclipse with Xtend plugin, or IntelliJ with Xtend support

## Git Workflow

- **Main Branch:** `develop`
- **Versioning:** CI-friendly `${revision}` property, currently `1.1.0-SNAPSHOT`
- **Branch naming:** `feature/JNG-NNN_summary`, `bugfix/JNG-NNN_summary`, `release/X.Y.Z`
- **Commit rule:** Every commit must reference a JIRA ticket (`JNG-xxx`)
- See [CIFLOW.md](.github/CIFLOW.md) for full branching strategy and CI/CD pipeline details

## Important Notes

1. The entire code generation logic lives in a single file: `generator/src/main/java/hu/blackbelt/judo/script/codegen/generator/Script2JavaGenerator.xtend` (~1800 lines). It uses Xtend `dispatch def` methods to handle each expression/statement type polymorphically.
2. Tests construct EMF models programmatically using fluent builders — there are no `.xmi` or `.ecore` fixture files to maintain. Each test method builds its own minimal model, invokes the generator, and asserts the Java output.
3. The `generator` module uses Tycho (eclipse-plugin packaging) while `generator-test` uses standard Maven jar packaging. This means test dependencies are managed via regular Maven `<dependency>` entries, not OSGi.
4. `xtend-gen/` directories are git-ignored and regenerated during build. Never edit files in `xtend-gen/` directly.
5. The Surefire plugin is configured with `--add-opens` JVM flags for Java 21 module access. If tests fail with `IllegalAccessError`, check the `<argLine>` configuration in the parent POM.

## Related Documentation

- [CONTRIBUTING.md](CONTRIBUTING.md) — Development setup and PR submission guidelines
- [.github/CIFLOW.md](.github/CIFLOW.md) — Branching strategy, version numbering, and CI/CD pipeline
- [LICENSE.txt](LICENSE.txt) — Eclipse Public License 2.0
