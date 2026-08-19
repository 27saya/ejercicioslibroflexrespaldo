%{
#include <stdio.h>
int yylex(void);
void yyerror(char *s);
%}

%token NUMBER
%token ADD SUB MUL DIV ABS
%token AND OP_OR
%token EOL

%%
calclist: 
 | calclist exp EOL { printf("= %d (0x%X)\n", $2, $2); }
 | calclist EOL
 ;

exp: factor
 | exp ADD factor { $$ = $1 + $3; }
 | exp SUB factor { $$ = $1 - $3; }
 | exp AND factor { $$ = $1 & $3; }
 | exp OP_OR factor { $$ = $1 | $3; }
 ;

factor: term
 | factor MUL term { $$ = $1 * $3; }
 | factor DIV term { $$ = $1 / $3; }
 ;

term: NUMBER
 | ABS term { $$ = $2 >= 0 ? $2 : - $2; }
 ;
%%

int main(int argc, char **argv)
{
    yyparse();
    return 0;
}

void yyerror(char *s)
{
    fprintf(stderr, "error: %s\n", s);
}
