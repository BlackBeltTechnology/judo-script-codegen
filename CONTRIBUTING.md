# Contributing to JUDO Script Codegen

This guide explains how to set up your development environment, understand the project structure, and submit changes to the `judo-script-codegen` repository.

## Development Environment Setup

Before contributing, ensure your environment meets these requirements:

- **Java 21** JDK (Zulu distribution recommended)
- **Maven 3.8.7+**
- Refer to the parent project's [CONTRIBUTING guide](https://github.com/BlackBeltTechnology/judo-community/blob/develop/CONTRIBUTING.adoc) for additional setup instructions

## Project Structure

The project is a Tycho-based Maven multi-module build that transpiles Judo Script (JCL) into Java source code. It uses Eclipse Modeling Framework (EMF) models and the Xtend language for code generation.

```mermaid
graph TD
    subgraph Modules
        G[generator<br/><i>eclipse-plugin</i>]
        GT[generator-test<br/><i>jar</i>]
        F[feature<br/><i>eclipse-feature</i>]
        S[site<br/><i>eclipse-repository</i>]
    end

    GT -.->|tests| G
    F --> G
    S --> F

    subgraph "External EMF Models"
        ASM[judo-meta-asm]
        EXPR[judo-meta-expression]
        SCRIPT[judo-meta-script]
        MEASURE[judo-meta-measure]
    end

    G --> ASM
    G --> EXPR
    G --> SCRIPT
    G --> MEASURE
```

| Module | Packaging | Purpose |
|--------|-----------|---------|
| `generator` | eclipse-plugin | Core `Script2JavaGenerator` — transpiles JCL scripts to Java using Xtend dispatch methods |
| `generator-test` | jar | JUnit 5 tests that build EMF models programmatically and assert generated Java output |
| `feature` | eclipse-feature | Eclipse feature descriptor for the generator plugin |
| `site` | eclipse-repository | P2 update site for Eclipse distribution |

## Build Commands

Run the full build (compile, test, package all modules):

```sh
mvn clean install
```

Run tests only:

```sh
mvn clean test
```

Run a single test class:

```sh
mvn clean test -pl generator-test -Dtest=JclGeneratorTest
```

Run a single test method:

```sh
mvn clean test -pl generator-test -Dtest=JclGeneratorTest#testIntegerAssignment
```

## Submission Guidelines

### Submitting an Issue

Before opening a new issue, search the [issue tracker](https://github.com/BlackBeltTechnology/judo-script-codegen/issues) to check if your problem has already been reported or resolved.

To help us reproduce and fix bugs quickly, please include:

- Output of `java -version` and `mvn -version`
- Relevant `pom.xml` or `.flattened-pom.xml` content
- A minimal reproduction case that demonstrates the failure

We require a minimal reproduction to efficiently triage and fix issues. You can file new issues using the [issue form](https://github.com/BlackBeltTechnology/judo-script-codegen/issues/new/choose).

### Submitting a Pull Request

This project follows [GitHub's standard forking model](https://guides.github.com/activities/forking/). Fork the repository and submit pull requests from your fork.

> **Important:** Every commit must reference a JIRA ticket number (e.g. `JNG-xxx`). Commits without a ticket reference will not be accepted. See [CIFLOW.md](.github/CIFLOW.md) for the full branching and versioning workflow.
