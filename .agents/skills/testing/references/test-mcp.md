# MCP Testing Rule - Generic Dynamic Testing

## Purpose

Rapidly test any MCP server during development with isolated, clean environments and dynamic tool discovery. The harness automatically discovers server capabilities and generates appropriate tests without hardcoded knowledge about specific MCP servers.

## When to Use This Rule

- User mentions testing MCP servers
- User wants to verify MCP tool functionality
- User needs to debug MCP server implementations
- User says "@test-mcp" or requests MCP testing

## Core Principles

### 1. **MCP-Agnostic Design**

- No hardcoded knowledge about specific MCP servers (PDF, etc.)
- Dynamic discovery of available tools and their schemas
- Auto-generation of valid test arguments based on JSON schemas
- Generic test patterns that work with any MCP server

### 2. **Discovery-First Approach**

- Always start by discovering what tools are available
- Inspect tool schemas to understand required arguments
- Generate valid example arguments automatically
- Test tools based on their actual capabilities, not assumptions

### 3. **CLI-Driven Configuration**

- All test specifications passed via CLI arguments
- Support for inline JSON test configurations
- No embedded test knowledge in the harness itself
- Complete flexibility for any MCP server type

### 4. **Isolation-First Testing**

- **CRITICAL**: Never modify the local repository during testing
- All file operations should happen in temporary directories
- Use test fixtures and sample files, not production code
- Preserve repository state - testing must be non-destructive

## Actions When This Rule is Invoked

### 1. **Identify Target MCP Server**

- Ask user for server path if not provided
- Default to most likely server based on context
- Validate server file exists

### 2. **Determine Test Mode**

Ask user to choose (or use default):

- **`discover`**: Show available tools and their schemas with example args
- **`basic`** (default): Smoke test - initialize, list tools, test first tool
- **`tool`**: Test specific tool with provided or auto-generated arguments
- **`comprehensive`**: Test all discovered tools systematically
- **`interactive`**: REPL mode for manual testing

### 3. **Ensure Testing Isolation**

**BEFORE running any tool tests:**

- Create temporary directory for test operations
- Use test fixtures (sample PDFs, text files) instead of production files
- For tools requiring file paths, use `/tmp/` or test fixture paths
- **NEVER** pass production repository paths to tools that modify files

### 4. **Execute Test Command**

Run the appropriate test command (all commands auto-build dependencies):

**⚠️ IMPORTANT: Always use absolute paths to avoid path resolution issues**

**⏱️ TIMEOUT REQUIREMENT: Always use --timeout 600000 (10 minutes) for tool tests to handle long-running operations like astra server startup**

**📋 OUTPUT REQUIREMENT: Always provide or meaningfully summarize the actual MCP tool results - never just report "test passed" without showing what the tool returned**

```bash
# Get absolute path (recommended first step)
realpath packages/your-mcp-server/dist/index.js

# Discovery mode - show what's available
yarn test-mcp $(realpath packages/your-mcp-server/dist/index.js) --discover

# Basic smoke test (recommended)
yarn test-mcp $(realpath packages/your-mcp-server/dist/index.js) --basic

# Test specific tool with inline args (ALWAYS include 10-minute timeout, use temp/test files)
yarn test-mcp $(realpath packages/your-mcp-server/dist/index.js) --test-tool "tool_name" --args '{"file_path": "/tmp/test.pdf"}' --timeout 600000

# Test multiple tools with JSON config (ALWAYS include 10-minute timeout)
yarn test-mcp $(realpath packages/your-mcp-server/dist/index.js) --test-config '{"tools": [{"name": "tool1", "args": {...}}]}' --timeout 600000

# Comprehensive testing of all tools (ALWAYS include 10-minute timeout)
yarn test-mcp $(realpath packages/your-mcp-server/dist/index.js) --comprehensive --timeout 600000

# Interactive mode
yarn test-mcp $(realpath packages/your-mcp-server/dist/index.js) --interactive
```

**Alternative: Set absolute path variable**

```bash
# Define server path once
SERVER_PATH=$(realpath packages/your-mcp-server/dist/index.js)

# Then use it
yarn test-mcp $SERVER_PATH --discover
yarn test-mcp $SERVER_PATH --basic
```

### 5. **Report Results**

- Show test execution status
- Highlight any failures with details
- Display discovered tool schemas when relevant
- **Provide or summarize tool output**: Always include actual MCP tool results
- **For large outputs**: Summarize key metrics (e.g., "446 text elements extracted", "3.2MB image rendered")
- **For small outputs**: Include full JSON response or key data
- Provide recommendations for fixes
- Suggest next steps

Worked examples, error messages and output samples: `.agents/skills/testing/references/test-mcp-examples.md`.

## Best Practices

### 1. **Repository Safety First (CRITICAL)**

- **NEVER** modify files in the production repository during testing
- Always create `/tmp/mcp-test/` directory for test operations
- Use test fixtures and sample files, not production code
- Verify all file paths point to temporary locations before testing

### 2. **Always Discover First**

- Start with `--discover` to understand capabilities
- Never assume what tools are available
- Use discovered schemas to generate valid tests
- Respect the actual tool implementations

### 3. **Use Safe Test Arguments**

- Let the harness generate valid arguments from schemas
- Override with specific values when testing edge cases
- **ALWAYS** use `/tmp/mcp-test/` paths for file operations
- Copy test fixtures to temp directory before testing

### 4. **Test Incrementally**

- Start with basic smoke test
- Test individual tools during development
- Run comprehensive tests before commits
- Use interactive mode for exploration

### 5. **Leverage Generic Patterns**

- The harness works with any MCP server
- No need for server-specific knowledge
- Focus on MCP protocol compliance
- Reuse patterns across different servers

### 6. **Handle Test Output Appropriately**

- **Always provide results**: Never just say "test passed" without showing what happened
- **Large outputs**: Summarize key metrics and show representative samples
- **Small outputs**: Include complete results or key data points
- **Performance data**: Always include timing information when available
- **Validation metrics**: Show confidence scores, element counts, file sizes, etc.
- **Representative samples**: For data extraction tools, show example extracted elements

## Critical Safety Summary

**🛡️ REPOSITORY PROTECTION IS MANDATORY**

1. **✅ ALWAYS DO**: Create `/tmp/mcp-test/` for all file operations
2. **✅ ALWAYS DO**: Copy test fixtures to temp directory before testing
3. **✅ ALWAYS DO**: Use `/tmp/mcp-test/` paths in all tool arguments
4. **❌ NEVER DO**: Pass production file paths to tools that modify files
5. **❌ NEVER DO**: Test with important repository files as targets

**Example Safe Testing Flow**:

```bash
# 1. Setup safe environment
mkdir -p /tmp/mcp-test
cp {common,common-testing,packages}/*/public/example-*/* /tmp/mcp-test/ 2>/dev/null || true

# 2. Test safely
SERVER_PATH=$(realpath packages/mcp-server/dist/index.js)
yarn test-mcp $SERVER_PATH --test-tool "process_file" --args '{"file_path": "/tmp/mcp-test/sample.pdf"}' --timeout 600000

# 3. Repository remains unchanged ✅
```

This rule enables rapid, isolated MCP testing with dynamic discovery that works with any MCP server implementation while providing clear, actionable feedback and maintaining complete separation from repository state.
