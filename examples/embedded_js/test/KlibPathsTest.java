import java.nio.charset.StandardCharsets;
import java.util.Collections;
import java.util.List;
import java.util.stream.Stream;
import java.util.zip.ZipEntry;
import java.util.zip.ZipFile;

/** Klibs name their source files. Absolute paths would differ between machines, which then could not share a build cache. */
public final class KlibPathsTest {
  public static void main(String[] files) throws Exception {
    List<String> klibs = Stream.of(files).filter(file -> file.endsWith(".klib")).toList();
    check(klibs.size() == 2, "expected a klib for JS and one for Native, got " + klibs);
    for (String klib : klibs) {
      String text = text(klib);
      check(text.contains("examples/embedded_js/common/Greeting.kt"), klib + " does not name its source file");
      check(!text.contains("/execroot/"), klib + " has an absolute path");
    }
  }

  private static String text(String klib) throws Exception {
    StringBuilder text = new StringBuilder();
    try (ZipFile zip = new ZipFile(klib)) {
      for (ZipEntry entry : Collections.list(zip.entries())) {
        text.append(new String(zip.getInputStream(entry).readAllBytes(), StandardCharsets.ISO_8859_1));
      }
    }
    return text.toString();
  }

  private static void check(boolean condition, String message) {
    if (!condition) {
      throw new AssertionError(message);
    }
  }
}
