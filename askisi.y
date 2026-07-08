//===================================================================
// ΕΝΟΤΗΤΑ ΟΡΙΣΜΩΝ
//===================================================================
%{
#include <stdio.h>
#include <stdlib.h>
#include "symtable.h" // Φέρνουμε τον καθαρό κώδικα της C

int yylex(void);
void yyerror(const char *s);

extern int yylineno;
extern char* yytext;
extern FILE *yyin;
%}

%union {
    int int_val;
    float float_val;
    char* str_val;
    struct { int type; int size; } dt_val;
}

%token CREATE TABLE SELECT FROM WHERE GROUP ORDER BY LIMIT JOIN ON AS
%token INT_TYPE FLOAT_TYPE VARCHAR_TYPE
%token AND OR NOT IN
%token NEQ GEQ LEQ EQ GT LT COMMA SEMICOLON LPAREN RPAREN DOT STAR

%token <int_val> INT_LITERAL
%token <float_val> FLOAT
%token <str_val> IDENTIFIER STRING_LITERAL

%type <dt_val> data_type

%left OR
%left AND
%right NOT
%left EQ NEQ GT LT GEQ LEQ

//===================================================================
// ΕΝΟΤΗΤΑ ΚΑΝΟΝΩΝ
//===================================================================
%%
program:
    statements
    ;

statements:
    statements statement | statement
    ;

statement:
    create_statement SEMICOLON | select_statement SEMICOLON
    ;

create_statement:
    CREATE TABLE IDENTIFIER { add_table($3); } LPAREN column_list RPAREN
    ;

column_list:
    column_list COMMA column_def | column_def
    ;

column_def:
    IDENTIFIER data_type { add_column($1, $2.type, $2.size); }
    ;

data_type:
    INT_TYPE { $$.type = TYPE_INT; $$.size = 0; }
    | FLOAT_TYPE { $$.type = TYPE_FLOAT; $$.size = 0; }
    | VARCHAR_TYPE LPAREN INT_LITERAL RPAREN {
        if ($3 <= 0) {
            fprintf(stderr, "Σημασιολογικό Σφάλμα (Γραμμή %d): Το μέγεθος του VARCHAR πρέπει να είναι > 0.\n", yylineno);
            exit(1);
        }
        $$.type = TYPE_VARCHAR;
        $$.size = $3;
    }
    ;

select_statement:
    SELECT { clear_query_tables(); } select_list FROM table_ref_list opt_where opt_group_by opt_order_by opt_limit
    ;

select_list:
    STAR | column_list_select
    ;

column_list_select:
    column_list_select COMMA column_ref | column_ref
    ;

column_ref:
    IDENTIFIER | IDENTIFIER DOT IDENTIFIER
    ;

table_ref_list:
    table_ref join_list
    ;

table_ref:
    IDENTIFIER { add_query_table($1, NULL); }
    | IDENTIFIER AS IDENTIFIER { add_query_table($1, $3); }
    | IDENTIFIER IDENTIFIER { add_query_table($1, $2); }
    ;

join_list:
    join_list join_clause | /* κενό */
    ;

join_clause:
    JOIN table_ref ON column_ref EQ column_ref
    ;

literal:
    INT_LITERAL | FLOAT | STRING_LITERAL
    ;

column_ref_list:
    column_ref_list COMMA column_ref | column_ref
    ;

literal_list:
    literal_list COMMA literal | literal
    ;

opt_where:
    WHERE condition | /* κενό */
    ;

condition:
    condition AND condition
    | condition OR condition
    | NOT condition
    | LPAREN condition RPAREN
    | simple_condition
    ;

simple_condition:
    column_ref comparison_op expr
    | column_ref IN LPAREN literal_list RPAREN
    | column_ref NOT IN LPAREN literal_list RPAREN
    ;

comparison_op:
    EQ | NEQ | GT | LT | GEQ | LEQ
    ;

expr:
    column_ref | literal
    ;

opt_group_by:
    GROUP BY column_ref_list | /* κενό */
    ;

opt_order_by:
    ORDER BY column_ref_list | /* κενό */
    ;

opt_limit:
    LIMIT INT_LITERAL {
        if ($2 <= 0) {
            fprintf(stderr, "Σημασιολογικό Σφάλμα (Γραμμή %d): Το LIMIT πρέπει να είναι αυστηρά θετικός.\n", yylineno);
            exit(1);
        }
    }
    | /* κενό */
    ;

%%
//===================================================================
// ΕΝΟΤΗΤΑ ΚΩΔΙΚΑ ΧΡΗΣΤΗ (MAIN)
//===================================================================

void yyerror(const char *s){
    fprintf(stderr, "\nΣυντακτικό Σφάλμα (Γραμμή %d): %s κοντά στο '%s'\n", yylineno, s, yytext);
}

int main(int argc, char **argv) {
    if (argc != 2) {
        fprintf(stderr, "Χρήση: %s <file_name>\n", argv[0]);
        return 1;
    }

    FILE *file = fopen(argv[1], "r");
    if (!file) {
        perror("Αποτυχία ανοίγματος αρχείου");
        return 1;
    }

    printf("--- Πηγαίος Κώδικας mySQLq ---\n");
    char line[512];
    while (fgets(line, sizeof(line), file)) {
        printf("%s", line);
    }
    printf("\n-------------------------------\n");

    rewind(file);
    yyin = file;

    printf("\nΞεκινάει η ανάλυση...\n");
    if (yyparse() == 0) {
        printf("\n=> Η ανάλυση ολοκληρώθηκε ΕΠΙΤΥΧΩΣ.\n");
    } else {
        printf("\n=> Η ανάλυση ΑΠΕΤΥΧΕ λόγω σφαλμάτων.\n");
    }

    fclose(file);
    return 0;
}
