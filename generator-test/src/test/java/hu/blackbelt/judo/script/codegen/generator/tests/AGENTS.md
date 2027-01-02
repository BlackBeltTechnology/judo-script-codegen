# AGENTS.md — `generator-test/src/test/java/hu/blackbelt/judo/script/codegen/generator/tests`

Tests of the Xtend code generator, kept in one Xtend class.

| File | Purpose |
| --- | --- |
| `JclGeneratorTest.xtend` | Class `JclGeneratorTest`. Each `@Test` builds a script with `JclScriptBuilder` and calls `generate`, which only logs the generated Java. No test asserts on the output; a test passes unless generation throws. `testNavigationSet` is `@Disabled("deprecated model")`. Loads `src/test/model/measure.model` from the working directory. |
