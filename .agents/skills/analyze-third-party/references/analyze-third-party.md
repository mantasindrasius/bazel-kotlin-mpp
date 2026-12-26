# Analyze a Third-Party Project

A comprehensive analysis of an external project. Run by `/analyze-third-party`. For technology stack decisions, read the profile's tech-stack pointer (`.agents/profile/tooling.md` § _Tech stack_).

## Step 1 — Handle the input

- **Git repository**: clone to the `tmp` directory of the repo, with the project name from the URL as the directory name. Never clone to production directories.

  ```bash
  git clone <url> <repo-root>/tmp/<project-name>
  ```

- **Local directory**: verify the path exists and is accessible, then use the provided path directly.

## Step 2 — Initial discovery

List the root directory:

```bash
ls -la <project-path>
```

Identify the key files: `package.json` (Node/TypeScript), `Cargo.toml` (Rust), `requirements.txt` (Python), `go.mod` (Go).

Read the README (project overview, setup instructions, known issues), and examine the config files (CI/CD configurations, build tools, test frameworks). Do not skip the README.

## Step 3 — Dependency analysis

Parse the dependency files for external libraries used, version constraints, potential conflicts, deprecated dependencies and security vulnerabilities. Analyze production, development and build dependencies separately.

## Step 4 — Code quality assessment

- **Code structure**: source organization, architectural patterns, separation of concerns, test coverage and structure.
- **Potential issues**: common anti-patterns, error handling approaches, security vulnerabilities, performance bottlenecks.

## Step 5 — Technology stack analysis

- **TypeScript/JavaScript**: check `tsconfig.json`, identify the build tools, examine the testing frameworks.
- **Rust**: examine `Cargo.toml`, the workspace structure, the feature flags.
- **Python**: check `requirements.txt`, the virtual environment setup.
- **CI/CD and deployment**: GitHub Actions, GitLab CI and so on; Docker configurations; deployment scripts. Do not ignore CI/CD configurations.

## Step 6 — Environment and compatibility

- **Common CI/CD problems**: missing system dependencies, environment variable requirements, platform-specific issues (Linux/macOS/Windows), version compatibility problems.
- **Build and runtime issues**: compilation dependencies, runtime library requirements, font and system resources (PDF/image processing), network access requirements.

## Step 7 — Specific issue analysis

For an issue such as "0-byte outputs in CI":

1. Compare the CI and local environment setup.
2. Check the system dependency installation in CI.
3. Examine the error handling in the core functionality.
4. Look for silent failures in stream and file operations.
5. Check the environment-specific resource requirements.

## Report structure

Give specific file references with line numbers, categorize issues (Critical/Warning/Info), and make every recommendation specific.

```markdown
## 📊 Third-Party Project Analysis

### Project Overview

- **Name**: [project-name]
- **Source**: [git URL | local path]
- **Type**: [TypeScript/Rust/Python/etc.]
- **Purpose**: [main purpose]

### Technology Stack

- **Language**: [primary language and version]
- **Framework**: [main framework]
- **Build Tool**: [webpack/cargo/etc.]
- **Test Framework**: [jest/vitest/etc.]

### Architecture

**High-Level Structure:**

- Source: `src/` or `lib/`
- Tests: `tests/` or `__tests__/`
- Configuration: [list key configs]

**Patterns Identified:**

- [Architectural pattern 1]

### Dependencies

#### Production Dependencies

- dependency1: ^version (notes)

#### Development Dependencies

- dev-dependency1: ^version

**Issues Identified:**

- ⚠️ dependency-X is deprecated
- 🔴 security-vulnerability in dependency-Y

### Issues Found

#### 🔴 Critical

- **Issue 1**: Description
  - File: `path/to/file.ts:line`
  - Impact: [description]
  - Solution: [recommendation]

#### ⚠️ Warnings

- **Issue 1**: Description
  - Solution: [recommendation]

#### ℹ️ Info

- **Observation 1**: [description]

### Code Quality

**Strengths:**

- [Positive aspect 1]

**Areas for Improvement:**

- [Issue 1]

### CI/CD Analysis

**CI Configuration**: [GitHub Actions | GitLab CI | etc.]

**Potential Issues:**

- Missing system dependencies
- Environment-specific problems

### Recommendations

1. **High Priority**:
   - Recommendation 1
2. **Medium Priority**:
   - Recommendation 3
3. **Nice to Have**:
   - Recommendation 4

### Integration Considerations

**To integrate this project:**

1. Step 1
2. Step 2
3. Dependencies to add to our project

**Potential Conflicts:**

- [Conflict 1]

### References

- README: [path]
- Documentation: [URLs]
- Issues found: [specific references with line numbers]
```

Stack-specific shapes of the _Technology Stack_ and _Dependencies_ sections:

```markdown
### Technology Stack

- **Language**: TypeScript 5.x
- **Framework**: React 18
- **Build Tool**: Vite
- **Test Framework**: Vitest

### Dependencies

**Production:**

- react: ^18.2.0
- typescript: ^5.0.0

**Issues:**

- ⚠️ Using deprecated enzyme for testing
- 🔴 Security vulnerability in dependency X
```

```markdown
### Technology Stack

- **Language**: Rust 1.75
- **Build System**: Cargo
- **Workspace**: Multi-crate workspace

### Dependencies (Cargo.toml)

**Production:**

- tokio = "1.35"
- serde = "1.0"

**Issues:**

- ⚠️ Some dependencies have newer versions available
```

## Rules

Do:

- Clone git repos to the `tmp` directory.
- Analyze all key configuration files.
- Identify security vulnerabilities.
- Check for deprecated dependencies.
- Compare the CI and local environments.
- Provide specific file references with line numbers.
- Categorize issues (Critical/Warning/Info).

Do not:

- Clone to production directories.
- Skip the dependency analysis.
- Ignore CI/CD configurations.
- Provide vague recommendations.
- Skip the README examination.
