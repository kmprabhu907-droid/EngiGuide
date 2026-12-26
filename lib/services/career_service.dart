import '../models/career_model.dart';
import '../models/technology_domain_model.dart';

class CareerService {
  // ==========================================
  // 1. COMPREHENSIVE CAREERS DATABASE (9 GROUPS)
  // ==========================================
  static final List<CareerModel> _careers = [
    // --- SOFTWARE & DEVELOPMENT ---
    CareerModel(
      id: 'software_engineer',
      name: 'Software Engineer',
      category: 'Software & Development',
      description: 'Designs, develops, tests, and maintains robust software systems, algorithms, and application architectures.',
      whatTheyDo: [
        'Write maintainable, modular, and performant source code across team repositories.',
        'Design efficient data structures, algorithms, and architectural components.',
        'Conduct peer code reviews, debug runtime issues, and write automated unit tests.',
        'Collaborate with product managers, QA engineers, and DevOps specialists.'
      ],
      relatedBranches: ['CSE', 'ISE', 'IT', 'Computer Engineering', 'Software Engineering'],
      relatedDomains: ['software_engineering', 'web_development', 'cloud_computing'],
      requiredSkills: ['Data Structures & Algorithms', 'Object-Oriented Programming', 'Git & GitHub', 'System Design'],
      recommendedSkills: ['Docker', 'CI/CD', 'Database Design', 'Unit Testing'],
      programmingLanguages: ['C++', 'Java', 'Python', 'Go'],
      tools: ['VS Code', 'Git', 'IntelliJ IDEA', 'Docker', 'Postman'],
      beginnerSkills: ['Variables, Loops, and Functions', 'Basic Data Structures (Arrays, Strings)', 'Git Version Control'],
      intermediateSkills: ['Trees, Graphs, and Dynamic Programming', 'Design Patterns (Factory, Singleton)', 'Relational Databases (SQL)'],
      advancedSkills: ['Distributed System Design', 'High Concurrency & Multithreading', 'Performance Profiling & Microservices'],
      recommendedCourses: ['DSA Masterclass', 'Object-Oriented Design', 'Operating Systems Internals'],
      recommendedProjects: ['CLI File Compression Tool', 'Multi-Threaded Web Server', 'Distributed Cache Engine'],
      interviewTopics: ['Coding Rounds (LeetCode Medium/Hard)', 'Object-Oriented Design (LLD)', 'System Design (HLD)', 'Concurrency & OS Concepts'],
      portfolioRequirements: ['Active GitHub repository showcasing clean code', '2+ deployed full-stack or systems projects', 'LeetCode problem-solving profile'],
      higherStudyOptions: ['M.S. in Computer Science', 'M.Tech in Software Engineering', 'PhD in Systems Computing'],
      relatedCareers: ['Backend Developer', 'Systems Engineer', 'Software Architect'],
      careerPrerequisites: ['Computer Programming Foundations', 'Basic Linear Algebra and Logic'],
      mathStatisticsRequirements: 'Discrete Mathematics, Graph Theory, and Combinatorics.',
      skillPriorityMatrix: {
        'Data Structures & Algorithms': 5,
        'Object-Oriented Programming': 5,
        'System Design': 4,
        'Git & GitHub': 4,
        'SQL Databases': 4,
        'Operating Systems': 3,
      },
      salaryRange: '₹8 - 28 LPA',
    ),

    CareerModel(
      id: 'frontend_developer',
      name: 'Frontend Developer',
      category: 'Software & Development',
      description: 'Crafts responsive, accessible, interactive, and high-performance user interfaces in web browsers and client applications.',
      whatTheyDo: [
        'Build interactive user interfaces from Figma UI/UX designs using modern web standards.',
        'Optimize client-side rendering speed, Largest Contentful Paint (LCP), and Core Web Vitals.',
        'Consume backend REST and GraphQL APIs with state management libraries.',
        'Ensure web accessibility (WCAG) and cross-browser responsiveness.'
      ],
      relatedBranches: ['CSE', 'ISE', 'IT', 'Software Engineering'],
      relatedDomains: ['web_development', 'mobile_development'],
      requiredSkills: ['JavaScript', 'HTML5 & CSS3', 'React.js', 'TypeScript', 'Web Performance'],
      recommendedSkills: ['Next.js', 'Tailwind CSS', 'Web Accessibility (a11y)', 'Redux / Zustand'],
      programmingLanguages: ['JavaScript', 'TypeScript', 'HTML/CSS'],
      tools: ['VS Code', 'Chrome DevTools', 'Vite', 'Figma', 'npm/pnpm'],
      beginnerSkills: ['Semantic HTML5', 'Responsive CSS Flexbox & Grid', 'JavaScript DOM Manipulation'],
      intermediateSkills: ['React Component Hooks (useState, useEffect)', 'TypeScript Interfaces & Generics', 'REST API Integration'],
      advancedSkills: ['Server Components & SSR with Next.js', 'Web Vitals Performance Optimization', 'Micro-Frontends & Design Systems'],
      recommendedCourses: ['Modern JavaScript Deep Dive', 'React.js Complete Masterclass', 'TypeScript Enterprise Patterns'],
      recommendedProjects: ['Interactive Kanban Productivity Board', 'E-Commerce Storefront with Cart & Stripe', 'Real-Time Crypto Dashboard with WebSockets'],
      interviewTopics: ['JavaScript Event Loop & Closures', 'React Virtual DOM & Reconciliation', 'CSS Layouts & Responsive Units', 'Frontend System Design'],
      portfolioRequirements: ['Live deployed portfolio website', 'Clean UI applications with live demos', 'Accessible and mobile-responsive codebases'],
      higherStudyOptions: ['M.S. in Human-Computer Interaction (HCI)', 'M.S. in Software Engineering'],
      relatedCareers: ['Full Stack Developer', 'UI/UX Engineer', 'Mobile App Developer'],
      careerPrerequisites: ['Web Fundamentals (HTML/CSS)', 'Basic Programming Logic'],
      mathStatisticsRequirements: 'Basic Coordinate Geometry and Responsive Pixel Arithmetic.',
      skillPriorityMatrix: {
        'JavaScript / TypeScript': 5,
        'React.js / Next.js': 5,
        'CSS Layout & Responsive Design': 4,
        'Web Accessibility & Core Web Vitals': 4,
        'State Management': 3,
      },
      salaryRange: '₹6 - 22 LPA',
    ),

    CareerModel(
      id: 'backend_developer',
      name: 'Backend Developer',
      category: 'Software & Development',
      description: 'Engineers server-side business logic, microservices, databases, authentication pipelines, and API integrations.',
      whatTheyDo: [
        'Architect secure, scalable RESTful and gRPC API endpoints for client consumption.',
        'Design relational and NoSQL database schemas, queries, indexes, and transactions.',
        'Implement authentication, authorization, rate-limiting, and data validation.',
        'Integrate message brokers (Kafka, RabbitMQ) and caching systems (Redis).'
      ],
      relatedBranches: ['CSE', 'ISE', 'IT', 'Software Engineering'],
      relatedDomains: ['software_engineering', 'web_development', 'cloud_computing'],
      requiredSkills: ['Node.js / Go / Java', 'SQL & Relational Databases', 'RESTful APIs', 'System Design'],
      recommendedSkills: ['Redis Caching', 'Docker', 'Message Queues (Kafka)', 'PostgreSQL'],
      programmingLanguages: ['Go', 'Java', 'Python', 'TypeScript'],
      tools: ['Postman', 'Docker', 'DBeaver', 'Git', 'Linux'],
      beginnerSkills: ['Server Scripting & HTTP Protocol', 'CRUD Database Operations', 'JSON API Response Handling'],
      intermediateSkills: ['JWT Authentication & Hashing', 'Database Indexing & Normalization', 'Middleware Architecture'],
      advancedSkills: ['Distributed Transactions & Saga Pattern', 'High-Throughput Caching with Redis', 'Kafka Event Streaming Architecture'],
      recommendedCourses: ['Backend Architecture Masterclass', 'Advanced Database Query Optimization', 'Building Microservices'],
      recommendedProjects: ['Multi-Tenant SaaS Authentication Service', 'High-Concurrency Ticket Booking API', 'Real-Time Chat & Notification Server'],
      interviewTopics: ['Database Normalization & ACID Properties', 'API Design & Idempotency', 'Caching Strategies', 'Microservices Communication'],
      portfolioRequirements: ['Production-grade APIs documented with Swagger/Postman', 'Docker Compose configurations', 'Benchmarked database query improvements'],
      higherStudyOptions: ['M.S. in Computer Science (Systems)', 'M.Tech in Information Technology'],
      relatedCareers: ['Software Engineer', 'Full Stack Developer', 'Cloud Engineer'],
      careerPrerequisites: ['Data Structures Basics', 'Basic Database Knowledge'],
      mathStatisticsRequirements: 'Discrete Mathematics and Hashing Probability.',
      skillPriorityMatrix: {
        'API Design (REST / gRPC)': 5,
        'SQL & Database Optimization': 5,
        'System Architecture': 4,
        'Caching & Concurrency': 4,
        'Containerization (Docker)': 3,
      },
      salaryRange: '₹7 - 25 LPA',
    ),

    CareerModel(
      id: 'full_stack_developer',
      name: 'Full Stack Developer',
      category: 'Software & Development',
      description: 'End-to-end software specialist capable of developing intuitive frontend user interfaces and resilient backend systems.',
      whatTheyDo: [
        'Deliver complete features spanning database schemas, API servers, and UI components.',
        'Coordinate state between client browsers, server workers, and database stores.',
        'Deploy and maintain containerized applications on cloud hosting platforms.',
        'Bridge gaps between designers, product managers, and infrastructure engineers.'
      ],
      relatedBranches: ['CSE', 'ISE', 'IT', 'Software Engineering'],
      relatedDomains: ['web_development', 'software_engineering', 'cloud_computing'],
      requiredSkills: ['React / Next.js', 'Node.js / Express', 'PostgreSQL / MongoDB', 'TypeScript', 'Git'],
      recommendedSkills: ['Docker', 'AWS / Vercel', 'Tailwind CSS', 'Prisma / Drizzle ORM'],
      programmingLanguages: ['JavaScript', 'TypeScript', 'Python', 'SQL'],
      tools: ['VS Code', 'Git', 'Docker', 'Postman', 'Vercel'],
      beginnerSkills: ['HTML, CSS, and JS DOM', 'Basic Node.js Server Setup', 'CRUD Database Operations'],
      intermediateSkills: ['React State & Context', 'JWT Auth & Protected Routes', 'Database Relationships & Migrations'],
      advancedSkills: ['Next.js Full-Stack App Router', 'Cloud CI/CD Deployment', 'Distributed Microservices & WebSockets'],
      recommendedCourses: ['Full-Stack Modern Web Bootcamp', 'Enterprise React & Node.js', 'Cloud Deployment for Developers'],
      recommendedProjects: ['Collaborative Project Management App', 'Social Media Platform with Real-Time Feeds', 'AI-Powered SaaS Application with Stripe Billing'],
      interviewTopics: ['Client-Server Lifecycle', 'Database Indexing vs Client Rendering', 'Full-Stack Security & CORS', 'API Architecture'],
      portfolioRequirements: ['2+ complete full-stack web applications deployed online', 'Clean repository structure with README and demo links'],
      higherStudyOptions: ['M.S. in Computer Science', 'M.Tech in Software Engineering'],
      relatedCareers: ['Software Engineer', 'Frontend Developer', 'Backend Developer'],
      careerPrerequisites: ['Web Basics', 'Programming Logic'],
      mathStatisticsRequirements: 'General Logic and Algorithmic Complexity.',
      skillPriorityMatrix: {
        'Full-Stack JavaScript / TypeScript': 5,
        'React / Next.js': 5,
        'REST APIs & Node.js': 4,
        'Relational Databases (SQL)': 4,
        'Cloud Deployment': 3,
      },
      salaryRange: '₹8 - 26 LPA',
    ),

    CareerModel(
      id: 'mobile_app_developer',
      name: 'Mobile App Developer',
      category: 'Software & Development',
      description: 'Develops sleek, native, or cross-platform mobile apps for Android and iOS devices using Flutter, Kotlin, or Swift.',
      whatTheyDo: [
        'Build responsive, touch-optimized user interfaces for phones, tablets, and foldables.',
        'Integrate device hardware APIs (Camera, GPS, Bluetooth, Push Notifications).',
        'Implement offline data caching, background synchronization, and local storage.',
        'Manage Google Play Console and Apple App Store release review pipelines.'
      ],
      relatedBranches: ['CSE', 'ISE', 'IT'],
      relatedDomains: ['mobile_development', 'software_engineering'],
      requiredSkills: ['Flutter / Dart', 'Kotlin / Android', 'Mobile UI Design', 'State Management'],
      recommendedSkills: ['Firebase', 'SQLite / Hive', 'REST API Integration', 'App Store Publishing'],
      programmingLanguages: ['Dart', 'Kotlin', 'Swift'],
      tools: ['Android Studio', 'Xcode', 'Flutter SDK', 'VS Code', 'Git'],
      beginnerSkills: ['Mobile Widget Hierarchies', 'Basic Screen Navigation', 'Handling Taps & Gestures'],
      intermediateSkills: ['State Management (Provider / BLoC)', 'Consuming REST APIs in Mobile', 'Local Storage & Offline Caching'],
      advancedSkills: ['Custom Canvas Animations', 'Platform Channels (Native C / Swift / Kotlin)', 'App Bundle Size Optimization & Release Pipelines'],
      recommendedCourses: ['Flutter & Dart Masterclass', 'Modern Android with Kotlin', 'Cross-Platform Mobile Architecture'],
      recommendedProjects: ['Personal Expense & Budget Tracker', 'Fitness Tracking App with Sensors & Charts', 'Food Delivery App with Map Tracking'],
      interviewTopics: ['Mobile Lifecycle (Activity/Fragment/Widgets)', 'State Management Approaches', 'Memory Leaks & UI Jank Reduction', 'Offline First Architecture'],
      portfolioRequirements: ['1+ app published on Google Play Store or APK demo', 'GitHub repository with clean architecture documentation'],
      higherStudyOptions: ['M.S. in Mobile Computing', 'M.S. in Computer Science'],
      relatedCareers: ['Software Engineer', 'Frontend Developer'],
      careerPrerequisites: ['OOP Foundations', 'Basic UI Concepts'],
      mathStatisticsRequirements: 'Screen Pixel Density and Coordinate Geometry.',
      skillPriorityMatrix: {
        'Flutter & Dart / Kotlin': 5,
        'Mobile UI & Layouts': 5,
        'State Management': 4,
        'API Integration & Storage': 4,
        'Store Deployment': 3,
      },
      salaryRange: '₹7 - 24 LPA',
    ),

    // --- DATA & AI ---
    CareerModel(
      id: 'data_scientist',
      name: 'Data Scientist',
      category: 'Data & AI',
      description: 'Leverages statistical modeling, machine learning, and data analytics to transform raw datasets into predictive strategic intelligence.',
      whatTheyDo: [
        'Explore, clean, and transform messy real-world datasets into structured tabular representations.',
        'Formulate hypotheses, design A/B experiments, and apply statistical tests.',
        'Train, evaluate, and tune machine learning regression and classification models.',
        'Communicate predictive findings to executive stakeholders via interactive dashboards.'
      ],
      relatedBranches: ['Data Science', 'AI & DS', 'AI/ML', 'CSE', 'ISE'],
      relatedDomains: ['data_science', 'machine_learning', 'artificial_intelligence', 'data_analytics'],
      requiredSkills: ['Python for Data Science', 'SQL & Querying', 'Statistics & Probability', 'Pandas & NumPy', 'Machine Learning'],
      recommendedSkills: ['Scikit-learn', 'Power BI / Tableau', 'Feature Engineering', 'Data Storytelling'],
      programmingLanguages: ['Python', 'SQL', 'R'],
      tools: ['Jupyter Notebook', 'Google Colab', 'DBeaver', 'Power BI', 'Git'],
      beginnerSkills: ['Data Manipulation with Pandas & NumPy', 'Exploratory Data Analysis (EDA)', 'SQL Aggregations and Filtering'],
      intermediateSkills: ['Hypothesis Testing & A/B Experiments', 'Supervised Learning (Regression & Classification)', 'Feature Scaling and Encoding'],
      advancedSkills: ['Ensemble Methods (Random Forest, XGBoost)', 'Time Series Forecasting', 'Model Explainability (SHAP & LIME)', 'Production ML Pipelines'],
      recommendedCourses: ['Python for Data Science & ML Bootcamp', 'Applied Statistics for Engineers', 'SQL for Data Analysis'],
      recommendedProjects: ['Customer Churn Prediction with XGBoost', 'House Price Forecasting Pipeline', 'E-Commerce Recommendation System'],
      interviewTopics: ['SQL Joins and Window Functions', 'Overfitting vs Underfitting & Regularization', 'P-Values & Confidence Intervals', 'ML Model Evaluation Metrics (ROC-AUC, Precision/Recall)'],
      portfolioRequirements: ['Kaggle notebook demonstrations with clear markdown', 'End-to-end data pipeline project with published web dashboard'],
      higherStudyOptions: ['M.S. in Data Science', 'M.Tech in Artificial Intelligence', 'PhD in Applied Statistics / Machine Learning'],
      relatedCareers: ['Data Analyst', 'Machine Learning Engineer', 'AI Engineer'],
      careerPrerequisites: ['Python Programming', 'Linear Algebra & Probability'],
      mathStatisticsRequirements: 'Linear Algebra (Matrices, Eigenvalues), Multivariate Calculus, Probability Distributions, and Hypothesis Testing.',
      skillPriorityMatrix: {
        'Python (Pandas, NumPy)': 5,
        'SQL Data Extraction': 5,
        'Statistics & Probability': 5,
        'Machine Learning (Scikit-learn)': 4,
        'Data Visualization': 4,
        'Feature Engineering': 4,
      },
      salaryRange: '₹9 - 30 LPA',
    ),

    CareerModel(
      id: 'machine_learning_engineer',
      name: 'Machine Learning Engineer',
      category: 'Data & AI',
      description: 'Designs, develops, trains, and operationalizes production machine learning pipelines and real-time inference microservices.',
      whatTheyDo: [
        'Convert research ML algorithms into scalable production software services.',
        'Build automated data preprocessing, model training, and evaluation pipelines.',
        'Optimize model inference latency, quantization, and GPU utilization.',
        'Implement model monitoring, concept drift detection, and automated retraining (MLOps).'
      ],
      relatedBranches: ['AI/ML', 'AI & DS', 'Data Science', 'CSE'],
      relatedDomains: ['machine_learning', 'artificial_intelligence', 'cloud_computing'],
      requiredSkills: ['Machine Learning', 'Python', 'PyTorch / TensorFlow', 'Docker', 'FastAPI / ML Serving'],
      recommendedSkills: ['MLOps (MLflow, Kubeflow)', 'Feature Stores', 'XGBoost', 'Distributed Training'],
      programmingLanguages: ['Python', 'C++', 'SQL'],
      tools: ['Docker', 'Jupyter', 'Git', 'MLflow', 'Linux', 'CUDA'],
      beginnerSkills: ['Data Preprocessing & Train/Test Splits', 'Scikit-learn Pipelines', 'Building REST Endpoints with FastAPI'],
      intermediateSkills: ['Deep Learning with PyTorch', 'Hyperparameter Tuning with Optuna', 'Containerizing Models with Docker'],
      advancedSkills: ['High-Throughput Model Serving (Triton, ONNX)', 'Distributed GPU Training', 'Full MLOps Pipeline Automation'],
      recommendedCourses: ['Machine Learning Specialization', 'Deep Learning with PyTorch', 'Production MLOps Engineering'],
      recommendedProjects: ['Real-Time Fraud Detection API with Docker', 'Computer Vision Defect Classifier', 'End-to-End MLOps Pipeline with MLflow'],
      interviewTopics: ['Loss Functions & Optimization (Adam, SGD)', 'Model Latency & Throughput Tradeoffs', 'Handling Imbalanced Datasets', 'ML System Design'],
      portfolioRequirements: ['GitHub repositories with deployed model endpoints', 'Benchmarked model inference comparisons', 'Clean production code structure'],
      higherStudyOptions: ['M.S. in Machine Learning', 'M.Tech in Artificial Intelligence', 'PhD in Deep Learning'],
      relatedCareers: ['Data Scientist', 'AI Engineer', 'Deep Learning Engineer'],
      careerPrerequisites: ['Python Proficiency', 'Linear Algebra & Calculus'],
      mathStatisticsRequirements: 'Matrix Decomposition, Vector Spaces, Multivariable Calculus (Gradients, Jacobians), and Optimization Algorithms.',
      skillPriorityMatrix: {
        'Python & PyTorch / TensorFlow': 5,
        'Machine Learning Algorithms': 5,
        'Model Deployment (FastAPI, Docker)': 4,
        'MLOps & Pipeline Automation': 4,
        'System Architecture': 3,
      },
      salaryRange: '₹10 - 35 LPA',
    ),

    CareerModel(
      id: 'ai_engineer',
      name: 'AI & Generative AI Engineer',
      category: 'Data & AI',
      description: 'Builds cutting-edge applications powered by Large Language Models (LLMs), Transformer architectures, Vector Databases, and Multi-Agent frameworks.',
      whatTheyDo: [
        'Architect Retrieval-Augmented Generation (RAG) knowledge retrieval systems.',
        'Fine-tune foundation models using PEFT techniques like LoRA and QLoRA.',
        'Implement autonomous AI agents using LangChain, LlamaIndex, and LangGraph.',
        'Ensure AI safety, prompt security, hallucination evaluation, and guardrails.'
      ],
      relatedBranches: ['AI/ML', 'AI & DS', 'CSE'],
      relatedDomains: ['artificial_intelligence', 'generative_ai', 'machine_learning'],
      requiredSkills: ['Python', 'Generative AI & LLMs', 'Vector Databases', 'Prompt Engineering', 'LangChain / LlamaIndex'],
      recommendedSkills: ['Fine-Tuning (LoRA)', 'FastAPI', 'RAG Evaluation (Ragas)', 'Docker'],
      programmingLanguages: ['Python', 'TypeScript'],
      tools: ['Ollama', 'Pinecone / ChromaDB', 'Hugging Face', 'Docker', 'Git'],
      beginnerSkills: ['Prompt Engineering Techniques', 'Consuming LLM APIs', 'Vector Embeddings & Semantic Search'],
      intermediateSkills: ['RAG Pipeline Architecture', 'Vector Databases & Chunking Strategies', 'Building Tools with LangChain'],
      advancedSkills: ['Autonomous Multi-Agent Systems (CrewAI, LangGraph)', 'Model Quantization & Local LLM Serving', 'LoRA / QLoRA Domain Fine-Tuning'],
      recommendedCourses: ['Generative AI Architecture', 'Building Production RAG Systems', 'AI Agents Masterclass'],
      recommendedProjects: ['Enterprise Document Q&A RAG Engine', 'Autonomous Software Coding Agent', 'Multimodal Voice & Vision AI Assistant'],
      interviewTopics: ['Transformer Attention Mechanism', 'RAG Failure Modes & Hallucination Mitigation', 'Token Limits & Context Windows', 'Vector Indexing (HNSW)'],
      portfolioRequirements: ['Deployed GenAI applications with real LLM integrations', 'Documented RAG evaluation metrics'],
      higherStudyOptions: ['M.S. in Artificial Intelligence', 'PhD in Generative Computing'],
      relatedCareers: ['Machine Learning Engineer', 'Data Scientist', 'NLP Engineer'],
      careerPrerequisites: ['Python Proficiency', 'Machine Learning Foundations'],
      mathStatisticsRequirements: 'High-Dimensional Vector Spaces, Cosine Distance, Probability Theory, and Attention Softmax Math.',
      skillPriorityMatrix: {
        'Generative AI & LLMs': 5,
        'RAG & Vector Databases': 5,
        'Python & Frameworks (LangChain)': 4,
        'AI Agents & Automation': 4,
        'Fine-Tuning & Quantization': 3,
      },
      salaryRange: '₹12 - 38 LPA',
    ),

    // --- CLOUD & DEVOPS ---
    CareerModel(
      id: 'cloud_engineer',
      name: 'Cloud Engineer',
      category: 'Cloud & DevOps',
      description: 'Designs, provisions, secures, and manages high-availability cloud infrastructure across AWS, Microsoft Azure, or Google Cloud.',
      whatTheyDo: [
        'Provision virtual compute, storage, and networking using Infrastructure as Code (Terraform).',
        'Configure Virtual Private Clouds (VPC), routing tables, and security groups.',
        'Implement cloud identity management (IAM) with least-privilege security principles.',
        'Optimize cloud cost expenditure, uptime, and disaster recovery strategies.'
      ],
      relatedBranches: ['CSE', 'IT', 'Cloud Computing', 'Software Engineering'],
      relatedDomains: ['cloud_computing', 'devops', 'cybersecurity'],
      requiredSkills: ['AWS / Azure / GCP', 'Linux Administration', 'Terraform (IaC)', 'Networking & VPCs'],
      recommendedSkills: ['Docker', 'Kubernetes', 'Cloud Security', 'Python / Bash Scripting'],
      programmingLanguages: ['Bash', 'Python', 'HCL (Terraform)'],
      tools: ['AWS Console', 'AWS CLI', 'Terraform', 'Git', 'Linux Terminal'],
      beginnerSkills: ['Cloud Service Models (IaaS, PaaS, SaaS)', 'Configuring S3 Buckets & EC2 Instances', 'IAM Roles & Policies'],
      intermediateSkills: ['VPC Peering, Subnets, and NAT Gateways', 'Infrastructure as Code with Terraform', 'Relational Database Service (RDS) & Backups'],
      advancedSkills: ['Multi-Region High Availability & Failover', 'Serverless Event-Driven Architectures', 'Cloud Cost Governance & FinOps'],
      recommendedCourses: ['AWS Solutions Architect Training', 'Terraform for Cloud Automation', 'Enterprise Cloud Networking'],
      recommendedProjects: ['Automated Multi-Tier AWS Architecture via Terraform', 'Serverless Image Processing Pipeline with Lambda & S3', 'Disaster Recovery Automated Failover Simulation'],
      interviewTopics: ['VPC Architecture & Subnetting', 'IAM Least Privilege Model', 'Block Storage vs Object Storage', 'High Availability Design'],
      portfolioRequirements: ['Terraform GitHub modules with architectural diagrams', 'Documented cloud deployments adhering to Well-Architected Framework'],
      higherStudyOptions: ['M.S. in Cloud Computing', 'M.S. in Computer Systems'],
      relatedCareers: ['DevOps Engineer', 'Cloud Architect', 'Site Reliability Engineer'],
      careerPrerequisites: ['Networking Basics', 'Command Line Fundamentals'],
      mathStatisticsRequirements: 'IP Subnetting Mathematics and System Availability Calculus (99.99%).',
      skillPriorityMatrix: {
        'Cloud Platforms (AWS / Azure / GCP)': 5,
        'Infrastructure as Code (Terraform)': 5,
        'Networking & Security Groups': 4,
        'Linux Administration': 4,
        'Storage & Database Hosting': 3,
      },
      salaryRange: '₹8 - 28 LPA',
    ),

    CareerModel(
      id: 'devops_engineer',
      name: 'DevOps & SRE Engineer',
      category: 'Cloud & DevOps',
      description: 'Bridges software development and IT operations through automated continuous integration, container orchestration, and system reliability monitoring.',
      whatTheyDo: [
        'Automate continuous integration and continuous delivery (CI/CD) pipelines.',
        'Manage and orchestrate containerized microservices workloads on Kubernetes.',
        'Configure observability dashboards, metrics monitoring, and alert paging (Prometheus, Grafana).',
        'Troubleshoot production incidents, perform root-cause analysis, and conduct blameless post-mortems.'
      ],
      relatedBranches: ['CSE', 'IT', 'Software Engineering'],
      relatedDomains: ['devops', 'cloud_computing', 'software_engineering'],
      requiredSkills: ['Linux', 'Docker', 'Kubernetes', 'CI/CD Pipelines (GitHub Actions / Jenkins)', 'Git'],
      recommendedSkills: ['Prometheus & Grafana', 'Terraform', 'Helm', 'Python / Go Scripting'],
      programmingLanguages: ['Bash', 'Python', 'Go', 'YAML'],
      tools: ['Docker', 'Kubernetes (kubectl)', 'GitHub Actions', 'Prometheus', 'Grafana', 'Helm'],
      beginnerSkills: ['Linux Shell Scripting & Crontabs', 'Writing Dockerfiles & Docker Compose', 'Git Branching Workflows'],
      intermediateSkills: ['Building GitHub Actions CI/CD Pipelines', 'Deploying Pods & Services in Kubernetes', 'Configuring Prometheus Monitoring'],
      advancedSkills: ['Zero-Downtime Deployments (Canary / Blue-Green)', 'Kubernetes Cluster Administration & Service Mesh', 'Infrastructure Chaos Engineering'],
      recommendedCourses: ['Docker & Kubernetes Mastery', 'Production CI/CD Automation', 'Site Reliability Engineering Fundamentals'],
      recommendedProjects: ['End-to-End Automated CI/CD Pipeline for Microservices', 'Kubernetes Cluster with Prometheus & Grafana Monitoring', 'Self-Healing Auto-Scaling Web Service'],
      interviewTopics: ['Container Lifecycle & Layer Caching', 'Kubernetes Ingress & Service Networking', 'CI/CD Rollback Strategies', 'MTTR, MTTD, and SLOs/SLAs'],
      portfolioRequirements: ['Public GitHub repository with automated workflow files', 'Kubernetes deployment YAML manifests with architecture diagrams'],
      higherStudyOptions: ['M.S. in Computer Systems', 'M.Tech in Information Technology'],
      relatedCareers: ['Cloud Engineer', 'Site Reliability Engineer', 'Backend Developer'],
      careerPrerequisites: ['Linux Familiarity', 'Basic Web Concepts'],
      mathStatisticsRequirements: 'Reliability Probability and Percentile Latency Calculations (p95, p99).',
      skillPriorityMatrix: {
        'Docker & Containers': 5,
        'Kubernetes Orchestration': 5,
        'CI/CD Pipelines': 4,
        'Linux Administration & Bash': 4,
        'Monitoring & Observability': 4,
      },
      salaryRange: '₹9 - 30 LPA',
    ),

    // --- CYBERSECURITY ---
    CareerModel(
      id: 'cybersecurity_analyst',
      name: 'Cybersecurity & SOC Analyst',
      category: 'Cybersecurity',
      description: 'Monitors, defends, detects, and responds to unauthorized digital intrusions, malware attacks, and enterprise vulnerabilities.',
      whatTheyDo: [
        'Analyze security event logs in Security Information & Event Management (SIEM) systems.',
        'Investigate and triage suspicious phishing emails, network alerts, and endpoint anomalies.',
        'Execute vulnerability scans and recommend defensive remediation patches.',
        'Participate in incident response workflows during security emergencies.'
      ],
      relatedBranches: ['Cyber Security', 'CSE', 'IT'],
      relatedDomains: ['cybersecurity', 'cloud_computing'],
      requiredSkills: ['Networking Fundamentals', 'Linux Security', 'SIEM & Log Analysis', 'Vulnerability Assessment'],
      recommendedSkills: ['Wireshark', 'Nmap', 'Python for Security', 'Incident Response Playbooks'],
      programmingLanguages: ['Python', 'Bash', 'SQL'],
      tools: ['Wireshark', 'Nmap', 'Splunk / ELK', 'Kali Linux', 'Burp Suite'],
      beginnerSkills: ['OSI Model & TCP/IP Protocols', 'Common Attack Vectors (Phishing, Malware, Brute Force)', 'Basic Linux File Permissions'],
      intermediateSkills: ['Network Packet Analysis with Wireshark', 'Configuring Firewalls & IDS/IPS Rules', 'SIEM Querying & Event Correlation'],
      advancedSkills: ['Threat Hunting & Forensic Artifact Recovery', 'Automated Incident Response Scripting', 'Security Framework Auditing (MITRE ATT&CK)'],
      recommendedCourses: ['CompTIA Security+ Blueprint', 'SOC Analyst Operations', 'Network Defense & Packet Analysis'],
      recommendedProjects: ['Home Lab SIEM & Intrusion Detection System', 'Automated Phishing Analysis Script in Python', 'Vulnerability Assessment Audit Report'],
      interviewTopics: ['TCP Three-Way Handshake & Flags', 'CIA Triad & Defense in Depth', 'Symmetric vs Asymmetric Encryption', 'Incident Response Lifecycle Steps'],
      portfolioRequirements: ['Home lab setup walkthrough on GitHub or blog', 'Sample incident triage analysis report (educational)'],
      higherStudyOptions: ['M.S. in Information Security', 'M.Tech in Cybersecurity'],
      relatedCareers: ['Security Engineer', 'Application Security Engineer', 'Penetration Tester'],
      careerPrerequisites: ['Computer Networks', 'Operating Systems'],
      mathStatisticsRequirements: 'Modular Arithmetic and Cryptographic Number Theory Basics.',
      skillPriorityMatrix: {
        'Network Protocols & Traffic Analysis': 5,
        'SIEM & Log Monitoring': 5,
        'Linux Administration': 4,
        'Vulnerability Assessment': 4,
        'Incident Response': 4,
      },
      salaryRange: '₹7 - 22 LPA',
    ),

    // --- ELECTRONICS & EMBEDDED ---
    CareerModel(
      id: 'embedded_systems_engineer',
      name: 'Embedded Systems & Firmware Engineer',
      category: 'Electronics & Embedded',
      description: 'Programs microcontrollers, writes hardware drivers, and develops firmware for smart devices, automotive ECUs, and robotics.',
      whatTheyDo: [
        'Develop bare-metal and RTOS firmware in C and C++ for microcontrollers (ARM, STM32, ESP32).',
        'Configure low-level communication peripherals (I2C, SPI, UART, CAN bus).',
        'Debug embedded hardware boards using oscilloscopes, logic analyzers, and JTAG probes.',
        'Optimize memory footprint, battery consumption, and execution timing.'
      ],
      relatedBranches: ['ECE', 'EEE', 'Computer Engineering', 'Mechatronics', 'Robotics'],
      relatedDomains: ['embedded_systems', 'iot', 'robotics'],
      requiredSkills: ['Embedded C', 'Microcontroller Architecture (ARM Cortex)', 'Communication Protocols (I2C, SPI, UART)', 'Real-Time Operating Systems (FreeRTOS)'],
      recommendedSkills: ['C++', 'PCB Schematic Reading', 'Hardware Debugging', 'CAN Bus Protocol'],
      programmingLanguages: ['Embedded C', 'C++', 'Assembly Basics', 'Python for Testing'],
      tools: ['STM32CubeIDE', 'Keil uVision', 'Logic Analyzer', 'Oscilloscope', 'Git'],
      beginnerSkills: ['GPIO Control & Bitwise Operations', 'Timer Delays & PWM Signal Generation', 'UART Serial Communication'],
      intermediateSkills: ['Hardware Interrupts & Priority Nesting', 'I2C/SPI Sensor Interfacing', 'ADC Sampling & Data Filtering'],
      advancedSkills: ['FreeRTOS Multi-Task Scheduling & Queues', 'Bare-Metal Bootloader Implementation', 'Ultra-Low-Power Sleep Optimization'],
      recommendedCourses: ['Embedded Systems with ARM Cortex', 'Mastering Microcontroller Firmware', 'Real-Time Operating Systems (RTOS) in C'],
      recommendedProjects: ['Smart Weather Station with Sensor Interfacing & RTOS', 'Automotive CAN Bus Telemetry Logger', 'Custom Bare-Metal Bootloader for STM32'],
      interviewTopics: ['Volatile Keyword & Memory Barriers', 'Pointer Arithmetic & Register Mapping', 'Interrupt Service Routine (ISR) Rules', 'I2C vs SPI Differences'],
      portfolioRequirements: ['GitHub repository with firmware code and hardware circuit diagrams', 'Video demo of working microcontroller hardware prototypes'],
      higherStudyOptions: ['M.S. in Embedded Systems', 'M.Tech in VLSI & Embedded Systems'],
      relatedCareers: ['Firmware Engineer', 'IoT Engineer', 'Robotics Engineer'],
      careerPrerequisites: ['Digital Electronics', 'C Programming'],
      mathStatisticsRequirements: 'Boolean Algebra, Binary/Hexadecimal Arithmetic, and Signal Sampling Nyquist Theorem.',
      skillPriorityMatrix: {
        'Embedded C Programming': 5,
        'Microcontroller Architecture': 5,
        'Bus Protocols (I2C / SPI / UART)': 5,
        'RTOS & Concurrency': 4,
        'Hardware Debugging (Oscilloscope)': 4,
      },
      salaryRange: '₹7 - 24 LPA',
    ),

    // --- ROBOTICS & AUTOMATION ---
    CareerModel(
      id: 'robotics_engineer',
      name: 'Robotics & Automation Engineer',
      category: 'Robotics & Automation',
      description: 'Integrates mechanical kinematics, sensor perception, actuators, and intelligent control algorithms into autonomous robotic systems.',
      whatTheyDo: [
        'Design robotic kinematics, link geometries, and motor transmission systems.',
        'Develop autonomous navigation, SLAM, and path-planning algorithms in ROS / ROS2.',
        'Integrate computer vision and LiDAR sensors for obstacle detection and environment mapping.',
        'Tune PID controllers and state-space models for precise robotic arm trajectory execution.'
      ],
      relatedBranches: ['Robotics & Automation', 'Mechatronics', 'Mechanical', 'ECE', 'AI/ML'],
      relatedDomains: ['robotics', 'automation', 'embedded_systems', 'computer_vision'],
      requiredSkills: ['Robot Operating System (ROS / ROS2)', 'C++ & Python', 'Kinematics & Dynamics', 'Sensor Fusion & SLAM', 'Control Systems'],
      recommendedSkills: ['Computer Vision (OpenCV)', 'Gazebo Simulation', 'SolidWorks CAD', 'Embedded Electronics'],
      programmingLanguages: ['C++', 'Python', 'MATLAB'],
      tools: ['ROS2', 'Gazebo Simulator', 'RViz', 'SolidWorks', 'MATLAB/Simulink', 'Git'],
      beginnerSkills: ['ROS2 Nodes, Topics, and Messages', 'Coordinate Frames and TF2 Transforms', 'Basic Kinematics (Forward & Inverse)'],
      intermediateSkills: ['Gazebo 3D Physics Simulation', 'PID Motor Control Tuning', 'Sensor Fusion (LiDAR, IMU, Odometry)'],
      advancedSkills: ['Simultaneous Localization and Mapping (SLAM)', 'Nav2 Autonomous Path Planning', 'Reinforcement Learning for Robotic Motion'],
      recommendedCourses: ['ROS2 for Robotics Developers', 'Robotics Kinematics & Mathematical Control', 'Autonomous Mobile Robots'],
      recommendedProjects: ['Autonomous Differential Drive Robot with LiDAR SLAM', '6-DOF Robotic Arm Inverse Kinematics Simulator', 'Vision-Guided Pick-and-Place Robotic System'],
      interviewTopics: ['Forward vs Inverse Kinematics', 'Euler Angles vs Quaternions', 'Kalman Filter & Odometry Fusion', 'PID Loop Tuning Principles'],
      portfolioRequirements: ['Gazebo simulation videos and physical robot build demos', 'GitHub repositories containing ROS2 workspace packages'],
      higherStudyOptions: ['M.S. in Robotics', 'M.Tech in Robotics & Mechatronics', 'PhD in Autonomous Systems'],
      relatedCareers: ['Control Systems Engineer', 'Embedded Systems Engineer', 'Autonomous Vehicles Engineer'],
      careerPrerequisites: ['Linear Algebra', 'Physics (Mechanics & Electricity)', 'C++ / Python Basics'],
      mathStatisticsRequirements: 'Rotational Matrices, Quaternions, Jacobian Matrices, Differential Equations, and Probability (Bayesian Filters).',
      skillPriorityMatrix: {
        'ROS2 & Simulation': 5,
        'Robotic Kinematics & Control': 5,
        'C++ & Python': 4,
        'Sensor Fusion & SLAM': 4,
        'Embedded Hardware Integration': 3,
      },
      salaryRange: '₹8 - 26 LPA',
    ),

    // --- CORE ENGINEERING ---
    CareerModel(
      id: 'mechanical_design_engineer',
      name: 'Mechanical Design Engineer',
      category: 'Core Engineering',
      description: 'Designs mechanical components, structural assemblies, automotive parts, and mechanisms using parametric 3D CAD and finite element analysis.',
      whatTheyDo: [
        'Create parametric 3D CAD models of mechanical components and complex assemblies.',
        'Perform finite element stress and thermal simulations (FEA) to validate structural integrity.',
        'Produce engineering 2D manufacturing drawings with Geometric Dimensioning & Tolerancing (GD&T).',
        'Select materials, evaluate manufacturing tolerances, and optimize for production efficiency (DFM/DFA).'
      ],
      relatedBranches: ['Mechanical', 'Automobile', 'Aerospace', 'Mechatronics', 'Manufacturing'],
      relatedDomains: ['semiconductors', 'electric_vehicles', 'green_technology'],
      requiredSkills: ['SolidWorks / CATIA CAD', 'GD&T (ASME Y14.5)', 'Finite Element Analysis (ANSYS)', 'Design for Manufacturing (DFM)'],
      recommendedSkills: ['Material Science', 'Topology Optimization', 'Additive Manufacturing (3D Printing)', 'Automotive Packaging'],
      programmingLanguages: ['MATLAB / Python for Engineering Calculations'],
      tools: ['SolidWorks', 'ANSYS Workbench', 'CATIA', 'AutoCAD', '3D Slicers'],
      beginnerSkills: ['2D Engineering Drafting & Views', '3D Parametric Part Modeling (Extrude, Revolve)', 'Assembly Mates and Bill of Materials'],
      intermediateSkills: ['Geometric Dimensioning & Tolerancing (GD&T)', 'Linear Static FEA Stress Analysis', 'Sheet Metal and Plastic Enclosure Design'],
      advancedSkills: ['Nonlinear & Dynamic Impact Simulation', 'Topology Optimization for Lightweighting', 'Design for Additive Manufacturing (DFAM)'],
      recommendedCourses: ['Certified SolidWorks Associate (CSWA/CSWP) Preparation', 'Engineering GD&T Masterclass', 'Finite Element Analysis with ANSYS'],
      recommendedProjects: ['Automotive Gearbox Mechanical Assembly & Stress Analysis', 'Electric Vehicle Battery Enclosure Design & Thermal Simulation', 'Drone Airframe Lightweighting with Topology Optimization'],
      interviewTopics: ['Stress-Strain Diagram & Failure Theories (Von Mises)', 'Interpreting GD&T Symbols (Feature Control Frames)', 'Fastener & Weld Strength Calculation', 'Material Selection Criteria'],
      portfolioRequirements: ['Engineering drawing portfolio showcasing GD&T standards', 'FEA simulation reports with meshing convergence studies', 'Rendered CAD assemblies'],
      higherStudyOptions: ['M.Tech in Machine Design', 'M.S. in Mechanical Engineering', 'M.Tech in Computational Mechanics'],
      relatedCareers: ['Automotive Engineer', 'Structural Engineer', 'Aerospace Engineer'],
      careerPrerequisites: ['Engineering Mechanics', 'Strength of Materials', 'Engineering Graphics'],
      mathStatisticsRequirements: 'Differential Calculus, Vector Mechanics, Matrix Algebra for FEA, and Statistical Process Control (Tolerance Stack-up).',
      skillPriorityMatrix: {
        '3D CAD Modeling (SolidWorks / CATIA)': 5,
        'GD&T & Manufacturing Drawings': 5,
        'Finite Element Analysis (ANSYS)': 4,
        'Strength of Materials & Mechanics': 4,
        'DFM / DFA Guidelines': 4,
      },
      salaryRange: '₹6 - 20 LPA',
    ),

    // --- PRODUCT & TECHNOLOGY ---
    CareerModel(
      id: 'technical_product_manager',
      name: 'Technical Product Manager',
      category: 'Product & Technology',
      description: 'Leads cross-functional technology roadmaps, defines product requirements, and balances customer needs with engineering feasibility.',
      whatTheyDo: [
        'Formulate product vision, define measurable KPIs, and manage feature prioritization roadmaps.',
        'Author detailed Product Requirement Documents (PRDs) and user stories for engineering squads.',
        'Analyze user metrics, conduct A/B testing, and gather customer feedback.',
        'Coordinate sprint planning and communicate product strategy to executive leadership.'
      ],
      relatedBranches: ['CSE', 'ISE', 'IT', 'Industrial', 'Software Engineering'],
      relatedDomains: ['software_engineering', 'data_analytics', 'fintech'],
      requiredSkills: ['Product Strategy & Roadmapping', 'Data Analytics & Metrics (SQL)', 'Agile / Scrum Methodologies', 'User Experience (UX) Principles'],
      recommendedSkills: ['System Architecture Basics', 'A/B Testing', 'Customer Discovery', 'Figma Wireframing'],
      programmingLanguages: ['SQL', 'Basic Python'],
      tools: ['Jira', 'Notion', 'Figma', 'Mixpanel', 'Google Analytics', 'SQL'],
      beginnerSkills: ['Writing Clear User Stories & Acceptance Criteria', 'Understanding Agile & Sprint Cycles', 'Product Metrics (DAU, Retention, Churn)'],
      intermediateSkills: ['Product Requirement Document (PRD) Authoring', 'SQL Product Funnel Analysis', 'User Journey Mapping in Figma'],
      advancedSkills: ['Experimentation Design & A/B Testing Significance', 'Technical Architecture Feasibility Assessment', 'Go-to-Market (GTM) Strategy Execution'],
      recommendedCourses: ['Product Management Foundations', 'Data-Driven Decision Making with SQL', 'Agile & Scrum Certification Guide'],
      recommendedProjects: ['Comprehensive PRD and Wireframes for a FinTech App', 'Feature Prioritization Matrix and Trade-Off Analysis', 'A/B Test Design Document with Statistical Justification'],
      interviewTopics: ['Product Sense & Favorite Product Critique', 'Prioritization Frameworks (RICE, MoSCoW)', 'Metric Definition for Feature Launches', 'Handling Engineering Trade-Offs'],
      portfolioRequirements: ['Published PRD case studies demonstrating user problem solving', 'Wireframe flows and feature specifications'],
      higherStudyOptions: ['MBA in Technology Management', 'M.S. in Management Science', 'M.S. in Engineering Management (MEM)'],
      relatedCareers: ['Solutions Engineer', 'Business Analyst', 'Software Engineer'],
      careerPrerequisites: ['Technology Foundations', 'Strong Communication'],
      mathStatisticsRequirements: 'Statistical Hypothesis Testing for A/B Experiments and KPI Ratio Arithmetic.',
      skillPriorityMatrix: {
        'Product Strategy & Roadmap': 5,
        'Data-Driven Decision Making (SQL)': 5,
        'Agile & Sprint Execution': 4,
        'Technical Architecture Literacy': 4,
        'User Experience & Wireframing': 3,
      },
      salaryRange: '₹12 - 32 LPA',
    ),

    // --- RESEARCH ---
    CareerModel(
      id: 'research_engineer',
      name: 'Research Engineer / Scientist',
      category: 'Research',
      description: 'Investigates fundamental scientific barriers, invents novel algorithms, and publishes groundbreaking academic and industrial literature.',
      whatTheyDo: [
        'Formulate research hypotheses in advanced computing, materials, AI, or hardware.',
        'Design rigorous experimental methodologies and author mathematical proofs.',
        'Implement prototype algorithms and benchmark against established state-of-the-art baselines.',
        'Author peer-reviewed conference papers (NeurIPS, ICML, IEEE) and register patents.'
      ],
      relatedBranches: ['CSE', 'AI/ML', 'ECE', 'Mechanical', 'Aerospace'],
      relatedDomains: ['artificial_intelligence', 'quantum_computing', 'robotics'],
      requiredSkills: ['Mathematical Modeling', 'Scientific Research Methodology', 'Python / C++ Implementation', 'Technical Academic Writing'],
      recommendedSkills: ['PyTorch / JAX', 'Experimental Design', 'LaTeX', 'Literature Review Synthesis'],
      programmingLanguages: ['Python', 'C++', 'MATLAB', 'LaTeX'],
      tools: ['Overleaf (LaTeX)', 'ArXiv', 'Google Colab', 'Jupyter', 'Git'],
      beginnerSkills: ['Reading Scientific Literature', 'Writing in LaTeX', 'Reproducing Benchmark Research Code'],
      intermediateSkills: ['Formulating Novel Algorithmic Hypotheses', 'Experimental Ablation Studies', 'Statistical Significance Testing'],
      advancedSkills: ['Authoring Peer-Reviewed Papers for IEEE / NeurIPS', 'Securing Research Grants', 'Developing Novel Theoretical Paradigms'],
      recommendedCourses: ['Scientific Computing & Proofs', 'Advanced Research Methodologies', 'Publishing High-Impact Academic Papers'],
      recommendedProjects: ['Replicating and Extending a Recent ArXiv Deep Learning Paper', 'Open-Source Research Benchmark Suite', 'Novel Algorithm Implementation with Rigorous Proofs'],
      interviewTopics: ['Deep Dive into Published Research Work', 'Proof Derivation & Theoretical Bounds', 'Experimental Ablation Explanations', 'Algorithm Complexity Limits'],
      portfolioRequirements: ['Published papers or preprints on ArXiv / IEEE', 'Clean research code repository with reproducibility instructions'],
      higherStudyOptions: ['Direct PhD Track', 'Post-Doctoral Fellowship', 'R&D Industrial Scientist Track'],
      relatedCareers: ['AI Researcher', 'Algorithm Developer', 'Academic Professor'],
      careerPrerequisites: ['Advanced Mathematics', 'Strong Analytical Foundations'],
      mathStatisticsRequirements: 'Rigorous Real Analysis, Abstract Algebra, Advanced Probability, and Optimization Theory.',
      skillPriorityMatrix: {
        'Mathematical & Algorithmic Foundations': 5,
        'Experimental Design & Benchmarking': 5,
        'Implementation in Python / C++': 4,
        'Academic Paper Writing (LaTeX)': 4,
        'Literature Synthesis': 4,
      },
      salaryRange: '₹10 - 36 LPA',
    ),
  ];

  // ==========================================
  // 2. 32 TECHNOLOGY DOMAINS DATABASE
  // ==========================================
  static final List<TechnologyDomainModel> _domains = [
    TechnologyDomainModel(
      id: 'artificial_intelligence',
      name: 'Artificial Intelligence',
      description: 'The science of creating computational systems capable of performing human-like cognitive tasks, learning from experience, and autonomous decision making.',
      whyItMatters: 'Drives autonomous vehicles, medical imaging diagnostics, enterprise automation, and intelligent software across every industry globally.',
      relatedBranches: ['AI/ML', 'AI & DS', 'CSE', 'ISE'],
      relatedCareerIds: ['ai_engineer', 'machine_learning_engineer', 'research_engineer'],
      keySkillIds: ['machine_learning', 'deep_learning', 'generative_ai', 'python'],
      programmingLanguages: ['Python', 'C++', 'Julia'],
      tools: ['PyTorch', 'TensorFlow', 'Hugging Face', 'Jupyter'],
      industryApplications: ['Autonomous driving perception', 'Medical radiology diagnostics', 'Algorithmic trading'],
      learningPath: ['Python Foundations', 'Linear Algebra & Calculus', 'Classical ML', 'Deep Learning', 'Generative AI & LLMs'],
      isPopular: true,
      isEmerging: true,
      relatedDomains: ['machine_learning', 'generative_ai', 'computer_vision', 'nlp'],
    ),
    TechnologyDomainModel(
      id: 'machine_learning',
      name: 'Machine Learning',
      description: 'Algorithms and mathematical optimization models that improve automatically through experience and historical training datasets.',
      whyItMatters: 'Powers recommendation algorithms, fraud detection, predictive analytics, and automated decision-making software.',
      relatedBranches: ['AI/ML', 'Data Science', 'AI & DS', 'CSE'],
      relatedCareerIds: ['machine_learning_engineer', 'data_scientist'],
      keySkillIds: ['machine_learning', 'pandas', 'python'],
      programmingLanguages: ['Python', 'R', 'C++'],
      tools: ['Scikit-learn', 'XGBoost', 'Optuna', 'MLflow'],
      industryApplications: ['Credit risk scoring', 'E-commerce recommendation engines', 'Predictive equipment maintenance'],
      learningPath: ['Exploratory Data Analysis', 'Supervised Learning', 'Unsupervised Clustering', 'Model Tuning & MLOps'],
      isPopular: true,
      isEmerging: false,
      relatedDomains: ['artificial_intelligence', 'data_science'],
    ),
    TechnologyDomainModel(
      id: 'data_science',
      name: 'Data Science',
      description: 'Multi-disciplinary field using scientific methods, algorithms, and processes to extract actionable knowledge from noisy structured and unstructured data.',
      whyItMatters: 'Enables data-driven decision-making, helping global businesses optimize revenue, eliminate inefficiencies, and discover market patterns.',
      relatedBranches: ['Data Science', 'AI & DS', 'CSE', 'Industrial'],
      relatedCareerIds: ['data_scientist', 'machine_learning_engineer'],
      keySkillIds: ['pandas', 'sql', 'python'],
      programmingLanguages: ['Python', 'SQL', 'R'],
      tools: ['Pandas', 'NumPy', 'Jupyter', 'Power BI'],
      industryApplications: ['Customer churn analysis', 'Supply chain demand forecasting', 'Healthcare clinical outcome prediction'],
      learningPath: ['SQL & Data Wrangling', 'Probability & Statistics', 'Exploratory Analysis', 'Predictive Modeling'],
      isPopular: true,
      isEmerging: false,
      relatedDomains: ['data_analytics', 'machine_learning', 'artificial_intelligence'],
    ),
    TechnologyDomainModel(
      id: 'data_analytics',
      name: 'Data Analytics',
      description: 'Examining datasets to identify trends, draw conclusions, and communicate quantitative business insights via executive dashboards.',
      whyItMatters: 'Translates raw database records into clear visual charts that empower management to make profitable operational decisions.',
      relatedBranches: ['Data Science', 'AI & DS', 'Industrial', 'IT'],
      relatedCareerIds: ['data_scientist', 'technical_product_manager'],
      keySkillIds: ['sql', 'powerbi', 'pandas'],
      programmingLanguages: ['SQL', 'Python'],
      tools: ['Power BI', 'Tableau', 'Excel', 'DBeaver'],
      industryApplications: ['Quarterly sales KPI dashboards', 'Digital marketing conversion tracking', 'Operational efficiency analytics'],
      learningPath: ['Advanced Excel', 'SQL Relational Queries', 'Power BI Data Modeling', 'Storytelling with Visuals'],
      isPopular: true,
      isEmerging: false,
      relatedDomains: ['data_science', 'fintech'],
    ),
    TechnologyDomainModel(
      id: 'generative_ai',
      name: 'Generative AI & LLMs',
      description: 'Advanced foundation models and deep generative architectures capable of producing novel text, code, audio, and visual imagery.',
      whyItMatters: 'Transforming knowledge work, automated software development, conversational interfaces, and enterprise knowledge retrieval.',
      relatedBranches: ['AI/ML', 'AI & DS', 'CSE'],
      relatedCareerIds: ['ai_engineer', 'machine_learning_engineer'],
      keySkillIds: ['generative_ai', 'deep_learning', 'python'],
      programmingLanguages: ['Python', 'TypeScript'],
      tools: ['LangChain', 'LlamaIndex', 'Pinecone', 'Ollama', 'Hugging Face'],
      industryApplications: ['Enterprise conversational assistants', 'Automated code generation', 'Legal contract synthesis'],
      learningPath: ['Transformer Architecture', 'Prompt Engineering', 'RAG Retrieval Systems', 'Autonomous AI Agents'],
      isPopular: true,
      isEmerging: true,
      relatedDomains: ['artificial_intelligence', 'nlp', 'computer_vision'],
    ),
    TechnologyDomainModel(
      id: 'nlp',
      name: 'Natural Language Processing',
      description: 'Computational linguistics and deep learning techniques enabling computers to understand, interpret, and generate human language.',
      whyItMatters: 'Powers automated language translation, sentiment analysis, speech transcription, and intelligent search engines.',
      relatedBranches: ['AI/ML', 'CSE', 'ISE'],
      relatedCareerIds: ['ai_engineer', 'machine_learning_engineer'],
      keySkillIds: ['deep_learning', 'python'],
      programmingLanguages: ['Python'],
      tools: ['Hugging Face Transformers', 'spaCy', 'NLTK', 'PyTorch'],
      industryApplications: ['Real-time language translation', 'Voice assistant speech comprehension', 'Customer service ticket classification'],
      learningPath: ['Tokenization & Word Embeddings', 'RNNs & LSTMs', 'BERT & Transformers', 'Instruction Fine-Tuning'],
      isPopular: false,
      isEmerging: true,
      relatedDomains: ['artificial_intelligence', 'generative_ai'],
    ),
    TechnologyDomainModel(
      id: 'computer_vision',
      name: 'Computer Vision',
      description: 'Enabling computing systems to derive meaningful information from digital images, videos, and multi-spectral visual inputs.',
      whyItMatters: 'Critical for autonomous vehicles, industrial manufacturing quality inspection, medical radiology, and facial recognition.',
      relatedBranches: ['AI/ML', 'ECE', 'Robotics & Automation', 'CSE'],
      relatedCareerIds: ['machine_learning_engineer', 'robotics_engineer'],
      keySkillIds: ['deep_learning', 'python'],
      programmingLanguages: ['Python', 'C++'],
      tools: ['OpenCV', 'PyTorch', 'YOLO', 'TensorRT'],
      industryApplications: ['Autonomous vehicle lane detection', 'Factory defect detection', 'Medical CT scan tumor localization'],
      learningPath: ['Digital Image Processing', 'Convolutional Neural Networks', 'Object Detection (YOLO)', 'Segmentation & 3D Vision'],
      isPopular: false,
      isEmerging: true,
      relatedDomains: ['artificial_intelligence', 'robotics', 'autonomous_systems'],
    ),
    TechnologyDomainModel(
      id: 'cybersecurity',
      name: 'Cybersecurity & Defense',
      description: 'Defending computing systems, digital networks, devices, and sensitive organizational data from malicious cyberattacks and unauthorized breach.',
      whyItMatters: 'Protects critical national infrastructure, banking systems, medical records, and digital privacy against ransomware and espionage.',
      relatedBranches: ['Cyber Security', 'CSE', 'IT'],
      relatedCareerIds: ['cybersecurity_analyst'],
      keySkillIds: ['cybersecurity_fundamentals', 'git'],
      programmingLanguages: ['Python', 'Bash', 'C'],
      tools: ['Wireshark', 'Nmap', 'Burp Suite', 'Splunk', 'Kali Linux'],
      industryApplications: ['Corporate Security Operations Centers (SOC)', 'Defensive web application firewalls', 'Penetration testing audits'],
      learningPath: ['Networking Foundations', 'Linux Security & Permissions', 'Threat Assessment', 'Incident Response Playbooks'],
      isPopular: true,
      isEmerging: false,
      relatedDomains: ['cloud_computing', 'blockchain'],
    ),
    TechnologyDomainModel(
      id: 'cloud_computing',
      name: 'Cloud Computing',
      description: 'On-demand delivery of IT computing power, database storage, applications, and networking over the internet with pay-as-you-go pricing.',
      whyItMatters: 'Powers virtually all modern software applications, allowing startups and enterprises to deploy worldwide without physical data centers.',
      relatedBranches: ['CSE', 'IT', 'Cloud Computing', 'Software Engineering'],
      relatedCareerIds: ['cloud_engineer', 'devops_engineer', 'backend_developer'],
      keySkillIds: ['cloud_aws', 'docker'],
      programmingLanguages: ['Bash', 'Python', 'HCL (Terraform)'],
      tools: ['AWS', 'Azure', 'Google Cloud', 'Terraform'],
      industryApplications: ['Global web application hosting', 'Big data lakes', 'Serverless microservices architectures'],
      learningPath: ['Cloud Service Fundamentals', 'Virtual Compute & VPC Networking', 'Storage & Databases', 'Infrastructure as Code'],
      isPopular: true,
      isEmerging: false,
      relatedDomains: ['devops', 'software_engineering', 'edge_computing'],
    ),
    TechnologyDomainModel(
      id: 'devops',
      name: 'DevOps & Site Reliability',
      description: 'Cultural philosophy, practices, and automated tooling that integrates software development with IT operations for rapid high-quality delivery.',
      whyItMatters: 'Enables continuous automated software deployment, eliminates manual server configuration, and guarantees 99.99% system uptime.',
      relatedBranches: ['CSE', 'IT', 'Software Engineering'],
      relatedCareerIds: ['devops_engineer', 'cloud_engineer', 'software_engineer'],
      keySkillIds: ['docker', 'kubernetes', 'git'],
      programmingLanguages: ['Bash', 'Python', 'Go', 'YAML'],
      tools: ['Docker', 'Kubernetes', 'GitHub Actions', 'Prometheus', 'Grafana'],
      industryApplications: ['Automated CI/CD release pipelines', 'Auto-scaling container clusters', 'Real-time production monitoring'],
      learningPath: ['Linux Administration', 'Docker Containerization', 'CI/CD Automation', 'Kubernetes Orchestration'],
      isPopular: true,
      isEmerging: false,
      relatedDomains: ['cloud_computing', 'software_engineering'],
    ),
    TechnologyDomainModel(
      id: 'web_development',
      name: 'Web Development',
      description: 'Constructing robust client interfaces and high-concurrency servers accessible via standard World Wide Web browsers.',
      whyItMatters: 'The universal digital medium connecting billions of users to services, banking, e-commerce, and collaborative software daily.',
      relatedBranches: ['CSE', 'ISE', 'IT', 'Software Engineering'],
      relatedCareerIds: ['frontend_developer', 'backend_developer', 'full_stack_developer'],
      keySkillIds: ['react', 'nextjs', 'nodejs', 'javascript', 'typescript'],
      programmingLanguages: ['JavaScript', 'TypeScript', 'HTML/CSS'],
      tools: ['VS Code', 'Chrome DevTools', 'Vite', 'Postman'],
      industryApplications: ['SaaS cloud dashboards', 'E-commerce transactional stores', 'Interactive social collaboration suites'],
      learningPath: ['HTML5 & Responsive CSS', 'JavaScript & TypeScript', 'React & Component Architecture', 'Backend APIs & Databases'],
      isPopular: true,
      isEmerging: false,
      relatedDomains: ['software_engineering', 'mobile_development'],
    ),
    TechnologyDomainModel(
      id: 'mobile_development',
      name: 'Mobile App Development',
      description: 'Engineering native and cross-platform software applications engineered specifically for portable smartphones, tablets, and wearables.',
      whyItMatters: 'Over 6 billion people interface with modern technology primarily through mobile operating systems (Android and iOS).',
      relatedBranches: ['CSE', 'ISE', 'IT'],
      relatedCareerIds: ['mobile_app_developer', 'frontend_developer'],
      keySkillIds: ['flutter', 'dart'],
      programmingLanguages: ['Dart', 'Kotlin', 'Swift'],
      tools: ['Android Studio', 'Xcode', 'Flutter SDK', 'VS Code'],
      industryApplications: ['Consumer banking applications', 'Ride-sharing on-demand dispatch', 'Mobile health & fitness tracking'],
      learningPath: ['Dart / Kotlin Fundamentals', 'Mobile UI Layouts', 'State Management & Offline Storage', 'Store Release Pipelines'],
      isPopular: true,
      isEmerging: false,
      relatedDomains: ['web_development', 'software_engineering'],
    ),
    TechnologyDomainModel(
      id: 'data_engineering',
      name: 'Data Engineering',
      description: 'Designing and building scalable data pipelines, data warehouses, and streaming architectures to feed clean data to analytics and AI.',
      whyItMatters: 'Without clean, automated data pipelines, no data scientist or AI algorithm can function reliably in enterprise environments.',
      relatedBranches: ['Data Science', 'CSE', 'IT'],
      relatedCareerIds: ['data_scientist', 'backend_developer'],
      keySkillIds: ['sql', 'pandas', 'python'],
      programmingLanguages: ['Python', 'SQL', 'Scala'],
      tools: ['Apache Spark', 'Kafka', 'Airflow', 'PostgreSQL', 'Snowflake'],
      industryApplications: ['Real-time financial transaction streams', 'Enterprise data warehousing (Snowflake/BigQuery)', 'Automated ETL ingestion'],
      learningPath: ['SQL & Data Modeling', 'Python Data Processing', 'Distributed Computing (Spark)', 'Workflow Orchestration (Airflow)'],
      isPopular: true,
      isEmerging: false,
      relatedDomains: ['data_science', 'cloud_computing'],
    ),
    TechnologyDomainModel(
      id: 'software_engineering',
      name: 'Software Engineering',
      description: 'Systematic application of engineering approaches to the design, implementation, testing, maintenance, and scalability of software systems.',
      whyItMatters: 'Ensures complex software projects with millions of lines of code remain maintainable, secure, fast, and crash-resistant over decades.',
      relatedBranches: ['CSE', 'ISE', 'Software Engineering', 'IT', 'Computer Engineering'],
      relatedCareerIds: ['software_engineer', 'backend_developer', 'full_stack_developer'],
      keySkillIds: ['dsa', 'cpp', 'java', 'git'],
      programmingLanguages: ['Java', 'C++', 'Python', 'Go'],
      tools: ['Git', 'IntelliJ', 'VS Code', 'Docker'],
      industryApplications: ['Enterprise banking systems', 'Operating system software', 'Search engines and distributed databases'],
      learningPath: ['Algorithms & Big-O Complexity', 'Object-Oriented Design', 'Database Systems', 'Distributed System Design'],
      isPopular: true,
      isEmerging: false,
      relatedDomains: ['web_development', 'cloud_computing', 'devops'],
    ),
    TechnologyDomainModel(
      id: 'iot',
      name: 'Internet of Things (IoT)',
      description: 'Interconnecting physical physical devices embedded with sensors, processing software, and network communication hardware over the internet.',
      whyItMatters: 'Transforms dumb physical objects into intelligent interconnected assets: smart grids, connected cars, smart cities, and factory sensors.',
      relatedBranches: ['ECE', 'EEE', 'Mechatronics', 'Computer Engineering'],
      relatedCareerIds: ['embedded_systems_engineer'],
      keySkillIds: ['embedded_c', 'c'],
      programmingLanguages: ['C', 'C++', 'Python'],
      tools: ['ESP32', 'Arduino', 'MQTT Brokers', 'Wireshark'],
      industryApplications: ['Smart city street lighting & water monitoring', 'Industrial predictive vibration monitoring', 'Home automation systems'],
      learningPath: ['Digital Electronics', 'Embedded C Programming', 'Wireless Protocols (MQTT, BLE, LoRa)', 'IoT Cloud Dashboards'],
      isPopular: false,
      isEmerging: true,
      relatedDomains: ['embedded_systems', 'robotics'],
    ),
    TechnologyDomainModel(
      id: 'embedded_systems',
      name: 'Embedded Systems & Firmware',
      description: 'Specialized computing hardware designed to perform dedicated functions within a larger mechanical or electrical system in real-time.',
      whyItMatters: 'Found inside every electronic gadget, medical ventilator, automotive brake controller, satellite, and appliance on earth.',
      relatedBranches: ['ECE', 'EEE', 'Computer Engineering', 'Mechatronics'],
      relatedCareerIds: ['embedded_systems_engineer'],
      keySkillIds: ['embedded_c', 'c', 'cpp'],
      programmingLanguages: ['C', 'C++', 'Assembly'],
      tools: ['STM32CubeIDE', 'Keil', 'Oscilloscopes', 'Logic Analyzers'],
      industryApplications: ['Automotive Electronic Control Units (ECUs)', 'Medical pacemakers and infusion pumps', 'Consumer drone flight controllers'],
      learningPath: ['Microcontroller Registers & GPIO', 'Buses (I2C, SPI, UART)', 'Real-Time Operating Systems (FreeRTOS)', 'Bare-Metal Drivers'],
      isPopular: true,
      isEmerging: false,
      relatedDomains: ['iot', 'robotics', 'vlsi'],
    ),
    TechnologyDomainModel(
      id: 'robotics',
      name: 'Robotics',
      description: 'Integration of mechanical engineering, electronics, computer science, and AI to build machines that can interact with the physical world autonomously.',
      whyItMatters: 'Automates hazardous industrial operations, enables automated warehouse logistics, robot-assisted surgery, and space exploration.',
      relatedBranches: ['Robotics & Automation', 'Mechatronics', 'Mechanical', 'ECE'],
      relatedCareerIds: ['robotics_engineer'],
      keySkillIds: ['cpp', 'embedded_c', 'solidworks'],
      programmingLanguages: ['C++', 'Python', 'MATLAB'],
      tools: ['ROS2', 'Gazebo', 'SolidWorks', 'RViz'],
      industryApplications: ['Automated warehouse AGVs (Amazon)', 'Surgical robotic manipulators', 'Automotive factory welding robots'],
      learningPath: ['Kinematics & Coordinate Frames', 'ROS2 Architecture', 'Sensors & SLAM Navigation', 'Control Loop Tuning'],
      isPopular: true,
      isEmerging: true,
      relatedDomains: ['automation', 'computer_vision', 'embedded_systems'],
    ),
    TechnologyDomainModel(
      id: 'automation',
      name: 'Industrial Automation',
      description: 'Using programmable logic controllers (PLCs), SCADA systems, and industrial robots to operate factories with minimal human intervention.',
      whyItMatters: 'Drives high-throughput factory manufacturing, chemical plant processing, food packaging, and power generation.',
      relatedBranches: ['Robotics & Automation', 'Mechatronics', 'Manufacturing', 'EEE'],
      relatedCareerIds: ['robotics_engineer'],
      keySkillIds: ['embedded_c', 'matlab_simulink'],
      programmingLanguages: ['Ladder Logic', 'Structured Text', 'C'],
      tools: ['Siemens TIA Portal', 'SCADA', 'MATLAB/Simulink'],
      industryApplications: ['Automated bottling packaging lines', 'Pharmaceutical manufacturing cleanrooms', 'Power substation automation'],
      learningPath: ['Industrial Sensors & Actuators', 'PLC Ladder Programming', 'SCADA Interfaces', 'Industrial Ethernet & Modbus'],
      isPopular: false,
      isEmerging: false,
      relatedDomains: ['robotics', 'embedded_systems'],
    ),
    TechnologyDomainModel(
      id: 'vlsi',
      name: 'VLSI & Chip Design',
      description: 'Very-Large-Scale Integration: creating integrated circuits by combining millions or billions of MOS transistors onto a single silicon chip.',
      whyItMatters: 'Creates the physical processors, GPUs, memory, and ASICs that run modern smartphones, cloud data centers, and AI models.',
      relatedBranches: ['ECE', 'Electronics Engineering', 'Computer Engineering'],
      relatedCareerIds: ['embedded_systems_engineer', 'research_engineer'],
      keySkillIds: ['embedded_c', 'cpp'],
      programmingLanguages: ['Verilog', 'SystemVerilog', 'VHDL'],
      tools: ['Cadence Virtuoso', 'Synopsys Design Compiler', 'ModelSim'],
      industryApplications: ['AI accelerator microchips', 'Smartphone application processors', 'High-speed 5G RF transceivers'],
      learningPath: ['Digital Electronics & CMOS Gates', 'Verilog HDL Coding', 'Synthesis & Static Timing Analysis', 'Physical ASIC Layout'],
      isPopular: true,
      isEmerging: true,
      relatedDomains: ['semiconductors', 'embedded_systems'],
    ),
    TechnologyDomainModel(
      id: 'semiconductors',
      name: 'Semiconductor Fabrication',
      description: 'Physics and materials manufacturing processes required to fabricate nanometer-scale silicon wafers into functioning integrated microchips.',
      whyItMatters: 'A critical pillar of modern geopolitical technology sovereignty and electronic device production.',
      relatedBranches: ['ECE', 'Chemical', 'Metallurgy & Materials', 'Mechanical'],
      relatedCareerIds: ['research_engineer'],
      keySkillIds: ['matlab_simulink'],
      programmingLanguages: ['Python', 'MATLAB'],
      tools: ['TCAD Simulators', 'Cleanroom Lithography Systems'],
      industryApplications: ['Advanced 3nm/2nm wafer fabrication (TSMC, Intel)', 'Silicon carbide power electronics', 'Solar photovoltaic cells'],
      learningPath: ['Solid-State Physics', 'Semiconductor Device Operation', 'Photolithography & Etching', 'Wafer Packaging & Testing'],
      isPopular: false,
      isEmerging: true,
      relatedDomains: ['vlsi', 'green_technology'],
    ),
    TechnologyDomainModel(
      id: 'blockchain',
      name: 'Blockchain & Web3',
      description: 'Distributed, immutable, decentralized cryptographic ledgers enabling peer-to-peer digital value transfer and smart contracts.',
      whyItMatters: 'Powers decentralized finance (DeFi), cryptographic currency transfers, and tamper-proof supply chain authentication.',
      relatedBranches: ['CSE', 'IT', 'Software Engineering'],
      relatedCareerIds: ['software_engineer', 'backend_developer'],
      keySkillIds: ['rust', 'go', 'javascript'],
      programmingLanguages: ['Solidity', 'Rust', 'Go'],
      tools: ['Hardhat', 'Metamask', 'Ethers.js', 'Solana CLI'],
      industryApplications: ['Decentralized finance lending protocols', 'Supply chain origin tracing', 'Digital identity verification'],
      learningPath: ['Cryptography Basics (Hashing, Asymmetric Keys)', 'Smart Contracts in Solidity', 'Consensus Mechanisms', 'Web3 DApp Integration'],
      isPopular: false,
      isEmerging: true,
      relatedDomains: ['cybersecurity', 'fintech'],
    ),
    TechnologyDomainModel(
      id: 'ar_vr',
      name: 'Augmented & Virtual Reality (Spatial Computing)',
      description: 'Immersive interactive visual technologies that blend digital objects with physical space (AR) or simulate completely artificial worlds (VR).',
      whyItMatters: 'Revolutionizes medical surgical planning, industrial manufacturing training, architectural visualization, and gaming.',
      relatedBranches: ['CSE', 'Computer Engineering', 'Mechanical'],
      relatedCareerIds: ['software_engineer', 'frontend_developer'],
      keySkillIds: ['cpp', 'javascript'],
      programmingLanguages: ['C#', 'C++', 'Shader Languages'],
      tools: ['Unity 3D', 'Unreal Engine', 'Blender', 'WebXR'],
      industryApplications: ['Surgical simulation for trainee doctors', 'Aerospace assembly line AR overlays', 'Virtual showroom real-estate walkthroughs'],
      learningPath: ['3D Math & Vectors', 'Unity / Unreal Engine Basics', 'Spatial Tracking & Physics', 'Shader Programming'],
      isPopular: false,
      isEmerging: true,
      relatedDomains: ['game_development', 'computer_vision'],
    ),
    TechnologyDomainModel(
      id: 'game_development',
      name: 'Game Development',
      description: 'Creating interactive entertainment software combining real-time 3D graphics rendering, physics simulation, audio, and game AI.',
      whyItMatters: 'The world\'s largest entertainment industry by revenue, driving computer graphics hardware advancements and virtual simulation.',
      relatedBranches: ['CSE', 'Software Engineering'],
      relatedCareerIds: ['software_engineer'],
      keySkillIds: ['cpp', 'dsa'],
      programmingLanguages: ['C++', 'C#', 'HLSL'],
      tools: ['Unreal Engine', 'Unity', 'Blender', 'Visual Studio'],
      industryApplications: ['AAA Console & PC video games', 'Military tactical flight simulations', 'Mobile interactive gaming'],
      learningPath: ['Game Loops & 3D Math', 'Unreal C++ or Unity C#', 'Physics Engines & Collision', 'Multiplayer Networking'],
      isPopular: true,
      isEmerging: false,
      relatedDomains: ['ar_vr', 'software_engineering'],
    ),
    TechnologyDomainModel(
      id: 'edge_computing',
      name: 'Edge Computing',
      description: 'Deploying computational processing, data storage, and AI inference near physical devices rather than relying solely on centralized cloud centers.',
      whyItMatters: 'Eliminates round-trip network latency for real-time safety systems like autonomous vehicle braking and factory emergency stops.',
      relatedBranches: ['CSE', 'ECE', 'IT'],
      relatedCareerIds: ['embedded_systems_engineer', 'cloud_engineer'],
      keySkillIds: ['docker', 'embedded_c', 'go'],
      programmingLanguages: ['C++', 'Go', 'Rust'],
      tools: ['K3s', 'EdgeX Foundry', 'Docker', 'Linux'],
      industryApplications: ['Autonomous vehicle sensor processing', 'Smart camera real-time video analytics', 'Remote oil rig local monitoring'],
      learningPath: ['Networking Latency Tradeoffs', 'Lightweight Containerization (k3s)', 'Edge AI Model Quantization', 'Decentralized Data Sync'],
      isPopular: false,
      isEmerging: true,
      relatedDomains: ['cloud_computing', 'iot', 'embedded_systems'],
    ),
    TechnologyDomainModel(
      id: 'quantum_computing',
      name: 'Quantum Computing',
      description: 'Harnessing fundamental quantum mechanics principles (superposition and entanglement) to solve computational problems intractable for classical computers.',
      whyItMatters: 'Potential to revolutionize molecular drug discovery, battery chemical synthesis, RSA cryptography, and financial portfolio optimization.',
      relatedBranches: ['CSE', 'ECE', 'Computer Engineering'],
      relatedCareerIds: ['research_engineer'],
      keySkillIds: ['python'],
      programmingLanguages: ['Python (Qiskit)', 'Q#'],
      tools: ['IBM Qiskit', 'Cirq', 'Jupyter'],
      industryApplications: ['Molecular drug candidate modeling', 'Battery cathode materials optimization', 'Quantum-safe cryptography research'],
      learningPath: ['Linear Algebra & Complex Numbers', 'Quantum Bits & Superposition', 'Quantum Logic Gates', 'Shor & Grover Algorithms'],
      isPopular: false,
      isEmerging: true,
      relatedDomains: ['artificial_intelligence', 'cybersecurity'],
    ),
    TechnologyDomainModel(
      id: 'electric_vehicles',
      name: 'Electric Vehicles (EV)',
      description: 'Transportation systems powered by rechargeable battery packs, electric traction motors, battery management systems (BMS), and power electronics.',
      whyItMatters: 'Drives global transport decarbonization, reduces petroleum dependence, and combines clean automotive hardware with software.',
      relatedBranches: ['EEE', 'Mechanical', 'Automobile', 'ECE', 'Mechatronics'],
      relatedCareerIds: ['mechanical_design_engineer', 'embedded_systems_engineer'],
      keySkillIds: ['matlab_simulink', 'solidworks', 'embedded_c'],
      programmingLanguages: ['MATLAB/Simulink', 'Embedded C', 'Python'],
      tools: ['MATLAB', 'SolidWorks', 'Ansys Maxwell', 'CANoe'],
      industryApplications: ['Electric passenger cars and buses', 'High-voltage Battery Management Systems (BMS)', 'Fast DC charging infrastructure'],
      learningPath: ['Lithium-Ion Battery Chemistry & Thermal', 'Power Inverters & Motor Drives', 'CAN Bus Communication in EVs', 'BMS Firmware Architecture'],
      isPopular: true,
      isEmerging: true,
      relatedDomains: ['renewable_energy', 'embedded_systems', 'autonomous_systems'],
    ),
    TechnologyDomainModel(
      id: 'renewable_energy',
      name: 'Renewable Energy Systems',
      description: 'Generation, storage, and distribution of clean power derived from naturally replenished resources such as solar, wind, and green hydrogen.',
      whyItMatters: 'Essential for reaching international net-zero emissions targets and building resilient national green energy grids.',
      relatedBranches: ['EEE', 'Mechanical', 'Chemical', 'Civil', 'Environmental'],
      relatedCareerIds: ['mechanical_design_engineer'],
      keySkillIds: ['matlab_simulink'],
      programmingLanguages: ['MATLAB', 'Python'],
      tools: ['PVsyst', 'HOMER Pro', 'MATLAB/Simulink'],
      industryApplications: ['Utility-scale solar photovoltaic farms', 'Offshore wind turbine power generation', 'Smart grid energy storage systems'],
      learningPath: ['Solar PV & Inverter Physics', 'Wind Turbine Aerodynamics & Generators', 'Grid Synchronization', 'Battery Energy Storage Systems'],
      isPopular: true,
      isEmerging: false,
      relatedDomains: ['green_technology', 'electric_vehicles'],
    ),
    TechnologyDomainModel(
      id: 'green_technology',
      name: 'Green Technology & Sustainability',
      description: 'Engineering solutions designed to mitigate negative environmental impact, recycle industrial waste, and conserve finite natural resources.',
      whyItMatters: 'Protects global ecosystems, reduces industrial carbon footprints, and implements circular economy lifecycles.',
      relatedBranches: ['Environmental', 'Chemical', 'Civil', 'Mechanical'],
      relatedCareerIds: ['mechanical_design_engineer', 'research_engineer'],
      keySkillIds: ['matlab_simulink'],
      programmingLanguages: ['Python'],
      tools: ['SimaPro (LCA)', 'ArcGIS', 'MATLAB'],
      industryApplications: ['Carbon capture and sequestration facilities', 'Industrial wastewater recycling plants', 'Biodegradable polymer packaging'],
      learningPath: ['Life Cycle Assessment (LCA)', 'Carbon Accounting Methodologies', 'Waste-to-Energy Systems', 'Environmental Compliance'],
      isPopular: false,
      isEmerging: true,
      relatedDomains: ['renewable_energy', 'electric_vehicles'],
    ),
    TechnologyDomainModel(
      id: 'autonomous_systems',
      name: 'Autonomous Systems & Drones',
      description: 'Vehicles, aerial drones, and mobile machines capable of navigating complex environments and executing missions without continuous human piloting.',
      whyItMatters: 'Transforms agricultural crop spraying, package delivery, search and rescue in disaster zones, and passenger transportation.',
      relatedBranches: ['Robotics & Automation', 'Aerospace', 'ECE', 'Mechanical', 'AI/ML'],
      relatedCareerIds: ['robotics_engineer', 'embedded_systems_engineer'],
      keySkillIds: ['cpp', 'embedded_c', 'matlab_simulink'],
      programmingLanguages: ['C++', 'Python'],
      tools: ['PX4 Autopilot', 'QGroundControl', 'ROS2', 'Gazebo'],
      industryApplications: ['Agricultural automated crop inspection drones', 'Autonomous mining haul trucks', 'Last-mile autonomous delivery rovers'],
      learningPath: ['Flight Dynamics & Coordinate Transforms', 'PX4 / ArduPilot Architecture', 'Computer Vision Object Avoidance', 'Fail-Safe Logic Design'],
      isPopular: false,
      isEmerging: true,
      relatedDomains: ['robotics', 'computer_vision', 'electric_vehicles'],
    ),
    TechnologyDomainModel(
      id: 'fintech',
      name: 'Financial Technology (FinTech)',
      description: 'Using advanced cloud software, cryptography, machine learning, and low-latency APIs to automate banking, payments, and investments.',
      whyItMatters: 'Enables instant mobile payments, democratic algorithmic investing, fraud protection, and frictionless global commerce.',
      relatedBranches: ['CSE', 'IT', 'Software Engineering', 'Data Science'],
      relatedCareerIds: ['software_engineer', 'backend_developer', 'data_scientist'],
      keySkillIds: ['sql', 'nodejs', 'python'],
      programmingLanguages: ['Java', 'Python', 'Go', 'SQL'],
      tools: ['PostgreSQL', 'Kafka', 'Redis', 'Docker'],
      industryApplications: ['Real-time credit card fraud detection', 'Unified Payments Interface (UPI) backends', 'High-frequency algorithmic trading'],
      learningPath: ['PCI-DSS Compliance & Financial Security', 'High-Concurrency Ledger Accounting', 'Real-Time Event Processing', 'Payment Gateway Integration'],
      isPopular: true,
      isEmerging: false,
      relatedDomains: ['blockchain', 'cybersecurity', 'data_analytics'],
    ),
    TechnologyDomainModel(
      id: 'healthtech',
      name: 'HealthTech & Bio-Informatics',
      description: 'Applying digital algorithms, wearable sensors, and genomic sequence computation to improve healthcare delivery and disease diagnosis.',
      whyItMatters: 'Accelerates precision oncology treatments, enables remote patient telemedicine, and reduces diagnostic medical errors.',
      relatedBranches: ['Biomedical', 'Biotechnology', 'CSE', 'AI/ML'],
      relatedCareerIds: ['data_scientist', 'research_engineer'],
      keySkillIds: ['python', 'pandas'],
      programmingLanguages: ['Python', 'R', 'C++'],
      tools: ['BioPython', 'DICOM Medical Viewers', 'Jupyter'],
      industryApplications: ['AI-powered MRI scan tumor segmentation', 'Wearable continuous glucose monitoring', 'Genomic variant effect prediction'],
      learningPath: ['Bio-Medical Signal Processing (ECG/EEG)', 'DICOM Medical Imaging Standards', 'HIPAA Healthcare Data Privacy', 'Clinical AI Model Evaluation'],
      isPopular: false,
      isEmerging: true,
      relatedDomains: ['artificial_intelligence', 'data_science'],
    ),
    TechnologyDomainModel(
      id: 'edtech',
      name: 'Educational Technology (EdTech)',
      description: 'Software platforms, adaptive algorithms, and interactive tools designed to enhance learning outcomes, engagement, and educational access.',
      whyItMatters: 'Democratizes quality engineering knowledge globally, enabling personalized learning pace for students anywhere.',
      relatedBranches: ['CSE', 'IT', 'Software Engineering'],
      relatedCareerIds: ['full_stack_developer', 'frontend_developer', 'technical_product_manager'],
      keySkillIds: ['react', 'flutter', 'nodejs'],
      programmingLanguages: ['TypeScript', 'Dart', 'Python'],
      tools: ['Flutter', 'React', 'Firebase', 'Node.js'],
      industryApplications: ['Adaptive student learning companions (like EngiGuide)', 'Interactive browser code execution engines', 'Gamified STEM skill progression platforms'],
      learningPath: ['Interactive UI/UX for Learning', 'Spaced Repetition & Quiz Algorithms', 'Mobile Client Performance', 'AI Tutor Context Engineering'],
      isPopular: false,
      isEmerging: false,
      relatedDomains: ['web_development', 'mobile_development', 'artificial_intelligence'],
    ),
  ];

  // ==========================================
  // 3. QUERY & HELPER METHODS
  // ==========================================

  static List<CareerModel> getAllCareers() => List.unmodifiable(_careers);

  static CareerModel? getCareerById(String id) {
    final clean = id.toLowerCase().trim();
    try {
      return _careers.firstWhere((c) => c.id.toLowerCase() == clean || c.name.toLowerCase() == clean);
    } catch (_) {
      return null;
    }
  }

  static List<String> getCareerCategories() {
    final set = <String>{'All'};
    for (final c in _careers) {
      if (c.category.isNotEmpty) set.add(c.category);
    }
    return set.toList();
  }

  static List<CareerModel> searchCareers(String query) {
    if (query.trim().isEmpty) return getAllCareers();
    final q = query.toLowerCase().trim();

    return _careers.where((c) {
      return c.name.toLowerCase().contains(q) ||
          c.category.toLowerCase().contains(q) ||
          c.description.toLowerCase().contains(q) ||
          c.requiredSkills.any((s) => s.toLowerCase().contains(q)) ||
          c.relatedDomains.any((d) => d.toLowerCase().contains(q)) ||
          c.relatedBranches.any((b) => b.toLowerCase().contains(q));
    }).toList();
  }

  static List<CareerModel> filterCareers({
    String? category,
    String? branch,
    String? domain,
    String? query,
  }) {
    var list = getAllCareers();

    if (category != null && category != 'All' && category.isNotEmpty) {
      list = list.where((c) => c.category.toLowerCase() == category.toLowerCase()).toList();
    }

    if (branch != null && branch != 'All' && branch.isNotEmpty) {
      final cleanBranch = branch.toLowerCase().trim();
      list = list.where((c) => c.relatedBranches.any((b) => b.toLowerCase() == cleanBranch)).toList();
    }

    if (domain != null && domain != 'All' && domain.isNotEmpty) {
      final cleanDomain = domain.toLowerCase().trim();
      list = list.where((c) => c.relatedDomains.any((d) => d.toLowerCase() == cleanDomain)).toList();
    }

    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase().trim();
      list = list.where((c) {
        return c.name.toLowerCase().contains(q) ||
            c.category.toLowerCase().contains(q) ||
            c.description.toLowerCase().contains(q) ||
            c.requiredSkills.any((s) => s.toLowerCase().contains(q));
      }).toList();
    }

    return list;
  }

  // --- TECHNOLOGY DOMAINS ---

  static List<TechnologyDomainModel> getAllDomains() => List.unmodifiable(_domains);

  static TechnologyDomainModel? getDomainById(String id) {
    final clean = id.toLowerCase().trim();
    try {
      return _domains.firstWhere((d) => d.id.toLowerCase() == clean || d.name.toLowerCase() == clean);
    } catch (_) {
      return null;
    }
  }

  static List<TechnologyDomainModel> searchDomains(String query) {
    if (query.trim().isEmpty) return getAllDomains();
    final q = query.toLowerCase().trim();

    return _domains.where((d) {
      return d.name.toLowerCase().contains(q) ||
          d.description.toLowerCase().contains(q) ||
          d.industryApplications.any((a) => a.toLowerCase().contains(q)) ||
          d.relatedBranches.any((b) => b.toLowerCase().contains(q));
    }).toList();
  }

  static List<TechnologyDomainModel> filterDomains({
    bool? isPopular,
    bool? isEmerging,
    String? query,
  }) {
    var list = getAllDomains();

    if (isPopular == true) {
      list = list.where((d) => d.isPopular).toList();
    }

    if (isEmerging == true) {
      list = list.where((d) => d.isEmerging).toList();
    }

    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase().trim();
      list = list.where((d) {
        return d.name.toLowerCase().contains(q) ||
            d.description.toLowerCase().contains(q) ||
            d.relatedBranches.any((b) => b.toLowerCase().contains(q));
      }).toList();
    }

    return list;
  }

  // --- CAREER COMPARISON ---

  static List<CareerModel> compareCareers(List<String> careerIds) {
    final result = <CareerModel>[];
    for (final id in careerIds.take(3)) {
      final c = getCareerById(id);
      if (c != null) result.add(c);
    }
    return result;
  }

  // --- INTERACTIVE CAREER QUESTIONNAIRE ENGINE ---

  static List<Map<String, dynamic>> recommendCareers(Map<String, dynamic> answers) {
    final interest = (answers['interest'] as String? ?? '').toLowerCase();
    final workPref = (answers['workPreference'] as String? ?? '').toLowerCase();

    final scored = _careers.map((career) {
      int score = 30; // base score

      // Match interest
      if (interest.contains('program') && career.category == 'Software & Development') score += 40;
      if (interest.contains('data') && (career.id.contains('data') || career.category == 'Data & AI')) score += 45;
      if ((interest.contains('ai') || interest.contains('intelligence') || interest.contains('artificial')) &&
          (career.category == 'Data & AI' || career.id.contains('ai') || career.id.contains('learning'))) {
        score += 45;
      }
      if (interest.contains('cloud') && career.category == 'Cloud & DevOps') score += 45;
      if (interest.contains('security') && career.category == 'Cybersecurity') score += 45;
      if (interest.contains('electronics') && career.category == 'Electronics & Embedded') score += 45;
      if (interest.contains('machine') && (career.category == 'Core Engineering' || career.category == 'Robotics & Automation')) score += 40;
      if (interest.contains('research') && career.category == 'Research') score += 45;
      if (interest.contains('business') && career.category == 'Product & Technology') score += 45;

      // Match work preference
      if (workPref.contains('build') && (career.id.contains('developer') || career.id.contains('engineer'))) score += 20;
      if (workPref.contains('analyz') && (career.id.contains('data') || career.id.contains('analyst'))) score += 25;
      if (workPref.contains('hardware') && (career.category == 'Electronics & Embedded' || career.category == 'Robotics & Automation')) score += 30;
      if (workPref.contains('security') && career.category == 'Cybersecurity') score += 30;
      if (workPref.contains('design') && (career.id.contains('design') || career.id.contains('product') || career.id.contains('frontend'))) score += 25;
      if (workPref.contains('manage') && (career.category == 'Product & Technology' || career.category == 'Cloud & DevOps')) score += 20;

      final normalizedScore = score.clamp(10, 98);
      return {
        'career': career,
        'score': normalizedScore,
        'fitReason': 'Matches your interest in $interest with a focus on $workPref.',
      };
    }).toList();

    scored.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
    return scored.take(4).toList();
  }
}
