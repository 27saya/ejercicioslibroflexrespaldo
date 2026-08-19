%option noyywrap
%{
#include "fb1-5.tab.h"
#include <stdlib.h>
%}

%%
"+" { return ADD; }
"-" { return SUB; }
"*" { return MUL; }
"/" { return DIV; }
"|" { return ABS; }
"&" { return AND; }
"OR" { return OP_OR; }
0x[a-fA-F0-9]+ { yylval = strtol(yytext, NULL, 16); return NUMBER; }
[0-9]+ { yylval = strtol(yytext, NULL, 10); return NUMBER; }
\n { return EOL; }
"//".*
[ \t] { }
. { printf("Mystery character %c\n", *yytext); }
%%
