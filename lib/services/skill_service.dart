import '../models/skill_model.dart';

class SkillService {
  static final List<SkillModel> _skills = [
    // ==========================================
    // A. PROGRAMMING LANGUAGES
    // ==========================================
    SkillModel(
      id: 'python',
      name: 'Python',
      category: 'Programming Languages',
      difficulty: 'Beginner',
      estimatedLearningTime: '35 Hours',
      description: 'High-level, versatile programming language renowned for readable syntax and vast ecosystem in web development, data science, automation, and AI.',
      whyLearn: 'Python is the world\'s most popular language for beginners, data scientists, and AI researchers. Clean syntax accelerates prototyping and job opportunities.',
      whereUsed: ['Web backends (Django, FastAPI)', 'Machine Learning (PyTorch, TensorFlow)', 'Data analytics (Pandas)', 'Scripting & Automation'],
      prerequisites: ['Basic Computer Literacy'],
      relatedSkills: ['NumPy', 'Pandas', 'SQL', 'Machine Learning', 'FastAPI'],
      careerPaths: ['Data Scientist', 'Software Developer', 'AI Engineer', 'Backend Developer', 'Automation Specialist'],
      relatedBranches: ['CSE', 'ISE', 'AI/ML', 'AI & DS', 'Data Science', 'ECE'],
      tools: ['VS Code', 'Jupyter Notebook', 'PyCharm', 'Python Virtualenv'],
      beginnerTopics: [
        'Syntax, Comments & Indentation',
        'Variables & Dynamic Typing',
        'Data Types (int, float, str, bool)',
        'Arithmetic & Logical Operators',
        'Conditional Statements (if-elif-else)',
        'Loops (for, while, range)',
        'Functions, Arguments & Return Values',
        'Lists & List Comprehensions',
        'Tuples & Immutability',
        'Dictionaries & Key-Value Lookups',
        'Sets & Set Operations',
        'String Methods & Formatting',
        'File Handling (read/write)',
        'Error Handling with try-except'
      ],
      intermediateTopics: [
        'Object-Oriented Programming (Classes & Objects)',
        'Inheritance, Polymorphism & Encapsulation',
        'Modules, Packages & __init__.py',
        'Iterators & Generators (yield)',
        'Decorators & Higher-Order Functions',
        'Virtual Environments (venv, poetry)',
        'HTTP Requests & Consuming REST APIs',
        'Unit Testing with pytest',
        'Regular Expressions (re module)'
      ],
      advancedTopics: [
        'Asynchronous Programming with asyncio',
        'Multithreading vs Multiprocessing (GIL internals)',
        'Metaclasses & Dunder Magic Methods',
        'Performance Profiling (cProfile) & Memory Optimization',
        'C-Extensions & Cython bindings',
        'Package Distribution to PyPI',
        'Production Clean Architecture'
      ],
      projects: [
        SkillProjectModel(
          title: 'CLI Task & Expense Manager',
          difficulty: 'Beginner',
          skillsRequired: ['Variables', 'File I/O', 'Functions', 'JSON'],
          description: 'Build a terminal command-line application that allows users to record, categorize, save, and summarize daily expenses.',
          expectedOutput: 'Interactive CLI supporting add, list, delete, and monthly expense calculation saved to JSON.',
          technologies: ['Python', 'JSON', 'Argparse'],
          estimatedTime: '2 Days',
        ),
        SkillProjectModel(
          title: 'RESTful API with FastAPI and SQLite',
          difficulty: 'Intermediate',
          skillsRequired: ['OOP', 'FastAPI', 'Pydantic', 'SQLAlchemy'],
          description: 'Create an asynchronous REST API managing engineering student notes and bookmarks with CRUD endpoints and automated Swagger documentation.',
          expectedOutput: 'Production-ready web API running with uvicorn with interactive docs at /docs.',
          technologies: ['Python', 'FastAPI', 'SQLite', 'Pydantic'],
          estimatedTime: '4 Days',
        ),
        SkillProjectModel(
          title: 'Asynchronous Web Scraper & Data Pipeline',
          difficulty: 'Advanced',
          skillsRequired: ['Asyncio', 'Aiohttp', 'BeautifulSoup', 'PostgreSQL'],
          description: 'High-concurrency web scraping engine that asynchronously downloads, parses, and loads tech job listings into a PostgreSQL database with rate limiting.',
          expectedOutput: 'Scrapes 1,000+ pages in under 30 seconds with fault-tolerant retry handling.',
          technologies: ['Python', 'Asyncio', 'PostgreSQL', 'Docker'],
          estimatedTime: '1 Week',
        ),
      ],
      resources: [
        SkillResourceModel(
          title: 'Official Python Documentation & Tutorial',
          provider: 'Python Software Foundation',
          url: 'https://docs.python.org/3/tutorial/',
          type: 'Documentation',
          description: 'The authoritative official guide covering Python syntax, data structures, and standard library.',
        ),
        SkillResourceModel(
          title: 'Python for Beginners Full Course',
          provider: 'FreeCodeCamp',
          url: 'https://www.freecodecamp.org/news/learn-python-basics/',
          type: 'Course',
          description: 'Comprehensive guided hands-on course covering fundamental to intermediate programming.',
        ),
      ],
      practicePlatforms: ['LeetCode', 'HackerRank', 'CodeWars'],
      courseModules: [
        CourseModuleModel(
          id: 'py_m1',
          title: 'Module 1 — Language Foundations & Syntax',
          description: 'Master variables, data types, operators, and basic user input/output in Python.',
          lessons: [
            CourseLessonModel(
              id: 'py_l1',
              title: 'Introduction to Python & Environment Setup',
              summary: 'Understand the Python interpreter, REPL, and write your first Hello World program.',
              content: 'Python is an interpreted, high-level, dynamically typed language. Code execution is handled by CPython bytecode.',
              keyTakeaways: ['Print statements', 'Python script execution', 'Indentation rules'],
            ),
            CourseLessonModel(
              id: 'py_l2',
              title: 'Variables, Dynamic Types & Memory References',
              summary: 'Learn how variables act as pointers to memory objects in Python.',
              content: 'In Python, everything is an object. Assigning a = 10 creates an integer object 10 in memory and binds name a to it.',
              keyTakeaways: ['Immutable numbers', 'Strings', 'Type conversion using int() and float()'],
            ),
          ],
          quizQuestion: 'Which of the following is an immutable data type in Python?',
          quizOptions: ['List', 'Dictionary', 'Tuple', 'Set'],
          correctAnswerIndex: 2,
          projectPrompt: 'Build a unit conversion CLI script that converts between Celsius, Fahrenheit, and Kelvin.',
        ),
        CourseModuleModel(
          id: 'py_m2',
          title: 'Module 2 — Control Flow & Iterations',
          description: 'Control program branching with if-else, while loops, and range iteration.',
          lessons: [
            CourseLessonModel(
              id: 'py_l3',
              title: 'Branching Conditions & Truthy Values',
              summary: 'Evaluate boolean expressions with if, elif, and else.',
              content: 'Empty sequences and collections evaluate to False in boolean context.',
              keyTakeaways: ['Logical operators (and, or, not)', 'Truthy and Falsy evaluations'],
            ),
          ],
          quizQuestion: 'What does range(1, 5) produce when converted to a list?',
          quizOptions: ['[1, 2, 3, 4, 5]', '[1, 2, 3, 4]', '[0, 1, 2, 3, 4]', '[2, 3, 4, 5]'],
          correctAnswerIndex: 1,
        ),
      ],
    ),

    SkillModel(
      id: 'cpp',
      name: 'C++',
      category: 'Programming Languages',
      difficulty: 'Intermediate',
      estimatedLearningTime: '45 Hours',
      description: 'High-performance compiled language combining low-level hardware control with object-oriented and generic programming.',
      whyLearn: 'Crucial for competitive programming, operating system kernels, game engines, graphics rendering, and embedded microchips.',
      whereUsed: ['Competitive programming (Codeforces, LeetCode)', 'Game development (Unreal Engine)', 'High-frequency trading', 'Operating systems'],
      prerequisites: ['Basic Logic / C Basics'],
      relatedSkills: ['C', 'Data Structures', 'Algorithms', 'System Design'],
      careerPaths: ['Systems Software Engineer', 'Game Developer', 'High-Frequency Trading Developer', 'Embedded Systems Engineer'],
      relatedBranches: ['CSE', 'ECE', 'Computer Engineering', 'Robotics'],
      tools: ['GCC / Clang', 'GDB Debugger', 'VS Code', 'CMake'],
      beginnerTopics: ['Syntax & Compilation', 'Pointers & References', 'Arrays & Strings', 'Functions & Overloading', 'Structs'],
      intermediateTopics: ['OOP & Class Architecture', 'Dynamic Memory Management (new/delete)', 'STL Containers (vector, map, set)', 'Templates & Generic Programming'],
      advancedTopics: ['Smart Pointers & RAII', 'Move Semantics & R-value References', 'Multithreading with std::thread', 'Memory Model & Concurrency'],
      practicePlatforms: ['LeetCode', 'Codeforces', 'HackerRank'],
    ),

    SkillModel(
      id: 'c',
      name: 'C',
      category: 'Programming Languages',
      difficulty: 'Beginner',
      estimatedLearningTime: '30 Hours',
      description: 'The lingua franca of systems programming. Provides procedural direct hardware access, manual pointer memory management, and speed.',
      whyLearn: 'Understanding C gives you direct comprehension of how computer hardware, CPU registers, and RAM memory actually work.',
      whereUsed: ['Linux Kernel', 'Microcontroller firmware (STM32, AVR)', 'Database storage engines', 'Device drivers'],
      prerequisites: ['None'],
      relatedSkills: ['C++', 'Embedded C', 'Operating Systems', 'Computer Architecture'],
      careerPaths: ['Embedded Firmware Engineer', 'Kernel Developer', 'Firmware Engineer', 'Systems Programmer'],
      relatedBranches: ['CSE', 'ECE', 'EEE', 'Mechatronics'],
      tools: ['GCC', 'Make', 'GDB', 'Valgrind'],
      beginnerTopics: ['Variables & Types', 'Operators & Expressions', 'Control Flow', 'Functions', 'Arrays'],
      intermediateTopics: ['Pointers & Pointer Arithmetic', 'Dynamic Memory (malloc, free)', 'Structures & Unions', 'File I/O'],
      advancedTopics: ['Bitwise Manipulation & Bitfields', 'Function Pointers', 'Memory Leaks & Valgrind', 'Inline Assembly'],
      practicePlatforms: ['HackerRank', 'LeetCode'],
    ),

    SkillModel(
      id: 'java',
      name: 'Java',
      category: 'Programming Languages',
      difficulty: 'Intermediate',
      estimatedLearningTime: '40 Hours',
      description: 'Enterprise-grade object-oriented language running on the JVM with automatic garbage collection, multithreading, and strong type safety.',
      whyLearn: 'Extensively used across global enterprise software, banking infrastructure, Spring Boot backend microservices, and Android apps.',
      whereUsed: ['Enterprise banking backends', 'Spring Boot microservices', 'Android app development', 'Big data processing (Apache Spark/Hadoop)'],
      prerequisites: ['Basic Programming Logic'],
      relatedSkills: ['Spring Boot', 'Kotlin', 'SQL', 'System Design'],
      careerPaths: ['Java Backend Developer', 'Enterprise Architect', 'Software Engineer', 'Android Developer'],
      relatedBranches: ['CSE', 'ISE', 'IT', 'Software Engineering'],
      tools: ['IntelliJ IDEA', 'Maven', 'Gradle', 'JDK 17/21'],
      beginnerTopics: ['JVM Architecture', 'Data Types & Control Flow', 'Methods & Arrays', 'Basic Classes & Objects'],
      intermediateTopics: ['Inheritance & Interfaces', 'Java Collections Framework', 'Exception Handling', 'Generics & Lambda Expressions'],
      advancedTopics: ['Multithreading & Concurrency', 'JVM Memory Model & Garbage Collection Tuning', 'Spring Boot Framework', 'Reflection & Annotations'],
      practicePlatforms: ['LeetCode', 'HackerRank'],
    ),

    SkillModel(
      id: 'javascript',
      name: 'JavaScript',
      category: 'Programming Languages',
      difficulty: 'Beginner',
      estimatedLearningTime: '35 Hours',
      description: 'The native scripting language of the World Wide Web, powering interactive browsers, server-side Node.js applications, and mobile apps.',
      whyLearn: 'Powers 98% of the web. Learning JS allows you to build full-stack web applications, interactive UI, and backend microservices.',
      whereUsed: ['Client-side web browsers', 'Node.js server backends', 'Mobile apps (React Native)', 'Electron desktop apps'],
      prerequisites: ['HTML', 'CSS Basics'],
      relatedSkills: ['TypeScript', 'React', 'Node.js', 'Next.js'],
      careerPaths: ['Frontend Developer', 'Full-Stack Developer', 'Backend Node.js Engineer'],
      relatedBranches: ['CSE', 'ISE', 'IT', 'Software Engineering'],
      tools: ['Chrome DevTools', 'Node.js', 'npm', 'VS Code'],
      beginnerTopics: ['Variables (var, let, const)', 'Data Types & Coercion', 'Functions & Arrow Functions', 'DOM Manipulation', 'Event Listeners'],
      intermediateTopics: ['Asynchronous JS (Promises, async/await)', 'Fetch API & AJAX', 'Closures & Scope', 'Array Higher-Order Methods (map, filter, reduce)', 'ES6+ Modules'],
      advancedTopics: ['Event Loop & Microtask Queue', 'Prototypal Inheritance', 'WebSockets', 'Performance & V8 Engine Optimization'],
      practicePlatforms: ['LeetCode', 'CodeWars'],
    ),

    SkillModel(
      id: 'typescript',
      name: 'TypeScript',
      category: 'Programming Languages',
      difficulty: 'Intermediate',
      estimatedLearningTime: '25 Hours',
      description: 'Typed superset of JavaScript that compiles to clean JS, adding compile-time type safety, interfaces, and refactoring scalability.',
      whyLearn: 'Industry standard for modern web and backend teams to catch bugs during development before code reaches production.',
      whereUsed: ['Next.js & React enterprise applications', 'Node.js backend architectures', 'Angular framework'],
      prerequisites: ['JavaScript Fundamentals'],
      relatedSkills: ['JavaScript', 'React', 'Next.js', 'Node.js'],
      careerPaths: ['Full-Stack Developer', 'Frontend Engineer', 'Web Architect'],
      relatedBranches: ['CSE', 'ISE', 'IT'],
      tools: ['tsc Compiler', 'VS Code', 'ESLint'],
      beginnerTopics: ['Type Annotations', 'Interfaces vs Type Aliases', 'Union & Literal Types', 'Functions with Types'],
      intermediateTopics: ['Generics', 'Utility Types (Partial, Pick, Omit)', 'Enums & Tuples', 'Type Narrowing & Guards'],
      advancedTopics: ['Conditional Types', 'Mapped Types & Keyof', 'Declaration Files (.d.ts)', 'TypeScript Compiler API'],
      practicePlatforms: ['TypeHero', 'LeetCode'],
    ),

    SkillModel(
      id: 'go',
      name: 'Go (Golang)',
      category: 'Programming Languages',
      difficulty: 'Intermediate',
      estimatedLearningTime: '30 Hours',
      description: 'Compiled language engineered by Google for concurrent distributed backend services, cloud-native tools, and high throughput.',
      whyLearn: 'Powers the entire modern cloud infrastructure ecosystem (Docker, Kubernetes, Terraform, Prometheus) with lightning compile speeds.',
      whereUsed: ['Cloud-native microservices', 'Docker & Kubernetes internals', 'High-concurrency network servers'],
      prerequisites: ['Basic C or Python'],
      relatedSkills: ['Docker', 'Kubernetes', 'Microservices', 'Distributed Systems'],
      careerPaths: ['Cloud Infrastructure Engineer', 'Backend Systems Developer', 'DevOps Engineer'],
      relatedBranches: ['CSE', 'IT', 'Software Engineering'],
      tools: ['Go CLI', 'VS Code', 'Docker'],
      beginnerTopics: ['Go Syntax & Variables', 'Pointers in Go', 'Structs & Slices', 'Functions & Multiple Returns'],
      intermediateTopics: ['Goroutines & Channels', 'Interfaces in Go', 'Error Handling Pattern', 'HTTP Standard Library (net/http)'],
      advancedTopics: ['Select statement & Context Package', 'Race Conditions & Sync Package', 'Benchmarking & Profiling with pprof', 'Microservices Architecture'],
      practicePlatforms: ['LeetCode', 'Gophercises'],
    ),

    SkillModel(
      id: 'rust',
      name: 'Rust',
      category: 'Programming Languages',
      difficulty: 'Advanced',
      estimatedLearningTime: '50 Hours',
      description: 'Systems programming language offering memory safety without garbage collection through its innovative borrow checker and ownership model.',
      whyLearn: 'Most loved programming language for building blazingly fast, crash-proof systems software, operating systems, and WebAssembly.',
      whereUsed: ['Linux kernel modules', 'WebAssembly engines', 'High-security cryptography', 'Blockchain nodes (Solana)'],
      prerequisites: ['C or C++ Programming'],
      relatedSkills: ['C++', 'Systems Programming', 'WebAssembly'],
      careerPaths: ['Systems Engineer', 'Security Researcher', 'Blockchain Protocol Developer'],
      relatedBranches: ['CSE', 'Computer Engineering'],
      tools: ['Cargo', 'Rustc', 'VS Code'],
      beginnerTopics: ['Variables & Mutability', 'Ownership & Moving', 'Borrowing & References', 'Data Types & Control Flow'],
      intermediateTopics: ['Structs & Enums', 'Pattern Matching', 'Option & Result Error Handling', 'Traits & Generics'],
      advancedTopics: ['Lifetimes & Borrow Checker', 'Smart Pointers (Box, Rc, Arc)', 'Unsafe Rust & FFI', 'Async Rust with Tokio'],
      practicePlatforms: ['Rustlings', 'LeetCode'],
    ),

    SkillModel(
      id: 'dart',
      name: 'Dart',
      category: 'Programming Languages',
      difficulty: 'Beginner',
      estimatedLearningTime: '25 Hours',
      description: 'Client-optimized programming language developed by Google for fast multiplatform apps on Android, iOS, web, and desktop using Flutter.',
      whyLearn: 'The primary language for Flutter cross-platform development, featuring ahead-of-time (AOT) machine code compilation and JIT hot reload.',
      whereUsed: ['Flutter mobile apps', 'Cross-platform desktop apps', 'Client-side web'],
      prerequisites: ['Basic OOP Knowledge'],
      relatedSkills: ['Flutter', 'Mobile Development', 'Firebase'],
      careerPaths: ['Flutter App Developer', 'Mobile Engineer', 'Cross-Platform App Specialist'],
      relatedBranches: ['CSE', 'ISE', 'IT'],
      tools: ['Dart SDK', 'Flutter CLI', 'VS Code', 'Android Studio'],
      beginnerTopics: ['Variables, Types & Null Safety', 'Operators & Control Flow', 'Functions & Optional Parameters', 'Collections (Lists, Sets, Maps)'],
      intermediateTopics: ['Object-Oriented Classes & Mixins', 'Abstract Classes & Interfaces', 'Asynchronous Futures & Streams', 'Extension Methods'],
      advancedTopics: ['Pattern Matching & Switch Expressions', 'Dart Isolates & Concurrency', 'FFI (Foreign Function Interface) Native C Interop', 'Code Generation with build_runner'],
      practicePlatforms: ['DartPad', 'LeetCode'],
    ),

    // ==========================================
    // B. WEB DEVELOPMENT
    // ==========================================
    SkillModel(
      id: 'react',
      name: 'React.js',
      category: 'Web Development',
      difficulty: 'Intermediate',
      estimatedLearningTime: '35 Hours',
      description: 'Declarative component-based JavaScript frontend library for building modern interactive user interfaces with virtual DOM efficiency.',
      whyLearn: 'The dominant frontend library globally, commanding the largest share of modern web frontend developer openings.',
      whereUsed: ['Interactive web apps (Meta, Netflix, Airbnb)', 'Next.js full-stack sites', 'React Native mobile apps'],
      prerequisites: ['HTML', 'CSS', 'JavaScript (ES6+)'],
      relatedSkills: ['Next.js', 'TypeScript', 'Redux', 'Tailwind CSS'],
      careerPaths: ['Frontend Developer', 'Full-Stack Developer', 'UI Engineer'],
      relatedBranches: ['CSE', 'ISE', 'IT', 'Software Engineering'],
      tools: ['Vite', 'React DevTools', 'npm / pnpm', 'VS Code'],
      beginnerTopics: ['JSX Syntax & Virtual DOM', 'Functional Components', 'Props & State (useState)', 'Handling User Events', 'Conditional Rendering'],
      intermediateTopics: ['Side Effects with useEffect', 'Form Handling & Controlled Components', 'Context API for Global State', 'Custom Hooks Creation', 'Routing with React Router'],
      advancedTopics: ['Performance Optimization (useMemo, useCallback)', 'React 18 Concurrent Rendering', 'Server Components', 'Micro-Frontends Architecture'],
      practicePlatforms: ['Frontend Mentor', 'LeetCode UI'],
    ),

    SkillModel(
      id: 'nextjs',
      name: 'Next.js',
      category: 'Web Development',
      difficulty: 'Intermediate',
      estimatedLearningTime: '30 Hours',
      description: 'Full-stack React framework enabling Server-Side Rendering (SSR), Static Site Generation (SSG), API routes, and optimized routing.',
      whyLearn: 'Industry standard framework for production React applications, providing search engine optimization (SEO) and blazingly fast page loads.',
      whereUsed: ['Production web apps', 'E-commerce platforms', 'High-traffic media websites'],
      prerequisites: ['React.js', 'JavaScript/TypeScript'],
      relatedSkills: ['React', 'TypeScript', 'Node.js', 'Tailwind CSS'],
      careerPaths: ['Full-Stack Web Developer', 'React / Next.js Engineer'],
      relatedBranches: ['CSE', 'ISE', 'IT'],
      tools: ['Vercel CLI', 'VS Code', 'npm'],
      beginnerTopics: ['App Router Architecture', 'Server vs Client Components', 'File-based Routing & Dynamic Routes', 'Image & Font Optimization'],
      intermediateTopics: ['Server Actions & Form Mutations', 'Data Fetching & Incremental Static Regeneration (ISR)', 'API Route Handlers', 'Middleware & Authentication'],
      advancedTopics: ['Streaming with Suspense', 'Edge Runtime Deployment', 'Next.js Cache Optimization', 'Multi-Tenant Applications'],
      practicePlatforms: ['Vercel Next.js Learn'],
    ),

    SkillModel(
      id: 'nodejs',
      name: 'Node.js & Express',
      category: 'Web Development',
      difficulty: 'Intermediate',
      estimatedLearningTime: '35 Hours',
      description: 'Asynchronous event-driven JavaScript runtime built on Chrome\'s V8 engine to construct scalable high-concurrency network servers.',
      whyLearn: 'Allows developers to use a single unified programming language (JavaScript/TypeScript) across both frontend browser and backend servers.',
      whereUsed: ['REST APIs', 'Microservices backends', 'Real-time chat & WebSockets servers'],
      prerequisites: ['JavaScript (Async/Await)'],
      relatedSkills: ['JavaScript', 'Express.js', 'MongoDB', 'PostgreSQL', 'Docker'],
      careerPaths: ['Backend Developer', 'Full-Stack Developer', 'API Engineer'],
      relatedBranches: ['CSE', 'ISE', 'IT'],
      tools: ['Postman', 'Node.js', 'npm', 'Docker'],
      beginnerTopics: ['Node.js Architecture & REPL', 'File System (fs) & Path Modules', 'Express.js Server Setup', 'HTTP Routing & Request/Response'],
      intermediateTopics: ['Express Middleware Pipeline', 'RESTful API Design & Status Codes', 'JWT Authentication & Password Hashing (bcrypt)', 'Connecting MongoDB & PostgreSQL'],
      advancedTopics: ['Event Loop Phases & Libuv internals', 'Streams & Buffers for File Processing', 'WebSockets with Socket.io', 'Cluster Mode & Production Scaling'],
      practicePlatforms: ['Postman API Challenges', 'LeetCode'],
    ),

    // ==========================================
    // C. DATA & DATABASES
    // ==========================================
    SkillModel(
      id: 'sql',
      name: 'SQL & Relational Databases',
      category: 'Data & Databases',
      difficulty: 'Beginner',
      estimatedLearningTime: '25 Hours',
      description: 'The universal declarative language for defining, querying, indexing, and manipulating structured relational databases like PostgreSQL, MySQL, and SQLite.',
      whyLearn: 'Every software application and data science pipeline relies on databases to persist, join, filter, and aggregate business records.',
      whereUsed: ['PostgreSQL', 'MySQL', 'SQLite', 'Snowflake', 'BigQuery', 'Oracle'],
      prerequisites: ['Basic Logic'],
      relatedSkills: ['PostgreSQL', 'Python', 'Database Design', 'Data Warehousing'],
      careerPaths: ['Data Analyst', 'Data Engineer', 'Backend Developer', 'Database Administrator (DBA)'],
      relatedBranches: ['CSE', 'ISE', 'AI & DS', 'Data Science', 'IT'],
      tools: ['DBeaver', 'pgAdmin', 'PostgreSQL', 'MySQL Workbench'],
      beginnerTopics: ['SELECT, WHERE & Filtering', 'Sorting with ORDER BY', 'Aggregate Functions (COUNT, SUM, AVG)', 'GROUP BY & HAVING', 'Basic INSERT, UPDATE, DELETE'],
      intermediateTopics: ['INNER, LEFT, RIGHT, FULL OUTER JOINs', 'Subqueries & Nested Queries', 'Indexes & Primary/Foreign Keys', 'Database Normalization (1NF, 2NF, 3NF)', 'Transactions (ACID properties)'],
      advancedTopics: ['Window Functions (ROW_NUMBER, RANK, LEAD/LAG)', 'Common Table Expressions (CTEs) & Recursive Queries', 'Query Execution Plan Analysis (EXPLAIN ANALYZE)', 'Database Sharding & Read Replicas'],
      practicePlatforms: ['LeetCode SQL', 'HackerRank SQL', 'SQLZoo'],
    ),

    SkillModel(
      id: 'mongodb',
      name: 'MongoDB (NoSQL)',
      category: 'Data & Databases',
      difficulty: 'Beginner',
      estimatedLearningTime: '20 Hours',
      description: 'Leading document-oriented NoSQL database storing data in flexible JSON-like BSON documents for agile prototyping and high horizontal scale.',
      whyLearn: 'Fundamental database component of the MERN (MongoDB, Express, React, Node) stack and flexible schemaless applications.',
      whereUsed: ['MERN Stack web apps', 'Real-time analytics event logging', 'Content management catalogs'],
      prerequisites: ['JSON Basics'],
      relatedSkills: ['Node.js', 'Express.js', 'SQL', 'Redis'],
      careerPaths: ['Full-Stack Developer', 'Backend Engineer', 'NoSQL Database Specialist'],
      relatedBranches: ['CSE', 'ISE', 'IT'],
      tools: ['MongoDB Compass', 'Mongosh CLI', 'Docker'],
      beginnerTopics: ['Documents & Collections', 'CRUD Operations (find, insertOne, updateOne, deleteOne)', 'Query Operators (\$gt, \$in, \$regex)'],
      intermediateTopics: ['Aggregation Pipeline (\$match, \$group, \$sort, \$project)', 'Indexing & Compound Indexes', 'Mongoose ODM in Node.js', 'Schema Validation'],
      advancedTopics: ['Replica Sets & High Availability', 'Sharding & Horizontal Partitioning', 'Change Streams for Real-Time Updates', 'Transactions in MongoDB'],
      practicePlatforms: ['MongoDB University', 'LeetCode'],
    ),

    // ==========================================
    // D. COMPUTER SCIENCE
    // ==========================================
    SkillModel(
      id: 'dsa',
      name: 'Data Structures & Algorithms',
      category: 'Computer Science',
      difficulty: 'Intermediate',
      estimatedLearningTime: '60 Hours',
      description: 'The foundation of efficient software engineering, covering memory layouts, search algorithms, graphs, dynamic programming, and computational complexity.',
      whyLearn: 'The primary metric used by top tech companies (Google, Microsoft, Amazon) during technical coding interviews to assess problem-solving ability.',
      whereUsed: ['Coding interviews', 'Optimizing system latency', 'Search engines', 'Database indexing', 'Game physics'],
      prerequisites: ['C++, Java, or Python Basics'],
      relatedSkills: ['Algorithms', 'Competitive Programming', 'System Design'],
      careerPaths: ['Software Development Engineer (SDE)', 'Algorithm Specialist', 'Systems Architect'],
      relatedBranches: ['CSE', 'ISE', 'IT', 'AI & ML', 'Computer Engineering'],
      tools: ['VS Code', 'LeetCode', 'GDB'],
      beginnerTopics: [
        'Time & Space Complexity (Big-O Notation)',
        'Arrays, Dynamic Sizing & Two-Pointer Technique',
        'Singly & Doubly Linked Lists',
        'Stacks & Monotonic Stack Patterns',
        'Queues, Deques & Circular Buffers',
        'Binary Search on Sorted Arrays'
      ],
      intermediateTopics: [
        'Binary Trees & Tree Traversals (Inorder, Preorder, Postorder)',
        'Binary Search Trees (BST) & Balancing Concepts',
        'Hash Tables, Hash Functions & Collision Resolution',
        'Heaps & Priority Queues',
        'Graph Representations (Adjacency Matrix/List)',
        'Graph Traversals (BFS, DFS)',
        'Recursion & Backtracking'
      ],
      advancedTopics: [
        'Dynamic Programming (1D, 2D, Knapsack, Longest Common Subsequence)',
        'Shortest Path Algorithms (Dijkstra, Bellman-Ford)',
        'Minimum Spanning Trees (Kruskal, Prim)',
        'Tries & Suffix Trees for Text Search',
        'Disjoint Set Union (Union-Find with Path Compression)',
        'Segment Trees & Fenwick Trees for Range Queries'
      ],
      practicePlatforms: ['LeetCode', 'HackerRank', 'Codeforces', 'GeeksforGeeks'],
      courseModules: [
        CourseModuleModel(
          id: 'dsa_m1',
          title: 'Module 1 — Asymptotic Analysis & Arrays',
          description: 'Analyze algorithm efficiency with Big-O and master array pointer manipulation.',
          lessons: [
            CourseLessonModel(
              id: 'dsa_l1',
              title: 'Understanding Big-O Notation',
              summary: 'Evaluate best, average, and worst-case time complexity.',
              content: 'Big-O describes upper bound runtime growth relative to input size N.',
              keyTakeaways: ['O(1) constant', 'O(log N) logarithmic', 'O(N) linear', 'O(N^2) quadratic'],
            ),
            CourseLessonModel(
              id: 'dsa_l2',
              title: 'Two-Pointer Technique',
              summary: 'Solve array problems in linear time with left and right indices.',
              content: 'By maintaining two index pointers moving towards each other, we eliminate redundant nested loops.',
              keyTakeaways: ['Sorted array pair sum', 'Container with most water'],
            ),
          ],
          quizQuestion: 'What is the time complexity of searching in a balanced Binary Search Tree?',
          quizOptions: ['O(1)', 'O(log N)', 'O(N)', 'O(N log N)'],
          correctAnswerIndex: 1,
        ),
      ],
    ),

    SkillModel(
      id: 'operating_systems',
      name: 'Operating Systems',
      category: 'Computer Science',
      difficulty: 'Intermediate',
      estimatedLearningTime: '30 Hours',
      description: 'Studies the core software managing computer hardware resources: processes, threads, virtual memory, paging, file systems, and concurrency synchronization.',
      whyLearn: 'Essential for understanding how programs actually run, how CPU scheduling works, and how to write high-concurrency crash-free software.',
      whereUsed: ['Linux, Windows, macOS internals', 'Cloud server virtualization', 'Embedded RTOS devices'],
      prerequisites: ['Computer Architecture', 'C Programming'],
      relatedSkills: ['C', 'Computer Networks', 'System Design'],
      careerPaths: ['Systems Engineer', 'Kernel Developer', 'Site Reliability Engineer (SRE)'],
      relatedBranches: ['CSE', 'ISE', 'Computer Engineering', 'ECE'],
      tools: ['Linux Terminal', 'QEMU', 'GDB'],
      beginnerTopics: ['OS Roles & Kernel vs User Mode', 'System Calls & Context Switching', 'Process Lifecycle & Process Control Block (PCB)'],
      intermediateTopics: ['CPU Scheduling Algorithms (FCFS, Round Robin, Priority)', 'Threads & Concurrency (Mutex, Semaphores)', 'Deadlocks (Conditions, Prevention, Banker\'s Algorithm)', 'Virtual Memory & Demand Paging'],
      advancedTopics: ['Page Replacement Algorithms (LRU, FIFO)', 'File System Architecture (Inodes, Ext4)', 'Device Drivers & Interrupt Handling', 'Memory Virtualization in Hypervisors'],
      practicePlatforms: ['GeeksforGeeks', 'OS-Three Easy Pieces'],
    ),

    // ==========================================
    // E. DATA SCIENCE
    // ==========================================
    SkillModel(
      id: 'pandas',
      name: 'Pandas & NumPy',
      category: 'Data Science',
      difficulty: 'Beginner',
      estimatedLearningTime: '25 Hours',
      description: 'The premier scientific data manipulation toolkit for Python, offering N-dimensional array vectorized calculations and tabular DataFrame wrangling.',
      whyLearn: 'The primary daily tool for every data scientist and analyst to clean, transform, aggregate, and inspect datasets before modeling.',
      whereUsed: ['Data preprocessing', 'Exploratory data analysis (EDA)', 'Financial time series calculations'],
      prerequisites: ['Python Basics'],
      relatedSkills: ['Python', 'SQL', 'Matplotlib', 'Machine Learning'],
      careerPaths: ['Data Analyst', 'Data Scientist', 'BI Developer', 'Machine Learning Engineer'],
      relatedBranches: ['Data Science', 'AI & DS', 'AI/ML', 'CSE'],
      tools: ['Jupyter Notebook', 'Google Colab', 'Pandas', 'NumPy'],
      beginnerTopics: ['NumPy Arrays & Vectorization', 'Broadcasting & Matrix Operations', 'Pandas Series & DataFrames', 'Reading CSV, Excel, and SQL Data'],
      intermediateTopics: ['Filtering & Indexing (.loc, .iloc)', 'Handling Missing Data (dropna, fillna)', 'Groupby & Aggregation Functions', 'Merging, Joining & Concatenating DataFrames'],
      advancedTopics: ['Pivot Tables & Reshaping (melt)', 'Date & Time Series Analysis', 'Vectorized Performance Optimization', 'Memory Management for Large Datasets'],
      practicePlatforms: ['Kaggle', 'LeetCode Pandas'],
    ),

    SkillModel(
      id: 'powerbi',
      name: 'Power BI & Tableau',
      category: 'Data Science',
      difficulty: 'Beginner',
      estimatedLearningTime: '25 Hours',
      description: 'Industry-leading business intelligence (BI) and interactive data visualization suites turning raw numbers into executive decision dashboards.',
      whyLearn: 'Non-technical executives make multi-million dollar business decisions based on interactive dashboards created in Power BI and Tableau.',
      whereUsed: ['Corporate executive reporting', 'Sales KPI tracking', 'Operations dashboards'],
      prerequisites: ['Excel Basics', 'Basic SQL'],
      relatedSkills: ['SQL', 'Excel for Data Analysis', 'Data Modeling'],
      careerPaths: ['BI Developer', 'Business Analyst', 'Data Analyst'],
      relatedBranches: ['Data Science', 'AI & DS', 'Industrial', 'CSE'],
      tools: ['Microsoft Power BI Desktop', 'Tableau Public', 'Excel'],
      beginnerTopics: ['Data Import & Connection', 'Bar Charts, Line Charts & KPI Cards', 'Basic Slicers & Filters'],
      intermediateTopics: ['DAX Formulas & Measures in Power BI', 'Star Schema & Data Modeling', 'Interactive Tooltips & Drill-Downs', 'Calculated Columns vs Measures'],
      advancedTopics: ['Row-Level Security (RLS)', 'Incremental Refresh & Cloud Publishing', 'Advanced DAX Time Intelligence (YTD, MTD)', 'Embedded Analytics'],
      practicePlatforms: ['NovyPro', 'Kaggle Datasets'],
    ),

    // ==========================================
    // F. MACHINE LEARNING & ARTIFICIAL INTELLIGENCE
    // ==========================================
    SkillModel(
      id: 'machine_learning',
      name: 'Machine Learning',
      category: 'Machine Learning',
      difficulty: 'Intermediate',
      estimatedLearningTime: '45 Hours',
      description: 'Algorithms and statistical models enabling computer systems to learn patterns from historical training data and make predictions without explicit rules.',
      whyLearn: 'Drives modern automated intelligence: recommendation algorithms, medical disease diagnostics, fraud detection, and credit approvals.',
      whereUsed: ['Product recommendations', 'Spam filters', 'Autonomous driving perception', 'Financial credit scoring'],
      prerequisites: ['Python', 'Linear Algebra', 'Calculus', 'Pandas'],
      relatedSkills: ['Scikit-learn', 'Deep Learning', 'PyTorch', 'Statistics'],
      careerPaths: ['Machine Learning Engineer', 'Data Scientist', 'AI Researcher'],
      relatedBranches: ['AI/ML', 'AI & DS', 'Data Science', 'CSE'],
      tools: ['Scikit-learn', 'Jupyter', 'XGBoost', 'Matplotlib'],
      beginnerTopics: ['Supervised vs Unsupervised Learning', 'Linear Regression & Cost Function', 'Logistic Regression for Classification', 'Train/Test Split & Overfitting'],
      intermediateTopics: ['Decision Trees & Random Forests', 'Support Vector Machines (SVM)', 'K-Means Clustering', 'Evaluation Metrics (Precision, Recall, F1, ROC-AUC)', 'Feature Scaling & One-Hot Encoding'],
      advancedTopics: ['Gradient Boosting (XGBoost, LightGBM)', 'Dimensionality Reduction (PCA, t-SNE)', 'Cross-Validation & Hyperparameter Tuning (Optuna)', 'Explainable AI with SHAP & LIME'],
      practicePlatforms: ['Kaggle Competitions', 'HackerRank ML'],
    ),

    SkillModel(
      id: 'deep_learning',
      name: 'Deep Learning & Neural Networks',
      category: 'Artificial Intelligence',
      difficulty: 'Advanced',
      estimatedLearningTime: '50 Hours',
      description: 'Multi-layered artificial neural network architectures modeled after the human brain, powering computer vision, speech recognition, and generative AI.',
      whyLearn: 'The technology behind ChatGPT, facial recognition, self-driving cars, and automated medical cancer imaging diagnostics.',
      whereUsed: ['Computer Vision (YOLO, ResNet)', 'Natural Language Processing (BERT, GPT)', 'Audio speech-to-text (Whisper)'],
      prerequisites: ['Machine Learning', 'Linear Algebra', 'Python'],
      relatedSkills: ['PyTorch', 'TensorFlow', 'Transformers', 'Computer Vision'],
      careerPaths: ['Deep Learning Specialist', 'AI Research Scientist', 'Computer Vision Engineer'],
      relatedBranches: ['AI/ML', 'AI & DS', 'CSE'],
      tools: ['PyTorch', 'TensorFlow / Keras', 'Google Colab GPU', 'Hugging Face'],
      beginnerTopics: ['Artificial Neurons (Perceptron)', 'Activation Functions (ReLU, Sigmoid, Softmax)', 'Forward Propagation & Loss Functions', 'Backpropagation & Gradient Descent'],
      intermediateTopics: ['Convolutional Neural Networks (CNNs) for Images', 'Recurrent Neural Networks (RNNs & LSTMs) for Sequences', 'Dropout, Batch Normalization & Regularization', 'Transfer Learning with Pretrained Models'],
      advancedTopics: ['Attention Mechanism & Transformer Architecture', 'Generative Adversarial Networks (GANs)', 'Model Quantization (ONNX, TensorRT)', 'Distributed Multi-GPU Training'],
      practicePlatforms: ['Kaggle', 'Hugging Face Hub'],
    ),

    SkillModel(
      id: 'generative_ai',
      name: 'Generative AI & LLMs',
      category: 'Artificial Intelligence',
      difficulty: 'Advanced',
      estimatedLearningTime: '40 Hours',
      description: 'Large Language Models (LLMs), Transformer decoders, prompt engineering, vector databases, and Retrieval-Augmented Generation (RAG) systems.',
      whyLearn: 'The most in-demand AI paradigm shift creating conversational agents, automated coding assistants, and enterprise knowledge search engines.',
      whereUsed: ['Enterprise AI chatbots', 'Automated code generation', 'Legal document synthesis', 'Autonomous multi-agent systems'],
      prerequisites: ['Python', 'Deep Learning Basics'],
      relatedSkills: ['PyTorch', 'Deep Learning', 'FastAPI'],
      careerPaths: ['Generative AI Engineer', 'LLM Developer', 'AI Solutions Architect'],
      relatedBranches: ['AI/ML', 'AI & DS', 'CSE'],
      tools: ['LangChain', 'LlamaIndex', 'Pinecone / ChromaDB', 'Ollama', 'Hugging Face'],
      beginnerTopics: ['Tokenization & Vector Embeddings', 'Prompt Engineering (Zero-Shot, Few-Shot, Chain-of-Thought)', 'OpenAI API & Local Models (Ollama)'],
      intermediateTopics: ['Vector Databases (Pinecone, Chroma, FAISS)', 'Retrieval-Augmented Generation (RAG) Architecture', 'Chunking Strategies & Hybrid Search', 'LangChain & LlamaIndex Frameworks'],
      advancedTopics: ['Fine-Tuning LLMs with LoRA & QLoRA', 'Autonomous Multi-Agent Frameworks (LangGraph, CrewAI)', 'Guardrails & Hallucination Mitigation', 'Evaluation Metrics (RAGAS framework)'],
      practicePlatforms: ['Hugging Face', 'Kaggle GenAI'],
    ),

    // ==========================================
    // H. CYBERSECURITY
    // ==========================================
    SkillModel(
      id: 'cybersecurity_fundamentals',
      name: 'Cybersecurity Fundamentals',
      category: 'Cybersecurity',
      difficulty: 'Beginner',
      estimatedLearningTime: '30 Hours',
      description: 'Core security principles (CIA triad), defensive network protection, encryption standards, authentication models, and security hygiene.',
      whyLearn: 'Digital security protects every company, government, and individual from data theft, ransomware, and unauthorized network intrusion.',
      whereUsed: ['Corporate security operations (SOC)', 'Defense networks', 'Online banking protection'],
      prerequisites: ['Basic Networking'],
      relatedSkills: ['Linux', 'Computer Networks', 'Web Security'],
      careerPaths: ['Security Analyst', 'SOC Analyst', 'Information Security Officer'],
      relatedBranches: ['Cyber Security', 'CSE', 'IT'],
      tools: ['Wireshark', 'Nmap', 'Kali Linux', 'Burp Suite'],
      beginnerTopics: ['CIA Triad (Confidentiality, Integrity, Availability)', 'Authentication vs Authorization (MFA, RBAC)', 'Common Threats (Phishing, Malware, Ransomware)', 'Password Hashing & Salt'],
      intermediateTopics: ['Network Defense & Firewalls', 'Vulnerability Assessment with Nmap', 'Packet Inspection with Wireshark', 'Public Key Infrastructure (PKI) & SSL/TLS'],
      advancedTopics: ['SIEM Log Monitoring & Threat Hunting', 'Incident Response Playbooks', 'Zero-Trust Architecture', 'Security Compliance Frameworks (ISO 27001, SOC 2)'],
      practicePlatforms: ['TryHackMe', 'Hack The Box'],
    ),

    // ==========================================
    // I. CLOUD COMPUTING & DEVOPS
    // ==========================================
    SkillModel(
      id: 'docker',
      name: 'Docker & Containerization',
      category: 'DevOps',
      difficulty: 'Beginner',
      estimatedLearningTime: '25 Hours',
      description: 'Packaging applications and dependencies into standardized, lightweight containers that execute identically across any operating system or cloud.',
      whyLearn: 'Eliminates the "it works on my machine" problem and is the universal standard for shipping microservices to production.',
      whereUsed: ['Microservices deployment', 'Local development environments', 'CI/CD automated build pipelines'],
      prerequisites: ['Linux Terminal Basics'],
      relatedSkills: ['Linux', 'Kubernetes', 'CI/CD', 'Cloud Architecture'],
      careerPaths: ['DevOps Engineer', 'Cloud Architect', 'Backend Developer', 'SRE'],
      relatedBranches: ['CSE', 'IT', 'Software Engineering'],
      tools: ['Docker CLI', 'Docker Compose', 'Docker Desktop'],
      beginnerTopics: ['Virtual Machines vs Containers', 'Images & Containers Lifecycle', 'Running Containers (docker run, stop, ps)', 'Port Forwarding & Environment Variables'],
      intermediateTopics: ['Writing Efficient Dockerfiles', 'Multi-Stage Docker Builds', 'Docker Volumes & Persistent Data', 'Docker Compose for Multi-Container Apps'],
      advancedTopics: ['Container Networking Internals', 'Security Hardening (Rootless containers)', 'Image Vulnerability Scanning (Trivy)', 'Optimizing Image Layers & Alpine Linux'],
      practicePlatforms: ['Play with Docker', 'KodeKloud'],
    ),

    SkillModel(
      id: 'kubernetes',
      name: 'Kubernetes (K8s)',
      category: 'DevOps',
      difficulty: 'Advanced',
      estimatedLearningTime: '40 Hours',
      description: 'Open-source container orchestration platform that automates deployment, scaling, healing, and management of containerized workloads.',
      whyLearn: 'The industry-standard platform running planet-scale modern cloud backends across AWS, Google Cloud, and Microsoft Azure.',
      whereUsed: ['Enterprise cloud hosting', 'Auto-scaling high-traffic web applications', 'Multi-cloud architectures'],
      prerequisites: ['Docker', 'Linux', 'Networking'],
      relatedSkills: ['Docker', 'Cloud Fundamentals', 'CI/CD'],
      careerPaths: ['DevOps Engineer', 'Site Reliability Engineer (SRE)', 'Cloud Architect'],
      relatedBranches: ['CSE', 'IT', 'Software Engineering'],
      tools: ['kubectl', 'Minikube / k3s', 'Helm', 'Lens'],
      beginnerTopics: ['K8s Architecture (Control Plane vs Worker Nodes)', 'Pods & Pod Lifecycle', 'Namespaces & Declarative YAML manifests', 'Basic kubectl commands'],
      intermediateTopics: ['Deployments & ReplicaSets', 'Services (ClusterIP, NodePort, LoadBalancer)', 'ConfigMaps & Secrets', 'Ingress Controllers & Routing'],
      advancedTopics: ['Horizontal Pod Autoscaler (HPA)', 'Persistent Volumes (PV & PVC)', 'StatefulSets & DaemonSets', 'Helm Package Management', 'Service Mesh (Istio)'],
      practicePlatforms: ['Killercoda K8s', 'KodeKloud'],
    ),

    SkillModel(
      id: 'cloud_aws',
      name: 'Cloud Computing & AWS',
      category: 'Cloud Computing',
      difficulty: 'Intermediate',
      estimatedLearningTime: '40 Hours',
      description: 'Cloud infrastructure engineering covering virtual computing (EC2), object storage (S3), serverless functions (Lambda), and managed cloud databases.',
      whyLearn: 'Amazon Web Services (AWS) is the world\'s largest cloud provider. Most modern applications are deployed, scaled, and secured on the cloud.',
      whereUsed: ['Hosting web applications', 'Big data lakes', 'Serverless microservices'],
      prerequisites: ['Linux Basics', 'Basic Networking'],
      relatedSkills: ['Docker', 'Linux', 'DevOps', 'Terraform'],
      careerPaths: ['Cloud Solutions Architect', 'Cloud Engineer', 'DevOps Specialist'],
      relatedBranches: ['CSE', 'IT', 'Cloud Computing', 'Software Engineering'],
      tools: ['AWS Management Console', 'AWS CLI', 'Terraform'],
      beginnerTopics: ['Cloud Concepts (IaaS, PaaS, SaaS)', 'AWS Regions & Availability Zones', 'IAM (Users, Roles, Policies)', 'Amazon S3 Object Storage'],
      intermediateTopics: ['EC2 Virtual Machines & Security Groups', 'Virtual Private Cloud (VPC) & Subnets', 'Relational Database Service (RDS)', 'Serverless Functions with AWS Lambda'],
      advancedTopics: ['Application Load Balancers & Auto Scaling Groups', 'CloudFront Content Delivery Network', 'Infrastructure as Code with Terraform', 'Cost Optimization & Well-Architected Framework'],
      practicePlatforms: ['AWS Free Tier', 'A Cloud Guru'],
    ),

    // ==========================================
    // K. MOBILE DEVELOPMENT
    // ==========================================
    SkillModel(
      id: 'flutter',
      name: 'Flutter & Cross-Platform Mobile',
      category: 'Mobile Development',
      difficulty: 'Intermediate',
      estimatedLearningTime: '35 Hours',
      description: 'Google\'s open-source UI software development kit for crafting beautiful, natively compiled multiplatform applications from a single Dart codebase.',
      whyLearn: 'Build iOS, Android, Web, and Desktop applications simultaneously with blazing fast hot reload and native 60/120 FPS graphics performance.',
      whereUsed: ['iOS and Android app development (Google Pay, BMW, Alibaba)', 'Web apps', 'Desktop client apps'],
      prerequisites: ['Dart Programming Basics'],
      relatedSkills: ['Dart', 'Firebase', 'Mobile App Architecture'],
      careerPaths: ['Flutter App Developer', 'Mobile Software Engineer', 'Cross-Platform App Specialist'],
      relatedBranches: ['CSE', 'ISE', 'IT'],
      tools: ['Flutter SDK', 'Android Studio', 'Xcode', 'VS Code'],
      beginnerTopics: ['Widget Tree (Stateless vs StatefulWidget)', 'Layout Widgets (Row, Column, Stack, Container)', 'Scaffold, AppBar & Navigation Routes', 'Handling User Taps & Gestures'],
      intermediateTopics: ['State Management (Provider, Riverpod, Bloc)', 'Asynchronous FutureBuilder & StreamBuilder', 'Consuming REST APIs with http / dio', 'Custom Themes & Dark Mode support'],
      advancedTopics: ['Custom Painters & Complex Animations', 'Local Persistence (Hive, SharedPreferences, SQLite)', 'Platform Channels for Native Swift/Kotlin Interop', 'App Store & Play Store Release Pipelines'],
      practicePlatforms: ['Flutter Codelabs', 'DartPad'],
    ),

    // ==========================================
    // L. DEVELOPER TOOLS & PLATFORMS
    // ==========================================
    SkillModel(
      id: 'git',
      name: 'Git & GitHub',
      category: 'Developer Tools',
      difficulty: 'Beginner',
      estimatedLearningTime: '20 Hours',
      description: 'Distributed version control system for tracking source code revisions, collaborating via branches, pull requests, and automating CI/CD pipelines.',
      whyLearn: 'Every software team on earth uses Git to collaborate, review code, and prevent catastrophic code loss.',
      whereUsed: ['Open source collaboration', 'Enterprise software codebases', 'CI/CD deployment pipelines'],
      prerequisites: ['Command Line Basics'],
      relatedSkills: ['Linux', 'DevOps', 'CI/CD'],
      careerPaths: ['Software Developer', 'DevOps Engineer', 'Open Source Contributor'],
      relatedBranches: ['All Engineering Branches'],
      tools: ['Git CLI', 'GitHub', 'VS Code Source Control'],
      beginnerTopics: ['git init, clone, add, commit', 'git status & git log', 'git push & git pull', 'Creating and Switching Branches (git branch, checkout)'],
      intermediateTopics: ['Merging & Resolving Merge Conflicts', 'Creating & Reviewing Pull Requests', 'git stash & git diff', '.gitignore best practices'],
      advancedTopics: ['Interactive Rebase (git rebase -i)', 'Cherry-Picking Commits (git cherry-pick)', 'Bisecting Bugs with git bisect', 'GitHub Actions CI/CD Workflows'],
      practicePlatforms: ['Learn Git Branching', 'GitHub Skills'],
    ),

    // ==========================================
    // M. CODING & PRACTICE PLATFORMS
    // ==========================================
    SkillModel(
      id: 'leetcode_platform',
      name: 'LeetCode Problem Solving',
      category: 'Coding & Practice Platforms',
      difficulty: 'Intermediate',
      estimatedLearningTime: '50 Hours',
      description: 'The global benchmark coding practice platform for mastering algorithmic problem-solving patterns required in technical recruitment interviews.',
      whyLearn: 'Practicing top LeetCode patterns (Two Pointers, Sliding Window, BFS/DFS, DP) is the proven method to clear tech interviews at Tier-1 companies.',
      whereUsed: ['FAANG/MAANG coding assessments', 'Campus placement technical rounds', 'Competitive programming'],
      prerequisites: ['One Programming Language (Python, C++, or Java)', 'Basic DSA'],
      relatedSkills: ['Data Structures & Algorithms', 'C++', 'Python', 'Java'],
      careerPaths: ['Software Development Engineer', 'Algorithmic Specialist'],
      relatedBranches: ['CSE', 'ISE', 'IT', 'AI & DS'],
      tools: ['LeetCode Online Judge', 'VS Code LeetCode Extension'],
      beginnerTopics: ['Easy Problem Patterns', 'Array & String Manipulation', 'Hash Map Lookups (Two Sum)', 'Stack & Queue Exercises'],
      intermediateTopics: ['Medium Interview Favorites', 'Sliding Window (Longest Substring)', 'Binary Search Variations', 'Graph Traversal Island Problems', 'Tree Path Queries'],
      advancedTopics: ['Hard Dynamic Programming', 'Graph Shortest Paths', 'Monotonic Stack Optimization', 'Bit Manipulation Tricks'],
      practicePlatforms: ['LeetCode.com', 'NeetCode 150'],
    ),

    // ==========================================
    // N. ENGINEERING SOFTWARE
    // ==========================================
    SkillModel(
      id: 'solidworks',
      name: 'SolidWorks (CAD / CAM)',
      category: 'Engineering Software',
      difficulty: 'Intermediate',
      estimatedLearningTime: '40 Hours',
      description: 'Industry-standard 3D parametric computer-aided design (CAD) software for modeling mechanical parts, assemblies, sheet metal, and drawings.',
      whyLearn: 'The primary 3D modeling tool used by automotive, aerospace, robotics, and consumer product design engineering teams worldwide.',
      whereUsed: ['Automotive component design', 'Robotics mechanism chassis', 'Consumer gadget enclosures', 'Manufacturing drawings'],
      prerequisites: ['Engineering Graphics & Drafting'],
      relatedSkills: ['AutoCAD', 'ANSYS', 'Mechanical Design'],
      careerPaths: ['Mechanical Design Engineer', 'Product CAD Specialist', 'Automotive Styling Designer', 'Robotics Hardware Engineer'],
      relatedBranches: ['Mechanical', 'Automobile', 'Aerospace', 'Mechatronics', 'Robotics'],
      tools: ['SolidWorks', '3D Printer Slicers'],
      beginnerTopics: ['2D Sketching & Geometric Constraints', 'Extrude Boss/Base & Extrude Cut', 'Revolve & Sweep Features', 'Fillets, Chamfers & Patterns'],
      intermediateTopics: ['Bottom-Up & Top-Down Assembly Mates', 'Exploded Views & Motion Studies', 'Sheet Metal Design (Bends, Flanges)', 'Engineering 2D Production Drawings with GD&T'],
      advancedTopics: ['Surface Modeling for Aerodynamic Shapes', 'Finite Element Stress Simulation (SolidWorks Simulation)', 'Topology Optimization for Lightweighting', 'Design for Additive Manufacturing (DFAM)'],
      practicePlatforms: ['SolidWorks Certification (CSWA/CSWP)'],
    ),

    SkillModel(
      id: 'matlab_simulink',
      name: 'MATLAB & Simulink',
      category: 'Engineering Software',
      difficulty: 'Intermediate',
      estimatedLearningTime: '35 Hours',
      description: 'High-level technical computing environment and block-diagram simulation platform for algorithm development, control systems, and DSP.',
      whyLearn: 'Essential across electrical, aerospace, automotive, and signal processing industries for simulating mathematical models before physical fabrication.',
      whereUsed: ['Control systems engineering', 'EV motor drive simulations', 'Radar signal processing', 'Aerospace flight dynamics'],
      prerequisites: ['Linear Algebra', 'Calculus', 'Basic Circuits / Dynamics'],
      relatedSkills: ['Control Systems', 'Digital Signal Processing', 'Embedded C'],
      careerPaths: ['Control Systems Engineer', 'Algorithm Developer', 'Automotive Powertrain Specialist'],
      relatedBranches: ['ECE', 'EEE', 'Mechanical', 'Aerospace', 'Mechatronics'],
      tools: ['MATLAB', 'Simulink', 'Stateflow'],
      beginnerTopics: ['Matrix Operations & Vectors', 'Scripting (.m files) & Plotting', 'Logical Indexing & Loops', 'Basic Symbolic Math'],
      intermediateTopics: ['Simulink Block Diagram Modeling', 'Transfer Functions & State-Space Models', 'PID Controller Tuning', 'Signal Filtering & FFT Spectrum Analysis'],
      advancedTopics: ['Embedded C Code Generation from Simulink', 'Hardware-in-the-Loop (HIL) Testing', 'Stateflow Finite State Machines', 'Nonlinear Dynamic Systems Simulation'],
      practicePlatforms: ['MathWorks Cody'],
    ),

    SkillModel(
      id: 'embedded_c',
      name: 'Embedded C & Microcontrollers',
      category: 'Engineering Software',
      difficulty: 'Intermediate',
      estimatedLearningTime: '40 Hours',
      description: 'Extension of C for programming resource-constrained microcontrollers, configuring hardware registers, interrupts, and peripheral communication buses.',
      whyLearn: 'The universal language powering all smart devices, IoT sensor nodes, automotive ECUs, medical implants, and robotics hardware.',
      whereUsed: ['Automotive ECUs', 'IoT hardware nodes', 'Consumer electronic appliances', 'Industrial robotics controllers'],
      prerequisites: ['C Programming', 'Digital Electronics'],
      relatedSkills: ['C', 'Computer Architecture', 'IoT', 'PCB Design'],
      careerPaths: ['Embedded Systems Engineer', 'Firmware Developer', 'IoT Hardware Engineer'],
      relatedBranches: ['ECE', 'EEE', 'Computer Engineering', 'Mechatronics', 'Robotics'],
      tools: ['STM32CubeIDE', 'Keil uVision', 'Logic Analyzer', 'Oscilloscope'],
      beginnerTopics: ['Bitwise Masking & Register Manipulation', 'GPIO Pin Configuration (Input/Output)', 'Hardware Timers & Delay Generation', 'UART Serial Communication'],
      intermediateTopics: ['Hardware Interrupts & NVIC Priority', 'I2C & SPI Sensor Interfacing', 'Analog-to-Digital Converter (ADC) Sampling', 'Pulse Width Modulation (PWM) for Motors'],
      advancedTopics: ['FreeRTOS Real-Time Tasks & Queues', 'Direct Memory Access (DMA) High-Speed Transfers', 'Low-Power Sleep Modes & Watchdog Timers', 'Bare-Metal Bootloader Design'],
      practicePlatforms: ['Wokwi Simulator', 'STM32 Hardware Labs'],
    ),
  ];

  // --- DEPENDENCY PATHS (Visual Learning Paths) ---
  static final List<SkillDependencyPathModel> _dependencyPaths = [
    SkillDependencyPathModel(
      id: 'path_ai_genai',
      title: 'Python to Generative AI & LLMs',
      domain: 'Artificial Intelligence & Data',
      description: 'Master programming foundations, mathematical data science, classical machine learning, and cutting-edge transformer LLMs.',
      skillIds: ['python', 'pandas', 'machine_learning', 'deep_learning', 'generative_ai'],
      targetCareer: 'AI Engineer / Generative AI Specialist',
    ),
    SkillDependencyPathModel(
      id: 'path_fullstack',
      title: 'Modern Full-Stack Web Architecture',
      domain: 'Web & Enterprise Systems',
      description: 'From browser client scripting to reactive components, scalable backend APIs, and distributed database storage.',
      skillIds: ['javascript', 'typescript', 'react', 'nextjs', 'nodejs', 'mongodb'],
      targetCareer: 'Full-Stack Software Engineer',
    ),
    SkillDependencyPathModel(
      id: 'path_core_cs_dsa',
      title: 'Core Computer Science & Algorithmic Problem Solving',
      domain: 'Software Engineering',
      description: 'Master procedural languages, low-level memory allocation, complex data structures, and operating system kernels.',
      skillIds: ['c', 'cpp', 'dsa', 'operating_systems', 'leetcode_platform'],
      targetCareer: 'Software Development Engineer (SDE)',
    ),
    SkillDependencyPathModel(
      id: 'path_cloud_devops',
      title: 'Cloud, Containers & Microservices Infrastructure',
      domain: 'DevOps & Cloud Systems',
      description: 'Automate code packaging, orchestration, automated CI/CD deployment, and high-availability cloud architecture.',
      skillIds: ['git', 'docker', 'kubernetes', 'cloud_aws', 'go'],
      targetCareer: 'DevOps Engineer / Cloud Architect',
    ),
    SkillDependencyPathModel(
      id: 'path_embedded_robotics',
      title: 'Embedded Firmware, Modeling & Hardware Systems',
      domain: 'Hardware & Core Engineering',
      description: 'Learn register-level microcontroller programming, 3D CAD mechanism design, and control systems simulation.',
      skillIds: ['c', 'embedded_c', 'solidworks', 'matlab_simulink'],
      targetCareer: 'Embedded Systems & Robotics Engineer',
    ),
  ];

  // --- QUERY METHODS ---

  static List<SkillModel> getAllSkills() => List.unmodifiable(_skills);

  static SkillModel? getSkillById(String id) {
    final clean = id.toLowerCase().trim();
    try {
      return _skills.firstWhere((s) => s.id.toLowerCase() == clean || s.name.toLowerCase() == clean);
    } catch (_) {
      return null;
    }
  }

  static List<String> getCategories() {
    return [
      'All',
      'Programming Languages',
      'Web Development',
      'Data & Databases',
      'Computer Science',
      'Data Science',
      'Machine Learning',
      'Artificial Intelligence',
      'Cybersecurity',
      'Cloud Computing',
      'DevOps',
      'Mobile Development',
      'Developer Tools',
      'Coding & Practice Platforms',
      'Engineering Software',
    ];
  }

  static List<String> getDifficultyLevels() => ['All', 'Beginner', 'Intermediate', 'Advanced'];

  static List<SkillDependencyPathModel> getDependencyPaths() => List.unmodifiable(_dependencyPaths);

  static List<SkillModel> searchSkills(String query) {
    if (query.trim().isEmpty) return getAllSkills();
    final q = query.toLowerCase().trim();

    return _skills.where((s) {
      return s.name.toLowerCase().contains(q) ||
          s.category.toLowerCase().contains(q) ||
          s.description.toLowerCase().contains(q) ||
          s.careerPaths.any((c) => c.toLowerCase().contains(q)) ||
          s.tools.any((t) => t.toLowerCase().contains(q)) ||
          s.relatedSkills.any((r) => r.toLowerCase().contains(q)) ||
          s.relatedBranches.any((b) => b.toLowerCase().contains(q));
    }).toList();
  }

  static List<SkillModel> filterSkills({
    String? category,
    String? difficulty,
    String? branch,
    String? query,
    String? sortBy,
  }) {
    var list = getAllSkills();

    if (category != null && category != 'All' && category.isNotEmpty) {
      list = list.where((s) => s.category.toLowerCase() == category.toLowerCase()).toList();
    }

    if (difficulty != null && difficulty != 'All' && difficulty.isNotEmpty) {
      list = list.where((s) => s.difficulty.toLowerCase() == difficulty.toLowerCase()).toList();
    }

    if (branch != null && branch != 'All' && branch.isNotEmpty) {
      final cleanBranch = branch.toLowerCase().trim();
      list = list.where((s) => s.relatedBranches.any((b) => b.toLowerCase() == cleanBranch)).toList();
    }

    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase().trim();
      list = list.where((s) {
        return s.name.toLowerCase().contains(q) ||
            s.category.toLowerCase().contains(q) ||
            s.description.toLowerCase().contains(q) ||
            s.careerPaths.any((c) => c.toLowerCase().contains(q)) ||
            s.tools.any((t) => t.toLowerCase().contains(q));
      }).toList();
    }

    if (sortBy != null) {
      switch (sortBy) {
        case 'Beginner friendly':
          list.sort((a, b) => (a.difficulty == 'Beginner' ? 0 : 1).compareTo(b.difficulty == 'Beginner' ? 0 : 1));
          break;
        case 'Shortest learning path':
          list.sort((a, b) => a.estimatedHours.compareTo(b.estimatedHours));
          break;
        case 'Popular':
          list.sort((a, b) => b.careerPaths.length.compareTo(a.careerPaths.length));
          break;
        default:
          break;
      }
    }

    return list;
  }
}
