# Generator Specification

## Purpose

The `generator` module contains `Script2JavaGenerator`, the core transpiler that converts Judo Script (JCL) AST models into executable Java source code. It consumes EMF-based Script, Expression, ASM, and Measure metamodels and produces Java method bodies via Xtend template expressions.

## Architecture

The generator is a single class `Script2JavaGenerator` in package `hu.blackbelt.judo.script.codegen.generator`. It uses Xtend `dispatch def` methods to polymorphically handle each node type in the expression and statement ASTs:

- **Entry point:** `generate(Script, OperationBinding)` — iterates over the script's blocks and emits a Java method body
- **Expression dispatch:** `dispatch def expressionText(...)` — ~60 dispatch variants covering all expression types (numeric, string, logical, temporal, collection, enumeration, custom, object navigation, queries, operations)
- **Statement dispatch:** `dispatch def generateStatement(...)` — handles `AssignStatement`, `AddStatement`, `RemoveStatement`, `ScriptIfStatement`, `ScriptWhileStatement`, `ScriptForStatement`, `ScriptReturnStatement`, `ScriptDeleteStatement`, `ScriptUnsetStatement`, `CallStatement`, `NewStatement`, `ScriptBlock`, `ScriptDeclaration`
- **Declaration dispatch:** `dispatch def generateDeclaration(...)` — emits Java variable declarations for each variable type (Integer, Decimal, Boolean, String, Object, Collection, Timestamp, Time, Date, Enumeration, Custom)
- **Payload helpers:** `dispatch def asPayload(...)` — converts expressions to payload map entries for object creation/update

## Requirements

### Requirement: Script-to-Java code generation

The generator SHALL produce syntactically correct Java source code from a valid JCL Script and OperationBinding pair.

#### Scenario: Generate Java method from script
- **GIVEN** a `Script` model with one `ScriptBlock` containing statements and an `OperationBinding` linking to a typed operation
- **WHEN** `generate(script, operationBinding)` is invoked
- **THEN** a `CharSequence` is returned containing a complete Java method body with proper variable declarations, statement translations, and return handling

### Requirement: Expression translation

The generator SHALL translate every supported JQL expression type to its Java equivalent using dispatch methods.

#### Scenario: Arithmetic expression
- **GIVEN** an `IntegerArithmeticExpression` with operator ADD and two integer operands
- **WHEN** `expressionText(expression)` is dispatched
- **THEN** the output is a Java expression like `left.add(right)`

#### Scenario: String expression
- **GIVEN** a `Concatenate` expression with two string operands
- **WHEN** `expressionText(expression)` is dispatched
- **THEN** the output uses Java string concatenation

#### Scenario: Temporal expression
- **GIVEN** a `TimestampAdditionExpression`
- **WHEN** `expressionText(expression)` is dispatched
- **THEN** the output uses `java.time.LocalDateTime` addition methods

#### Scenario: Collection expression
- **GIVEN** a `CollectionFilterExpression` with a lambda predicate
- **WHEN** `expressionText(expression)` is dispatched
- **THEN** the output uses Java stream `.filter()` with the translated predicate

### Requirement: Statement translation

The generator SHALL translate every supported JCL statement type to its Java equivalent.

#### Scenario: Assignment statement
- **GIVEN** an `AssignStatement` assigning a value expression to a target reference
- **WHEN** `generateStatement(statement)` is dispatched
- **THEN** the output is a Java assignment with proper container/payload handling

#### Scenario: If statement
- **GIVEN** a `ScriptIfStatement` with a condition, then-block, and optional else-block
- **WHEN** `generateStatement(statement)` is dispatched
- **THEN** the output is a Java `if/else` block with the translated condition and nested statements

#### Scenario: For statement
- **GIVEN** a `ScriptForStatement` iterating over a collection expression
- **WHEN** `generateStatement(statement)` is dispatched
- **THEN** the output is a Java `for` loop with the translated iterator and body

#### Scenario: New statement (object creation)
- **GIVEN** a `NewStatement` creating an instance of a typed entity with parameter assignments
- **WHEN** `generateStatement(statement)` is dispatched
- **THEN** the output includes a DAO `.create()` call with a payload map containing all parameter values

#### Scenario: Delete statement
- **GIVEN** a `ScriptDeleteStatement` targeting an object reference
- **WHEN** `generateStatement(statement)` is dispatched
- **THEN** the output includes a DAO `.delete()` call for the referenced object

### Requirement: Variable declaration

The generator SHALL emit correctly typed Java variable declarations for all JCL variable types.

#### Scenario: Integer variable declaration
- **GIVEN** an `IntegerVariable` with an initializer expression
- **WHEN** `generateDeclaration(variable)` is dispatched
- **THEN** the output declares a `java.lang.Integer` variable with the translated initializer

#### Scenario: Collection variable declaration
- **GIVEN** a `CollectionVariable` with an initializer
- **WHEN** `generateDeclaration(variable)` is dispatched
- **THEN** the output declares a typed `java.util.Collection` variable

### Requirement: Object navigation and payload management

The generator SHALL correctly resolve container references and construct payload maps when translating object property access and mutation.

#### Scenario: Nested object navigation
- **GIVEN** an `ObjectNavigationExpression` traversing multiple references (e.g., `order.customer.address`)
- **WHEN** `expressionText(expression)` is dispatched
- **THEN** the output chains DAO navigation calls with proper null-safety handling

### Requirement: Query call translation

The generator SHALL translate query calls to DAO method invocations with proper type handling.

#### Scenario: Primitive query call
- **GIVEN** an `IntegerQueryCall` invoking a typed query
- **WHEN** `expressionText(queryCall)` is dispatched
- **THEN** the output invokes the corresponding DAO query method and casts the result to `Integer`

#### Scenario: Complex query call
- **GIVEN** a `ComplexQueryCall` returning an object or collection
- **WHEN** `expressionText(queryCall)` is dispatched
- **THEN** the output invokes the DAO query and wraps the result in proper container handling
