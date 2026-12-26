# MCP Testing — worked examples

Templates, sample conversations, error messages and output samples for `.agents/skills/testing/references/test-mcp.md`.

## Command Templates

### Generic MCP Server Testing

```bash
# Quick discovery (recommended first step)
yarn test-mcp $(realpath packages/mcp-server/dist/index.js) --discover

# Basic smoke test (auto-builds)
yarn test-mcp $(realpath packages/mcp-server/dist/index.js) --basic

# Test specific tool with custom args (auto-builds, 10-minute timeout, safe test file)
yarn test-mcp $(realpath packages/mcp-server/dist/index.js) --test-tool "inspect_structure" --args '{"file_path": "/tmp/sample.pdf"}' --timeout 600000

# Test all tools comprehensively (auto-builds, 10-minute timeout)
yarn test-mcp $(realpath packages/mcp-server/dist/index.js) --comprehensive --timeout 600000

# Build test harness only
yarn test-mcp:build
```

### Safe Testing Practices

```bash
# CRITICAL: Always create temporary test files before testing
mkdir -p /tmp/mcp-test
cp packages/pdf-vector-prototype/public/example-pdf/sample-local-pdf.pdf /tmp/mcp-test/
echo "Hello World Test" > /tmp/mcp-test/sample.txt

# Use temporary paths in all tool arguments
yarn test-mcp $SERVER_PATH --test-tool "extract_text" --args '{"file_path": "/tmp/mcp-test/sample-local-pdf.pdf"}' --timeout 600000

# For tools that create files, ensure they write to temp locations
yarn test-mcp $SERVER_PATH --test-tool "create_report" --args '{"output_path": "/tmp/mcp-test/output.txt"}' --timeout 600000

# NEVER use production repo paths for tools that modify files
# ❌ BAD: --args '{"file_path": "packages/important-package/src/index.ts"}'
# ✅ GOOD: --args '{"file_path": "/tmp/mcp-test/sample.ts"}'
```

### Path Resolution Helpers

```bash
# Check if server file exists
ls -la $(realpath packages/your-mcp-server/dist/index.js)

# Get absolute path from any directory
SERVER_PATH=$(realpath packages/your-mcp-server/dist/index.js)
echo "Server path: $SERVER_PATH"

# Alternative if realpath not available (macOS/Linux)
SERVER_PATH=$(cd packages/your-mcp-server/dist && pwd)/index.js

# Windows (if using Git Bash)
SERVER_PATH=$(cygpath -w "$(realpath packages/your-mcp-server/dist/index.js)")
```

### Development Workflow Integration

```bash
# Set server path variable for convenience
SERVER_PATH=$(realpath packages/your-mcp-server/dist/index.js)

# After implementing a feature - discover capabilities
yarn test-mcp $SERVER_PATH --discover

# Test new tool specifically (10-minute timeout)
yarn test-mcp $SERVER_PATH --test-tool "new_tool_name" --args '{"param": "value"}' --timeout 600000

# Before committing changes (10-minute timeout)
yarn test-mcp $SERVER_PATH --comprehensive --timeout 600000

# Debug failing tool with verbose output (10-minute timeout)
yarn test-mcp $SERVER_PATH --test-tool "failing_tool" --debug --verbose --timeout 600000
```

## Expected User Interactions

### User Says: "@test-mcp"

**Response**:

```
I'll test the MCP server for you safely without modifying your repository. Let me start with discovery.

Setting up safe testing environment:
mkdir -p /tmp/mcp-test
SERVER_PATH=$(realpath packages/your-mcp-server/dist/index.js)
yarn test-mcp $SERVER_PATH --discover

This will show all available tools and their required arguments. Any file operations will use /tmp/mcp-test/ to avoid repository changes.
```

### User Says: "@test-mcp inspect_pdf_structure"

**Response**:

```
Testing the inspect_pdf_structure tool safely with a temporary test file. Let me discover its schema and run the test.

Setting up safe test environment:
mkdir -p /tmp/mcp-test
cp packages/pdf-vector-prototype/public/example-pdf/sample-local-pdf.pdf /tmp/mcp-test/

Commands:
SERVER_PATH=$(realpath packages/your-mcp-server/dist/index.js)
1. yarn test-mcp $SERVER_PATH --discover
2. yarn test-mcp $SERVER_PATH --test-tool "inspect_pdf_structure" --args '{"file_path": "/tmp/mcp-test/sample-local-pdf.pdf"}' --timeout 600000
```

### User Says: "@test-mcp [server-path]"

**Response**:

```
Testing MCP server safely with basic smoke test and tool discovery:

Setting up isolated test environment:
mkdir -p /tmp/mcp-test
SERVER_PATH=$(realpath [server-path])
1. yarn test-mcp $SERVER_PATH --discover
2. yarn test-mcp $SERVER_PATH --basic

All tests will use temporary files to avoid modifying your repository.
```

## Error Handling

### If mcp-test-harness package doesn't exist:

```
❌ MCP Test Harness not found!

The testing infrastructure needs to be set up first:
1. Create common-testing/mcp-test-harness/ package
2. Implement the test runner according to docs/<area>/mcp-test-harness.md
3. Install dependencies: yarn install
4. Add test-mcp scripts to root package.json

Would you like me to help set up the test harness?
```

### If server path doesn't exist:

```
❌ MCP Server not found: [path]

Common path resolution issues:
1. Using relative paths instead of absolute paths
2. Test harness running from different working directory
3. Server not built (missing dist/ files)

Quick fixes:
# 1. Always use absolute paths and setup safe testing
mkdir -p /tmp/mcp-test
SERVER_PATH=$(realpath packages/your-mcp-server/dist/index.js)
yarn test-mcp $SERVER_PATH --discover

# 2. Check if file actually exists
ls -la $(realpath packages/your-mcp-server/dist/index.js)

# 3. Build server if missing
cd packages/your-mcp-server && yarn build

# 4. Find available MCP servers in repo
find . -name "index.js" -path "*/dist/*" | grep -E "(mcp|server)"

# 5. CRITICAL: Setup test files before testing tools that require files
cp {common,common-testing,packages}/*/public/example-*/* /tmp/mcp-test/ 2>/dev/null || true

Available MCP servers in this repo:
[List discovered .ts/.js files that might be MCP servers]
```

### If tool discovery fails:

```
❌ Tool Discovery Failed

Issues found:
- Server failed to initialize
- No tools found or tools/list failed
- Invalid tool schemas returned

Recommendations:
1. Check server implementation
2. Verify MCP protocol compliance
3. Run with --debug for detailed logs

Next steps: yarn test-mcp [server-path] --basic --debug
```

### If tool test fails:

```
❌ Tool Test Failed: [tool-name]

Issues found:
- [specific error details]
- Arguments used: [actual arguments]
- Expected schema: [tool schema]

Recommendations:
1. Check tool implementation
2. Verify argument validation
3. Test with different arguments

Next steps: yarn test-mcp [server-path] --test-tool "[tool-name]" --args '{...}' --debug
```

## Integration with Development Workflow

### Discovery-First Development

```
Great! Let's safely discover what tools your MCP server provides:

Setting up isolated test environment:
mkdir -p /tmp/mcp-test
SERVER_PATH=$(realpath packages/your-mcp-server/dist/index.js)
yarn test-mcp $SERVER_PATH --discover

This will show all available tools, their descriptions, and example arguments. Any testing will use /tmp/mcp-test/ to protect your repository.
```

### After Implementing New Tool

```
Perfect! You've implemented [tool-name]. Let's test it safely:

Setting up test environment:
mkdir -p /tmp/mcp-test
# Copy any needed test files here
SERVER_PATH=$(realpath packages/your-mcp-server/dist/index.js)
1. First, let's see its schema: yarn test-mcp $SERVER_PATH --discover
2. Then test it safely: yarn test-mcp $SERVER_PATH --test-tool "[tool-name]" --args '{"file_path": "/tmp/mcp-test/sample.pdf"}' --timeout 600000
```

### Before Committing

```
Before committing, let's run comprehensive tests on all tools safely:

Setting up comprehensive test environment:
mkdir -p /tmp/mcp-test
cp {common,common-testing,packages}/*/public/example-*/* /tmp/mcp-test/ 2>/dev/null || true

SERVER_PATH=$(realpath packages/your-mcp-server/dist/index.js)
yarn test-mcp $SERVER_PATH --comprehensive --timeout 600000

This will test every discovered tool with auto-generated valid arguments using temporary files only.
```

### During Debugging

```
To debug the [tool-name] issue safely:

Setting up debug environment:
mkdir -p /tmp/mcp-test
# Copy relevant test files for debugging
SERVER_PATH=$(realpath packages/your-mcp-server/dist/index.js)
1. Discover the schema: yarn test-mcp $SERVER_PATH --discover
2. Test with debug logs: yarn test-mcp $SERVER_PATH --test-tool "[tool-name]" --args '{"file_path": "/tmp/mcp-test/debug-file.pdf"}' --debug --verbose --timeout 600000
3. Try interactive mode: yarn test-mcp $SERVER_PATH --interactive
```

## Output Interpretation

### Successful Discovery Output

```
✅ MCP Server Discovery Results

📊 Server Info:
- Name: example-mcp-server
- Protocol Version: 1.0.0
- Capabilities: [list]

🛠️ Available Tools (3):
1. tool_one
   Description: Does something useful
   Arguments: {"file_path": "string", "options": "object"}
   Example: {"file_path": "test.pdf", "options": {}}

2. tool_two
   Description: Another useful tool
   Arguments: {"input": "string"}
   Example: {"input": "sample text"}

💡 Next steps:
- Test specific tool: yarn test-mcp $SERVER_PATH --test-tool "tool_one" --args '{...}'
- Test all tools: yarn test-mcp $SERVER_PATH --comprehensive
```

### Successful Test Output

```
✅ MCP Test Results

📊 Summary:
- Initialized: ✅
- Tools Discovered: ✅ (3 tools found)
- tool_one: ✅ (120ms)
- tool_two: ✅ (85ms)

🎉 All tests passed! Server is working correctly.

💡 Next steps:
- Continue development
- Run comprehensive suite before committing
```

### Large Output Handling Example

```
✅ MCP Test Results - extract_text_with_ocr

📊 Performance Metrics:
- Rendering: 1,050ms (pdf2pic successful)
- OCR Processing: 4,988ms (tesseract.js extraction)
- Total Time: 6,039ms

📝 OCR Results Summary:
- Text Elements Extracted: 446 individual words
- Average Confidence: 96%+ (high accuracy)
- Sample Text: "Lorem", "ipsum", "dolor", "sit", "amet", "consectetur"...
- Coordinate System: PDF coordinates with precise bounding boxes

🔍 Example Element:
{
  "text": "lorem",
  "confidence": 0.9633,
  "bounding_box": {"x": 1353, "y": 2628, "width": 129, "height": 38}
}

✅ Complete pipeline validated: PDF → Rendering → OCR → 446 elements extracted
```

### Failed Test Output

```
❌ MCP Test Results

📊 Summary:
- Initialized: ✅
- Tools Discovered: ✅ (3 tools found)
- tool_one: ❌ Invalid arguments
- tool_two: ⏭️ Skipped due to dependency

🔍 Failure Details:
tool_one: Argument 'file_path' is required but was not provided
  Schema: {"file_path": {"type": "string", "description": "Path to file"}}
  Provided: {}

🛠️ Recommended Actions:
1. Check tool argument validation
2. Update test with required arguments
3. Verify schema matches implementation

💡 Quick fix command:
SERVER_PATH=$(realpath packages/your-mcp-server/dist/index.js)
yarn test-mcp $SERVER_PATH --test-tool "tool_one" --args '{"file_path": "test.pdf"}' --debug
```
