import java.io.BufferedReader;
import java.io.ByteArrayOutputStream;
import java.io.FileDescriptor;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.PrintStream;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Map;

/**
 * Runs a Kotlin compiler in this process, once or as a Bazel persistent worker.
 *
 * <p>Without {@code --persistent_worker} it compiles with its arguments and exits with the compiler's exit code. With
 * it as the last argument, it reads one WorkRequest per line from stdin and writes one WorkResponse per line to stdout, until stdin closes.
 * Each request gets a compiler of its own. The compiler class is the system property {@code kotlin_mpp.compiler}.
 */
public final class KotlincWorker {
  private static final String COMPILER_PROPERTY = "kotlin_mpp.compiler";
  private static final String PERSISTENT_WORKER = "--persistent_worker";
  private static final String WORKING_DIRECTORY = "%working_directory%";
  private static final int INTERNAL_ERROR = 2;

  public static void main(String[] args) throws IOException {
    String compiler = System.getProperty(COMPILER_PROPERTY);
    if (compiler == null) {
      System.err.println("KotlincWorker needs the system property " + COMPILER_PROPERTY);
      System.exit(INTERNAL_ERROR);
    }
    System.exit(run(compiler, expand(Arrays.asList(args)), System.err));
  }

  /** Compiles once, or answers WorkRequests when the last argument says so. Returns the exit code of the process. */
  static int run(String compiler, List<String> arguments, PrintStream messages) throws IOException {
    int last = arguments.size() - 1;
    if (last < 0 || !arguments.get(last).equals(PERSISTENT_WORKER)) {
      return compile(compiler, arguments, messages);
    }
    serve(compiler, arguments.subList(0, last));
    return 0;
  }

  /**
   * Answers WorkRequests from stdin until it closes.
   *
   * @param firstArguments the arguments that the worker was started with, which every compile gets before those of its request
   */
  private static void serve(String compiler, List<String> firstArguments) throws IOException {
    PrintStream responses = new PrintStream(new FileOutputStream(FileDescriptor.out), false, StandardCharsets.UTF_8);
    System.setOut(System.err);
    BufferedReader requests = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.UTF_8));
    String request;
    while ((request = requests.readLine()) != null) {
      if (request.isBlank()) {
        continue;
      }
      responses.print(respond(compiler, firstArguments, request));
      responses.flush();
    }
  }

  /** Answers one WorkRequest with one WorkResponse line. A request that is not valid is an internal error. */
  static String respond(String compiler, List<String> firstArguments, String line) {
    long requestId = 0;
    try {
      Map<?, ?> request = object(Json.parse(line));
      requestId = requestId(request.get("requestId"));
      if (!string(request.get("sandboxDir")).isEmpty()) {
        return response(requestId, 1, "KotlincWorker does not support sandboxed workers\n");
      }
      List<String> arguments = new ArrayList<>(firstArguments);
      arguments.addAll(strings(request.get("arguments")));
      ByteArrayOutputStream output = new ByteArrayOutputStream();
      PrintStream messages = new PrintStream(output, true, StandardCharsets.UTF_8);
      int exitCode = compile(compiler, arguments, messages);
      return response(requestId, exitCode, output.toString(StandardCharsets.UTF_8));
    } catch (IllegalArgumentException e) {
      return response(requestId, INTERNAL_ERROR, "invalid WorkRequest: " + e.getMessage() + "\n");
    }
  }

  /** Compiles with a new instance of the compiler, and returns its exit code. A crash is an internal error. */
  static int compile(String compiler, List<String> arguments, PrintStream messages) {
    try {
      Object instance = Class.forName(compiler).getConstructor().newInstance();
      Method exec = instance.getClass().getMethod("exec", PrintStream.class, String[].class);
      Object result = exec.invoke(instance, messages, arguments.toArray(new String[0]));
      return (Integer) result.getClass().getMethod("getCode").invoke(result);
    } catch (Throwable crash) {
      Throwable cause = crash instanceof InvocationTargetException ? crash.getCause() : crash;
      cause.printStackTrace(messages);
      return INTERNAL_ERROR;
    }
  }

  /** Puts in the absolute path of the working directory, which rules do not know. Does not look into a param file. */
  static List<String> expand(List<String> arguments) {
    String directory = Path.of("").toAbsolutePath().toString();
    List<String> expanded = new ArrayList<>();
    for (String argument : arguments) {
      expanded.add(argument.replace(WORKING_DIRECTORY, directory));
    }
    return expanded;
  }

  private static String response(long requestId, int exitCode, String output) {
    return "{\"exitCode\":" + exitCode + ",\"output\":" + Json.quote(output) + ",\"requestId\":" + requestId + "}\n";
  }

  private static Map<?, ?> object(Object value) {
    if (!(value instanceof Map)) {
      throw new IllegalArgumentException("the request is not a JSON object");
    }
    return (Map<?, ?>) value;
  }

  private static long requestId(Object value) {
    if (value == null) {
      return 0;
    }
    if (!(value instanceof BigDecimal)) {
      throw new IllegalArgumentException("requestId is not a number");
    }
    try {
      return ((BigDecimal) value).longValueExact();
    } catch (ArithmeticException e) {
      throw new IllegalArgumentException("requestId is not an integer");
    }
  }

  private static String string(Object value) {
    if (value == null) {
      return "";
    }
    if (!(value instanceof String)) {
      throw new IllegalArgumentException("sandboxDir is not a string");
    }
    return (String) value;
  }

  private static List<String> strings(Object value) {
    List<String> strings = new ArrayList<>();
    if (value == null) {
      return strings;
    }
    if (!(value instanceof List)) {
      throw new IllegalArgumentException("arguments is not a list");
    }
    for (Object item : (List<?>) value) {
      if (!(item instanceof String)) {
        throw new IllegalArgumentException("an argument is not a string");
      }
      strings.add((String) item);
    }
    return strings;
  }
}
