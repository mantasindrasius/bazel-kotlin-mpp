import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.File;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.math.BigDecimal;
import java.net.URL;
import java.net.URLClassLoader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.concurrent.TimeUnit;

/** Drives the kotlinc_jvm worker over stdin and stdout, as Bazel does: one process, one WorkRequest per compile. */
public final class KotlincWorkerTest {
  private static Path stdlib;

  public static void main(String[] args) throws Exception {
    Path launcher = Path.of("kotlin_mpp/private/kotlinc_jvm").toAbsolutePath();
    stdlib = stdlibJar();
    Path dir = Files.createDirectories(Path.of(System.getenv("TEST_TMPDIR")).resolve("sources"));
    Worker worker = new Worker(launcher);
    try {
      compilesAGoodFileWithEscapedRequest(worker, dir);
      reportsACompileErrorAndStaysUsable(worker, dir);
      compilesAGoodFileAfterTheError(worker, dir);
      forgetsARemovedSourceFile(worker, dir);
      forgetsARemovedSymbol(worker, dir);
      refusesASandboxedRequest(worker);
      worker.finish();
    } finally {
      worker.stop();
    }
  }

  /** The first request is written by hand: its output path uses unicode escapes, and it has a field to skip. */
  private static void compilesAGoodFileWithEscapedRequest(Worker worker, Path dir) throws Exception {
    Path source = write(dir, "Greeting.kt", "fun greet(): String = \"hello from the worker\"\n");
    Path jar = dir.resolve("greeting.jar");
    String request = "{\"requestId\": 1, \"ignored\": {\"list\": [1, -2.5e+3, true, null, \"x\"]}, \"arguments\": ["
        + "\"-no-stdlib\", \"-no-reflect\", \"-classpath\", " + quote(stdlib.toString())
        + ", \"-d\", " + unicodeEscaped(jar.toString())
        + ", " + quote(source.toString()) + "]}";
    Response response = worker.send(request, 1);
    check(response.exitCode == 0, "a good file compiles, but exits " + response.exitCode + ": " + response.output);
    check(greet(jar).equals("hello from the worker"), "the jar's greet() is " + greet(jar));
  }

  private static void reportsACompileErrorAndStaysUsable(Worker worker, Path dir) throws Exception {
    Path source = write(dir, "Broken.kt", "fun broken(): Int = \"not an Int\"\n");
    Response response = worker.compile(jvmArguments(dir.resolve("broken.jar"), source));
    check(response.exitCode != 0, "a file with an error gives a nonzero exit code");
    check(response.output.contains("Broken.kt:1:"), "the message names the file and line: " + response.output);
    check(response.output.contains("error: return type mismatch"),
        "the message says what is wrong: " + response.output);
  }

  private static void compilesAGoodFileAfterTheError(Worker worker, Path dir) throws Exception {
    Path source = write(dir, "Next.kt", "fun next(): Int = 42\n");
    Path jar = dir.resolve("next.jar");
    Response response = worker.compile(jvmArguments(jar, source));
    check(response.exitCode == 0, "the good file after the error compiles: " + response.output);
    check(invoke(jar, "NextKt", "next").equals(42), "next() returns 42");
  }

  private static void forgetsARemovedSourceFile(Worker worker, Path dir) throws Exception {
    Path lib = write(dir, "Lib.kt", "fun libValue(): Int = 41\n");
    Path main = write(dir, "Main.kt", "fun mainValue(): Int = libValue() + 1\n");
    Path jar = dir.resolve("main.jar");
    Response both = worker.compile(jvmArguments(jar, lib, main));
    check(both.exitCode == 0, "Lib.kt and Main.kt compile together: " + both.output);
    check(invoke(jar, "MainKt", "mainValue").equals(42), "mainValue() returns 42");

    Response alone = worker.compile(jvmArguments(dir.resolve("main_alone.jar"), main));
    check(alone.exitCode != 0, "Main.kt alone does not compile, because Lib.kt was removed");
    check(alone.output.contains("libValue"), "the message names the removed symbol: " + alone.output);
  }

  private static void forgetsARemovedSymbol(Worker worker, Path dir) throws Exception {
    Path lib = write(dir, "Lib.kt", "fun otherValue(): Int = 41\n");
    Path main = dir.resolve("Main.kt");
    Response response = worker.compile(jvmArguments(dir.resolve("renamed.jar"), lib, main));
    check(response.exitCode != 0, "libValue() does not compile, because Lib.kt no longer declares it");
    check(response.output.contains("libValue"), "the message names the removed symbol: " + response.output);
  }

  private static void refusesASandboxedRequest(Worker worker) throws IOException {
    Response response = worker.send("{\"requestId\": 6, \"sandboxDir\": \"/tmp/sandbox\", \"arguments\": []}", 6);
    check(response.exitCode != 0, "a sandboxed request is refused");
    check(response.output.contains("sandboxed"), "the refusal says why: " + response.output);
  }

  private static List<String> jvmArguments(Path output, Path... sources) {
    List<String> arguments = new ArrayList<>(List.of(
        "-no-stdlib", "-no-reflect", "-classpath", stdlib.toString(), "-d", output.toString()));
    for (Path source : sources) {
      arguments.add(source.toString());
    }
    return arguments;
  }

  private static Object invoke(Path jar, String className, String method) throws Exception {
    try (URLClassLoader loader = new URLClassLoader(
        new URL[] {jar.toUri().toURL(), stdlib.toUri().toURL()}, null)) {
      return loader.loadClass(className).getMethod(method).invoke(null);
    }
  }

  private static String greet(Path jar) throws Exception {
    return (String) invoke(jar, "GreetingKt", "greet");
  }

  private static Path write(Path dir, String name, String text) throws IOException {
    return Files.writeString(dir.resolve(name), text, StandardCharsets.UTF_8);
  }

  private static Path stdlibJar() {
    for (String entry : System.getProperty("java.class.path").split(File.pathSeparator)) {
      Path path = Path.of(entry);
      if (path.getFileName().toString().equals("kotlin-stdlib.jar")) {
        return path.toAbsolutePath();
      }
    }
    throw new IllegalStateException("kotlin-stdlib.jar is not on the test's classpath");
  }

  private static void check(boolean condition, String message) {
    if (!condition) {
      throw new AssertionError(message);
    }
  }

  /** A JSON string literal that spells every character as a unicode escape. */
  private static String unicodeEscaped(String text) {
    StringBuilder out = new StringBuilder("\"");
    for (char c : text.toCharArray()) {
      out.append(String.format("\\u%04x", (int) c));
    }
    return out.append('"').toString();
  }

  private static String quote(String text) {
    return Json.quote(text);
  }

  /** The worker's answer to one WorkRequest. */
  private static final class Response {
    final long requestId;
    final int exitCode;
    final String output;

    Response(Map<?, ?> fields) {
      this.requestId = ((BigDecimal) fields.get("requestId")).longValueExact();
      this.exitCode = ((BigDecimal) fields.get("exitCode")).intValueExact();
      this.output = (String) fields.get("output");
    }
  }

  /** One worker process. Finishing it closes its stdin, and the process must then exit with 0. */
  private static final class Worker {
    private final Process process;
    private final BufferedWriter requests;
    private final BufferedReader responses;
    private long nextRequestId = 1;

    Worker(Path launcher) throws IOException {
      process = new ProcessBuilder(launcher.toString(), "--persistent_worker")
          .redirectError(ProcessBuilder.Redirect.INHERIT)
          .start();
      requests = new BufferedWriter(new OutputStreamWriter(process.getOutputStream(), StandardCharsets.UTF_8));
      responses = new BufferedReader(new InputStreamReader(process.getInputStream(), StandardCharsets.UTF_8));
    }

    Response compile(List<String> arguments) throws IOException {
      StringBuilder request = new StringBuilder("{\"requestId\":").append(nextRequestId)
          .append(",\"arguments\":[");
      for (int i = 0; i < arguments.size(); i++) {
        request.append(i == 0 ? "" : ",").append(quote(arguments.get(i)));
      }
      return send(request.append("]}").toString(), nextRequestId);
    }

    Response send(String request, long requestId) throws IOException {
      nextRequestId = requestId + 1;
      requests.write(request);
      requests.write('\n');
      requests.flush();
      String line = responses.readLine();
      check(line != null, "the worker closed stdout without answering request " + requestId);
      check(process.isAlive(), "the worker exited after request " + requestId);
      Response response = new Response((Map<?, ?>) Json.parse(line));
      check(response.requestId == requestId, "the response echoes request " + requestId);
      return response;
    }

    void finish() throws IOException, InterruptedException {
      requests.close();
      check(process.waitFor(60, TimeUnit.SECONDS), "the worker did not exit when its stdin closed");
      check(process.exitValue() == 0, "the worker exited with " + process.exitValue());
    }

    void stop() {
      if (process.isAlive()) {
        process.destroyForcibly();
      }
    }
  }
}
