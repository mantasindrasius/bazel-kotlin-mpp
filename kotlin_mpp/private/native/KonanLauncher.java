import java.io.IOException;
import java.nio.file.FileSystemException;
import java.nio.file.FileVisitResult;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.SimpleFileVisitor;
import java.nio.file.attribute.BasicFileAttributes;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

/**
 * Runs a Kotlin/Native tool, konanc or cinterop, without network access.
 *
 * <p>Usage: {@code KonanLauncher <tool> <konan home> <name>=<dir>... -- <tool arguments>}
 *
 * <p>With {@code --persistent_worker} as the last argument, konanc runs as a Bazel persistent worker.
 *
 * <p>The compiler wants its LLVM, sysroots and so on in one data directory, and downloads what is missing. Bazel
 * fetched them as separate repositories, so this links them into a temporary data directory and turns downloads off.
 */
public final class KonanLauncher {
  private static final String KONANC = "org.jetbrains.kotlin.cli.bc.K2Native";
  private static final boolean WINDOWS = System.getProperty("os.name").startsWith("Windows");

  public static void main(String[] args) throws Exception {
    String tool = args[0];
    Path home = Path.of(args[1]).toAbsolutePath();
    int end = Arrays.asList(args).indexOf("--");

    Path data = Files.createTempDirectory("konan");
    // The tools end the process themselves, so only a hook runs after them.
    Runtime.getRuntime().addShutdownHook(new Thread(() -> delete(data)));
    Path dependencies = Files.createDirectory(data.resolve("dependencies"));
    List<String> names = new ArrayList<>();
    for (String dependency : Arrays.asList(args).subList(2, end)) {
      String[] parts = dependency.split("=", 2);
      link(dependencies.resolve(parts[0]), Path.of(parts[1]).toAbsolutePath());
      names.add(parts[0]);
    }
    Files.write(dependencies.resolve(".extracted"), names);

    System.setProperty("konan.home", home.toString());
    System.setProperty("user.home", data.toString());

    List<String> toolArgs = new ArrayList<>();
    toolArgs.add(tool);
    addOption(toolArgs, "-Xoverride-konan-properties", "airplaneMode=true");
    addOption(toolArgs, "-Xkonan-data-dir", data.toString());
    toolArgs.addAll(KotlincWorker.expand(Arrays.asList(args).subList(end + 1, args.length)));
    if (toolArgs.get(toolArgs.size() - 1).equals("--persistent_worker")) {
      System.exit(KotlincWorker.run(KONANC, toolArgs.subList(1, toolArgs.size()), System.err));
    }
    Class.forName("org.jetbrains.kotlin.cli.utilities.MainKt")
        .getMethod("main", String[].class)
        .invoke(null, (Object) toolArgs.toArray(new String[0]));
  }

  /** Adds an option that konanc takes as one word and cinterop as two. */
  private static void addOption(List<String> args, String name, String value) {
    if (args.get(0).equals("cinterop")) {
      args.addAll(List.of(name, value));
    } else {
      args.add(name + "=" + value);
    }
  }

  private static void link(Path link, Path directory) throws IOException, InterruptedException {
    if (!WINDOWS) {
      Files.createSymbolicLink(link, directory);
      return;
    }
    // A junction, unlike a symbolic link, needs no special rights on Windows.
    Process mklink =
        new ProcessBuilder("cmd.exe", "/c", "mklink", "/J", link.toString(), directory.toString())
            .redirectErrorStream(true)
            .start();
    String output = new String(mklink.getInputStream().readAllBytes());
    if (mklink.waitFor() != 0) {
      throw new FileSystemException(link.toString(), directory.toString(), output);
    }
  }

  /** Deletes the data directory but not what its links point to. */
  private static void delete(Path data) {
    try {
      Files.walkFileTree(
          data,
          new SimpleFileVisitor<>() {
            @Override
            public FileVisitResult preVisitDirectory(Path dir, BasicFileAttributes attributes) throws IOException {
              // Java sees a junction as a directory that is also "other".
              if (attributes.isOther()) {
                Files.delete(dir);
                return FileVisitResult.SKIP_SUBTREE;
              }
              return FileVisitResult.CONTINUE;
            }

            @Override
            public FileVisitResult visitFile(Path file, BasicFileAttributes attributes) throws IOException {
              Files.delete(file);
              return FileVisitResult.CONTINUE;
            }

            @Override
            public FileVisitResult postVisitDirectory(Path dir, IOException error) throws IOException {
              Files.delete(dir);
              return FileVisitResult.CONTINUE;
            }
          });
    } catch (IOException e) {
      System.err.println("warning: could not delete " + data + ": " + e);
    }
  }
}
