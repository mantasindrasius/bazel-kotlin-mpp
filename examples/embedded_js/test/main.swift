import EmbeddedJs

let greeting = EmbeddedJsKt.greetFromJs(name: "Swift")
precondition(greeting == "Hello Swift from Kotlin/JS, run by Kotlin/Native on ios", "unexpected greeting: \(greeting)")
print("PASSED: \(greeting)")
