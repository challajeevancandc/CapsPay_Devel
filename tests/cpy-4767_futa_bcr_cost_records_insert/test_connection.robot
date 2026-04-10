*** Settings ***
Documentation    Simple Database Connection Test
Library          DatabaseLibrary

Force Tags       skip

*** Variables ***
${DB_MODULE}        pyodbc
${DB_NAME}          Caps_Pay_Payroll_Dev_Redesign
${DB_HOST}          cpas-db-dev1.dev.aws.castandcrew.com
${DB_DRIVER}        ODBC Driver 17 for SQL Server

*** Test Cases ***
Test Database Connection
    [Documentation]    Test basic database connectivity
    ${conn_string}=    Set Variable    DRIVER\={${DB_DRIVER}};SERVER\=${DB_HOST};DATABASE\=${DB_NAME};Trusted_Connection\=yes
    Log    Connection String: ${conn_string}
    Connect To Database    ${DB_MODULE}    ${conn_string}
    ${result}=    Query    SELECT 1 AS TestValue
    Log    Query Result: ${result}
    Should Not Be Empty    ${result}
    Disconnect From Database

