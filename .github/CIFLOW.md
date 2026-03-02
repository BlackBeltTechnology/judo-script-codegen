# Development Version and Branch Handling

This document describes the Git branching strategy, version numbering rules, and CI/CD pipeline for the `judo-script-codegen` project. The workflow is based on GitFlow and automated through GitHub Actions.

## Branches

The branching model follows [GitFlow](https://www.atlassian.com/git/tutorials/comparing-workflows/gitflow-workflow). Each branch type serves a specific purpose in the development lifecycle:

| Branch Pattern | Purpose | Base Branch |
|---------------|---------|-------------|
| `develop` | Main development branch with the latest sources for the current active version | — |
| `feature/JNG-NNN_summary` | New feature development | `develop` |
| `release/X.Y.Z` or `X_Y_betaN` | Stabilization branch for an upcoming release | `develop` |
| `bugfix/JNG-NNN_summary` | Bug fixes during release testing | release branch |
| `support/JNG-NNN_summary` | Minor changes applied to a previous release | release branch |
| `hotfix/JNG-NNN_summary` | Critical fixes applied to both release and master | `master` |
| `master` | Latest released sources | — |

### Branch Lifecycle

```mermaid
gitGraph
    commit id: "initial"
    branch develop order: 1
    commit id: "dev-1"
    branch feature/JNG-1 order: 2
    commit id: "feat-1"
    commit id: "feat-2"
    checkout develop
    merge feature/JNG-1 id: "merge-feat"
    branch release/1.0 order: 3
    commit id: "rc-1"
    branch bugfix/JNG-4 order: 4
    commit id: "fix-1"
    checkout release/1.0
    merge bugfix/JNG-4 id: "merge-fix"
    checkout master
    merge release/1.0 id: "release-1.0" tag: "v1.0.0"
    checkout develop
    merge release/1.0 id: "back-merge"
    commit id: "dev-2"
```

## Version Numbers

Version numbers follow semantic versioning with these rules:

| Event | Version Change |
|-------|---------------|
| Start a `feature/` branch | No version change |
| Start a `release/` branch | Increment 2nd number on `develop` |
| Start a `bugfix/` branch | No version change (applied on release branch before merge to master) |
| Start a `support/` branch | Increment 3rd number (for patching a previous release) |
| Start a `hotfix/` branch | Increment 4th number (applied to both release and master) |

> **Note:** The project uses CI-friendly versioning with `${revision}` in `pom.xml`. The current development version is `1.1.0-SNAPSHOT`. The `flatten-maven-plugin` resolves the placeholder during build.

## GitHub Actions CI/CD Pipeline

The CI/CD pipeline is composed of several GitHub Actions workflows that trigger each other based on branch and tag events.

### Workflow Overview

```mermaid
flowchart TD
    subgraph "Triggers"
        PUSH_DEV["Push to develop"]
        PR["PR to develop / master / release/*"]
        MANUAL["Manual trigger (release.yml)"]
        PUSH_MASTER["Push to master"]
        TAG["Push merge-pr/* tag"]
    end

    subgraph "Workflows"
        BUILD["build.yml<br/>Build, test & deploy"]
        RELEASE["release.yml<br/>Create release PRs"]
        MERGE["merge-pr-tagged.yml<br/>Merge/squash PR"]
        MASTER_REL["create-release-on-master.yml<br/>Create GitHub release"]
    end

    PUSH_DEV --> BUILD
    PR --> BUILD
    MANUAL --> RELEASE
    PUSH_MASTER --> MASTER_REL
    TAG --> MERGE

    BUILD -->|"on release/* PR"| TAG
    RELEASE -->|"creates PRs"| BUILD
    MERGE -->|"merge to master"| MASTER_REL
    MERGE -->|"squash to develop"| BUILD
```

### build.yml

Triggered on pushes to `develop` and pull requests to `develop`, `master`, `increment/*`, and `release/*` branches.

```mermaid
flowchart LR
    A["Determine version"] --> B["Build & deploy to Nexus"]
    B --> C["Create git tag v&lt;version&gt;"]
    C --> D{Branch type?}
    D -->|"increment/*, release/*"| E["Create merge-pr tag"]
    D -->|"develop"| F["Build changelog & create GitHub prerelease"]
```

**Version calculation:**
- For `master` and `release/*` branches: version is taken directly from `pom.xml` (without `-SNAPSHOT`)
- For `develop` and `increment/*` branches: version is `major.minor.qualifier.date_commitId_branchName`

### release.yml

Triggered manually with an optional version parameter (`Auto` uses the version from `pom.xml`).

```mermaid
flowchart LR
    A["Determine release version"] --> B["Calculate next version"]
    B --> C["Create PR to master<br/>with release version"]
    B --> D["Create PR to develop<br/>with next version"]
    C --> E["Triggers build.yml"]
    D --> F["Triggers build.yml"]
```

### merge-pr-tagged.yml

Triggered when a `merge-pr/*` tag is pushed (created by `build.yml`).

```mermaid
flowchart LR
    A["Get version from tag"] --> B{Version format?}
    B -->|"major.minor.qualifier"| C["Merge PR to master"]
    B -->|"other"| D["Squash PR to develop"]
    C --> E["Triggers create-release-on-master.yml"]
    D --> F["Triggers build.yml"]
    C --> G["Delete merge-pr tag"]
    D --> G
```

### create-release-on-master.yml

Triggered on pushes to `master`. Builds a changelog and creates a final GitHub release.

## Development Rules

> **Important:** There is no commit without a JIRA ticket number. Every pull request and commit must include `JNG-xxx` in the message.

Issue tracking uses [JIRA](https://blackbelt.atlassian.net/jira/dashboards).
