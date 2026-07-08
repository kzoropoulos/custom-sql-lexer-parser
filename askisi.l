 /*==ΕΝΟΤΗΤΑ ΟΡΙΣΜΩΝ==*/
%{
#include <stdio.h>
#include <stdlib.h>
 /*Συμπεριλαμβάνουμε την επικεφαλίδα που το Bison θα παράξει αυτόματα*/
#include "askisi.tab.h"
%}

%option noyywrap
%option yylineno

 /*Ορίζουμε αποκλειστική κατάσταση για τα σχόλια πολλαπλών γραμμών*/
%x MULTI_COMMENT

 /*Ορίζουμε το WS (Whitespace) ως 1 ή περισσότερα κενά, tabs ή αλλαγές γραμμής*/
WS [ \t\n]+



 /*==ΕΝΟΤΗΤΑ ΚΑΝΟΝΩΝ==*/
%%
 /*Σχόλια*/
"--".* { /*Αγνοούμε τα σχόλια μονής γραμμής*/ }

"/*" { BEGIN(MULTI_COMMENT); }
<MULTI_COMMENT>"*/" { BEGIN(INITIAL); /*Βρήκαμε το τέλος, επιστροφή στην κανονική κατάσταση*/ }
<MULTI_COMMENT>.|\n { /*Αγνοούμε οποιονδήποτε χαρακτήρα ή αλλαγή γραμμής μέσα στο σχόλιο*/ }


 /*Λέξεις-Κλειδιά (Case-Insensitive) - Επιστρέφουν Tokens στο Bison*/
[cC][rR][eE][aA][tT][eE] { return CREATE; }
[tT][aA][bB][lL][eE] { return TABLE; }
[sS][eE][lL][eE][cC][tT] { return SELECT; }
[fF][rR][oO][mM] { return FROM; }
[wW][hH][eE][rR][eE] { return WHERE; }
[gG][rR][oO][uU][pP] { return GROUP; }
[oO][rR][dD][eE][rR] { return ORDER; }
[bB][yY] { return BY; }
[lL][iI][mM][iI][tT] { return LIMIT; }
[jJ][oO][iI][nN] { return JOIN; }
[oO][nN] { return ON; }
[aA][sS] { return AS; }


 /*Τύποι Δεδομένων (Case-Insensitive)*/
[iI][nN][tT] { return INT_TYPE; }
[fF][lL][oO][aA][tT] { return FLOAT_TYPE; }
[vV][aA][rR][cC][hH][aA][rR] { return VARCHAR_TYPE; }


 /*Λογικοί Τελεστές (Case-Insensitive)*/
[aA][nN][dD] { return AND; }
[oO][rR] { return OR; }
[nN][oO][tT] { return NOT; }
[iI][nN] { return IN; }


 /*Συμβολικοί Τελεστές*/
"!=" { return NEQ; }
">=" { return GEQ; }
"<=" { return LEQ; }
"=" { return EQ; }
">" { return GT; }
"<" { return LT; }

 /*Σύμβολα Στίξης και Ειδικοί Χαρακτήρες*/
"," { return COMMA; }
";" { return SEMICOLON; }
"(" { return LPAREN; }
")" { return RPAREN; }
"." { return DOT; }
"*" { return STAR; }


 /*Κυριολεκτικά*/
"-"?[0-9]+"."[0-9]+ { yylval.float_val = atof(yytext); return FLOAT; }
"-"?[0-9]+ { yylval.int_val = atoi(yytext); return INT_LITERAL; }
\'[^'\n]*\' { /*Αποθηκεύουμε το αλφαριθμητικό (μαζί με τα εισαγωγικά)*/ yylval.str_val = strdup(yytext); return STRING_LITERAL; }


 /*Αναγνωριστικά (Case-Sensitive)*/
[a-zA-Z_][a-zA-Z0-9_]* { yylval.str_val = strdup(yytext); return IDENTIFIER; }


 /*Αγνόηση Κενών και Χειρισμός Αγνώστων Χαρακτήρων */
{WS}                                {/*Αγνοούμε τα κενά*/}
. { printf("Λεκτικό Σφάλμα: Άγνωστος χαρακτήρας '%s'\n", yytext); }

%%
 /* Η συνάρτηση main() έχει αφαιρεθεί καθώς θα υλοποιηθεί στο αρχείο parser.y του Bison */
