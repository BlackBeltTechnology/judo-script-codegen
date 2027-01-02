# AGENTS.md — `generator/src/main/java/hu/blackbelt/judo/script/codegen/generator`

Code generator package: turns a JCL script into Java source for a generated operation class.

| File | Purpose |
| --- | --- |
| `Script2JavaGenerator.xtend` | Class `Script2JavaGenerator`. `generate(Script, OperationBinding)` emits an `AbstractGeneratedScript` subclass from `script.blocks.get(0)` only; other blocks are not generated. `generateClassName` throws on an empty name. Unknown nodes throw `UnsupportedOperationException` via `generationError`. Dispatch methods cover `expressionText`, `asPayload` and `generateStatement`. |
