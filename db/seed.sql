-- TaskTrack — Seed Data
-- Run this AFTER schema.sql in the Supabase SQL Editor

------------------------------------------------------------
-- CLEANUP (safe to re-run — removes any partial seed data)
------------------------------------------------------------
DELETE FROM task_categories;
DELETE FROM prerequisites;
DELETE FROM solutions;
DELETE FROM user_progress;
DELETE FROM tasks;
DELETE FROM categories;

------------------------------------------------------------
-- CATEGORIES
------------------------------------------------------------

INSERT INTO categories (name, description) VALUES
  ('Algorithms', 'Basic algorithm and programming logic questions'),
  ('C Programming', 'C language tasks: declarations, file I/O, debugging, memory, structs'),
  ('Python', 'Python programming: classes, objects, PDB, bytecode, REPL'),
  ('Databases & SQL', 'SQLite, SQL queries, indexing, schema design'),
  ('Linux & Shell', 'Shell commands, permissions, PATH, redirection, process management'),
  ('File Systems', 'Inodes, blocks, allocation, file formats, metadata'),
  ('Networking & HTTP', 'HTTP, netcat, curl, SSH, port forwarding, encryption'),
  ('Web & Frontend', 'HTML, CSS, DOM, events, responsive design, GitHub Pages'),
  ('AI & Deep Learning', 'LLMs, transformers, models, RAG, MCP, vision APIs'),
  ('Computer Architecture', 'Memory segments, cache, endianness, call stack, SoCs'),
  ('Security & Cryptography', 'Encryption, key generation, checksums, buffer overflow'),
  ('Tools & Workflows', 'Git, debuggers, editors, Postman, terminal recorders'),
  ('Cloud & DevOps', 'AWS, Azure, GCP, service management, deployment'),
  ('Systems & Compilers', 'Compiler bootstrapping, compression, binary tools');

------------------------------------------------------------
-- ALGORITHM TASKS (22 Questions)
------------------------------------------------------------

INSERT INTO tasks (title, description, difficulty) VALUES
('Sum of 2 Numbers', 'Write a program that takes two numbers as input from the user and prints their sum. Handle both integer and decimal inputs gracefully.', 'easy'),
('Product of 3 Numbers', 'Write a program that takes three numbers as input and prints their product. Display the result clearly with the input values.', 'easy'),
('Print the First N Natural Numbers', 'Write a program that takes a number N as input and prints all natural numbers from 1 to N, each on a new line.', 'easy'),
('Print Even Numbers Up to N', 'Write a program that takes a number N as input and prints all even numbers from 1 up to N (inclusive if N is even).', 'easy'),
('Print Odd Numbers Up to N', 'Write a program that takes a number N as input and prints all odd numbers from 1 up to N (inclusive if N is odd).', 'easy'),
('Print the First N Even Numbers', 'Write a program that takes a number N as input and prints the first N even numbers (2, 4, 6, 8, ...). Note: this is different from printing even numbers up to N.', 'easy'),
('Print the First N Odd Numbers', 'Write a program that takes a number N as input and prints the first N odd numbers (1, 3, 5, 7, ...). Note: this is different from printing odd numbers up to N.', 'easy'),
('Sum of N Natural Numbers', 'Write a program that takes a number N as input and calculates the sum of the first N natural numbers (1 + 2 + 3 + ... + N). Print the result.', 'easy'),
('N Multiples of 7', 'Write a program that takes a number N as input and prints the first N multiples of 7 (7, 14, 21, 28, ...).', 'easy'),
('Multiplication Table of a Given Number', 'Write a program that takes a number as input and prints its multiplication table from 1 to 10 in a formatted manner (e.g., 5 x 1 = 5).', 'easy'),
('Multiplication Table Book', 'Write a program that prints multiplication tables for numbers 1 through 20 (a complete multiplication table book). Format each table clearly with headers.', 'medium'),
('Print 1, 4, 9, 16 Up to N Terms', 'Write a program that takes a number N as input and prints the first N perfect squares: 1, 4, 9, 16, 25, ... (i.e., print N terms of the series i*i).', 'easy'),
('Print Perfect Squares Till N', 'Write a program that takes a number N as input and prints all perfect squares that are less than or equal to N. For example, if N=20, print 1, 4, 9, 16.', 'easy'),
('Calculate N Power N', 'Write a program that takes a number N as input and calculates N raised to the power N (N^N). For example, if N=5, the result is 5^5 = 3125.', 'easy'),
('Print 1, 4, 27 Up to N Terms', 'Write a program that takes N as input and prints the first N terms of the series where each term is i^i: 1^1, 2^2, 3^3, 4^4, ... (i.e., 1, 4, 27, 256, ...).', 'medium'),
('Sum of First N Even Numbers', 'Write a program that takes a number N as input and calculates the sum of the first N even numbers (2 + 4 + 6 + ... + 2N). Print the result.', 'easy'),
('Add N, N Times', 'Write a program that takes a number N as input and calculates the result of adding N to itself N times. This is essentially N * N computed using repeated addition only -- no multiplication operator.', 'easy'),
('Factorial of a Given Number', 'Write a program that takes a number N as input and calculates its factorial (N! = 1 x 2 x 3 x ... x N). Handle edge cases like 0! = 1.', 'medium'),
('Comparison of Two Numbers', 'Write a program that takes two numbers as input and determines which one is greater, or if they are equal. Use conditional statements to display the result.', 'easy'),
('Check Whether a Number is Prime', 'Write a program that takes a number as input and checks whether it is a prime number or not. A prime number is divisible only by 1 and itself. Handle edge cases for numbers less than 2.', 'medium'),
('Find Two Numbers Given Sum and Product', 'The sum of two numbers is 20 and their product is 96. Write a program to find these two numbers. Hint: use the quadratic equation approach -- if a + b = 20 and a * b = 96, solve for a and b.', 'medium'),
('Comparison of Three Numbers', 'Write a program that takes three numbers as input and determines the greatest and smallest among them. Handle all cases including when two or all three numbers are equal.', 'easy');

-- Link Algorithm tasks to the Algorithms category
INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t
CROSS JOIN categories c
WHERE c.name = 'Algorithms'
AND t.title IN (
  'Sum of 2 Numbers',
  'Product of 3 Numbers',
  'Print the First N Natural Numbers',
  'Print Even Numbers Up to N',
  'Print Odd Numbers Up to N',
  'Print the First N Even Numbers',
  'Print the First N Odd Numbers',
  'Sum of N Natural Numbers',
  'N Multiples of 7',
  'Multiplication Table of a Given Number',
  'Multiplication Table Book',
  'Print 1, 4, 9, 16 Up to N Terms',
  'Print Perfect Squares Till N',
  'Calculate N Power N',
  'Print 1, 4, 27 Up to N Terms',
  'Sum of First N Even Numbers',
  'Add N, N Times',
  'Factorial of a Given Number',
  'Comparison of Two Numbers',
  'Check Whether a Number is Prime',
  'Find Two Numbers Given Sum and Product',
  'Comparison of Three Numbers'
);

------------------------------------------------------------
-- SYSTEMS & COMPILERS TASKS
------------------------------------------------------------

INSERT INTO tasks (title, description, difficulty) VALUES
('History of the C Compiler',
'Research: When the C language was first created, how was the compiler built and using which languages? Write a summary of compiler bootstrapping.',
'medium'),

('Explore grep and find Commands',
'Explore the grep and find commands on the terminal. Document at least 5 useful flags for each with examples.',
'easy'),

('Custom Binaries on PATH',
'Create your own custom binaries (shell scripts or compiled programs), put them in a folder, and add that folder to the $PATH variable. Verify they run from any directory.',
'medium'),

('How Image Compression Works',
'Research and explain how image compression works. Compare lossy vs lossless compression with examples (JPEG vs PNG).',
'medium');

INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'Systems & Compilers'
AND t.title IN ('History of the C Compiler', 'Explore grep and find Commands', 'Custom Binaries on PATH', 'How Image Compression Works');

------------------------------------------------------------
-- C PROGRAMMING TASKS
------------------------------------------------------------

INSERT INTO tasks (title, description, difficulty) VALUES
('C Declarations, Errors, and Warnings',
'Write down declaration statements, commenting statements, errors, and warnings in C programming. Compile sample code and document all compiler messages.',
'easy'),

('Debug product_function.c',
'Debug product_function.c — identify local variable addresses, return addresses, and verify the increasing/decreasing order of addresses in the stack.',
'hard'),

('C Billing Program',
'Write a billing program that takes item name, number of items, cost per item for multiple items, and prints the total cost and total bill.',
'medium'),

('C Input/Output Redirection',
'For sum.c, create an input.txt which contains the inputs. Use > and < redirection operators with ./sum to pipe input and capture output.',
'medium'),

('Hash Table Lookup in C',
'Find a particular record using a hash table in C. Implement a simple hash table with insert and search operations.',
'hard'),

('Cross-Platform Binary Inspection',
'Create a binary sum.exe on Ubuntu VM, push to GitHub, pull to local machine, and use hexedit or xxd to inspect the binary file contents.',
'medium'),

('Debug Character Conversion in C',
'Debug the code that converts lowercase to uppercase (ch = ch - (''a'' - ''A'')). Print the memory of the variable at every line using memory read.',
'medium'),

('C File I/O: fopen, fprintf, fclose',
'Explore fopen, fprintf, and fclose functions in C. Write a program that creates a file, writes formatted data, and closes it properly.',
'easy'),

('Convert File to Executable with chmod',
'Learn how to convert a file into an executable using chmod. Create a script, set execute permissions, and run it.',
'easy'),

('C Program: Print ASCII Chart',
'Write a C program to print the complete ASCII chart showing character codes 0-127 with their corresponding characters.',
'easy'),

('C Program: Endianness Display',
'Write a C program to print the bytes of an integer in Little Endian style and then in Big Endian style. Verify with your system architecture.',
'medium'),

('C Program: Error File Generation',
'Write a C program that deliberately generates errors (runtime and compile-time) and stores error output in a file using stderr redirection.',
'easy'),

('Explore readelf and Binary Metadata',
'Use readelf with -a and -h options to observe the metadata of a binary file. Document the ELF header fields and section headers.',
'medium'),

('C Static and Global Variables',
'Create a C program with one global variable and one function with two local variables (one static). Compile, verify data segment membership, and print addresses.',
'hard'),

('C Preprocessor Comparison',
'Compile two C programs — one with only stdio.h, another with stdio.h and math.h. Use --save-temps with clang. Compare both .i files and document differences.',
'medium'),

('C Functions: Prime and Product',
'Write functions for prime checking and product calculation in C. Debug them using lldb/gdb and run a backtrace to observe the call stack.',
'medium'),

('C Structs: Applications and Usage',
'Read about struct in C — its applications and the contexts in which it is most commonly used. Write example programs demonstrating struct usage.',
'easy'),

('C typedef: User-Defined Types',
'Explore typedef in C — create user-defined data types and experiment with them. Write programs that use typedef for clarity and abstraction.',
'easy'),

('C Multi-Function Memory Segments',
'Write a C program where main has 2 local variables. Define a second function with a local and static variable. Declare a global variable. Debug and verify all memory segments.',
'hard'),

('Find a Multi-Platform C Project',
'Find a GitHub repository of a C application that works on Windows, macOS, and Linux. Study its build system (Makefile, CMake) and document how it achieves portability.',
'medium');

INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'C Programming'
AND t.title IN (
  'C Declarations, Errors, and Warnings', 'Debug product_function.c', 'C Billing Program',
  'C Input/Output Redirection', 'Hash Table Lookup in C', 'Cross-Platform Binary Inspection',
  'Debug Character Conversion in C', 'C File I/O: fopen, fprintf, fclose',
  'Convert File to Executable with chmod', 'C Program: Print ASCII Chart',
  'C Program: Endianness Display', 'C Program: Error File Generation',
  'Explore readelf and Binary Metadata', 'C Static and Global Variables',
  'C Preprocessor Comparison', 'C Functions: Prime and Product',
  'C Structs: Applications and Usage', 'C typedef: User-Defined Types',
  'C Multi-Function Memory Segments', 'Find a Multi-Platform C Project'
);

------------------------------------------------------------
-- FILE SYSTEMS TASKS
------------------------------------------------------------

INSERT INTO tasks (title, description, difficulty) VALUES
('How Files Are Named and Stored on Disk',
'Research how files are named and stored on disk. Cover inodes, directory entries, and data blocks in your explanation.',
'medium'),

('How the OS Locates a File',
'Research how the operating system locates a file on disk. Explain the role of file allocation tables, inodes, and directory traversal.',
'medium'),

('Disk Space Allocation and Management',
'Research how disk space is allocated and managed. Cover contiguous, linked, and indexed allocation strategies.',
'medium'),

('HFS+ vs HFSX Case Sensitivity',
'Research: How does HFSX differ from HFS+ in terms of case sensitivity? Document the practical implications for developers.',
'easy'),

('Inode Corruption and Recovery',
'Research: What happens when an inode is corrupted or lost? How can file systems recover from such situations?',
'medium'),

('NTFS Encryption History',
'Research: In which version of NTFS was encryption (EFS) introduced? How does it work at a high level?',
'easy'),

('Explore File Formats: Media and Documents',
'Explore the following file formats: MP4, MP3, PDF, DOCX, JPG, PNG. Document what each format contains at a binary level.',
'medium');

INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'File Systems'
AND t.title IN (
  'How Files Are Named and Stored on Disk', 'How the OS Locates a File',
  'Disk Space Allocation and Management', 'HFS+ vs HFSX Case Sensitivity',
  'Inode Corruption and Recovery', 'NTFS Encryption History',
  'Explore File Formats: Media and Documents'
);

------------------------------------------------------------
-- LINUX & SHELL TASKS
------------------------------------------------------------

INSERT INTO tasks (title, description, difficulty) VALUES
('Explore VIM Basics',
'Explore VIM editor: learn modes (normal, insert, visual, command), basic navigation, editing commands, and saving/quitting.',
'easy'),

('Read and Understand man ssh',
'Run man ssh and read the SSH manual thoroughly. Document the most important flags and usage patterns.',
'easy'),

('Handling Files with Spaces in Names',
'Research and demonstrate how to handle files and folders with spaces in their names on the command line.',
'easy'),

('Absolute Path vs Relative Path',
'Explain what an absolute path and a relative path are. Provide examples and demonstrate when to use each.',
'easy'),

('PATH Variable and Custom Binaries via .bashrc',
'Create custom binaries, add their folder to $PATH using .bashrc, and verify they run from three different directory locations.',
'medium'),

('man grep and man find Deep Dive',
'Read man grep and man find thoroughly. Document 10 useful command patterns combining both tools.',
'easy'),

('echo: Suppress Trailing Newline',
'Use man echo to learn how to suppress the trailing newline. Document the -n flag and other useful echo options.',
'easy'),

('Explore exiftool and chmod',
'Use exiftool to view file metadata, then use chmod to change file permissions. Document your observations.',
'easy'),

('I/O Redirection: stdin, stdout, stderr',
'Run a program that takes input from input.txt, saves output to output.txt, and saves errors to error.txt using redirection operators.',
'medium'),

('Explore man tac, tail, head, more',
'Read the man pages for tac, tail, head, and more. Write examples demonstrating each command practical use.',
'easy'),

('cat Error Handling Observation',
'Run cat existing-file non-existing-file and record the errors and observations. Understand how cat handles multiple arguments.',
'easy'),

('Explore ls -l Output',
'Create a file and a directory inside a directory. Run ls -l and observe the output. Document each column meaning.',
'easy'),

('Stop and Restart sshd Service',
'Stop and restart the sshd service using systemctl. Document the commands and verify the service status.',
'easy'),

('Explore pkill Command',
'Explore the pkill command — why and where is it used? Demonstrate with practical examples of process management.',
'easy'),

('Linux Package Installation Analysis',
'Install a few random packages on Linux and understand every word in the output after running the install command.',
'easy'),

('What is Metadata in Different Contexts',
'Explain metadata in different contexts: files, databases, images, HTTP headers. Provide examples for each.',
'medium');

INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'Linux & Shell'
AND t.title IN (
  'Explore VIM Basics', 'Read and Understand man ssh', 'Handling Files with Spaces in Names',
  'Absolute Path vs Relative Path', 'PATH Variable and Custom Binaries via .bashrc',
  'man grep and man find Deep Dive', 'echo: Suppress Trailing Newline',
  'Explore exiftool and chmod', 'I/O Redirection: stdin, stdout, stderr',
  'Explore man tac, tail, head, more', 'cat Error Handling Observation',
  'Explore ls -l Output', 'Stop and Restart sshd Service', 'Explore pkill Command',
  'Linux Package Installation Analysis', 'What is Metadata in Different Contexts'
);

------------------------------------------------------------
-- DATABASES & SQL TASKS
------------------------------------------------------------

INSERT INTO tasks (title, description, difficulty) VALUES
('Explore Basic SQLite',
'Explore basic SQLite using SQL commands: CREATE TABLE, INSERT, SELECT, UPDATE, DELETE. Set up a small database and run queries.',
'easy'),

('Explore REPL Shells for Multiple Languages',
'Explore REPL-type shells and playgrounds for Java, C, SQL, JavaScript, and Python. Document how to start each REPL and run simple expressions.',
'easy'),

('SQLite: Create Table and Inspect with xxd',
'Create a table with name and height columns. Inspect the .db file using xxd before and after inserting data. Document the binary changes.',
'medium'),

('SQLite: Primary Key Experiments',
'In SQLite, experiment with PRIMARY KEY. Test integer, text, and composite primary keys. Observe behavior with duplicates.',
'easy'),

('SQL: Insert a Flight Record',
'Write a SQL query to add a new flight from Visakhapatnam with a duration of 60 minutes into a flights table.',
'easy'),

('Python SQLite Flight Queries',
'Write a Python script that connects to a SQLite database and executes queries to answer flight-related questions.',
'medium'),

('WhatsApp Database Exploration',
'Get the SQLite database file from your WhatsApp onto your computer and explore its schema and data using sqlite3.',
'medium'),

('Database Indexing Performance Test',
'Create dummy data using an AI tool. Measure the time difference for 10 queries with and without database indexing. Document results.',
'medium'),

('What is an Index: Textbook vs Database vs Array',
'Explain what an index means in a textbook, a database, and an array. Compare and contrast the concepts.',
'easy'),

('Is There Metadata in a Database?',
'Research whether databases contain metadata. Explore sqlite_master, information_schema, and system catalogs.',
'easy');

INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'Databases & SQL'
AND t.title IN (
  'Explore Basic SQLite', 'Explore REPL Shells for Multiple Languages',
  'SQLite: Create Table and Inspect with xxd', 'SQLite: Primary Key Experiments',
  'SQL: Insert a Flight Record', 'Python SQLite Flight Queries',
  'WhatsApp Database Exploration', 'Database Indexing Performance Test',
  'What is an Index: Textbook vs Database vs Array', 'Is There Metadata in a Database?'
);

------------------------------------------------------------
-- PYTHON TASKS
------------------------------------------------------------

INSERT INTO tasks (title, description, difficulty) VALUES
('Python Bytecode Disassembly',
'Create a sample.py file (num1=2, num2=3, num1=num1+num2, print(num1)). Use the dis module to inspect its bytecode disassembly.',
'medium'),

('Python Error Generation',
'Write Python code that deliberately generates different types of errors: SyntaxError, TypeError, ValueError, IndexError, KeyError. Observe tracebacks.',
'easy'),

('Debug Python with PDB',
'Debug sum.py using the Python Debugger (PDB). Practice using n, s, p, locals(), and args commands.',
'medium'),

('Python Classes, Objects, and Instances',
'Explore class, object, and instance in Python. Create classes with methods, instantiate objects, and demonstrate instance vs class attributes.',
'medium'),

('Python REPL: Functions',
'Create two Python functions in the Python REPL and call each of them three times. Document the interactive session.',
'easy'),

('Explore PDB: locals() and args',
'In Python PDB, explore the locals() and args commands during debugging. Set breakpoints and inspect variable state at each step.',
'medium');

INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'Python'
AND t.title IN (
  'Python Bytecode Disassembly', 'Python Error Generation', 'Debug Python with PDB',
  'Python Classes, Objects, and Instances', 'Python REPL: Functions', 'Explore PDB: locals() and args'
);

------------------------------------------------------------
-- NETWORKING & HTTP TASKS
------------------------------------------------------------

INSERT INTO tasks (title, description, difficulty) VALUES
('Explore Linux Kernel and TCP Source Code',
'Explore the open-source code of the Linux kernel and TCP implementation. Find the relevant files and document key data structures.',
'hard'),

('Explore netcat and curl',
'Explore netcat and curl commands. Demonstrate making HTTP requests, listening on ports, and transferring data.',
'medium'),

('Read Introduction to HTTP by Launch School',
'Read the Introduction to HTTP book by Launch School. Summarize key concepts: request/response cycle, headers, status codes.',
'easy'),

('Responsive vs Non-Responsive Websites',
'List 4 responsive websites and 4 non-responsive websites. Explain what makes a website responsive and test at different viewports.',
'easy'),

('Raw HTTP Headers with netcat',
'Run netcat -l on a remote server and a VM. Make a request and observe the raw HTTP headers. Document the complete request/response.',
'medium'),

('Ed25519 Key Generation',
'Research Ed25519: What do the public and private keys contain, and how are they generated? Explain the elliptic curve mathematics at a high level.',
'hard'),

('How Long to Break Modern Encryption',
'Research how long a supercomputer would take to break modern encryption (AES-256, RSA-2048). Consider quantum computing threats.',
'medium'),

('What is a Checksum',
'Research what a checksum is and how it is computed. Cover CRC32, MD5, SHA-256 with practical examples.',
'easy'),

('Python HTTP Server Connectivity Test',
'Run a Python HTTP server on Ubuntu and try to connect from a friends browser. Document what happens and explain NAT/firewall implications.',
'medium'),

('Explore Port Forwarding',
'Explore port forwarding to understand how two machines can transfer data across networks. Set up a practical example.',
'medium'),

('HTTPie vs HTTP',
'Research: HTTPie vs HTTP — what is the difference? Compare HTTPie, curl, and wget for making HTTP requests.',
'easy'),

('Explore Postman',
'Explore Postman for API testing. Create a collection, make GET/POST requests, inspect responses, and use environment variables.',
'easy'),

('Client Timeout Behavior',
'Research: When a client connects to a server and the server does not respond within 2 minutes, does the client terminate? Explore timeout behavior.',
'medium'),

('Server Breakpoint Timeout Experiment',
'Start a Python service with a debugger. Add a breakpoint to a function. Make a GET request, let the breakpoint hold, and observe when the client disconnects.',
'medium');

INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'Networking & HTTP'
AND t.title IN (
  'Explore Linux Kernel and TCP Source Code', 'Explore netcat and curl',
  'Read Introduction to HTTP by Launch School', 'Responsive vs Non-Responsive Websites',
  'Raw HTTP Headers with netcat', 'Ed25519 Key Generation',
  'How Long to Break Modern Encryption', 'What is a Checksum',
  'Python HTTP Server Connectivity Test', 'Explore Port Forwarding',
  'HTTPie vs HTTP', 'Explore Postman', 'Client Timeout Behavior',
  'Server Breakpoint Timeout Experiment'
);

------------------------------------------------------------
-- WEB & FRONTEND TASKS
------------------------------------------------------------

INSERT INTO tasks (title, description, difficulty) VALUES
('Explore HTML Tags: p, pre, br',
'Explore HTML tags <p>, <pre>, and <br>. Create a page demonstrating the differences between paragraph, preformatted text, and line break elements.',
'easy'),

('Create a Movie Directory Structure',
'Create a movie directory structure using the command line with folders organized by genre, year, or any logical hierarchy.',
'easy'),

('APK File Exploration',
'Download an APK file, change the extension to .zip, unzip it, and explore its contents. Document the directory structure inside an APK.',
'easy'),

('Explore ASCII, UTF-8, and UTF-16',
'Research and compare ASCII chart, UTF-8, and UTF-16 encoding. Demonstrate how the same character is represented differently in each.',
'medium'),

('Explore File Formats: HTML, XML, Markdown, JSON',
'Explore file formats: HTML, XML, Markdown, markup, JSON, TXT. Create a sample file in each format and compare their structure.',
'easy'),

('URI vs URL vs Link',
'Explore URI, URL, and link — what are the differences? Provide clear examples and diagrams to distinguish them.',
'easy'),

('Explore the DOM',
'Explore the Document Object Model (DOM). Use browser DevTools to inspect, modify, and traverse DOM elements on a live page.',
'medium'),

('DOM Events: Keyboard, Mouse, Form',
'Explore keyboard events, mouse events, button events, text box events, radio button events, and checkbox events. Build a demo page.',
'medium'),

('Why is the Default File Named index.html',
'Research and explain why the default file name is index.html. Trace the convention back to early web servers.',
'easy'),

('GitHub Pages with Markdown',
'Create a website using GitHub Pages with .md files only. Compare README.md with the generated index.html and document the differences.',
'medium'),

('Browser DevTools Network Tab Analysis',
'Open browser DevTools, clear the Network tab, open a website, and observe all activity. Write down your observations about each request type.',
'easy');

INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'Web & Frontend'
AND t.title IN (
  'Explore HTML Tags: p, pre, br', 'Create a Movie Directory Structure',
  'APK File Exploration', 'Explore ASCII, UTF-8, and UTF-16',
  'Explore File Formats: HTML, XML, Markdown, JSON', 'URI vs URL vs Link',
  'Explore the DOM', 'DOM Events: Keyboard, Mouse, Form',
  'Why is the Default File Named index.html', 'GitHub Pages with Markdown',
  'Browser DevTools Network Tab Analysis'
);

------------------------------------------------------------
-- AI & DEEP LEARNING TASKS
------------------------------------------------------------

INSERT INTO tasks (title, description, difficulty) VALUES
('Research: LLM, SLM, TLM, Agents, MCP, RAG',
'Research and understand the following terms: LLM, SLM, TLM, Agents, MCP Server, RAG, Web Services. Write clear definitions and use cases for each.',
'medium'),

('Deep Learning Revolution Pioneer',
'Research: Who is the person who found the new approach to training neural networks that gave rise to the deep learning revolution? Document their contributions.',
'easy'),

('Read: Attention Is All You Need',
'Read and understand the paper "Attention Is All You Need". Summarize the transformer architecture, self-attention mechanism, and its impact.',
'hard'),

('CAPTCHAs as Training Data Collection',
'Research: CAPTCHAs are used to collect annotated training data — explore how this works. Explain reCAPTCHA and its role in digitizing books.',
'easy'),

('Image Segmentation with Vision APIs',
'Explore image segmentation with Vision APIs. Try Google Cloud Vision or similar APIs to segment objects in images.',
'medium'),

('AI Model Research Project',
'Research AI models studied in your batch. For each: document versions, release dates, creator, core specialty, and companies using it.',
'medium'),

('LLM Model Sizes',
'Research: What are the maximum and minimum sizes (in GB) for base LLM models? Compare parameter counts across model families.',
'easy'),

('Alternatives to GitHub',
'Research: What are alternatives to GitHub? Compare GitLab, Bitbucket, Codeberg, Gitea, and SourceHut.',
'easy'),

('Curated Prompt Collection',
'Create a GitHub repo with a curated collection of prompts for different use cases: coding, writing, analysis, creative tasks.',
'medium');

INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'AI & Deep Learning'
AND t.title IN (
  'Research: LLM, SLM, TLM, Agents, MCP, RAG', 'Deep Learning Revolution Pioneer',
  'Read: Attention Is All You Need', 'CAPTCHAs as Training Data Collection',
  'Image Segmentation with Vision APIs', 'AI Model Research Project',
  'LLM Model Sizes', 'Alternatives to GitHub', 'Curated Prompt Collection'
);

------------------------------------------------------------
-- COMPUTER ARCHITECTURE TASKS
------------------------------------------------------------

INSERT INTO tasks (title, description, difficulty) VALUES
('Memory: What Happens When a Program Ends',
'Research: What happens to the data in main memory when a program ends or crashes? Explain virtual memory cleanup and page deallocation.',
'easy'),

('Why Persistent Storage Uses Disks',
'Research: Why do we use hard disks or SSDs to store data permanently? Compare volatile vs non-volatile storage technologies.',
'easy'),

('What is a File System in Simple Words',
'Explain what a file system is in simple words that a beginner would understand. Use analogies to make it clear.',
'easy'),

('File Name vs File Contents',
'Research: What is the difference between a file name and the contents of the file? Explain how the OS tracks both separately.',
'easy'),

('Why Files Are Stored in Blocks',
'Research: Why are files stored in blocks instead of one byte at a time? Explain disk I/O efficiency and block addressing.',
'easy'),

('L1 and L2 Cache: Size and Speed',
'Research: What is the memory size and speed of the L1 and L2 cache in your computer and mobile processor? Compare across devices.',
'easy'),

('SoC Chips in Mobile Phones',
'Research: What types of SoC chips are in your mobile phone? Which company created them? Do they license from ARM?',
'easy'),

('Is a JVM Running on Your Phone',
'Research: Is a JVM running on your mobile phone? Explain ART (Android Runtime) vs JVM and how Android executes Java/Kotlin code.',
'easy'),

('Call Stack: Functions Below Main',
'Write down all the functions that appear below main in the call stack. Debug a program and observe the runtime startup functions.',
'medium'),

('Execution Model Slides: C, Python, Java',
'Create slides explaining the execution model details for C (compiled), Python (interpreted bytecode), and Java (JIT compilation).',
'medium'),

('Return Address Manipulation in Debugger',
'Change the return address to the calling address in a debugger. Observe what happens when the function returns to a different location.',
'hard'),

('Encode Event Types in Optimised Structure',
'Try to encode the information about event types (keyboard, mouse, button, etc.) in an optimised data structure — array, bitfield, or enum.',
'medium');

INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'Computer Architecture'
AND t.title IN (
  'Memory: What Happens When a Program Ends', 'Why Persistent Storage Uses Disks',
  'What is a File System in Simple Words', 'File Name vs File Contents',
  'Why Files Are Stored in Blocks', 'L1 and L2 Cache: Size and Speed',
  'SoC Chips in Mobile Phones', 'Is a JVM Running on Your Phone',
  'Call Stack: Functions Below Main', 'Execution Model Slides: C, Python, Java',
  'Return Address Manipulation in Debugger', 'Encode Event Types in Optimised Structure'
);

------------------------------------------------------------
-- SECURITY & CRYPTOGRAPHY TASKS
------------------------------------------------------------

INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'Security & Cryptography'
AND t.title IN (
  'Ed25519 Key Generation', 'How Long to Break Modern Encryption',
  'What is a Checksum', 'NTFS Encryption History',
  'Return Address Manipulation in Debugger'
);

------------------------------------------------------------
-- TOOLS & WORKFLOWS TASKS
------------------------------------------------------------

INSERT INTO tasks (title, description, difficulty) VALUES
('Find and Understand an Open-Source Project',
'Find a sample open-source project and try to understand its code structure. Document the architecture, dependencies, and build process.',
'medium'),

('Open LLM Models: Where and How',
'Research: Where can you find open LLM models (Hugging Face, Ollama, etc.) and how do you use them locally?',
'easy'),

('Contribute to Open Source',
'Complete two contributions to any open-source project. Document the process: finding issues, forking, submitting PRs.',
'hard'),

('Asciinema: Record lldb Sessions',
'Create 3 recordings of your lldb debugging sessions using Asciinema. Share the recordings with terminal playback links.',
'easy'),

('Write Clean Code: Array Search',
'Write clean, well-structured code for finding a number in an array. Focus on readability, naming, and edge case handling.',
'easy'),

('Install Tools on Local VM',
'Install all the tools used in the remote cloud onto your local virtual machine using a single command (or script).',
'easy'),

('Daily: Open Source Code Reading',
'Spend one hour reading open-source code. Document what you learned about code structure, patterns, and conventions.',
'easy'),

('Running Glossary of New Concepts',
'Write down all new concepts, protocols, libraries, and frameworks encountered. Maintain a running glossary with definitions.',
'easy');

INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'Tools & Workflows'
AND t.title IN (
  'Find and Understand an Open-Source Project', 'Open LLM Models: Where and How',
  'Contribute to Open Source', 'Asciinema: Record lldb Sessions',
  'Write Clean Code: Array Search', 'Install Tools on Local VM',
  'Daily: Open Source Code Reading', 'Running Glossary of New Concepts'
);

------------------------------------------------------------
-- CLOUD & DEVOPS TASKS
------------------------------------------------------------

INSERT INTO tasks (title, description, difficulty) VALUES
('AWS Storage Types: Speed and Cost',
'Research: What are the different types of storage available in AWS services? Document read speed, write speed, and cost for each (S3, EBS, EFS, Instance Store).',
'medium'),

('Cloud VM Instance Types',
'Research: What are the different types of instances (VM sizes) available in AWS, Azure, and Google Cloud? Compare CPU, RAM, and pricing.',
'medium'),

('Build a CLI Client for Your Backend',
'Build a CLI client for your backend application (in addition to any existing web client). Use Python, Node, or any language to call your API endpoints.',
'medium');

INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'Cloud & DevOps'
AND t.title IN (
  'AWS Storage Types: Speed and Cost', 'Cloud VM Instance Types',
  'Build a CLI Client for Your Backend'
);

------------------------------------------------------------
-- Cross-category links (tasks that belong to multiple categories)
------------------------------------------------------------

-- grep/find also belongs to Linux & Shell
INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'Linux & Shell' AND t.title = 'Explore grep and find Commands';

-- Custom binaries also belongs to Linux & Shell
INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'Linux & Shell' AND t.title = 'Custom Binaries on PATH';

-- xxd/hex inspection also belongs to Tools & Workflows
INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'Tools & Workflows' AND t.title = 'Cross-Platform Binary Inspection';

-- DOM events also belongs to Computer Architecture
INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'Computer Architecture' AND t.title = 'DOM Events: Keyboard, Mouse, Form';

-- Network tab also belongs to Networking & HTTP
INSERT INTO task_categories (task_id, category_id)
SELECT t.id, c.id FROM tasks t CROSS JOIN categories c
WHERE c.name = 'Networking & HTTP' AND t.title = 'Browser DevTools Network Tab Analysis';

