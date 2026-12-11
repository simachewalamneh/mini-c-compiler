# Mini-C Compiler

A small C-like language compiler front end implemented in C using **Flex** and **Bison**.

The project demonstrates lexical analysis, syntax analysis, basic semantic analysis, and symbol-table management.

## Project Structure

```text
Mini-C-Compiler/
├── minic.l
├── minic.y
├── test.c
├── README.md
└── .gitignore
```

Generated parser/scanner files and compiled executables are excluded from version control because they can be recreated from the source files.

## Features

### Lexical Analysis

Implemented with Flex:

- Recognizes keywords: `int`, `float`, `if`, `else`, `while`, and `return`.
- Recognizes identifiers and numeric literals.
- Recognizes arithmetic, comparison, and assignment operators.
- Handles single-line (`//`) and block (`/* ... */`) comments.
- Detects malformed numeric tokens and invalid characters.
- Tracks source line and column positions.

### Syntax Analysis

Implemented with Bison using an LALR(1) parser:

- Parses variable declarations and assignments.
- Parses arithmetic and comparison expressions.
- Supports `if/else`, `while`, `return`, and compound blocks.
- Reports syntax errors and attempts recovery at statement-ending semicolons.

### Semantic Analysis

- Maintains a symbol table.
- Records each variable's name, type, declaration line, and use count.
- Detects use of undeclared variables.
- Detects variable redeclarations.

### Program Summary

- Displays the symbol table.
- Reports the number of statements.
- Reports lexical, syntax, and semantic error counts.

## Supported Language Constructs

The parser supports statement forms such as:

```c
int count;
float score;

count = 10;
score = 85.5;

if (count > 0) {
    score = score + 1;
}

while (count > 0) {
    count = count - 1;
}

return count;
```

This project implements an educational subset of C, not the complete C language.

## Requirements

On Ubuntu or another Debian-based Linux distribution, install:

```bash
sudo apt update
sudo apt install build-essential flex bison
```

Check the installed versions:

```bash
gcc --version
flex --version
bison --version
```

## Build

Run these commands from the project directory:

```bash
bison -d minic.y
flex minic.l
gcc -Wall minic.tab.c lex.yy.c -o minic
```

The commands perform the following steps:

1. Bison generates the parser source (`minic.tab.c`) and token header (`minic.tab.h`).
2. Flex generates the scanner source (`lex.yy.c`).
3. GCC compiles both generated C files into the `minic` executable.

## Run

Run the compiler front end on a source file:

```bash
./minic test.c
```

The program prints the symbol table and a summary of statements and detected errors.

## Testing

Use `test.c` as a sample input. Modify it to test valid and invalid programs.

Suggested test cases:

- Valid declarations and assignments.
- Valid conditional and loop statements.
- Use of an undeclared variable.
- Redeclaration of an existing variable.
- Missing semicolons or parentheses.
- Missing expressions.
- Invalid characters and malformed numeric tokens.
- Unterminated block comments.

## Current Limitations

- The symbol table uses a single global scope.
- Function declarations and function calls are not implemented.
- Expression type checking is not implemented.
- The parser performs syntax analysis and basic semantic checks; it does not generate machine code or execute the input program.
- Error recovery is basic and synchronizes at semicolons.

## Compiler Front-End Workflow

1. **Lexical analysis:** converts source characters into tokens.
2. **Syntax analysis:** checks whether the token sequence follows the grammar.
3. **Semantic analysis:** checks basic declaration and variable-use rules.
4. **Symbol-table management:** stores information about declared identifiers.

## Author

**Simachew Alamneh**

GitHub: [@simachewalamneh](https://github.com/simachewalamneh)
