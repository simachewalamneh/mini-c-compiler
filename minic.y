
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int yylex(void);
void yyerror(const char *s);

extern FILE *yyin;
extern int lex_errs;

int line = 1, col = 1, tok_col = 1;
int syn_errs = 0;
int sem_errs = 0;
int n_stmts = 0;

#define MAX_SYM 100

typedef struct {
    char name[64];
    char type[16];
    int first_line;
    int uses;
} Symbol;

static Symbol symtab[MAX_SYM];
static int sym_n = 0;

static int lookup(const char *name)
{
    int i;

    for (i = 0; i < sym_n; i++) {
        if (strcmp(symtab[i].name, name) == 0)
            return i;
    }

    return -1;
}

static void declare(const char *type, const char *name)
{
    int index = lookup(name);

    if (index >= 0) {
        printf("line %d: semantic error: redeclaration of '%s'\n",
               line, name);
        sem_errs++;
        return;
    }

    if (sym_n >= MAX_SYM) {
        printf("Symbol table is full.\n");
        sem_errs++;
        return;
    }

    strncpy(symtab[sym_n].name, name, sizeof(symtab[sym_n].name) - 1);
    symtab[sym_n].name[sizeof(symtab[sym_n].name) - 1] = '\0';

    strncpy(symtab[sym_n].type, type, sizeof(symtab[sym_n].type) - 1);
    symtab[sym_n].type[sizeof(symtab[sym_n].type) - 1] = '\0';

    symtab[sym_n].first_line = line;
    symtab[sym_n].uses = 0;

    sym_n++;
}

static void use(const char *name)
{
    int index = lookup(name);

    if (index < 0) {
        printf("line %d: semantic error: undeclared variable '%s'\n",
               line, name);
        sem_errs++;
    } else {
        symtab[index].uses++;
    }
}

static void print_table(void)
{
    int i;

    printf("\nSymbol Table\n");
    printf("-----------------------------------------------\n");
    printf("%-15s %-10s %-12s %-8s\n",
           "Name", "Type", "Decl. line", "Uses");
    printf("-----------------------------------------------\n");

    for (i = 0; i < sym_n; i++) {
        printf("%-15s %-10s %-12d %-8d\n",
               symtab[i].name,
               symtab[i].type,
               symtab[i].first_line,
               symtab[i].uses);
    }
}
%}

%define parse.error verbose

%union {
    double num;
    char *str;
}

%token <num> NUMBER
%token <str> IDENT

%token INT FLOAT IF ELSE WHILE RETURN EQ

%type <str> type

%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE

%nonassoc EQ '<' '>'
%left '+' '-'
%left '*' '/'
%right UMINUS

%%

program:
    stmt_list
;

stmt_list:
    /* empty */
  | stmt_list stmt
;

stmt:
    decl              { n_stmts++; }
  | assign            { n_stmts++; }
  | if_stmt           { n_stmts++; }
  | while_stmt        { n_stmts++; }
  | RETURN expr ';'   { n_stmts++; }
  | '{' stmt_list '}' { n_stmts++; }
  | error ';'         { yyerrok; }
;

type:
    INT   { $$ = "int"; }
  | FLOAT { $$ = "float"; }
;

decl:
    type IDENT ';'
    {
        declare($1, $2);
        free($2);
    }
  | type IDENT '=' expr ';'
    {
        declare($1, $2);
        free($2);
    }
;

assign:
    IDENT '=' expr ';'
    {
        use($1);
        free($1);
    }
;

if_stmt:
    IF '(' expr ')' stmt %prec LOWER_THAN_ELSE
  | IF '(' expr ')' stmt ELSE stmt
;

while_stmt:
    WHILE '(' expr ')' stmt
;

expr:
    NUMBER
  | IDENT
    {
        use($1);
        free($1);
    }
  | expr '+' expr
  | expr '-' expr
  | expr '*' expr
  | expr '/' expr
  | expr EQ expr
  | expr '<' expr
  | expr '>' expr
  | '-' expr %prec UMINUS
  | '(' expr ')'
;

%%

void yyerror(const char *s)
{
    printf("line %d, col %d: syntax error: %s\n",
           line, tok_col, s);
    syn_errs++;
}

int main(int argc, char *argv[])
{
    int rc;

    if (argc > 1) {
        yyin = fopen(argv[1], "r");

        if (!yyin) {
            perror("Cannot open input file");
            return 1;
        }
    }

    rc = yyparse();

    print_table();

    printf("\nProgram Summary\n");
    printf("------------------------------\n");
    printf("Statements:      %d\n", n_stmts);
    printf("Lexical errors:  %d\n", lex_errs);
    printf("Syntax errors:   %d\n", syn_errs);
    printf("Semantic errors: %d\n", sem_errs);

    if (rc == 0 && lex_errs + syn_errs + sem_errs == 0)
        printf("Result: program is correct.\n");
    else
        printf("Result: program has errors.\n");

    if (argc > 1)
        fclose(yyin);

    return (rc != 0);
}
