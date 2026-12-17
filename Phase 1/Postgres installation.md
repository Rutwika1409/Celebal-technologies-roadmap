PostgreSQL Installation and Setup
=================================

1\. What is PostgreSQL?
-----------------------

PostgreSQL is an open-source Relational Database Management System (RDBMS). Basically, it is software that helps us store, manage and retrieve data in an organised way.

It uses SQL (Structured Query Language) to communicate with databases. We can use SQL to create tables, insert data, update records, delete data and perform different types of analysis.

About PostgreSQL:

*   It is free and open-source.
*   Data is organised into tables containing rows and columns.
*   It supports SQL operations such as joins, filtering, grouping and aggregations.
*   It supports constraints like primary keys and foreign keys to maintain data integrity.
*   It can handle large datasets and complex queries.
    

**What I understood:** PostgreSQL is where the actual data is stored and processed. SQL is the language I use to interact with it.

2\. Why am I using PostgreSQL?
------------------------------

My dataset is available as a CSV file. Could open it in Excel, but to work with SQL and understand how data is stored and analysed using a database.

PostgreSQL gives an environment where I can import the dataset into a table and perform different types of analysis using SQL queries.

For this project, I am using PostgreSQL to:

*   Store the e-commerce dataset in a structured table.
    
*   Analyse sales, profit, customers and product performance.
    
*   Perform calculations and aggregations on the dataset.
    
*   Write and execute SQL queries without depending on Python for the analysis.
    
*   Save my queries so that I can reuse and modify them whenever needed.
    

**What I understood:** Instead of directly analysing a CSV file, I can load it into a database and use SQL to retrieve exactly the information I need.

3\. Installing PostgreSQL
-------------------------

Two main applications:

*   **PostgreSQL:** The actual database server where my data is stored.
*   **pgAdmin 4:** A graphical interface that helps me manage PostgreSQL and execute SQL queries without having to use the command line.
    

I followed these steps to install PostgreSQL on Windows:

1.  Opened the official PostgreSQL download page: [https://www.postgresql.org/download/windows/]
2.  Downloaded and ran the Windows installer.
3.  Selected PostgreSQL Server, pgAdmin 4 and Command Line Tools.
4.  Chose the installation and data directories.
5.  Set a password for the default postgres user.
6.  Kept the default port number 5432.
7.  Completed the installation.
    

** Things I learned during installation:**

*   The PostgreSQL server runs in the background and manages the database.
*   The postgres user is the default administrative user created during installation.
*   The port number 5432 is the default port through which PostgreSQL accepts connections.
*   pgAdmin is just the interface; it connects to the PostgreSQL server to perform operations.
    

4\. Creating a Database in pgAdmin
----------------------------------

PgAdmin 4 and connected to local PostgreSQL server using the password I had created.
I then created a separate database for this project.

Steps followed:
1.  Opened pgAdmin 4.
2.  Expanded the Servers section.
3.  Connected to the installed PostgreSQL server.
4.  Right-clicked Databases and selected Create → Database.
5.  Entered the database name as ecommerce\_analytics.
6.  Saved the database.
    

A server can contain multiple databases, and each database can contain multiple tables.

For this project, I am using ecommerce\_analytics as the main database where I will store and analyse my e-commerce dataset.

5\. Writing and Running SQL Queries
-----------------------------------

Once the database was created, the Query Tool in pgAdmin is used to write and execute SQL commands.

Steps followed:

1.  Expanded the Databases section.
2.  Selected ecommerce\_analytics.
3.  Right-clicked the database and opened Query Tool.
4.  Wrote my table creation query in the editor.
5.  Executed it using the Execute button/F5.

6\. Importing the E-Commerce Dataset
------------------------------------

After creating the table, I imported my e-commerce CSV file into PostgreSQL.

Steps followed:
1.  Located ecommerce\_raw under Schemas → public → Tables.
2.  Right-clicked the table and selected Import/Export Data.
3.  Selected Import mode.
4.  Chose the CSV file from my local system.
5.  Set the format to CSV and enabled the Header option.
6.  Checked the delimiter and other import settings.
7.  Started the import process.

**What I understood:** Creating a table only defines its structure. Importing the CSV is what actually populates the table with data.

7\. My PostgreSQL Workflow
--------------------------

The overall process I followed for this project:

1.  Installed PostgreSQL and pgAdmin 4.
2.  Connected to the local PostgreSQL server.
3.  Created the ecommerce\_analytics database.
4.  Created the ecommerce\_raw table with appropriate data types.
5.  Imported the e-commerce CSV dataset.
6.  Verified the imported records.
7.  Wrote SQL queries in VS Code and executed them using pgAdmin.
8.  Analysed the results and saved important outputs.
    

**My takeaway:** I now understand the basic process of working with PostgreSQL, starting from installation and database creation to importing a dataset and using SQL to analyse it. I also understand the difference between the database server, the database itself and the tool used to interact with it.