# Initial discovery: n3 of `#proto-workers`

Checked 2026-12-27, against `master` at 2b04abd.

- `rules_kotlin` 2.5.0 has no protobuf rule. Its users have `.srcjar` sources, plus `kt_jvm_proto_library` and
  `kt_jvm_grpc_library` from `grpc-kotlin`, all for the JVM.
- `rules_kotlin` compiles on persistent workers. Here, every compile starts a process.
- One process that compiled the same small file four times took 3.4 s, then about 0.4 s (JVM); 3.0 s, then about
  0.25 s (JS klib); 2.8 s, then about 0.25 s (Native klib). Linking was not measured.
- protobuf 33.4 is already in the module graph, through `rules_java`.
- Wire 7.2.2 publishes messages for JVM, JS, iOS, macOS, Linux and Windows. Only its JVM gRPC client has a network
  layer.
- kotlinx-rpc publishes gRPC as pre-releases, in JetBrains' own repository. Build 0.11.0-grpc-191 has a compiler plugin
  for Kotlin 2.5.0, and artifacts for JVM, iOS, macOS and Linux, but none for JS or Windows.
