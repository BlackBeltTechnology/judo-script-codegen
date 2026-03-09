# Generator Test Specification

## Purpose

The `generator-test` module validates that `Script2JavaGenerator` correctly transpiles JCL Script models into Java source code. Tests programmatically construct EMF models using fluent builders and assert the generated output covers all supported language features.

## Architecture

The test suite is a single class `JclGeneratorTest` in package `hu.blackbelt.judo.script.codegen.generator.tests`. It uses:

- `@TestInstance(TestInstance.Lifecycle.PER_CLASS)` for shared model setup across test methods
- `@BeforeAll startTests()` initializes the ASM model with synthetic types (`String`, `Integer`, `Double`, `Boolean`, `Timestamp`, `Time`, `Date`, `Country` enum, `GPS` custom type), entity classes (`Category`, `Product`, `OrderItem`, `Comment`), and relations
- `JclScriptBuilder` and `JqlExpressionBuilder` construct script/expression models per test
- `Script2JavaGenerator.generate()` is invoked and the `CharSequence` output is logged/asserted

## Requirements

### Requirement: Test model construction

The test suite SHALL construct a complete ASM type model programmatically using EMF Ecore builders, covering all primitive types, enumerations, custom types, entity classes with attributes and references.

#### Scenario: Model initialization
- **GIVEN** the test class is instantiated
- **WHEN** `@BeforeAll startTests()` executes
- **THEN** an in-memory ASM model is created with packages (`types`, `entities`), data types, entity classes (`Category`, `Product`, `OrderItem`, `Comment`), attributes, references (single and multi-valued, containment), and a `JclScriptBuilder` is initialized against this model

### Requirement: Variable assignment coverage

The test suite SHALL verify code generation for variable declarations and assignments of all supported types.

#### Scenario: Integer assignment
- **WHEN** a script assigns an integer literal to a variable
- **THEN** the generated Java declares an `Integer` variable with the literal value

#### Scenario: String assignment
- **WHEN** a script assigns a string literal to a variable
- **THEN** the generated Java declares a `String` variable with the literal value

#### Scenario: Boolean assignment
- **WHEN** a script assigns a boolean literal to a variable
- **THEN** the generated Java declares a `Boolean` variable

#### Scenario: Decimal assignment
- **WHEN** a script assigns a decimal literal to a variable
- **THEN** the generated Java declares a `BigDecimal` variable

#### Scenario: Temporal type assignments
- **WHEN** a script assigns date, time, or timestamp literals
- **THEN** the generated Java uses `LocalDate`, `LocalTime`, or `LocalDateTime` constructors

### Requirement: Object creation and manipulation coverage

The test suite SHALL verify code generation for creating, modifying, and deleting entity instances.

#### Scenario: New object creation
- **WHEN** a script creates a new entity instance with attribute assignments
- **THEN** the generated Java invokes a DAO `.create()` with a populated payload map

#### Scenario: Object attribute assignment
- **WHEN** a script assigns a value to an object's attribute via navigation
- **THEN** the generated Java navigates to the container and updates the attribute

#### Scenario: Object deletion
- **WHEN** a script deletes an entity instance
- **THEN** the generated Java invokes a DAO `.delete()` call

### Requirement: Collection operation coverage

The test suite SHALL verify code generation for collection creation, manipulation, and querying.

#### Scenario: Collection creation
- **WHEN** a script creates a new collection variable
- **THEN** the generated Java initializes a typed collection

#### Scenario: Add to collection
- **WHEN** a script adds an element to a collection reference
- **THEN** the generated Java invokes the appropriate DAO add/link operation

#### Scenario: Remove from collection
- **WHEN** a script removes an element from a collection reference
- **THEN** the generated Java invokes the appropriate DAO remove/unlink operation

### Requirement: Control flow coverage

The test suite SHALL verify code generation for all control flow statements.

#### Scenario: If/else statement
- **WHEN** a script contains an if-else block with a boolean condition
- **THEN** the generated Java produces a correct `if/else` structure

#### Scenario: While loop
- **WHEN** a script contains a while loop with a condition
- **THEN** the generated Java produces a correct `while` loop

#### Scenario: For loop over collection
- **WHEN** a script iterates over a collection with a for statement
- **THEN** the generated Java produces a correct `for` loop with iterator variable

### Requirement: Expression coverage

The test suite SHALL verify code generation for arithmetic, logical, string, temporal, navigation, and enumeration expressions.

#### Scenario: Arithmetic expressions
- **WHEN** a script uses addition, subtraction, multiplication, or division on integers/decimals
- **THEN** the generated Java uses the correct `BigInteger`/`BigDecimal` arithmetic methods

#### Scenario: Navigation expressions
- **WHEN** a script navigates object references (single and multi-valued)
- **THEN** the generated Java chains DAO navigation calls correctly

#### Scenario: Enumeration expressions
- **WHEN** a script assigns or compares enumeration values
- **THEN** the generated Java uses the correct enum literal references

#### Scenario: Query calls
- **WHEN** a script invokes typed queries returning primitives or objects
- **THEN** the generated Java invokes the DAO query methods with proper type casting
