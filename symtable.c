#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "symtable.h"

// Μεταβλητή που έρχεται από το Flex για την εκτύπωση σφαλμάτων
extern int yylineno;

// Αποθήκευση Πινάκων (Symbol Table)
#define MAX_TABLES 50
Table sym_table[MAX_TABLES];
int table_count = 0;

// Αποθήκευση πινάκων του τρέχοντος SELECT
QueryTable current_query_tables[20];
int current_query_table_count = 0;

// Βοηθητικές (Εσωτερικές) Συναρτήσεις

static int table_exists(const char* name) {
    for (int i = 0; i < table_count; i++) {
        if (strcmp(sym_table[i].name, name) == 0) return 1;
    }
    return 0;
}

static int column_exists_in_current(const char* col_name) {
    if (table_count == 0) return 0;
    Table *current = &sym_table[table_count - 1]; // Δείκτης στον τρέχοντα πίνακα
    for (int i = 0; i < current->col_count; i++) {
        if (strcmp(current->columns[i].name, col_name) == 0) return 1;
    }
    return 0;
}

// Κύριες Συναρτήσεις (Αυτές που καλεί το Bison)

void add_table(const char* name) {
    if (table_exists(name)) {
        fprintf(stderr, "Σημασιολογικό Σφάλμα (Γραμμή %d): Ο πίνακας '%s' υπάρχει ήδη.\n", yylineno, name);
        exit(1);
    }
    strcpy(sym_table[table_count].name, name);
    sym_table[table_count].col_count = 0;
    table_count++;
}

void add_column(const char* col_name, DataType type, int size) {
    Table *current = &sym_table[table_count - 1];

    if (column_exists_in_current(col_name)) {
        fprintf(stderr, "Σημασιολογικό Σφάλμα (Γραμμή %d): Η στήλη '%s' υπάρχει ήδη στον πίνακα '%s'.\n",
                yylineno, col_name, current->name);
        exit(1);
    }

    int col_idx = current->col_count;
    strcpy(current->columns[col_idx].name, col_name);
    current->columns[col_idx].type = type;
    current->columns[col_idx].size = size;
    current->col_count++;
}

void clear_query_tables() {
    current_query_table_count = 0;
}

void add_query_table(const char* name, const char* alias) {
    if (!table_exists(name)) {
        fprintf(stderr, "Σημασιολογικό Σφάλμα (Γραμμή %d): Ο πίνακας '%s' δεν έχει δημιουργηθεί.\n", yylineno, name);
        exit(1);
    }
    strcpy(current_query_tables[current_query_table_count].name, name);
    if (alias) {
        strcpy(current_query_tables[current_query_table_count].alias, alias);
    } else {
        strcpy(current_query_tables[current_query_table_count].alias, "");
    }
    current_query_table_count++;
}
