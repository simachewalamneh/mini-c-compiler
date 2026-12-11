
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "minic.tab.h"

extern int line, col, tok_col;

int lex_errs = 0;

int comment_line = 1;
int comment_col = 1;

#define YY_USER_ACTION \
    do { tok_col = col; col += yyleng; } while (0);
%}

%option noyywrap
%x COMMENT

DIGIT  [0-9]
LETTER [a-zA-Z_]

%%

    /* Block comments */

"/*" {
    comment_line = line;
    comment_col = tok_col;
    BEGIN(COMMENT);
}

<COMMENT>"*/" {
    BEGIN(INITIAL);
}

<COMMENT>\n {
    line++;
    col = 1;
}

<COMMENT>. {
    /* Ignore comment contents */
}

<COMMENT><<EOF>> {
    printf("line %d, col %d: lexical error: Unterminated comment\n",
           comment_line, comment_col);
    lex_errs++;
    BEGIN(INITIAL);
    return 0;
}

    /* Single-line comments */

"//".* {
    /* Ignore single-line comments */
}

    /* Keywords */

"int" {
    return INT;
}

"float" {
    return FLOAT;
}

"if" {
    return IF;
}

"else" {
    return ELSE;
}

"while" {
    return WHILE;
}

"return" {
    return RETURN;
}

    /* Multi-character operators */

"==" {
    return EQ;
}

    /* Identifiers */

{LETTER}({LETTER}|{DIGIT})* {
    yylval.str = strdup(yytext);
    return IDENT;
}

    /* Malformed numeric tokens */

{DIGIT}+{LETTER}({LETTER}|{DIGIT})* {
    printf("line %d, col %d: lexical error: Malformed token -> %s\n",
           line, tok_col, yytext);
    lex_errs++;
}

    /* Numbers */

{DIGIT}+(\.{DIGIT}+)? {
    yylval.num = atof(yytext);
    return NUMBER;
}

    /* Single-character operators and delimiters */

[-+*/=<>;(){}] {
    return yytext[0];
}

    /* Whitespace */

[ \t\r]+ {
    /* Ignore spaces and tabs */
}

\n {
    line++;
    col = 1;
}

    /* Invalid characters */

. {
    printf("line %d, col %d: lexical error: Invalid character -> %s\n",
           line, tok_col, yytext);
    lex_errs++;
}

%%
