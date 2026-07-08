#ifndef SYMTABLE_H
#define SYMTABLE_H

// Ορισμός των διαθέσιμων τύπων δεδομένων
typedef enum {
    TYPE_INT,
    TYPE_FLOAT,
    TYPE_VARCHAR,
    TYPE_UNKNOWN
} DataType;

// Δομές δεδομένων
typedef struct {
    char name[100];
    DataType type;
    int size;
} Column;

typedef struct {
    char name[100];
    Column columns[50];
    int col_count;
} Table;

typedef struct {
    char name[100];
    char alias[100];
} QueryTable;

// Δηλώσεις συναρτήσεων που θα χρησιμοποιεί το Bison
void add_table(const char* name);
void add_column(const char* col_name, DataType type, int size);
void clear_query_tables();
void add_query_table(const char* name, const char* alias);

#endif
