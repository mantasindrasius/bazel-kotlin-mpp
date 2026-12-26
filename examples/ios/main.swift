import Greeter

let greeting = GreeterKt.greet(name: "Swift")
precondition(greeting == "Hello Swift from Kotlin/Native on iOS", "unexpected greeting: \(greeting)")
print("PASSED: \(greeting)")
