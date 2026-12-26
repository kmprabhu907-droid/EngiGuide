import '../models/branch_model.dart';

class BranchService {
  static final List<BranchModel> _branches = [
    // 1. Computer Science & Engineering (CSE)
    BranchModel(
      id: 'cse',
      name: 'Computer Science & Engineering',
      shortName: 'CSE',
      category: 'Computer/IT',
      description: 'The foundation of computing, software engineering, algorithms, operating systems, and computer architecture driving global technology innovation.',
      whatYouStudy: [
        'Data Structures, Algorithms & Computational Complexity',
        'Object-Oriented & Functional Programming (C++, Java, Python)',
        'Database Management Systems, Distributed Storage & SQL',
        'Operating Systems, Kernel Internals & System Calls',
        'Computer Networks, Protocols & Network Security',
        'Software Engineering Principles, Design Patterns & CI/CD'
      ],
      coreSubjects: [
        'Data Structures & Algorithms',
        'Operating Systems',
        'Computer Networks',
        'Database Management Systems',
        'Theory of Computation',
        'Compiler Design',
        'Computer Organization & Architecture'
      ],
      importantSkills: ['Problem Solving & DSA', 'System Architecture & Design', 'Full-Stack Web & Mobile', 'Git & Cloud DevOps', 'Database Optimization'],
      beginnerSkills: ['C / C++ Basics', 'Python Fundamentals', 'Basic Data Structures (Arrays, Linked Lists, Stacks)', 'Git & GitHub Basics', 'SQL Fundamentals'],
      intermediateSkills: ['Advanced DSA (Trees, Graphs, DP)', 'OOP Design Principles', 'Operating Systems & Threading', 'RESTful APIs & Database Indexing', 'Docker Basics'],
      advancedSkills: ['High-Level System Design', 'Distributed Systems & Microservices', 'Kubernetes & CI/CD Pipelines', 'Performance Profiling & Kernel Tuning', 'Cloud Architecture (AWS/GCP)'],
      programmingLanguages: ['Python', 'C++', 'Java', 'JavaScript', 'TypeScript', 'SQL', 'Go'],
      softwareTools: ['Git', 'Docker', 'Postman', 'VS Code', 'Linux Terminal', 'MySQL', 'MongoDB'],
      careerDomains: ['Software Development', 'Cloud & Systems', 'Fintech', 'Enterprise Platforms', 'Consumer Tech'],
      careerPaths: [
        'Software Developer',
        'Full-Stack Developer',
        'Backend Developer',
        'Frontend Developer',
        'Mobile App Developer',
        'Data Analyst',
        'Data Scientist',
        'Machine Learning Engineer',
        'AI Engineer',
        'Cloud Engineer',
        'DevOps Engineer',
        'Cybersecurity Engineer',
        'Database Engineer',
        'Blockchain Developer',
        'Game Developer',
        'Systems Engineer',
        'QA/Automation Engineer',
        'UI/UX Technical Architect',
        'Research & Academia'
      ],
      jobRoles: ['Software Development Engineer (SDE)', 'Full-Stack Developer', 'Backend Systems Engineer', 'Frontend Engineer', 'DevOps Engineer', 'Cloud Solutions Architect'],
      industries: ['Enterprise Software', 'Banking & FinTech', 'E-Commerce', 'Healthcare IT', 'Gaming & Entertainment', 'Automotive Software'],
      higherStudyOptions: ['M.Tech in Computer Science', 'MS in Computer Science (USA, Europe)', 'MBA in Technology Management', 'PhD in Distributed Systems / AI'],
      governmentPublicSector: ['GATE CSE for PSU (IOCL, NTPC, ONGC, BARC, ISRO, DRDO)', 'NIC Scientist-B / Technical Officer', 'Railways RRB-IT', 'Centre for Development of Advanced Computing (C-DAC)'],
      industryApplications: ['Enterprise SaaS platforms, search engines, mobile applications, banking core networks, and operating system platforms.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Exponential demand driven by cloud computing, generative AI integration, digital transformation, and global software infrastructure.',
      salaryRange: 'Entry: Competitive to High; Experienced: Exceptional Growth potential globally.',
      topRecruiters: ['Google', 'Microsoft', 'Amazon', 'Adobe', 'Uber', 'TCS', 'Infosys', 'Goldman Sachs'],
      recommendedProjects: [
        'Distributed In-Memory Key-Value Store with Replication',
        'Full-Stack Collaborative Markdown Editor with WebSockets',
        'Peer-to-Peer Encrypted File Transfer Network over TCP'
      ],
      recommendedCertifications: ['AWS Certified Solutions Architect', 'Google Associate Cloud Engineer', 'Meta Back-End Developer Professional Certificate'],
      recommendedLearningResources: ['CS50 Introduction to Computer Science', 'Introduction to Algorithms (CLRS)', 'Designing Data-Intensive Applications by Martin Kleppmann'],
      relatedBranches: ['ISE', 'IT', 'AI & ML', 'Data Science', 'Software Engineering'],
      mathRequirement: 'High',
      codingRequirement: 'Intensive',
      isPopular: true,
      isEmerging: false,
    ),

    // 2. Information Science & Engineering (ISE)
    BranchModel(
      id: 'ise',
      name: 'Information Science & Engineering',
      shortName: 'ISE',
      category: 'Computer/IT',
      description: 'Focuses on the collection, storage, retrieval, processing, and transmission of information through secure computing networks and database systems.',
      whatYouStudy: [
        'Information Systems Architecture & Storage Management',
        'Database Design, Indexing & Big Data Handling',
        'Software Quality Assurance & Automated Testing',
        'Web Architecture, REST APIs & Information Security',
        'Network Management & Systems Administration'
      ],
      coreSubjects: [
        'Design and Analysis of Algorithms',
        'Data Mining & Warehousing',
        'Object-Oriented Analysis & Design',
        'Information Storage & Retrieval',
        'Software Testing Methodology',
        'Computer Communication Networks'
      ],
      importantSkills: ['Data Modeling & Query Tuning', 'API Design & Integration', 'Cloud Storage Lifecycle', 'Agile Software Development', 'Information Security Auditing'],
      beginnerSkills: ['Java & Python Basics', 'Relational Databases & SQL', 'HTML/CSS/JS Basics', 'Version Control with Git'],
      intermediateSkills: ['Database Normalization & Query Tuning', 'Software Quality Assurance & Selenium', 'REST API Construction with Spring/Express', 'NoSQL Datastores'],
      advancedSkills: ['Data Warehousing & ETL Pipelines', 'Cloud Data Lake Architectures', 'Enterprise Information Systems Governance', 'Security & Compliance Audits'],
      programmingLanguages: ['Java', 'Python', 'SQL', 'JavaScript', 'C#'],
      softwareTools: ['PostgreSQL', 'Git', 'Jira', 'Selenium', 'Jenkins', 'MongoDB'],
      careerDomains: ['IT Consulting', 'Enterprise Information Systems', 'Data Management', 'Quality Engineering', 'Corporate IT Operations'],
      careerPaths: [
        'Information Systems Analyst',
        'Database Administrator (DBA)',
        'QA Automation Engineer',
        'Software Developer',
        'IT Consultant',
        'Data Warehouse Specialist',
        'Data Governance Officer',
        'Business Systems Analyst',
        'ERP Consultant (SAP/Oracle)'
      ],
      jobRoles: ['Information Systems Analyst', 'Database Administrator', 'QA Automation Engineer', 'Software Developer', 'IT Consultant'],
      industries: ['Global IT Consulting', 'Banking & Insurance', 'Hospital Healthcare Systems', 'Supply Chain ERP'],
      higherStudyOptions: ['MS in Information Systems (MIS)', 'M.Tech in Information Technology', 'MBA in Information Technology'],
      governmentPublicSector: ['GATE CS/IT for PSUs (ONGC, IOCL, BHEL, GAIL)', 'State Government IT Departments', 'Banking Specialist Officers (IBPS SO IT)'],
      industryApplications: ['Hospital patient management systems, banking core record keeping, enterprise resource planning (ERP), and distributed cloud databases.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Consistent corporate demand across IT consulting firms, financial institutions, and global enterprise operations.',
      salaryRange: 'Entry: Stable to Competitive; Experienced: Strong career advancement.',
      topRecruiters: ['Accenture', 'Deloitte', 'Cognizant', 'Capgemini', 'Oracle', 'SAP Labs'],
      recommendedProjects: [
        'Enterprise Resource Planning (ERP) Mini Portal',
        'Automated Test Regression Pipeline with Selenium',
        'Medical Records Management System with Role-Based Access'
      ],
      recommendedCertifications: ['Oracle Database Certified Associate', 'ISTQB Software Tester Certification', 'Certified Scrum Master (CSM)'],
      recommendedLearningResources: ['Database System Concepts by Silberschatz', 'Clean Code by Robert C. Martin'],
      relatedBranches: ['CSE', 'IT', 'Data Science', 'Software Engineering'],
      mathRequirement: 'Moderate',
      codingRequirement: 'High',
      isPopular: true,
      isEmerging: false,
    ),

    // 3. Artificial Intelligence & Machine Learning (AI/ML)
    BranchModel(
      id: 'aiml',
      name: 'Artificial Intelligence & Machine Learning',
      shortName: 'AI/ML',
      category: 'Emerging branches',
      description: 'Cutting-edge branch dedicated to machine learning algorithms, deep neural networks, computer vision, natural language processing, and autonomous intelligence.',
      whatYouStudy: [
        'Linear Algebra, Multivariate Calculus & Bayesian Probability',
        'Supervised & Unsupervised Machine Learning Frameworks',
        'Deep Neural Architectures (CNNs, RNNs, Transformers)',
        'Natural Language Processing & Large Language Models (LLMs)',
        'Computer Vision & Real-Time Object Recognition',
        'MLOps, Model Quantization & Edge AI Deployment'
      ],
      coreSubjects: [
        'Machine Learning Algorithms',
        'Deep Learning & Neural Networks',
        'Mathematics for Machine Learning',
        'Natural Language Processing',
        'Computer Vision',
        'Reinforcement Learning'
      ],
      importantSkills: ['Python & PyTorch/TensorFlow', 'Data Preprocessing & Feature Engineering', 'Transformer Fine-Tuning & Prompt Engineering', 'Vector Embeddings & RAG', 'ML Model Deployment'],
      beginnerSkills: ['Python for Data Science (NumPy, Pandas)', 'Linear Algebra & Calculus', 'Exploratory Data Analysis', 'Scikit-Learn Basics (Regression, Trees)'],
      intermediateSkills: ['Deep Learning with PyTorch', 'CNNs for Computer Vision', 'NLP Text Tokenization & Embeddings', 'Model Evaluation & Hyperparameter Tuning'],
      advancedSkills: ['Transformers & LLM Architecture', 'Retrieval-Augmented Generation (RAG)', 'MLOps (MLflow, Docker, Kubernetes)', 'Edge AI TensorRT Quantization'],
      programmingLanguages: ['Python', 'SQL', 'C++', 'R', 'Julia'],
      softwareTools: ['PyTorch', 'TensorFlow', 'Hugging Face', 'Jupyter', 'Weights & Biases', 'OpenCV'],
      careerDomains: ['Autonomous Vehicles', 'Healthcare Diagnostics', 'Generative AI & LLMs', 'Robotics Vision', 'Algorithmic Trading'],
      careerPaths: [
        'Machine Learning Engineer',
        'AI Research Scientist',
        'Computer Vision Engineer',
        'NLP Engineer',
        'Generative AI / LLM Developer',
        'MLOps Engineer',
        'AI Product Specialist',
        'Perception Engineer for Robotics',
        'Algorithmic Trading Quantitative Researcher',
        'AI Ethics & Safety Auditor'
      ],
      jobRoles: ['Machine Learning Engineer', 'AI Research Scientist', 'Computer Vision Engineer', 'NLP Engineer', 'Generative AI Developer'],
      industries: ['Autonomous Mobility', 'Biomedical Imaging', 'Financial Trading', 'Big Tech AI Labs', 'EdTech & Gaming'],
      higherStudyOptions: ['M.Tech in Artificial Intelligence', 'MS in Machine Learning (USA, Germany, UK)', 'PhD in Deep Learning / Cognitive Computing'],
      governmentPublicSector: ['DRDO Centre for Artificial Intelligence & Robotics (CAIR)', 'ISRO Space Data Analysis', 'Centre for Artificial Intelligence (C-DAC)'],
      industryApplications: ['Self-driving car computer vision, automated radiology scan diagnosis, generative AI voice & text agents, and personalized recommendation algorithms.'],
      difficultyLevel: 'Advanced',
      futureScope: 'The primary frontier of computing revolution, commanding massive research investment and talent acquisition worldwide.',
      salaryRange: 'Entry: High to Very High; Experienced: Exceptional industry-leading packages.',
      topRecruiters: ['OpenAI', 'Google DeepMind', 'Meta AI', 'Nvidia', 'Microsoft', 'Amazon', 'Apple'],
      recommendedProjects: [
        'End-to-End Retrieval-Augmented Generation (RAG) System with Pinecone & LangChain',
        'Real-Time Multi-Object Tracking System using YOLO & DeepSORT',
        'Transformer-based Multi-Lingual Translation Model in PyTorch'
      ],
      recommendedCertifications: ['DeepLearning.AI Deep Learning Specialization', 'TensorFlow Developer Certificate', 'AWS Certified Machine Learning Specialty'],
      recommendedLearningResources: ['Deep Learning by Ian Goodfellow', 'Stanford CS229 & CS231n', 'Hugging Face NLP Course'],
      relatedBranches: ['Data Science', 'AI & DS', 'CSE', 'Robotics & Automation'],
      mathRequirement: 'Very High',
      codingRequirement: 'Intensive',
      isPopular: true,
      isEmerging: true,
    ),

    // 4. Artificial Intelligence & Data Science (AI & DS)
    BranchModel(
      id: 'aids',
      name: 'Artificial Intelligence & Data Science',
      shortName: 'AI & DS',
      category: 'Emerging branches',
      description: 'Blends automated statistical inference, big data architecture, predictive modeling, and applied machine learning to power data-driven intelligent organizations.',
      whatYouStudy: [
        'Data Warehousing, ETL Pipelines & Big Data Systems',
        'Statistical Inference, Probability & Hypothesis Testing',
        'Machine Learning Pipelines & Predictive Modeling',
        'Exploratory Data Analysis & Business Intelligence Dashboards',
        'Deep Learning & Practical Generative Modeling'
      ],
      coreSubjects: [
        'Data Science Fundamentals',
        'Machine Learning Techniques',
        'Big Data Analytics with Apache Spark',
        'Applied Statistics & Probability',
        'Data Visualization & Decision Intelligence'
      ],
      importantSkills: ['Pandas, NumPy & Scikit-Learn', 'Advanced SQL & Window Functions', 'Distributed Computing with Spark', 'Data Storytelling & Dashboards', 'Predictive Forecasting'],
      beginnerSkills: ['Python & Pandas Basics', 'SQL Queries & Joins', 'Descriptive Statistics', 'Data Visualization (Seaborn/Matplotlib)'],
      intermediateSkills: ['Predictive ML Models (XGBoost, Random Forest)', 'A/B Testing & Hypothesis Testing', 'Feature Engineering & Data Cleaning', 'Tableau / PowerBI Dashboards'],
      advancedSkills: ['Apache Spark Big Data Pipelines', 'Deep Neural Networks in PyTorch', 'Automated ML & Cloud Data Pipelines (Airflow, Snowflake)', 'Production Model Monitoring'],
      programmingLanguages: ['Python', 'SQL', 'R', 'Scala'],
      softwareTools: ['Apache Spark', 'PowerBI', 'Tableau', 'Jupyter', 'PostgreSQL', 'Scikit-Learn'],
      careerDomains: ['Consumer Tech Analytics', 'Fintech Credit Risk', 'Healthcare Predictive Analytics', 'Marketing Science', 'E-Commerce Intelligence'],
      careerPaths: [
        'AI Data Scientist',
        'Data Science Consultant',
        'Predictive Modeler',
        'Business Intelligence Architect',
        'Machine Learning Practitioner',
        'Data Product Manager',
        'Risk Analytics Specialist',
        'Quantitative Market Researcher'
      ],
      jobRoles: ['AI Data Scientist', 'Data Science Consultant', 'Predictive Modeler', 'Business Intelligence Architect', 'Machine Learning Practitioner'],
      industries: ['E-Commerce', 'Financial Services', 'Retail & FMCG', 'Healthcare & Pharma', 'Telecoms'],
      higherStudyOptions: ['MS in Data Science & Machine Learning', 'M.Tech in AI & Data Science', 'MBA in Business Analytics'],
      governmentPublicSector: ['NITI Aayog National Data Analytics Portal', 'RBI Data Analytics Specialist', 'SBI Specialist Cadre Officer (Analytics)'],
      industryApplications: ['Credit card fraud prevention, dynamic pricing in ride-hailing apps, hospital inpatient length-of-stay forecasting, and algorithmic customer retention.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Rapid ongoing acceleration as enterprises transition from intuition-based decisions to automated AI data intelligence.',
      salaryRange: 'Entry: High; Experienced: Substantial market value.',
      topRecruiters: ['Amazon', 'Flipkart', 'American Express', 'Fractal Analytics', 'Mu Sigma', 'EY'],
      recommendedProjects: [
        'Customer Churn Prediction Model with SHAP Feature Explainability',
        'Real-Time Streaming Analytics Pipeline using Kafka and Spark',
        'Automated Financial Fraud Detection Dashboard'
      ],
      recommendedCertifications: ['IBM Data Science Professional Certificate', 'Databricks Certified Associate Developer for Apache Spark'],
      recommendedLearningResources: ['Python for Data Analysis by Wes McKinney', 'An Introduction to Statistical Learning (ISLR)'],
      relatedBranches: ['AI/ML', 'Data Science', 'CSE'],
      mathRequirement: 'High',
      codingRequirement: 'High',
      isPopular: true,
      isEmerging: true,
    ),

    // 5. Data Science
    BranchModel(
      id: 'data_science',
      name: 'Data Science & Analytics',
      shortName: 'Data Science',
      category: 'Computer/IT',
      description: 'Focuses on extracting meaningful patterns and business insights from petabyte-scale structured and unstructured data using mathematics, statistics, and visualization.',
      whatYouStudy: [
        'Statistical Modeling, Inference & A/B Testing',
        'Data Wrangling, Cleaning & Exploratory Analysis',
        'Distributed Storage (HDFS, S3) & Big Data Query Engines',
        'Database Optimization & Dimensional Modeling',
        'Data Visualization Principles & Decision Intelligence'
      ],
      coreSubjects: [
        'Applied Statistics & Probability',
        'Big Data Architectures',
        'Data Mining & Warehousing',
        'Predictive Analytics',
        'Information Visualization'
      ],
      importantSkills: ['Data Wrangling with Pandas', 'High-Performance SQL Queries', 'A/B Experimentation Design', 'Dashboard Building (Tableau / PowerBI)', 'Statistical Hypothesis Testing'],
      beginnerSkills: ['Basic Python & SQL', 'Descriptive Statistics', 'Excel Advanced Formulas', 'Data Cleaning Techniques'],
      intermediateSkills: ['Pandas & NumPy Data Wrangling', 'Exploratory Data Analysis', 'Supervised Regression & Classification', 'PowerBI / Tableau'],
      advancedSkills: ['Causal Inference & Experimentation Design', 'Distributed Big Data with Spark & Snowflake', 'Time Series Forecasting (ARIMA, Prophet)', 'Data Storytelling for Executives'],
      programmingLanguages: ['Python', 'SQL', 'R', 'Scala'],
      softwareTools: ['Pandas', 'Apache Spark', 'Tableau', 'PowerBI', 'Snowflake', 'BigQuery'],
      careerDomains: ['Business Analytics', 'Big Data Engineering', 'Consumer Tech', 'Supply Chain Analytics', 'Quantitative Finance'],
      careerPaths: [
        'Data Scientist',
        'Data Analyst',
        'Data Engineer',
        'BI Developer',
        'Quantitative Research Analyst',
        'Supply Chain Data Modeler',
        'Marketing Analytics Manager',
        'Analytics Consultant'
      ],
      jobRoles: ['Data Scientist', 'Data Analyst', 'Data Engineer', 'BI Developer', 'Quantitative Research Analyst'],
      industries: ['Tech & Streaming Media', 'Retail & Consumer Goods', 'Investment Banking', 'Healthcare & Logistics'],
      higherStudyOptions: ['MS in Data Science / Business Analytics', 'M.Tech in Data Engineering', 'PhD in Computational Statistics'],
      governmentPublicSector: ['Ministry of Statistics and Programme Implementation (MOSPI)', 'RBI Analytics Cell', 'ISRO Data Processing Facilities'],
      industryApplications: ['Retail demand forecasting, social media engagement analysis, music/video recommendation ranking, and customer lifetime value optimization.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Sustained rapid expansion as global data generation expands exponentially every year across all industries.',
      salaryRange: 'Entry: Competitive to High; Experienced: High value in data-heavy organizations.',
      topRecruiters: ['Netflix', 'Walmart Labs', 'Target', 'Uber', 'Mastercard', 'McKinsey & Co'],
      recommendedProjects: [
        'Predictive Real Estate Valuation Engine with Scikit-Learn',
        'Live Sentiment Analysis Dashboard for Social Media Trends',
        'Automated ETL Pipeline using Airflow, Snowflake, and dbt'
      ],
      recommendedCertifications: ['Google Data Analytics Professional Certificate', 'Snowflake SnowPro Core Certification'],
      recommendedLearningResources: ['Storytelling with Data by Cole Nussbaumer Knaflic', 'Practical Statistics for Data Scientists'],
      relatedBranches: ['AI & DS', 'AI/ML', 'CSE', 'IT'],
      mathRequirement: 'High',
      codingRequirement: 'High',
      isPopular: true,
      isEmerging: true,
    ),

    // 6. Information Technology (IT)
    BranchModel(
      id: 'it',
      name: 'Information Technology',
      shortName: 'IT',
      category: 'Computer/IT',
      description: 'Applied computing branch emphasizing business software applications, network administration, cloud infrastructure, and enterprise IT management.',
      whatYouStudy: [
        'Web Application Engineering & E-Commerce Technologies',
        'Computer Networks, Routing, Protocols & Administration',
        'Cyber Security Fundamentals & Incident Response',
        'Cloud Infrastructure & Virtualization',
        'Database Administration & Server Management'
      ],
      coreSubjects: [
        'Internet & Web Technology',
        'Computer Networks & Security',
        'Database Management Systems',
        'Software Project Management',
        'Cloud Computing Architectures'
      ],
      importantSkills: ['Network Configuration & Troubleshooting', 'Full-Stack Web Scripting', 'Cloud Platform Deployment', 'System Administration & Shell Scripting', 'API Management'],
      beginnerSkills: ['HTML, CSS, JavaScript Basics', 'Basic Networking (IP, DNS, OSI Model)', 'Linux Terminal Commands', 'SQL Basics'],
      intermediateSkills: ['Full-Stack Web Apps (React/Node)', 'Network Configuration (Cisco Packet Tracer)', 'Cloud Virtual Machines (AWS EC2, S3)', 'Bash Automation Scripting'],
      advancedSkills: ['Enterprise Cloud Migrations', 'Network Vulnerability Hardening', 'CI/CD Pipeline Automation', 'High-Availability Server Load Balancing'],
      programmingLanguages: ['JavaScript', 'Python', 'Java', 'PHP', 'Bash', 'SQL'],
      softwareTools: ['Git', 'Linux/Unix', 'AWS Management Console', 'Postman', 'Wireshark', 'Apache/Nginx'],
      careerDomains: ['IT Infrastructure', 'Cloud Support', 'Web Services', 'Corporate IT Operations', 'Enterprise Systems'],
      careerPaths: [
        'IT Systems Engineer',
        'Network Administrator',
        'Cloud Support Engineer',
        'Web Applications Developer',
        'Technical Account Specialist',
        'IT Project Manager',
        'Cybersecurity Support Analyst',
        'Database Support Specialist'
      ],
      jobRoles: ['IT Systems Engineer', 'Network Administrator', 'Cloud Support Engineer', 'Web Applications Developer', 'Technical Account Specialist'],
      industries: ['IT Services & Consulting', 'Telecommunications', 'Banking & Financial IT', 'Healthcare IT Support'],
      higherStudyOptions: ['M.Tech in Information Technology', 'MS in IT / Cyber Infrastructure', 'MBA in Technology Management'],
      governmentPublicSector: ['GATE CS/IT for PSUs (IOCL, NTPC, ONGC, SAIL)', 'National Informatics Centre (NIC)', 'State e-Governance Projects'],
      industryApplications: ['Corporate corporate IT operations, data center management, enterprise web platforms, and telecommunication networks.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'High evergreen demand across both IT product companies and traditional corporate organizations maintaining digital operations.',
      salaryRange: 'Entry: Competitive; Experienced: Substantial advancement in tech operations.',
      topRecruiters: ['IBM', 'Cisco', 'Wipro', 'Infosys', 'Dell Technologies', 'HP Enterprise'],
      recommendedProjects: [
        'Enterprise Intranet Helpdesk Ticketing System with SLA Tracking',
        'Network Traffic Monitoring and Alerting Tool with Wireshark & Python',
        'Multi-Tier Cloud Hosted Web Application on AWS'
      ],
      recommendedCertifications: ['CompTIA Network+ / Security+', 'Cisco Certified Network Associate (CCNA)', 'AWS Certified Cloud Practitioner'],
      recommendedLearningResources: ['Computer Networking: A Top-Down Approach by Kurose & Ross', 'The Practice of System and Network Administration'],
      relatedBranches: ['CSE', 'ISE', 'Cyber Security', 'Software Engineering'],
      mathRequirement: 'Moderate',
      codingRequirement: 'High',
      isPopular: true,
      isEmerging: false,
    ),

    // 7. Cyber Security
    BranchModel(
      id: 'cybersecurity',
      name: 'Cyber Security & Information Assurance',
      shortName: 'Cyber Security',
      category: 'Computer/IT',
      description: 'Dedicated to defending computer networks, cloud infrastructure, applications, and cryptographic secrets from digital attacks, espionage, and breaches.',
      whatYouStudy: [
        'Network Defense, Firewalls, IDS/IPS & Threat Intelligence',
        'Ethical Hacking, Penetration Testing & Vulnerability Assessment',
        'Cryptography, PKI & Modern Encryption Algorithms',
        'Digital Forensics, Incident Response & Malware Analysis',
        'Cloud Security, Zero Trust Architecture & Compliance'
      ],
      coreSubjects: [
        'Applied Cryptography',
        'Network Security & Protocols',
        'Ethical Hacking & Penetration Testing',
        'Digital Forensics & Cyber Law',
        'Secure Software Development'
      ],
      importantSkills: ['Vulnerability Assessment & Penetration Testing (VAPT)', 'Network Packet Analysis with Wireshark', 'Linux Security Hardening & Bash Scripting', 'SIEM & Log Monitoring (Splunk)', 'Web Application Security (OWASP Top 10)'],
      beginnerSkills: ['Networking Fundamentals (TCP/IP, Ports, Protocols)', 'Linux System Administration', 'Python/Bash Scripting', 'Basic Cryptography (Hashing, Symmetric/Asymmetric)'],
      intermediateSkills: ['Web App Security (OWASP Top 10, Burp Suite)', 'Network Penetration Testing (Nmap, Metasploit)', 'SIEM Log Monitoring (Splunk)', 'Firewall & VPN Configuration'],
      advancedSkills: ['Reverse Engineering & Malware Analysis', 'Red Teaming & Active Directory Exploitation', 'Cloud Security (AWS IAM, GuardDuty)', 'Incident Response & Memory Forensics'],
      programmingLanguages: ['Python', 'Bash', 'C', 'Go', 'PowerShell', 'SQL'],
      softwareTools: ['Kali Linux', 'Wireshark', 'Burp Suite', 'Metasploit', 'Nmap', 'Splunk'],
      careerDomains: ['Security Operations (SOC)', 'Defense & Government', 'Banking & FinTech', 'Penetration Testing Consultancies', 'Cloud Security'],
      careerPaths: [
        'Information Security Analyst',
        'Penetration Tester / Ethical Hacker',
        'Security Operations Center (SOC) Analyst',
        'Cyber Forensics Investigator',
        'Cloud Security Specialist',
        'Threat Intelligence Researcher',
        'Incident Response Specialist',
        'Cryptographic Engineer',
        'Security Compliance & Risk Auditor'
      ],
      jobRoles: ['Information Security Analyst', 'Penetration Tester', 'SOC Analyst', 'Cyber Forensics Investigator', 'Cloud Security Specialist'],
      industries: ['Defense & National Security', 'Banking & Financial Services', 'Healthcare & Critical Infrastructure', 'Cybersecurity Product Companies'],
      higherStudyOptions: ['MS in Information Security / Cybersecurity', 'M.Tech in Cyber Security & Forensics', 'Executive Master in National Cyber Defense'],
      governmentPublicSector: ['Indian Computer Emergency Response Team (CERT-In)', 'National Technical Research Organisation (NTRO)', 'DRDO Defence Cyber Agency (DCA)', 'Intelligence Bureau / CBI Cyber Cell'],
      industryApplications: ['Securing online banking platforms, defense command networks, electronic medical records, and smart electrical grids.'],
      difficultyLevel: 'Advanced',
      futureScope: 'Massive worldwide talent deficit, making qualified security engineers exceptionally valuable and secure from automation.',
      salaryRange: 'Entry: High; Experienced: Elite tier compensation for top ethical hackers and defense architects.',
      topRecruiters: ['CrowdStrike', 'Palo Alto Networks', 'FireEye / Mandiant', 'Cisco', 'PwC', 'KPMG', 'Indian Armed Forces'],
      recommendedProjects: [
        'Automated Vulnerability Scanner for Web Apps using Python',
        'Network Intrusion Detection System with Snort and ELK Stack',
        'Custom Ransomware Simulation & Decryption Defense Lab'
      ],
      recommendedCertifications: ['CompTIA Security+', 'Certified Ethical Hacker (CEH)', 'Offensive Security Certified Professional (OSCP)'],
      recommendedLearningResources: ['The Web Application Hacker\'s Handbook', 'Practical Malware Analysis', 'TryHackMe & Hack The Box'],
      relatedBranches: ['CSE', 'IT', 'Computer Engineering'],
      mathRequirement: 'High',
      codingRequirement: 'High',
      isPopular: true,
      isEmerging: true,
    ),

    // 8. Computer Engineering
    BranchModel(
      id: 'computer_engineering',
      name: 'Computer Engineering',
      shortName: 'Computer Eng',
      category: 'Computer/IT',
      description: 'Bridges computer science and electrical engineering, focusing on hardware-software co-design, microprocessors, firmware, and system-level software.',
      whatYouStudy: [
        'Digital Logic & CPU Architecture',
        'Embedded Firmware & Device Drivers',
        'Microprocessor & Microcontroller Interfacing',
        'Operating Systems & Kernel Programming',
        'Computer Organization & Assembly Code'
      ],
      coreSubjects: [
        'Computer Architecture',
        'Embedded Systems Design',
        'Digital System Design with VHDL/Verilog',
        'Microprocessor Interfacing',
        'Operating System Internals'
      ],
      importantSkills: ['Hardware-Software Integration', 'Low-Level Memory Management', 'Device Driver Development', 'Circuit Logic Debugging', 'Real-Time Operating Systems (RTOS)'],
      beginnerSkills: ['C Programming & Pointers', 'Digital Logic Design (Boolean Algebra, Gates)', 'Assembly Basics', 'Basic Microcontroller Interfacing'],
      intermediateSkills: ['Verilog / VHDL Hardware Description', 'Embedded C on ARM Cortex', 'Linux Kernel Module Programming', 'RTOS Concepts (FreeRTOS)'],
      advancedSkills: ['SoC Architecture & Interconnects (AHB/AXI)', 'Hardware Acceleration for AI', 'FPGA Prototyping in Vivado', 'High-Speed Board Bring-Up'],
      programmingLanguages: ['C', 'C++', 'Assembly (x86/ARM)', 'Verilog', 'Python'],
      softwareTools: ['GDB', 'QEMU', 'Keil', 'Xilinx Vivado', 'Wireshark', 'Logic Analyzers'],
      careerDomains: ['Semiconductors', 'Embedded Devices', 'Automotive Computers', 'IoT Systems', 'Hardware Systems'],
      careerPaths: [
        'Computer Systems Architect',
        'Firmware Engineer',
        'Embedded Systems Developer',
        'Hardware Validation Engineer',
        'BIOS / Kernel Engineer',
        'FPGA Design Specialist',
        'SoC Verification Engineer',
        'Automotive ECU Software Engineer'
      ],
      jobRoles: ['Computer Systems Architect', 'Firmware Engineer', 'Embedded Systems Developer', 'Hardware Validation Engineer', 'BIOS/Kernel Engineer'],
      industries: ['Semiconductor Design Houses', 'Consumer Hardware (Smartphones, Wearables)', 'Automotive Electronics', 'Defense & Aerospace Avionics'],
      higherStudyOptions: ['MS in Computer Engineering', 'M.Tech in VLSI & Embedded Systems', 'PhD in Computer Architecture'],
      governmentPublicSector: ['BARC / ISRO Computer Divisions', 'DRDO Advanced Numerical Research & Analysis Group (ANURAG)', 'Centre for Development of Telematics (C-DOT)'],
      industryApplications: ['CPU/GPU microarchitecture (Intel, AMD, Nvidia), embedded controllers for automobiles, smartphones, and robotics.'],
      difficultyLevel: 'Advanced',
      futureScope: 'Crucial for future edge computing, customized AI hardware accelerators, and autonomous vehicle electronics.',
      salaryRange: 'Entry: High; Experienced: Exceptional specialist compensation.',
      topRecruiters: ['Intel', 'Qualcomm', 'Nvidia', 'AMD', 'Apple', 'Texas Instruments'],
      recommendedProjects: [
        'Custom 8-bit RISC Processor Core in Verilog with Testbench',
        'Bare-Metal ARM Kernel with Task Scheduler on STM32',
        'USB Device Driver for Linux Kernel'
      ],
      recommendedCertifications: ['Arm Certified Engineer', 'Linux Foundation Embedded Linux Development'],
      recommendedLearningResources: ['Computer Organization and Design by Patterson & Hennessy', 'Making Embedded Systems by Elecia White'],
      relatedBranches: ['CSE', 'ECE', 'Electronics Engineering', 'Robotics'],
      mathRequirement: 'High',
      codingRequirement: 'High',
      isPopular: false,
      isEmerging: false,
    ),

    // 9. Software Engineering
    BranchModel(
      id: 'software_engineering',
      name: 'Software Engineering',
      shortName: 'Software Eng',
      category: 'Computer/IT',
      description: 'Rigorous engineering discipline focused on large-scale software design, architecture, automated testing, reliability, and lifecycle maintenance.',
      whatYouStudy: [
        'Software Architecture & Microservices Design',
        'Design Patterns & Clean Code Paradigms',
        'Automated Testing, CI/CD Pipelines & DevOps',
        'Agile, Scrum & Large-Scale Project Governance',
        'Fault Tolerance, High Availability & Site Reliability'
      ],
      coreSubjects: [
        'Software Architecture & Design Patterns',
        'Software Metrics & Quality Assurance',
        'Continuous Integration & Continuous Deployment',
        'Advanced Data Structures',
        'System Requirements Engineering'
      ],
      importantSkills: ['Object-Oriented Design (SOLID principles)', 'Test-Driven Development (TDD)', 'CI/CD Pipeline Construction', 'Distributed System Debugging', 'Refactoring Legacy Systems'],
      beginnerSkills: ['Java / TypeScript Programming', 'Git Branching & Pull Requests', 'Unit Testing (JUnit / Jest)', 'Basic OOP Design'],
      intermediateSkills: ['Design Patterns (Factory, Strategy, Observer)', 'Microservices Architecture', 'CI/CD with GitHub Actions', 'Database Indexing & Query Tuning'],
      advancedSkills: ['Distributed System Fault-Tolerance', 'Domain-Driven Design (DDD)', 'Chaos Engineering & Observability', 'Zero-Downtime Database Migrations'],
      programmingLanguages: ['Java', 'C#', 'TypeScript', 'Go', 'Python', 'C++'],
      softwareTools: ['Git', 'Docker', 'Kubernetes', 'GitHub Actions', 'SonarQube', 'Jira'],
      careerDomains: ['Product Engineering', 'Enterprise SaaS', 'Platform Engineering', 'Fintech Platforms'],
      careerPaths: [
        'Software Engineer (SWE)',
        'Site Reliability Engineer (SRE)',
        'Platform Engineer',
        'Software Architect',
        'Release Automation Engineer',
        'Engineering Manager',
        'DevOps Specialist',
        'Quality Assurance Architect'
      ],
      jobRoles: ['Software Engineer (SWE)', 'Site Reliability Engineer (SRE)', 'Platform Engineer', 'Software Architect', 'Release Automation Engineer'],
      industries: ['Global SaaS', 'Cloud Providers', 'Financial Infrastructure', 'Streaming & Social Media'],
      higherStudyOptions: ['MS in Software Engineering', 'M.Tech in Software Engineering', 'Executive MBA in Product Management'],
      governmentPublicSector: ['ISRO Software Engineering Facilities', 'DRDO Missile Systems Software Cells', 'National Informatics Centre (NIC)'],
      industryApplications: ['Mission-critical software, global fintech platforms, streaming architectures, and high-concurrency cloud systems.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Tremendous global demand for engineers who write dependable, modular, and maintainable production code.',
      salaryRange: 'Entry: High; Experienced: Industry-leading compensation.',
      topRecruiters: ['Microsoft', 'Amazon', 'Atlassian', 'Salesforce', 'Stripe', 'Palantir'],
      recommendedProjects: [
        'Microservices-based E-Commerce Platform with Event Bus and RabbitMQ',
        'Automated CI/CD Deployment Pipeline for Multi-Cloud Environments',
        'Distributed Rate Limiter with Redis and Go'
      ],
      recommendedCertifications: ['Certified Kubernetes Application Developer (CKAD)', 'AWS Certified DevOps Engineer', 'Professional Scrum Developer'],
      recommendedLearningResources: ['Refactoring by Martin Fowler', 'Building Microservices by Sam Newman'],
      relatedBranches: ['CSE', 'ISE', 'IT'],
      mathRequirement: 'Moderate',
      codingRequirement: 'Intensive',
      isPopular: true,
      isEmerging: false,
    ),

    // 10. Electronics & Communication Engineering (ECE)
    BranchModel(
      id: 'ece',
      name: 'Electronics & Communication Engineering',
      shortName: 'ECE',
      category: 'Electronics',
      description: 'Integrates microchip semiconductors, VLSI circuit fabrication, wireless communication, antenna design, and embedded firmware systems.',
      whatYouStudy: [
        'Analog & Digital Integrated Circuit Design',
        'VLSI Architecture & Hardware Description Languages (Verilog/VHDL)',
        'Signals & Systems, Digital Signal Processing (DSP)',
        'Microcontrollers, ARM Architecture & Real-Time Embedded Systems',
        'Electromagnetic Waves, Antennas & RF Wireless Systems'
      ],
      coreSubjects: [
        'Digital Electronics & Logic Design',
        'VLSI Design',
        'Signals & Systems',
        'Microcontrollers & Embedded Systems',
        'Communication Theory',
        'Electromagnetic Field Theory'
      ],
      importantSkills: ['Verilog / SystemVerilog for VLSI', 'Embedded C / C++ for Microcontrollers', 'MATLAB & Simulink Mathematical Modeling', 'PCB Design (KiCad / Altium)', 'Hardware Debugging with Oscilloscopes'],
      beginnerSkills: ['Basic Circuit Analysis (Kirchhoff\'s laws)', 'Digital Logic & Truth Tables', 'C Programming Basics', 'Breadboard Prototyping'],
      intermediateSkills: ['Verilog RTL Coding & Simulation', 'ARM Cortex Embedded C Programming', 'Analog Op-Amp Circuit Design', 'Signals & Frequency Spectrum Analysis'],
      advancedSkills: ['SystemVerilog UVM Verification', 'Physical Design & Static Timing Analysis (STA)', 'RF & 5G Antenna Matching Networks', 'Embedded Linux Kernel Bring-Up'],
      programmingLanguages: ['C', 'Embedded C', 'C++', 'Verilog', 'SystemVerilog', 'MATLAB', 'Python'],
      softwareTools: ['Cadence Virtuoso', 'Xilinx Vivado', 'MATLAB', 'KiCAD', 'ModelSim', 'Keil'],
      careerDomains: ['Semiconductors & Chip Design', 'Telecommunications & 5G', 'Embedded Systems', 'Automotive Electronics', 'Defense Avionics'],
      careerPaths: [
        'VLSI Physical Design Engineer',
        'Embedded Systems Firmware Developer',
        'ASIC / FPGA Verification Engineer',
        'RF & Antenna Design Engineer',
        'Telecom Network Specialist',
        'Hardware Test & Validation Engineer',
        'Analog IC Layout Designer',
        'Automotive Electronics Specialist',
        'Signal Processing Engineer',
        'Robotics Hardware Integration Engineer'
      ],
      jobRoles: ['VLSI Physical Design Engineer', 'Embedded Firmware Developer', 'ASIC/FPGA Verification Engineer', 'RF Engineer', 'Telecom Specialist'],
      industries: ['Semiconductors & Silicon Fabs', 'Telecommunications & 5G/6G', 'Automotive OEMs', 'Defense & Aerospace', 'Consumer Electronics'],
      higherStudyOptions: ['M.Tech in VLSI Design & Microelectronics', 'M.Tech in Embedded Systems', 'MS in Electrical & Computer Engineering (USA, Germany, Taiwan)', 'PhD in Semiconductor Devices'],
      governmentPublicSector: ['GATE EC for PSUs (ISRO, DRDO, BEL, BHEL, BSNL, ECIL)', 'Indian Engineering Services (IES/ESE)', 'Semiconductor Laboratory (SCL Chandigarh)'],
      industryApplications: ['Designing smartphone processor chips (Apple A-series, Qualcomm Snapdragon), 5G cellular base stations, radar systems, and automotive ECUs.'],
      difficultyLevel: 'Advanced',
      futureScope: 'Critical national and global priority driven by semiconductor sovereignty, chips manufacturing expansion, and 5G/6G communications.',
      salaryRange: 'Entry: Competitive to High; Experienced: Exceptionally lucrative in top semiconductor design houses.',
      topRecruiters: ['Qualcomm', 'Intel', 'Texas Instruments', 'Nvidia', 'MediaTek', 'Broadcom', 'ISRO', 'Samsung Semiconductor'],
      recommendedProjects: [
        '32-bit RISC-V Processor Core in Verilog with Verification Testbench',
        'Real-Time Acoustic Noise Cancellation System using DSP on STM32',
        'Multi-Layer High-Frequency IoT PCB with KiCAD'
      ],
      recommendedCertifications: ['Cadence Certified VLSI Engineer', 'ARM Architecture Certified Engineer'],
      recommendedLearningResources: ['CMOS VLSI Design by Weste & Harris', 'Digital Design by Morris Mano'],
      relatedBranches: ['EEE', 'Electrical Engineering', 'Electronics Engineering', 'Computer Engineering', 'IoT'],
      mathRequirement: 'Very High',
      codingRequirement: 'High',
      isPopular: true,
      isEmerging: false,
    ),

    // 11. Electrical & Electronics Engineering (EEE)
    BranchModel(
      id: 'eee',
      name: 'Electrical & Electronics Engineering',
      shortName: 'EEE',
      category: 'Electronics',
      description: 'Focuses on electrical power systems, power electronics, renewable solar/wind grids, electric vehicle powertrains, and industrial automation.',
      whatYouStudy: [
        'Electric Power Systems, Grid Transmission & Distribution',
        'Power Electronics (Inverters, Converters, Motor Drives)',
        'Electrical Machines (Transformers, Induction & BLDC Motors)',
        'Control Systems Engineering & Automation',
        'Renewable Energy Integration & Electric Vehicle (EV) Powertrains'
      ],
      coreSubjects: [
        'Power Systems Analysis',
        'Electrical Machines',
        'Power Electronics',
        'Control Systems',
        'High Voltage Engineering',
        'Renewable Energy Systems'
      ],
      importantSkills: ['MATLAB & Simulink Power Modeling', 'Motor Drive Control Algorithms', 'PLC & SCADA Industrial Automation', 'Battery Management Systems (BMS) for EVs', 'High Voltage Circuit Design'],
      beginnerSkills: ['DC/AC Circuit Theory', 'Electromagnetic Principles', 'MATLAB Basics', 'Single-Phase & Three-Phase Transformer Testing'],
      intermediateSkills: ['Power Electronic Converter Topologies (Buck/Boost/Inverter)', 'Motor Speed Control (BLDC / Induction)', 'Power World / PSCAD Simulation', 'PLC Ladder Logic'],
      advancedSkills: ['Grid-Tied Inverter Synchronization', 'Battery Management System (BMS) Architecture', 'High-Voltage Switchgear & Protection Relay Coordination', 'Smart Grid Phasor Measurement'],
      programmingLanguages: ['MATLAB', 'C', 'Embedded C', 'Python'],
      softwareTools: ['MATLAB/Simulink', 'ETAP', 'PSCAD', 'LabVIEW', 'AutoCAD Electrical'],
      careerDomains: ['Renewable Energy (Solar/Wind)', 'Electric Vehicles (EVs)', 'Power Grid & Utilities', 'Industrial Heavy Automation', 'Locomotives & Metro'],
      careerPaths: [
        'Power Systems Engineer',
        'EV Powertrain Engineer',
        'Battery Management Systems (BMS) Developer',
        'Renewable Energy Grid Consultant',
        'Substation Electrical Engineer',
        'Power Electronics Hardware Designer',
        'Industrial Automation & PLC Specialist',
        'Metro Rail Traction Engineer',
        'Energy Efficiency Auditor'
      ],
      jobRoles: ['Power Systems Engineer', 'EV Powertrain Engineer', 'BMS Developer', 'Renewable Energy Consultant', 'Substation Electrical Engineer'],
      industries: ['Electric Vehicles', 'Power Generation & Utilities', 'Renewable Clean Energy', 'Railways & Metro Transit', 'Heavy Industrial Manufacturing'],
      higherStudyOptions: ['M.Tech in Power Electronics & Drives', 'M.Tech in Electric Vehicle Technology', 'MS in Renewable Energy Engineering (Europe, USA)', 'MBA in Energy & Infrastructure'],
      governmentPublicSector: ['GATE EE for PSUs (Power Grid PGCIL, NTPC, BHEL, NHPC, IOCL)', 'Indian Railways (IRSEE via ESE/IES)', 'State Electricity Boards (BESCOM, MSEDCL, TANGEDCO)'],
      industryApplications: ['Electric car battery and motor control, national electrical power grids, solar mega-farms, and high-speed metro electric trains.'],
      difficultyLevel: 'Advanced',
      futureScope: 'At the heart of the global green energy transition, decarbonization mandates, and electric vehicle adoption.',
      salaryRange: 'Entry: Stable to High; Experienced: High value in renewable and EV automotive sectors.',
      topRecruiters: ['Tesla', 'ABB', 'Siemens', 'Schneider Electric', 'Tata Power', 'NTPC', 'General Electric (GE)'],
      recommendedProjects: [
        'Closed-Loop Speed Control of BLDC Motor using Simulink & DSP',
        'Solar MPPT Battery Charge Controller with Real-Time Efficiency Monitoring',
        'Simulated Grid Fault Ride-Through Mechanism in PSCAD'
      ],
      recommendedCertifications: ['Certified Energy Auditor (BEE)', 'Siemens Industrial Automation PLC Specialist'],
      recommendedLearningResources: ['Electric Machinery by Fitzgerald & Kingsley', 'Power Electronics by Ned Mohan'],
      relatedBranches: ['Electrical Engineering', 'ECE', 'Renewable Energy', 'Mechatronics'],
      mathRequirement: 'Very High',
      codingRequirement: 'Moderate',
      isPopular: true,
      isEmerging: false,
    ),

    // 12. Electrical Engineering (EE)
    BranchModel(
      id: 'ee',
      name: 'Electrical Engineering',
      shortName: 'EE',
      category: 'Core engineering',
      description: 'The traditional engineering discipline dealing with the study and application of heavy electricity, electromagnetism, power generation, transmission, and electrical machinery.',
      whatYouStudy: [
        'Power Generation (Thermal, Hydro, Nuclear, Solar)',
        'High Voltage AC & DC Transmission Networks',
        'Electrical Machines Design & Performance',
        'Switchgear, Protection Relays & Substation Automation',
        'Industrial Electrical Installations & Safety Codes'
      ],
      coreSubjects: [
        'Electric Circuits & Network Theory',
        'Electrical Machines I & II',
        'Transmission & Distribution of Electrical Power',
        'Switchgear & Protection',
        'Utilization of Electrical Energy'
      ],
      importantSkills: ['ETAP Load Flow Analysis', 'Substation Layout Design', 'Transformer Testing & Oil Analysis', 'Relay Coordination', 'National Electrical Code (NEC/IS)'],
      beginnerSkills: ['Ohm\'s & Kirchhoff\'s Laws', 'AC Circuit Phasors', 'Single/Three-Phase Connections', 'Basic Electrical Wiring & Safety'],
      intermediateSkills: ['Power Transmission Line Modeling', 'Transformer Parameter Extraction', 'Circuit Breaker Sizing', 'ETAP Load Flow & Short-Circuit Analysis'],
      advancedSkills: ['Substation Protection Relay Scheme Design', 'HVDC Transmission Control', 'Arc Flash Analysis', 'Smart Grid Phasor Data Concentrator Systems'],
      programmingLanguages: ['MATLAB', 'Python', 'C'],
      softwareTools: ['ETAP', 'AutoCAD Electrical', 'MATLAB', 'DigSILENT PowerFactory'],
      careerDomains: ['Power Utilities & Grids', 'Heavy Industrial Plants', 'Locomotive Traction', 'Engineering & Construction Consultancies'],
      careerPaths: [
        'Electrical Distribution Engineer',
        'Substation Design Specialist',
        'Protection & Commissioning Engineer',
        'Transmission Line Engineer',
        'Industrial Plant Electrical Supervisor',
        'Traction Power Engineer for Railways',
        'Energy Audit Consultant'
      ],
      jobRoles: ['Electrical Engineer', 'Substation Design Engineer', 'Relay Protection Specialist', 'Traction Power Engineer', 'Plant Electrical Lead'],
      industries: ['National Power Utilities', 'Heavy Metal & Cement Industries', 'Railways & Metros', 'Oil & Gas Plants'],
      higherStudyOptions: ['M.Tech in Power Systems', 'M.Tech in High Voltage Engineering', 'MS in Energy Systems'],
      governmentPublicSector: ['GATE EE (PGCIL, NTPC, BHEL, NHPC, DDA)', 'Indian Engineering Services (IES/ESE)', 'State Electricity Transmission Companies (TRANSCO/GENCO)'],
      industryApplications: ['National electrical supergrids, thermal/hydroelectric power plants, high-voltage substations, and metro rail electrified catenary.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Evergreen fundamental requirement for national electricity grid modernisation and large infrastructure projects.',
      salaryRange: 'Entry: Stable to High; Experienced: High value in core public utilities and EPC contractors.',
      topRecruiters: ['Power Grid Corporation of India (PGCIL)', 'NTPC', 'BHEL', 'Tata Power', 'L&T Construction', 'ABB'],
      recommendedProjects: [
        'Load Flow and Short Circuit Analysis of an Industrial Substation in ETAP',
        'Microgrid Islanding Detection System in MATLAB Simulink',
        'Automatic Power Factor Correction System using Microcontroller'
      ],
      recommendedCertifications: ['BEE Certified Energy Manager', 'ETAP Power System Analysis Certification'],
      recommendedLearningResources: ['Power System Engineering by Nagrath & Kothari', 'Electric Power Systems by Weedy'],
      relatedBranches: ['EEE', 'Renewable Energy', 'Mechanical'],
      mathRequirement: 'High',
      codingRequirement: 'Basic',
      isPopular: false,
      isEmerging: false,
    ),

    // 13. Electronics Engineering
    BranchModel(
      id: 'electronics_engineering',
      name: 'Electronics Engineering',
      shortName: 'Electronics',
      category: 'Electronics',
      description: 'Focuses primarily on electronic circuits, semiconductor devices, consumer gadgets, analog/digital filters, and sensor instrumentation.',
      whatYouStudy: [
        'Semiconductor Physics & Diode/Transistor Operation',
        'Operational Amplifiers & Analog Signal Processing',
        'Digital Logic & Microprocessor Architecture',
        'Printed Circuit Board (PCB) Fabrication & Testing',
        'Consumer Electronics & Power Supplies'
      ],
      coreSubjects: [
        'Electronic Devices & Circuits',
        'Linear Integrated Circuits (Op-Amps)',
        'Digital Systems & Microprocessors',
        'Electronic Instrumentation',
        'Consumer Electronics Design'
      ],
      importantSkills: ['Analog Circuit Simulation (SPICE)', 'PCB Schematic & Layout (Altium/KiCad)', 'Soldering & SMD Component Assembly', 'Signal Debugging with Oscilloscopes'],
      beginnerSkills: ['Breadboarding & Soldering', 'Resistor, Capacitor, Inductor Behavior', 'Diode & Transistor Switching', 'Multimeter & Scope Usage'],
      intermediateSkills: ['Op-Amp Active Filter Design', 'PCB Layout in KiCAD', 'Microcontroller Interfacing (ESP32/STM32)', 'Switched-Mode Power Supply (SMPS) Design'],
      advancedSkills: ['High-Frequency PCB Routing & EMI/EMC Mitigation', 'Analog IC Design with SPICE', 'Mixed-Signal Circuit Debugging', 'Audio/Video Electronic Hardware Engineering'],
      programmingLanguages: ['C', 'Embedded C', 'Python'],
      softwareTools: ['KiCad', 'Altium Designer', 'LTspice', 'Multisim', 'Arduino IDE'],
      careerDomains: ['Consumer Hardware', 'Industrial Sensors', 'Medical Electronics', 'Automotive Electronics'],
      careerPaths: [
        'Electronics Design Engineer',
        'Hardware Test & Validation Engineer',
        'PCB Layout Specialist',
        'Analog Circuit Design Specialist',
        'Microcontroller Firmware Developer',
        'Component Applications Engineer',
        'Consumer Electronics Product Engineer',
        'Electronics Quality & Reliability Lead',
      ],
      jobRoles: ['Electronics Design Engineer', 'Hardware Test Engineer', 'PCB Layout Specialist', 'Component Applications Engineer', 'Electronics Quality Lead'],
      industries: ['Consumer Electronics Brands', 'Medical Device Hardware', 'Automotive Tier-1 Suppliers', 'Smart Appliances'],
      higherStudyOptions: ['M.Tech in Electronic Systems', 'MS in Electronics Engineering (Germany, Netherlands)'],
      governmentPublicSector: ['BEL (Bharat Electronics Limited)', 'ECIL', 'ISRO Satellite Centre', 'DRDO Solid State Physics Laboratory (SSPL)'],
      industryApplications: ['Smartphone internal circuitry, medical patient monitoring boards, LED television display drivers, and automotive dashboard instrument clusters.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'High ongoing demand with electronics hardware manufacturing expansion under "Make in India" and global device consumerism.',
      salaryRange: 'Entry: Stable to Competitive; Experienced: High in hardware development houses.',
      topRecruiters: ['Samsung Electronics', 'LG Electronics', 'Honeywell', 'Havells', 'Daikin', 'Bosch'],
      recommendedProjects: [
        'Precision Audio Equalizer and Preamplifier using Op-Amps and Active Filters',
        'Low-Noise Medical Biosignal Amplifier PCB Designed in KiCad',
        'Smart Wireless Environmental Sensor Node with Ultra-Low Power Consumption'
      ],
      recommendedCertifications: ['IPC Certified IPC Specialist (CIS)', 'Altium Essentials Certification'],
      recommendedLearningResources: ['The Art of Electronics by Horowitz & Hill', 'Microelectronic Circuits by Sedra & Smith'],
      relatedBranches: ['ECE', 'EEE', 'Biomedical', 'IoT'],
      mathRequirement: 'High',
      codingRequirement: 'Moderate',
      isPopular: false,
      isEmerging: false,
    ),

    // 14. Electronics & Instrumentation Engineering (E&I)
    BranchModel(
      id: 'eie',
      name: 'Electronics & Instrumentation Engineering',
      shortName: 'E&I',
      category: 'Electronics',
      description: 'Combines microelectronic circuits and signal conditioning with precision industrial measurement sensors and process automation.',
      whatYouStudy: [
        'Electronic Transducers & Signal Conditioning Circuits',
        'Microcontroller Architecture & Data Acquisition Systems',
        'Industrial Automation & Process Measurement',
        'VLSI & Digital Signal Processing'
      ],
      coreSubjects: ['Electronic Instrumentation', 'Signal Conditioning', 'Microcontrollers', 'Process Control', 'Digital Electronics'],
      importantSkills: ['Circuit Design', 'Sensor Interfacing', 'PLC Programming', 'Embedded C', 'Calibration'],
      beginnerSkills: ['Basic Electronic Circuits', 'Sensor Types (RTD, Thermocouple, LVDT)', 'Op-Amp Buffers & Amplifiers', 'Microcontroller ADC Reading'],
      intermediateSkills: ['Signal Conditioning Filters', 'PLC Ladder Programming', 'PID Controller Tuning', 'Data Acquisition (DAQ) Setup'],
      advancedSkills: ['SCADA Network Engineering', 'Industrial Fieldbus Integration', 'Precision Calibration Auditing', 'Cleanroom Automation Systems'],
      programmingLanguages: ['C', 'Embedded C', 'Python', 'MATLAB'],
      softwareTools: ['LabVIEW', 'Multisim', 'Siemens TIA Portal', 'MATLAB'],
      careerDomains: ['Automated Manufacturing', 'Semiconductor Fabrication', 'Energy Utilities', 'Biotech Cleanrooms'],
      careerPaths: [
        'Instrumentation Specialist',
        'Calibration Engineer',
        'Process Automation Engineer',
        'Electronic System Designer',
        'Control Systems Technician',
        'Field Service Engineer for Industrial Instruments'
      ],
      jobRoles: ['Instrumentation Specialist', 'Calibration Engineer', 'Electronic System Designer', 'Automation Technologist'],
      industries: ['Semiconductor Cleanrooms', 'Chemical Processing', 'Power Utilities', 'Automotive Testing'],
      higherStudyOptions: ['M.Tech in Instrumentation Technology', 'MS in Electrical & Measurement Systems'],
      governmentPublicSector: ['GATE IN for PSUs (IOCL, ONGC, NTPC, GAIL, BHEL)', 'ISRO Launch Vehicle Measurement Telemetry', 'BARC Instrumentation Cell'],
      industryApplications: ['Precision semiconductor cleanrooms, chemical reaction temperature control, and automotive sensor endurance testing.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Essential for precision manufacturing, semiconductor fabrication plants, and sensor-dense smart factories.',
      salaryRange: 'Entry: Stable; Experienced: High growth.',
      topRecruiters: ['Honeywell', 'Texas Instruments', 'BHEL', 'NTPC', 'Yokogawa', 'National Instruments'],
      recommendedProjects: ['Precision Multi-Channel Temperature and Pressure Data Logger with High-Resolution ADC'],
      recommendedCertifications: ['Certified Automation Professional (CAP)', 'LabVIEW Associate Developer (CLAD)'],
      recommendedLearningResources: ['Measurement Systems by Ernest Doebelin', 'Principles of Industrial Instrumentation by Patranabis'],
      relatedBranches: ['ECE', 'ICE', 'EEE'],
      mathRequirement: 'High',
      codingRequirement: 'Moderate',
      isPopular: false,
      isEmerging: false,
    ),

    // 15. Mechanical Engineering (ME)
    BranchModel(
      id: 'mech',
      name: 'Mechanical Engineering',
      shortName: 'ME',
      category: 'Mechanical',
      description: 'The foundation of physical engineering, dealing with the design, thermal analysis, manufacturing, and mechanics of machines, engines, and structures.',
      whatYouStudy: [
        'Engineering Thermodynamics, Heat Transfer & Refrigeration',
        'Fluid Mechanics & Computational Fluid Dynamics (CFD)',
        'Strength of Materials, Kinematics & Machine Design',
        'Computer-Aided 3D Design (CAD) & Finite Element Analysis (FEA)',
        'Manufacturing Processes, CNC Machining & 3D Printing'
      ],
      coreSubjects: [
        'Thermodynamics',
        'Fluid Mechanics',
        'Design of Machine Elements',
        'Manufacturing Technology',
        'Heat & Mass Transfer',
        'Kinematics & Dynamics of Machines'
      ],
      importantSkills: ['3D Parametric CAD (SolidWorks, CATIA)', 'Finite Element Analysis (ANSYS)', 'GD&T (Dimensioning and Tolerancing)', 'CNC Toolpath Generation', 'Thermal Fluid Simulation'],
      beginnerSkills: ['Engineering Graphics & Drafting', 'Mechanics of Solids', 'Basic Hand Tools & Lathe Machining', 'AutoCAD 2D Drafting'],
      intermediateSkills: ['3D Parametric Modeling in SolidWorks', 'Stress & Strain FEA Simulation in ANSYS', 'Thermodynamics Cycle Calculations', 'Kinematic Linkage Design'],
      advancedSkills: ['Non-Linear FEA & Crash Analysis', 'Computational Fluid Dynamics (CFD) in Fluent', 'Additive Manufacturing & Metal 3D Printing', 'Thermal Management for EV Batteries'],
      programmingLanguages: ['Python', 'MATLAB', 'C++'],
      softwareTools: ['SolidWorks', 'ANSYS Mechanical / Fluent', 'AutoCAD', 'CATIA', 'Mastercam'],
      careerDomains: ['Automotive Engineering', 'Aerospace & Defense', 'Energy & Power Plants', 'Robotics & Automation', 'Heavy Machinery'],
      careerPaths: [
        'Mechanical Design Engineer',
        'Thermal & CFD Simulation Analyst',
        'Manufacturing & Production Specialist',
        'Automotive Powertrain Engineer',
        'Quality Assurance Engineer',
        'Piping & Pressure Vessel Designer',
        'HVAC Building Services Engineer',
        'Robotics Mechanical Systems Engineer',
        'Supply Chain & Operations Manager'
      ],
      jobRoles: ['Mechanical Design Engineer', 'Thermal & CFD Analyst', 'Manufacturing Specialist', 'Automotive Powertrain Engineer', 'Quality Assurance Engineer'],
      industries: ['Automotive OEMs', 'Aerospace Contractors', 'Energy & Turbines', 'Heavy Equipment (Caterpillar, JCB)', 'Consumer Appliances'],
      higherStudyOptions: ['M.Tech in Machine Design / Thermal Engineering', 'MS in Mechanical / Automotive Engineering (Germany, USA)', 'MBA in Operations & Supply Chain'],
      governmentPublicSector: ['GATE ME for Maharatna PSUs (ONGC, IOCL, NTPC, BHEL, SAIL, GAIL)', 'Indian Engineering Services (IES/ESE)', 'ISRO & DRDO Scientist-SC', 'Indian Railways Mechanical Engineers'],
      industryApplications: ['Designing electric car engines, aircraft fuselages, rocket propulsion nozzles, gas turbines, and automated factory production lines.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Evergreen demand shifting toward electric vehicles, lightweight composite structures, and advanced additive manufacturing.',
      salaryRange: 'Entry: Stable; Experienced: High growth in automotive, aerospace, and energy sectors.',
      topRecruiters: ['Tata Motors', 'Mahindra & Mahindra', 'ISRO', 'Boeing', 'Airbus', 'L&T', 'Caterpillar'],
      recommendedProjects: [
        'Aerodynamic Drag Optimization of an Electric Vehicle Body using CFD',
        'Topology-Optimized Automotive Suspension Arm with FEA Stress Analysis',
        'Automated 3-Axis CNC Plotter Machine with Stepper Motors'
      ],
      recommendedCertifications: ['Certified SolidWorks Associate / Professional (CSWA/CSWP)', 'ANSYS FEA Professional Specialist'],
      recommendedLearningResources: ['Shigley\'s Mechanical Engineering Design', 'Fundamentals of Thermodynamics by Moran & Shapiro'],
      relatedBranches: ['Automobile', 'Aerospace', 'Mechatronics', 'Robotics'],
      mathRequirement: 'High',
      codingRequirement: 'Basic',
      isPopular: true,
      isEmerging: false,
    ),

    // 16. Mechatronics Engineering
    BranchModel(
      id: 'mechatronics',
      name: 'Mechatronics Engineering',
      shortName: 'Mechatronics',
      category: 'Mechanical',
      description: 'Synergistic fusion of mechanical engineering, electronic circuits, computer control, and software to design intelligent smart machines and automated systems.',
      whatYouStudy: [
        'Microcontrollers, Sensors & Actuators Interfacing',
        'Mechanical Linkages, Pneumatics & Hydraulics',
        'Digital Signal Conditioning & Closed-Loop Control',
        'Robotic Kinematics & Inverse Dynamics',
        'Industrial Automation & Embedded Firmware'
      ],
      coreSubjects: ['Sensors & Signal Processing', 'Fluid Power & Pneumatics', 'Microcontroller Programming', 'Robotics & Motion Control', 'Mechatronic System Modeling'],
      importantSkills: ['Electro-Mechanical Integration', 'Embedded C Control', 'Hydraulic/Pneumatic Circuit Design', 'MATLAB Motion Simulation'],
      beginnerSkills: ['Arduino / ESP32 Interfacing', 'Relay & Motor Driver Basics', 'C Programming', 'Basic Mechanism CAD'],
      intermediateSkills: ['Pneumatic Circuit Design (FluidSIM)', 'PID Motor Position & Velocity Control', 'Sensor Signal Conditioning', 'Robotic Kinematics Simulation'],
      advancedSkills: ['ROS (Robot Operating System) Control', 'Industrial SCADA / PLC Interfacing', 'Digital Twin Machine Simulation', 'Autonomous System Integration'],
      programmingLanguages: ['C', 'C++', 'Python', 'MATLAB'],
      softwareTools: ['SolidWorks', 'MATLAB/Simulink', 'FluidSIM', 'Arduino / STM32', 'ROS'],
      careerDomains: ['Robotics Manufacturing', 'Automated Warehouse Systems', 'Consumer Electronics', 'Medical Automation'],
      careerPaths: [
        'Mechatronics Engineer',
        'Automation Systems Specialist',
        'Robotics Hardware Developer',
        'Electro-Mechanical Designer',
        'Smart Device Prototype Engineer',
        'Industrial Assembly Line Integrator'
      ],
      jobRoles: ['Mechatronics Engineer', 'Automation Systems Specialist', 'Robotics Hardware Developer', 'Electro-Mechanical Designer'],
      industries: ['Factory Automation', 'Warehouse Logistics', 'Medical Robotics', 'Consumer Electronics'],
      higherStudyOptions: ['MS in Mechatronics & Robotics (Germany, USA)', 'M.Tech in Mechatronics'],
      governmentPublicSector: ['ISRO Robotics Divisions', 'DRDO R&DE Engineers', 'BHEL Automation Cell'],
      industryApplications: ['Automated warehouse distribution robots, robotic camera stabilizers, 3D printers, and bionic prosthetic arms.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Extremely high demand as every modern machine integrates microcontrollers, sensors, and software.',
      salaryRange: 'Entry: Competitive to High; Experienced: High growth across smart manufacturing.',
      topRecruiters: ['Siemens', 'Bosch', 'Festo', 'ABB', 'FANUC Robotics', 'Apple Hardware'],
      recommendedProjects: ['Self-Balancing Inverted Pendulum Robot with PID Control & Gyroscope'],
      recommendedCertifications: ['Festo Certified Industrial Mechatronics Specialist'],
      recommendedLearningResources: ['Mechatronics by W. Bolton', 'Introduction to Mechatronics and Measurement Systems by Alciatore'],
      relatedBranches: ['Robotics & Automation', 'Mechanical', 'ECE', 'EEE'],
      mathRequirement: 'High',
      codingRequirement: 'High',
      isPopular: false,
      isEmerging: true,
    ),

    // 17. Robotics & Automation Engineering
    BranchModel(
      id: 'robotics',
      name: 'Robotics & Automation Engineering',
      shortName: 'Robotics',
      category: 'Mechanical',
      description: 'Dedicated to the design, construction, artificial intelligence, computer vision, and autonomous operation of robots and robotic manipulators.',
      whatYouStudy: [
        'Robot Kinematics, Dynamics & Trajectory Planning',
        'Robot Operating System (ROS / ROS 2)',
        'Computer Vision & LiDAR SLAM Navigation',
        'Autonomous Pathfinding Algorithms (A*, RRT)',
        'Actuator Controls, Servomotors & Grippers'
      ],
      coreSubjects: ['Robotics Kinematics & Dynamics', 'Robot Operating System (ROS)', 'Computer Vision for Autonomous Machines', 'Industrial Robotic Arms & Manipulators', 'Autonomous Mobile Robots (AMR)'],
      importantSkills: ['ROS / ROS 2 in C++ & Python', 'SLAM & Sensor Fusion', 'Computer Vision with OpenCV', 'Inverse Kinematics', 'Actuator Driver Circuits'],
      beginnerSkills: ['Python & C++ Basics', 'Linear Algebra for Transformations', 'Basic Servo & Stepper Motor Control', 'Gazebo Simulator Basics'],
      intermediateSkills: ['ROS 2 Node Communication & Topics', 'OpenCV Color & Edge Detection', 'Forward & Inverse Kinematics (DH Parameters)', 'PID Motor Tuning'],
      advancedSkills: ['LiDAR SLAM (Cartographer, Nav2)', 'Deep Learning Object Detection on Jetson', 'Multi-DOF Motion Planning (MoveIt)', 'Human-Robot Collaboration Safety'],
      programmingLanguages: ['C++', 'Python', 'C', 'MATLAB'],
      softwareTools: ['ROS 2', 'Gazebo Simulator', 'OpenCV', 'SolidWorks', 'MoveIt', 'PyTorch'],
      careerDomains: ['Industrial Robotic Arms', 'Warehouse Mobile Bots', 'Surgical Robotics', 'Defense Unmanned Vehicles'],
      careerPaths: [
        'Robotics Software Engineer',
        'Robotics Perception Engineer',
        'Motion Planning Engineer',
        'Automation Commissioning Lead',
        'Autonomous Systems Developer',
        'Robotics Research Scientist',
        'Cobot Safety Specialist'
      ],
      jobRoles: ['Robotics Software Engineer', 'Robotics Perception Engineer', 'Motion Planning Engineer', 'Automation Commissioning Lead', 'Autonomous Systems Developer'],
      industries: ['Automotive Welding Factories', 'E-Commerce Logistics (Amazon)', 'Defense & Space Robotics', 'Precision Surgery Devices'],
      higherStudyOptions: ['MS in Robotics (Carnegie Mellon, ETH Zurich, Stanford)', 'M.Tech in Robotics & Autonomous Systems', 'PhD in Bipedal Locomotion'],
      governmentPublicSector: ['DRDO CAIR (Centre for AI & Robotics)', 'ISRO Space Robotics (Gaganyaan / Chandrayaan Rover teams)', 'BARC Division of Remote Handling & Robotics'],
      industryApplications: ['Automated car assembly welding arms, warehouse logistics bots, robotic surgical operations, and space planetary rovers.'],
      difficultyLevel: 'Advanced',
      futureScope: 'Exponential growth driven by warehouse logistics automation, defense robotics, and companion humanoid development.',
      salaryRange: 'Entry: High; Experienced: Exceptional compensation for specialized robotics software developers.',
      topRecruiters: ['Boston Dynamics', 'Tesla (Optimus)', 'ABB Robotics', 'KUKA', 'FANUC', 'Amazon Robotics'],
      recommendedProjects: [
        'Autonomous Warehouse Mobile Robot with LiDAR SLAM Navigation in ROS 2 Gazebo',
        '6-DOF Robotic Arm with Computer Vision Object Pick-and-Place',
        'Quadruped Walking Robot Simulation with Inverse Kinematics'
      ],
      recommendedCertifications: ['ROS 2 Developer Certificate', 'NVIDIA Isaac Robotics Certification'],
      recommendedLearningResources: ['Introduction to Robotics by John J. Craig', 'Probabilistic Robotics by Thrun & Fox'],
      relatedBranches: ['Mechatronics', 'AI/ML', 'Mechanical', 'ECE'],
      mathRequirement: 'Very High',
      codingRequirement: 'Intensive',
      isPopular: true,
      isEmerging: true,
    ),

    // 18. Automobile Engineering
    BranchModel(
      id: 'automobile',
      name: 'Automobile Engineering',
      shortName: 'Automobile',
      category: 'Mechanical',
      description: 'Deals with the design, manufacturing, dynamics, powertrain engineering, crash safety, and connected electronics of modern automobiles and electric vehicles.',
      whatYouStudy: [
        'Vehicle Dynamics, Suspension, Steering & Braking',
        'Electric Vehicle Powertrains, Motors & Battery Packs',
        'Internal Combustion Engines & Emission Regulations',
        'Automotive Aerodynamics & Wind Tunnel Testing',
        'Crash Safety, Airbags & Autonomous Driving ADAS'
      ],
      coreSubjects: ['Automotive Chassis & Transmission', 'Vehicle Dynamics', 'Electric & Hybrid Vehicles', 'Automotive Electrical Systems', 'Automotive Safety Standards'],
      importantSkills: ['Vehicle Dynamics Simulation', 'CAN Bus Network Analysis', 'Automotive CAD Styling', 'Crashworthiness FEA', 'Battery Thermal Management'],
      beginnerSkills: ['Internal Combustion Engine Fundamentals', 'Chassis & Suspension Layouts', 'AutoCAD Drafting', 'Basic Vehicle Inspection'],
      intermediateSkills: ['Vehicle Dynamics Simulation (Adams Car)', 'Electric Vehicle Powertrain Sizing', 'CAN Bus Protocol Debugging', 'Braking Distance & Weight Transfer Calculations'],
      advancedSkills: ['Crashworthiness Non-Linear FEA (LS-DYNA)', 'Autonomous Driving ADAS Sensor Integration', 'EV Battery Pack Thermal Simulation', 'Active Suspension Electronic Tuning'],
      programmingLanguages: ['C', 'Embedded C', 'Python', 'MATLAB'],
      softwareTools: ['Adams Car', 'MATLAB/Simulink', 'SolidWorks', 'ANSYS LS-DYNA', 'CANoe'],
      careerDomains: ['Electric Vehicle OEMs', 'Autonomous Vehicle Tech', 'Automotive Tier-1 Suppliers', 'Motorsports Engineering'],
      careerPaths: [
        'Vehicle Dynamics Engineer',
        'Automotive Powertrain Developer',
        'Chassis Design Engineer',
        'Crash Safety Analyst',
        'EV Battery Systems Engineer',
        'NVH (Noise, Vibration, Harshness) Specialist',
        'Automotive Testing & Homologation Engineer'
      ],
      jobRoles: ['Vehicle Dynamics Engineer', 'Automotive Powertrain Developer', 'Chassis Design Engineer', 'Crash Safety Analyst', 'EV Battery Specialist'],
      industries: ['Automobile Manufacturers (OEMs)', 'Motorsports & Racing', 'Electric Mobility Startups', 'Automotive Component Suppliers (Bosch, Valeo)'],
      higherStudyOptions: ['MS in Automotive Engineering (Germany, UK)', 'M.Tech in EV Technology'],
      governmentPublicSector: ['ARAI (Automotive Research Association of India)', 'State Road Transport Corporations (KSRTC, MSRTC)', 'Indian Army Corps of EME'],
      industryApplications: ['Electric passenger cars, autonomous commercial trucks, Formula 1 racing racecars, and automotive safety crash ratings.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Revolutionary transformation toward electric powertrains, battery cell chemistry, and AI self-driving platforms.',
      salaryRange: 'Entry: Competitive; Experienced: High value in EV startups and luxury automakers.',
      topRecruiters: ['Tesla', 'Tata Motors', 'Mercedes-Benz R&D', 'Mahindra', 'Hyundai', 'Bosch Automotive'],
      recommendedProjects: ['Electric Go-Kart Powertrain Design with Custom Battery Pack and Regenerative Braking'],
      recommendedCertifications: ['Automotive Functional Safety (ISO 26262)', 'EV Powertrain Certification'],
      recommendedLearningResources: ['Race Car Vehicle Dynamics by Milliken', 'Automotive Engineering by David Crolla'],
      relatedBranches: ['Mechanical', 'EEE', 'Mechatronics'],
      mathRequirement: 'High',
      codingRequirement: 'Moderate',
      isPopular: false,
      isEmerging: false,
    ),

    // 19. Aerospace Engineering
    BranchModel(
      id: 'aerospace',
      name: 'Aerospace Engineering',
      shortName: 'Aerospace',
      category: 'Mechanical',
      description: 'Focuses on the science, design, propulsion, structural integrity, and orbital mechanics of flight vehicles operating within and beyond Earth\'s atmosphere.',
      whatYouStudy: [
        'Aerodynamics, Supersonic & Hypersonic Flow',
        'Rocket & Jet Propulsion Engines',
        'Orbital Mechanics, Astrodynamics & Space Missions',
        'Aerospace Lightweight Alloys & Carbon Composites',
        'Avionics, Flight Control & Autonomous Navigation'
      ],
      coreSubjects: ['Aerodynamics', 'Aircraft & Rocket Propulsion', 'Flight Mechanics', 'Aerospace Structures', 'Orbital Mechanics', 'Avionics Systems'],
      importantSkills: ['CFD Simulation (ANSYS Fluent)', 'Orbital Trajectory Simulation (STK)', 'Structural FEA (NASTRAN)', 'Flight Dynamics Modeling in MATLAB', 'Composite Material Analysis'],
      beginnerSkills: ['Fluid Mechanics Basics', 'Newtonian Mechanics for Orbits', 'MATLAB Basics', 'Basic Airfoil Geometry'],
      intermediateSkills: ['Supersonic Shockwave Aerodynamics', 'Rocket Propulsion Thrust Sizing', 'Orbital Transfers (Hohmann Transfers)', 'Finite Element Stress Modeling'],
      advancedSkills: ['Hypersonic Re-Entry Aerothermal CFD', 'Autonomous Spacecraft Attitude Determination & Control (ADCS)', 'Rocket Combustion Chamber Cooling Design', 'Aeroelastic Flutter Prevention'],
      programmingLanguages: ['Python', 'MATLAB', 'C++', 'Fortran'],
      softwareTools: ['ANSYS Fluent', 'CATIA', 'Systems Tool Kit (STK)', 'NASA CEA', 'MATLAB'],
      careerDomains: ['Space Exploration Agencies', 'Commercial Aviation', 'Defense Missiles & Drones', 'Satellite Manufacturing'],
      careerPaths: [
        'Aerospace Aerodynamicist',
        'Propulsion Systems Engineer',
        'Orbital Trajectory Analyst',
        'Flight Controls Specialist',
        'Avionics Integration Engineer',
        'Satellite Mission Operations Engineer',
        'Spacecraft Structural Analyst'
      ],
      jobRoles: ['Aerospace Aerodynamicist', 'Propulsion Systems Engineer', 'Orbital Trajectory Analyst', 'Flight Controls Specialist', 'Avionics Engineer'],
      industries: ['National Space Agencies', 'Commercial Space (NewSpace)', 'Defense Aerospace Contractors', 'Commercial Airplane Manufacturers'],
      higherStudyOptions: ['MS in Aerospace / Astronautical Engineering (USA, France)', 'M.Tech in Aerospace Engineering', 'PhD in Hypersonic Flow / Space Propulsion'],
      governmentPublicSector: ['ISRO (Indian Space Research Organisation)', 'DRDO (Defence Research and Development Organisation)', 'HAL (Hindustan Aeronautics Limited)', 'National Aerospace Laboratories (NAL)'],
      industryApplications: ['Space launch vehicles (ISRO PSLV/LVM3, SpaceX Falcon 9), commercial jetliners (Boeing 787), interplanetary orbiters, and defense hypersonic missiles.'],
      difficultyLevel: 'Advanced',
      futureScope: 'Massive private space industry boom (NewSpace), satellite internet megaconstellations, drone logistics, and interplanetary exploration.',
      salaryRange: 'Entry: High; Experienced: Exceptional compensation and prestige in global aerospace and defense contractors.',
      topRecruiters: ['ISRO', 'DRDO', 'SpaceX', 'Boeing', 'Airbus', 'Lockheed Martin', 'HAL'],
      recommendedProjects: [
        'Supersonic Converging-Diverging Rocket Nozzle CFD Flow Simulation',
        'Low-Earth Orbit Satellite Constellation Coverage Simulator in Python',
        'Autonomous Quadcopter Flight Controller with PID and Gyroscope'
      ],
      recommendedCertifications: ['ANSYS CFD Specialist', 'AIAA Aerospace Professional Course'],
      recommendedLearningResources: ['Fundamentals of Aerodynamics by John D. Anderson', 'Rocket Propulsion Elements by Sutton'],
      relatedBranches: ['Aeronautical', 'Mechanical', 'Robotics'],
      mathRequirement: 'Very High',
      codingRequirement: 'Moderate',
      isPopular: true,
      isEmerging: true,
    ),

    // 20. Aeronautical Engineering
    BranchModel(
      id: 'aeronautical',
      name: 'Aeronautical Engineering',
      shortName: 'Aeronautical',
      category: 'Mechanical',
      description: 'Specializes specifically in atmospheric flight vehicles including commercial airliners, military fighter jets, helicopters, and unmanned aerial drones.',
      whatYouStudy: [
        'Subsonic & Supersonic Aerodynamics',
        'Aircraft Jet Propulsion (Turbofans, Turbojets)',
        'Aircraft Structural Stability & Fatigue',
        'Flight Instruments, Navigation & Autopilot Systems'
      ],
      coreSubjects: ['Aircraft Design', 'Gas Turbine Propulsion', 'Aircraft Stability & Control', 'Aviation Safety & Maintenance'],
      importantSkills: ['Wind Tunnel Testing', 'Airfoil CAD Generation', 'Aircraft Weight & Balance Estimation', 'Avionics Interfacing'],
      beginnerSkills: ['Bernoulli\'s Principle & Lift/Drag', 'Airfoil Geometry & Terminology', 'Engineering Drawing', 'Basic Propulsion Cycles'],
      intermediateSkills: ['Wing Lift Distribution Calculations', 'Gas Turbine Cycle Analysis', 'Aircraft Static Stability Modeling', 'XFLR5 Airfoil Analysis'],
      advancedSkills: ['Transonic Flutter Simulation', 'Avionics Bus Communication (ARINC 429)', 'Composite Fuselage Stress Analysis', 'Flight Test Data Reduction'],
      programmingLanguages: ['MATLAB', 'Python', 'C++'],
      softwareTools: ['XFLR5', 'SolidWorks', 'ANSYS Fluent', 'AutoCAD'],
      careerDomains: ['Commercial Airlines Maintenance (MRO)', 'Military Aircraft Design', 'Drone Manufacturing'],
      careerPaths: [
        'Aeronautical Structural Engineer',
        'Flight Test Engineer',
        'Aircraft Maintenance Engineer (AME)',
        'Drone Design Specialist',
        'Gas Turbine Specialist',
        'Aviation Safety Inspector'
      ],
      jobRoles: ['Aeronautical Structural Engineer', 'Flight Test Engineer', 'Aircraft Maintenance Engineer (AME)', 'Drone Design Specialist'],
      industries: ['Civil Aviation Airlines', 'Military Aircraft Manufacturing', 'Commercial Drone Companies', 'Aircraft Maintenance (MRO)'],
      higherStudyOptions: ['M.Tech in Aeronautical Engineering', 'MS in Aviation Technology'],
      governmentPublicSector: ['Hindustan Aeronautics Limited (HAL)', 'Indian Air Force (Technical Branch)', 'Directorate General of Civil Aviation (DGCA)'],
      industryApplications: ['Commercial passenger jets, fighter jet wings, cargo transport aircraft, and delivery drones.'],
      difficultyLevel: 'Advanced',
      futureScope: 'Strong demand driven by booming civil aviation and electric vertical takeoff (eVTOL) air taxis.',
      salaryRange: 'Entry: Stable to High; Experienced: Substantial in airline and defense sectors.',
      topRecruiters: ['HAL', 'Airbus', 'Boeing', 'Indian Air Force', 'IndiGo Airlines'],
      recommendedProjects: ['Design, Fabrication and Flight Testing of an RC Fixed-Wing Surveillance UAV'],
      recommendedCertifications: ['DGCA Aircraft Maintenance License', 'Certified Flight Test Analyst'],
      recommendedLearningResources: ['Aircraft Design: A Conceptual Approach by Daniel Raymer', 'Flight Stability and Automatic Control by Nelson'],
      relatedBranches: ['Aerospace', 'Mechanical'],
      mathRequirement: 'High',
      codingRequirement: 'Moderate',
      isPopular: false,
      isEmerging: false,
    ),

    // 21. Civil Engineering (CE)
    BranchModel(
      id: 'civil',
      name: 'Civil Engineering',
      shortName: 'Civil',
      category: 'Civil',
      description: 'Designs, constructs, and maintains foundational public and private infrastructure including skyscrapers, bridges, highways, dams, airports, and water networks.',
      whatYouStudy: [
        'Structural Analysis, Reinforced Concrete & Steel Structures',
        'Geotechnical Engineering, Soil Mechanics & Deep Foundations',
        'Surveying, Total Station & Geographic Information Systems (GIS)',
        'Transportation Engineering, Highway Layout & Traffic Flow',
        'Hydrology, Water Resources Engineering & Wastewater Treatment',
        'Building Information Modeling (BIM) & Construction Management'
      ],
      coreSubjects: [
        'Structural Analysis',
        'Design of Concrete Structures',
        'Geotechnical Engineering',
        'Fluid Mechanics & Hydraulics',
        'Transportation Engineering',
        'Construction Planning & Management'
      ],
      importantSkills: ['BIM Modeling (Revit)', 'Structural Stress Analysis with ETABS / STAAD Pro', 'AutoCAD Civil 3D Blueprint Drafting', 'Project Scheduling with Primavera / MS Project', 'Site Concrete Quality Audits'],
      beginnerSkills: ['Engineering Mechanics', 'Surveying & Levelling', 'Concrete Technology & Mix Design', 'AutoCAD 2D Drafting'],
      intermediateSkills: ['Structural Frame Analysis (Shear & Moment Diagrams)', 'Soil Bearing Capacity Testing', 'Reinforced Concrete (RCC) Column/Beam Sizing', 'STAAD.Pro Modeling'],
      advancedSkills: ['Seismic Earthquake Analysis in ETABS', 'Building Information Modeling (Revit BIM 4D/5D)', 'Pre-Stressed Concrete Bridge Engineering', 'Geotechnical Deep Piling Analysis'],
      programmingLanguages: ['Python', 'MATLAB', 'AutoLISP'],
      softwareTools: ['AutoCAD Civil 3D', 'Revit BIM', 'STAAD.Pro', 'ETABS', 'Primavera P6', 'ArcGIS'],
      careerDomains: ['Mega Infrastructure Contractors', 'Structural Engineering Consultancies', 'Real Estate & Urban Planning', 'Government Public Works', 'Highway Authorities'],
      careerPaths: [
        'Structural Design Engineer',
        'Civil Site Execution Manager',
        'BIM Coordinator',
        'Geotechnical Consultant',
        'Urban Infrastructure Planner',
        'Project Estimation & Quantity Surveyor',
        'Highway & Transportation Engineer',
        'Water Resources Engineer',
        'Construction Project Manager'
      ],
      jobRoles: ['Structural Design Engineer', 'Civil Site Execution Manager', 'BIM Coordinator', 'Geotechnical Consultant', 'Urban Infrastructure Planner'],
      industries: ['Mega Infrastructure Projects (Highways, Metros, Dams)', 'Real Estate High-Rise Buildings', 'EPC Construction Giants', 'Municipal Smart Cities'],
      higherStudyOptions: ['M.Tech in Structural Engineering', 'M.Tech in Construction Management', 'MS in Civil Infrastructure (USA, Germany)', 'MBA in Real Estate & Urban Infrastructure'],
      governmentPublicSector: ['GATE CE for Maharatna PSUs (NTPC, NHPC, IOCL, ONGC, NBCC, RITES)', 'Central Public Works Department (CPWD via IES/ESE)', 'National Highways Authority of India (NHAI)', 'State Public Works Departments (PWD/Irrigation)'],
      industryApplications: ['Building high-speed rail corridors, metro railway viaducts, suspension bridges, modern airports, and earthquake-resistant towers.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Immense multitrillion-dollar global investments in smart city infrastructure, clean water grids, and climate-resilient construction.',
      salaryRange: 'Entry: Stable; Experienced: High value for certified structural consultants and mega project directors.',
      topRecruiters: ['Larsen & Toubro (L&T)', 'Tata Projects', 'Afcons Infrastructure', 'Shapoorji Pallonji', 'AECOM', 'NHAI'],
      recommendedProjects: [
        '3D Earthquake Response Analysis of a 20-Story Building using ETABS',
        'Complete BIM Model and Clash Detection of an Airport Terminal in Revit',
        'GIS-Based Urban Stormwater Drainage Route Optimization'
      ],
      recommendedCertifications: ['Autodesk Certified Professional: Revit / AutoCAD', 'Project Management Professional (PMP)', 'STAAD.Pro Certified Structural Designer'],
      recommendedLearningResources: ['Design of Reinforced Concrete Structures by N. Krishna Raju', 'Soil Mechanics & Foundations by B.C. Punmia'],
      relatedBranches: ['Environmental', 'Architectural', 'Mechanical'],
      mathRequirement: 'High',
      codingRequirement: 'Basic',
      isPopular: true,
      isEmerging: false,
    ),

    // 22. Chemical Engineering
    BranchModel(
      id: 'chemical',
      name: 'Chemical Engineering',
      shortName: 'Chemical',
      category: 'Chemical/Biotech',
      description: 'Transforms raw chemicals, petroleum, biochemicals, and energy into valuable commercial products through chemical reactions and unit operations.',
      whatYouStudy: [
        'Chemical Reaction Kinetics & Reactor Design',
        'Thermodynamics, Phase Equilibria & Molecular Physics',
        'Mass Transfer (Distillation, Absorption, Extraction)',
        'Heat Transfer, Fluid Dynamics & Heat Exchanger Design',
        'Process Modeling, Simulation & Plant Safety (HAZOP)'
      ],
      coreSubjects: ['Chemical Reaction Engineering', 'Mass Transfer Operations', 'Process Dynamics & Control', 'Transport Phenomena', 'Plant Design & Economics'],
      importantSkills: ['Process Simulation with Aspen Plus / HYSYS', 'P&ID and Mass Balance Calculation', 'Reactor Sizing & Catalyst Selection', 'HAZOP Safety Studies', 'Scale-Up of Lab Reactions'],
      beginnerSkills: ['Stoichiometry & Material Balance', 'Fluid Flow in Pipes', 'Thermodynamics Laws', 'Chemical Laboratory Safety'],
      intermediateSkills: ['Distillation Column Design & Number of Stages', 'Heat Exchanger Rating (Shell & Tube)', 'Reaction Rate Law Derivations', 'Aspen Plus Steady-State Modeling'],
      advancedSkills: ['Dynamic Plant Process Control Tuning', 'HAZOP Risk Hazard Assessment', 'Catalytic Fixed/Fluidized Bed Reactor Design', 'Carbon Capture & Green Hydrogen Electrolysis Simulation'],
      programmingLanguages: ['MATLAB', 'Python'],
      softwareTools: ['Aspen Plus', 'Aspen HYSYS', 'MATLAB', 'COMSOL Multiphysics', 'AutoCAD P&ID'],
      careerDomains: ['Petrochemical Refineries', 'Pharmaceutical API Synthesis', 'Polymer & Plastics Manufacturing', 'Hydrogen Energy & Carbon Capture', 'FMCG Specialty Chemicals'],
      careerPaths: [
        'Chemical Process Engineer',
        'Refinery Operations Specialist',
        'Process Simulation Modeler',
        'Safety & Loss Prevention Lead',
        'R&D Chemical Scientist',
        'Petrochemical Plant Manager',
        'Battery Electrolyte Process Engineer',
        'Catalyst Synthesis Specialist'
      ],
      jobRoles: ['Chemical Process Engineer', 'Refinery Operations Specialist', 'Process Simulation Modeler', 'Safety & Loss Prevention Lead', 'R&D Chemical Scientist'],
      industries: ['Petroleum Refineries', 'Pharmaceutical Manufacturing', 'Fertilizers & Agro-Chemicals', 'Clean Energy (Hydrogen/Biofuels)'],
      higherStudyOptions: ['M.Tech in Chemical Engineering', 'MS in Chemical & Biomolecular Engineering (USA, Germany)', 'PhD in Catalyst Design / Green Energy'],
      governmentPublicSector: ['GATE CH for Maharatna PSUs (IOCL, BPCL, HPCL, ONGC, GAIL)', 'BARC Nuclear Fuel Chemical Reprocessing', 'DRDO High Energy Materials Research Laboratory (HEMRL)'],
      industryApplications: ['Crude oil refining, synthesizing pharmaceutical life-saving drugs, manufacturing polymers, and green hydrogen electrolysis.'],
      difficultyLevel: 'Advanced',
      futureScope: 'Critical for green hydrogen energy, battery chemistry for electric cars, carbon capture, and sustainable bioplastics.',
      salaryRange: 'Entry: Stable to High; Experienced: Substantial compensation in energy and specialty chemical firms.',
      topRecruiters: ['Reliance Industries', 'Shell', 'ExxonMobil', 'BASF', 'Dow Chemical', 'Dr. Reddy’s Laboratories'],
      recommendedProjects: [
        'Aspen HYSYS Simulation of a Bioethanol Distillation Column with Heat Integration',
        'Computational Modeling of a Catalytic Packed Bed Reactor in COMSOL',
        'HAZOP Safety Audit for an Ammonia Synthesis Plant'
      ],
      recommendedCertifications: ['Aspen Plus Certified User', 'Process Safety Management (CCPS)'],
      recommendedLearningResources: ['Unit Operations of Chemical Engineering by McCabe & Smith', 'Elements of Chemical Reaction Engineering by Fogler'],
      relatedBranches: ['Biotechnology', 'Petroleum', 'Environmental'],
      mathRequirement: 'Very High',
      codingRequirement: 'Moderate',
      isPopular: false,
      isEmerging: false,
    ),

    // 23. Biotechnology Engineering
    BranchModel(
      id: 'biotech',
      name: 'Biotechnology Engineering',
      shortName: 'Biotech',
      category: 'Chemical/Biotech',
      description: 'Harnesses cellular, molecular, and genetic mechanisms of living organisms to engineer life-saving pharmaceuticals, vaccines, and sustainable biofuels.',
      whatYouStudy: [
        'Genetic Engineering, Recombinant DNA & CRISPR Gene Editing',
        'Bioprocess Engineering & Industrial Bioreactor Fermentation',
        'Immunology, Monoclonal Antibodies & Vaccine Technology',
        'Bioinformatics, Genomic Sequencing & Computational Biology',
        'Downstream Processing & Protein Purification'
      ],
      coreSubjects: ['Molecular Biology & Genetic Engineering', 'Bioprocess Principles', 'Bioinformatics & Computational Genomics', 'Immunology & Medical Biotechnology', 'Enzyme Engineering'],
      importantSkills: ['Aseptic Cell Culture', 'Bioreactor Operation & Scale-Up', 'Genomic Analysis with Python (Biopython)', 'Protein Chromatography Purification', 'PCR & Electrophoresis'],
      beginnerSkills: ['Cell Biology & Biochemistry', 'Microbiology Lab Techniques', 'Pipetting & Aseptic Transfer', 'Python Basics'],
      intermediateSkills: ['PCR Amplification & Gel Electrophoresis', 'Bacterial Recombinant DNA Cloning', 'Bioreactor Kinetic Modeling', 'Bioinformatics Alignment (BLAST)'],
      advancedSkills: ['CRISPR-Cas9 Gene Editing Protocols', 'Mammalian Cell Culture for Monoclonal Antibodies', 'Protein Crystallography & Molecular Docking', 'Industrial Bioprocess Scale-Up (10,000L)'],
      programmingLanguages: ['Python (Biopython)', 'R', 'Bash'],
      softwareTools: ['BLAST', 'PyMOL', 'BioEdit', 'RStudio', 'SnapGene', 'MATLAB'],
      careerDomains: ['Biopharmaceutical Drugs', 'Vaccine Manufacturing', 'Agricultural Biotechnology', 'Genomics & Bioinformatics Research', 'Food & Enzyme Processing'],
      careerPaths: [
        'Bioprocess Engineer',
        'Bioinformatics Analyst',
        'Biotech Research Scientist',
        'Quality Control Microbiologist',
        'Clinical Genomics Specialist',
        'Fermentation Technologist',
        'Cell Line Development Specialist',
        'Regulatory Affairs Officer'
      ],
      jobRoles: ['Bioprocess Engineer', 'Bioinformatics Analyst', 'Biotech Research Scientist', 'Quality Control Microbiologist', 'Clinical Genomics Specialist'],
      industries: ['Biopharma & Vaccines', 'Genomics Clinics', 'Agricultural Crop Sciences', 'Industrial Enzyme Processing'],
      higherStudyOptions: ['MS in Biotechnology / Computational Biology (USA, Switzerland, Germany)', 'M.Tech in Biotechnology', 'PhD in Genetic Engineering / Synthetic Biology'],
      governmentPublicSector: ['Department of Biotechnology (DBT)', 'Indian Council of Medical Research (ICMR)', 'CSIR Institute of Genomics & Integrative Biology (IGIB)'],
      industryApplications: ['Developing mRNA vaccines (COVID-19), recombinant human insulin, genetically engineered drought-resistant crops, and industrial enzyme detergents.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'High ongoing growth in personalized genetic medicine, synthetic biology, and cell-based clean agriculture.',
      salaryRange: 'Entry: Stable; Experienced: High rewards in clinical trials and biopharma innovation.',
      topRecruiters: ['Biocon', 'Serum Institute of India', 'Novartis', 'Pfizer', 'Thermo Fisher Scientific', 'Syngene'],
      recommendedProjects: [
        'Bioinformatics Analysis of Cancer Gene Mutations using Python & Biopython',
        'Bioreactor Fermentation Kinetic Optimization for Microbial Enzymes',
        'Molecular Docking Study of Potential Antiviral Drug Inhibitors in PyMOL'
      ],
      recommendedCertifications: ['Certified Bioinformatician', 'Good Manufacturing Practices (cGMP) in Pharma'],
      recommendedLearningResources: ['Molecular Biology of the Cell by Alberts', 'Bioprocess Engineering Principles by Doran'],
      relatedBranches: ['Biomedical', 'Chemical', 'Food Technology'],
      mathRequirement: 'Moderate',
      codingRequirement: 'Moderate',
      isPopular: false,
      isEmerging: true,
    ),

    // 24. Biomedical Engineering
    BranchModel(
      id: 'biomedical',
      name: 'Biomedical Engineering',
      shortName: 'Biomedical',
      category: 'Electronics',
      description: 'Blends engineering electronics, robotics, and computational systems with human biology and medicine to create lifesaving healthcare devices.',
      whatYouStudy: [
        'Bio-instrumentation & Physiological Signal Processing (ECG, EEG, EMG)',
        'Medical Imaging Systems (MRI, CT Scan, Ultrasound, X-Ray)',
        'Biomaterials & Artificial Implants',
        'Rehabilitation Robotics & Bionic Prosthetics',
        'Hospital Clinical Equipment Management & Regulatory Compliance'
      ],
      coreSubjects: ['Biomedical Instrumentation', 'Medical Imaging Modalities', 'Biomaterials & Tissue Engineering', 'Physiological Signal Analysis', 'Biomedical Sensors'],
      importantSkills: ['Biosignal Processing with MATLAB', 'Embedded Medical Sensor Interfacing', 'Regulatory Compliance (FDA / CE Medical Devices)', '3D CAD for Medical Prosthetics', 'Medical Image Segmentation with Python'],
      beginnerSkills: ['Human Anatomy & Physiology', 'Basic Electronics & Transducers', 'Operational Amplifiers for Biosignals', 'MATLAB Basics'],
      intermediateSkills: ['ECG & EEG Instrumentation Amplifier Design', 'Medical Image Processing (DICOM, CT/MRI)', 'Biomaterial Biocompatibility Testing', 'Embedded Arduino Health Monitors'],
      advancedSkills: ['AI-Assisted Diagnostic Radiomics', 'Robotic Surgical Arm Kinematics', 'Implantable Pacemaker Circuit Design', 'FDA 510(k) Medical Device Regulatory Clearance'],
      programmingLanguages: ['Python', 'MATLAB', 'C', 'C++'],
      softwareTools: ['MATLAB', 'LabVIEW', 'SolidWorks Medical', '3D Slicer', 'Arduino'],
      careerDomains: ['Medical Device Manufacturing', 'Hospital Clinical Engineering', 'Healthcare Software', 'Bionics & Prosthetics Research'],
      careerPaths: [
        'Biomedical Equipment Engineer',
        'Clinical Imaging Specialist',
        'Medical Device R&D Engineer',
        'Healthcare Regulatory Consultant',
        'Prosthetics Design Engineer',
        'Hospital Biomedical Services Manager',
        'Surgical Robotics Systems Specialist'
      ],
      jobRoles: ['Biomedical Equipment Engineer', 'Clinical Imaging Specialist', 'Medical Device R&D Engineer', 'Healthcare Regulatory Consultant', 'Prosthetics Design Engineer'],
      industries: ['Medical Device Giants', 'Hospital Chains (Apollo, Fortis)', 'Bionics & Prosthetics', 'Healthcare AI Startups'],
      higherStudyOptions: ['MS in Biomedical Engineering (USA, Germany)', 'M.Tech in Biomedical Instrumentation', 'PhD in Neural Engineering / Regenerative Medicine'],
      governmentPublicSector: ['All India Institute of Medical Sciences (AIIMS) Biomedical Engineer', 'Sree Chitra Tirunal Institute for Medical Sciences & Technology', 'ICMR Research Facilities'],
      industryApplications: ['Developing robotic surgical arms (Da Vinci), cardiac pacemakers, advanced MRI scanners, automated insulin pumps, and bionic prosthetic limbs.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Rapidly growing with aging global demographics, demand for non-invasive medical diagnostics, and AI-assisted medicine.',
      salaryRange: 'Entry: Stable to High; Experienced: High value in specialized healthcare tech.',
      topRecruiters: ['GE Healthcare', 'Siemens Healthineers', 'Philips Healthcare', 'Medtronic', 'Johnson & Johnson'],
      recommendedProjects: [
        'Wearable Multi-Lead Wireless ECG Monitor with Arrhythmia Detection',
        'Prosthetic Hand Actuated by Surface EMG Biosignals',
        'Automated Brain Tumor Segmentation from MRI Scans using Deep Learning'
      ],
      recommendedCertifications: ['Certified Biomedical Equipment Technician (CBET)', 'Regulatory Affairs Certified (RAC)'],
      recommendedLearningResources: ['Medical Instrumentation: Application and Design by John G. Webster', 'Introduction to Biomedical Engineering by Enderle'],
      relatedBranches: ['Biotechnology', 'ECE', 'Robotics'],
      mathRequirement: 'High',
      codingRequirement: 'Moderate',
      isPopular: false,
      isEmerging: true,
    ),

    // 25. Environmental Engineering
    BranchModel(
      id: 'environmental',
      name: 'Environmental Engineering',
      shortName: 'Environmental',
      category: 'Civil',
      description: 'Applies engineering and biological principles to eliminate pollution, purify drinking water, remediate contaminated land, and design circular waste ecosystems.',
      whatYouStudy: [
        'Water & Wastewater Treatment Plant Engineering',
        'Air Pollution Control & Emission Monitoring',
        'Solid & Hazardous Waste Management',
        'Environmental Impact Assessment (EIA) & Carbon Accounting',
        'Remediation of Contaminated Soil & Groundwater'
      ],
      coreSubjects: ['Water Supply & Sewage Engineering', 'Air Pollution Engineering', 'Solid Waste Management', 'Environmental Chemistry & Microbiology', 'Environmental Impact Assessment'],
      importantSkills: ['Wastewater Plant Process Design', 'Air Dispersion Modeling (AERMOD)', 'EIA Reporting', 'Carbon Footprint Calculation', 'Water Network Modeling (EPANET)'],
      beginnerSkills: ['Environmental Chemistry & pH/BOD/COD Tests', 'Water Quality Sampling', 'Microbiology Basics', 'Excel Environmental Calculations'],
      intermediateSkills: ['Biological Wastewater Treatment Sizing (Activated Sludge)', 'Air Dispersion Modeling with AERMOD', 'EPANET Pipe Network Simulation', 'Solid Waste Landfill Leachate Control'],
      advancedSkills: ['Membrane Bioreactor & Seawater Desalination Plant Design', 'Corporate Scope 1/2/3 Carbon Footprint Auditing', 'Industrial Hazardous Waste Thermal Incineration', 'Climate Adaptation Hydrology'],
      programmingLanguages: ['Python', 'R'],
      softwareTools: ['ArcGIS', 'EPANET', 'AERMOD', 'BioWin', 'AutoCAD'],
      careerDomains: ['Municipal Water Authorities', 'Corporate Sustainability Auditing', 'Renewable Clean-Tech', 'Pollution Control Boards'],
      careerPaths: [
        'Environmental Consultant',
        'Water Treatment Plant Designer',
        'Corporate Sustainability Officer (ESG)',
        'Pollution Control Engineer',
        'Carbon Accounting Analyst',
        'Remediation Project Manager'
      ],
      jobRoles: ['Environmental Consultant', 'Water Treatment Plant Designer', 'Sustainability Officer', 'Pollution Control Engineer'],
      industries: ['Municipal Water Authorities', 'Corporate Sustainability Departments', 'Renewable Clean-Tech', 'Industrial Manufacturing EHS'],
      higherStudyOptions: ['MS in Environmental Engineering (Europe, USA)', 'M.Tech in Environmental Science & Engineering'],
      governmentPublicSector: ['Central Pollution Control Board (CPCB)', 'State Pollution Control Boards (SPCB)', 'Ministry of Environment, Forest and Climate Change (MoEFCC)', 'Municipal Water Supply & Sewerage Boards'],
      industryApplications: ['Mega seawater desalination plants, zero liquid discharge industrial factories, and municipal solid waste-to-energy power plants.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'High global priority as climate change regulations, ESG compliance, and water scarcity intensify worldwide.',
      salaryRange: 'Entry: Stable; Experienced: Substantial corporate growth in sustainability leadership.',
      topRecruiters: ['Veolia', 'Suez Water', 'AECOM', 'Pollution Control Boards (CPCB)', 'Tata Sustainability Group'],
      recommendedProjects: ['Design and Simulation of a Zero-Liquid-Discharge Wastewater Treatment System in BioWin'],
      recommendedCertifications: ['LEED AP', 'Certified Environmental Professional (CEP)'],
      recommendedLearningResources: ['Wastewater Engineering: Treatment and Resource Recovery by Metcalf & Eddy', 'Environmental Engineering by Peavy & Rowe'],
      relatedBranches: ['Civil', 'Chemical', 'Biotechnology'],
      mathRequirement: 'Moderate',
      codingRequirement: 'Basic',
      isPopular: false,
      isEmerging: true,
    ),

    // 26. Industrial Engineering
    BranchModel(
      id: 'industrial',
      name: 'Industrial Engineering & Management',
      shortName: 'Industrial',
      category: 'Mechanical',
      description: 'Optimizes complex manufacturing, logistics, healthcare, and enterprise operations by eliminating waste of time, money, materials, and energy.',
      whatYouStudy: [
        'Operations Research & Linear Mathematical Optimization',
        'Supply Chain Management & Global Logistics Architecture',
        'Six Sigma, Lean Manufacturing & Statistical Quality Control',
        'Ergonomics, Work Study & Facility Plant Layout Design',
        'Financial Engineering & Project Risk Assessment'
      ],
      coreSubjects: ['Operations Research', 'Supply Chain Management', 'Quality Engineering & Six Sigma', 'Facility Planning & Layout', 'Work Study & Ergonomics'],
      importantSkills: ['Lean Six Sigma Process Optimization', 'Supply Chain Modeling & Forecasting', 'Inventory Optimization Algorithms', 'Discrete Event Simulation (Arena, AnyLogic)', 'Data-Driven Root Cause Analysis'],
      beginnerSkills: ['Work Sampling & Time Studies', 'Basic Statistics (Normal Distribution, Mean/Variance)', 'Process Flowcharting & Value Stream Mapping', 'Excel Advanced Modeling'],
      intermediateSkills: ['Linear Programming & Simplex Method', 'Statistical Process Control (Control Charts)', 'Facility Layout Optimization', 'Arena Discrete-Event Simulation'],
      advancedSkills: ['Multi-Echelon Supply Chain Network Optimization', 'Six Sigma Black Belt DMAIC Lead', 'Factory Digital Twin Simulation (AnyLogic)', 'Operations Research with Python/Gurobi'],
      programmingLanguages: ['Python', 'R', 'SQL'],
      softwareTools: ['Arena Simulation', 'AnyLogic', 'Minitab', 'Tableau', 'SAP ERP', 'Excel Advanced Solver'],
      careerDomains: ['E-Commerce Fulfillment Centers', 'Supply Chain Consultancies', 'Manufacturing Plants', 'Aviation Logistics', 'Management Consulting'],
      careerPaths: [
        'Industrial Engineer',
        'Supply Chain Optimization Analyst',
        'Continuous Improvement / Lean Manager',
        'Operations Specialist',
        'Management Consultant',
        'Plant Productivity Specialist',
        'Logistics Network Planner'
      ],
      jobRoles: ['Industrial Engineer', 'Supply Chain Optimization Analyst', 'Lean Manager', 'Operations Specialist', 'Management Consultant'],
      industries: ['E-Commerce (Amazon, Flipkart)', 'Global Management Consulting', 'Automotive Plants', 'Aviation Logistics (FedEx)'],
      higherStudyOptions: ['MS in Industrial Engineering & Operations Research (USA)', 'MBA in Operations / Supply Chain Management', 'M.Tech in Industrial Engineering'],
      governmentPublicSector: ['Defence Ordnance Factories', 'Railway Production Units', 'National Institute of Industrial Engineering (NITIE/IIM Mumbai)'],
      industryApplications: ['Optimizing Amazon fulfillment center parcel movement, hospital emergency room patient flow, airline flight scheduling, and automotive assembly lines.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'High evergreen corporate demand across all e-commerce, global supply chains, manufacturing, and management consulting.',
      salaryRange: 'Entry: Competitive; Experienced: Lucrative leadership and supply chain director roles.',
      topRecruiters: ['Amazon', 'Flipkart', 'McKinsey & Co', 'Bain & Company', 'FedEx', 'Procter & Gamble'],
      recommendedProjects: [
        'Warehouse Layout Simulation and Bottleneck Reduction using Arena',
        'Six Sigma DMAIC Project to Reduce Assembly Line Defect Rates',
        'Multi-Echelon Supply Chain Inventory Optimization Model in Python'
      ],
      recommendedCertifications: ['Six Sigma Green / Black Belt (ASQ / CSSGB)', 'APICS Certified Supply Chain Professional (CSCP)'],
      recommendedLearningResources: ['Operations Research: An Introduction by Hamdy Taha', 'The Goal by Eliyahu Goldratt'],
      relatedBranches: ['Production', 'Manufacturing', 'Mechanical'],
      mathRequirement: 'High',
      codingRequirement: 'Moderate',
      isPopular: false,
      isEmerging: false,
    ),

    // 27. Manufacturing Engineering
    BranchModel(
      id: 'manufacturing_engineering',
      name: 'Manufacturing Engineering',
      shortName: 'Manufacturing',
      category: 'Mechanical',
      description: 'Focuses on transforming raw materials into finished components through automated systems, additive 3D manufacturing, robotics, and smart factory technologies.',
      whatYouStudy: [
        'Additive Manufacturing & Advanced 3D Printing Technology',
        'Computer Integrated Manufacturing (CIM) & Flexible Cells',
        'Precision Tooling, Jigs & Fixtures Engineering',
        'Smart Factory Automation & Industry 4.0 Industrial IoT',
        'Product Design for Manufacturing and Assembly (DFMA)'
      ],
      coreSubjects: ['Computer Integrated Manufacturing', 'Additive Manufacturing Technology', 'Tool Design & Prototyping', 'Precision Engineering', 'Metrology & CMM Inspection'],
      importantSkills: ['Design for Manufacturing & Assembly (DFMA)', 'Metal Additive Manufacturing', 'CMM Coordinate Measurement', 'CAM CNC Toolpath Programming'],
      beginnerSkills: ['Basic Machining & Workshop Practice', 'Engineering Drawing & Tolerances (GD&T)', 'AutoCAD 2D', 'Basic 3D Slicing (Cura/Prusa)'],
      intermediateSkills: ['Multi-Axis CNC Programming in Mastercam', 'Jigs and Fixtures Design in SolidWorks', 'Laser Sintering & Metal 3D Printing Parameters', 'CMM Coordinate Metrology Inspection'],
      advancedSkills: ['Smart Factory Digital Twin Modeling', 'Design for Additive Manufacturing (DFAM)', 'Robotic Welding Automation Integration', 'Advanced Composite Mold Design'],
      programmingLanguages: ['G-Code', 'Python', 'C'],
      softwareTools: ['Mastercam', 'SolidWorks', 'Siemens NX', 'AutoCAD', 'Magics (3D Printing)'],
      careerDomains: ['Automotive Assembly Plants', 'Aerospace Precision Machining', 'Medical Implant Manufacturing', 'Smart Factory Automation'],
      careerPaths: [
        'Manufacturing Engineer',
        'Additive Manufacturing Specialist',
        'Tooling & Fixture Designer',
        'CMM Quality Metrologist',
        'Smart Factory Lead',
        'CNC Production Specialist'
      ],
      jobRoles: ['Manufacturing Engineer', 'Additive Manufacturing Specialist', 'Tooling Designer', 'CMM Quality Metrologist'],
      industries: ['Aerospace Component Fabs', 'Automotive Assembly', 'Medical Implants', 'Consumer Appliance Production'],
      higherStudyOptions: ['MS in Manufacturing Systems (Germany, USA)', 'M.Tech in Manufacturing Engineering'],
      governmentPublicSector: ['Hindustan Aeronautics Limited (HAL)', 'Bharat Heavy Electricals (BHEL)', 'DRDO Advanced Manufacturing Centres'],
      industryApplications: ['3D printing titanium aerospace brackets, high-speed automated car assembly, and orthopedic knee implant fabrication.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'High expansion with additive manufacturing, automated robotic cells, and smart factory digital twins.',
      salaryRange: 'Entry: Stable; Experienced: High value in aerospace and precision engineering.',
      topRecruiters: ['Tata Motors', 'Boeing Manufacturing', 'L&T', 'Bharat Forge', 'Godrej & Boyce'],
      recommendedProjects: ['DFAM Topology Optimization and 3D Printing of a Lightweight Aerospace Bracket'],
      recommendedCertifications: ['Certified Manufacturing Engineer (CMfgE)', 'Siemens NX Certified Expert'],
      recommendedLearningResources: ['Manufacturing Engineering and Technology by Kalpakjian', 'Additive Manufacturing Technologies by Gibson'],
      relatedBranches: ['Production', 'Industrial', 'Mechanical', 'Mechatronics'],
      mathRequirement: 'Moderate',
      codingRequirement: 'Basic',
      isPopular: false,
      isEmerging: true,
    ),

    // 28. Production Engineering
    BranchModel(
      id: 'production',
      name: 'Production Engineering',
      shortName: 'Production',
      category: 'Mechanical',
      description: 'Focuses directly on the practical factory floor execution, foundry metal casting, assembly line throughput, tool design, and shop floor management.',
      whatYouStudy: [
        'Advanced Metal Casting, Welding & Metal Forming',
        'Computer Numerical Control (CNC) Machining & CAM',
        'Tool Design, Jigs & Fixtures Engineering',
        'Assembly Line Balancing & Factory Throughput',
        'Shop Floor Metrology & Quality Inspection'
      ],
      coreSubjects: ['Manufacturing Technology', 'CNC Technology & CAM', 'Metrology & Quality Inspection', 'Tool & Die Design', 'Plant Engineering & Maintenance'],
      importantSkills: ['CNC G-Code Programming', 'Jigs & Fixture Tooling Design', 'Metrology with CMM', 'Assembly Line Balancing', 'Die Casting Design'],
      beginnerSkills: ['Machine Shop Practice (Lathe, Milling, Shaper)', 'Engineering Graphics & Limits/Fits', 'Welding & Casting Basics', 'Basic G-Code Syntax'],
      intermediateSkills: ['Multi-Axis CNC Programming', 'Stamping Die & Mold Design in SolidWorks', 'Statistical Process Control Charts', 'Shop Floor Line Balancing'],
      advancedSkills: ['Flexible Manufacturing System (FMS) Implementation', 'Toyota Production System (TPS / Kaizen)', 'High-Pressure Die Casting Simulation', 'Zero-Defect Quality Systems'],
      programmingLanguages: ['G-Code', 'Python', 'C'],
      softwareTools: ['Mastercam', 'SolidWorks CAM', 'AutoCAD', 'Delmia'],
      careerDomains: ['Automotive Assembly Plants', 'Heavy Machinery Manufacturing', 'Precision Tooling Workshops'],
      careerPaths: [
        'Production Engineer',
        'CNC Programmer & Machinist',
        'Tool & Die Designer',
        'Plant Quality Manager',
        'Operations Floor Supervisor',
        'Assembly Line Integration Lead'
      ],
      jobRoles: ['Production Engineer', 'Manufacturing Specialist', 'CNC Programmer', 'Tool Design Engineer', 'Plant Quality Manager'],
      industries: ['Automotive Tier-1 Suppliers', 'Heavy Machine Tools', 'Foundries & Forgings', 'Defense Ordnance'],
      higherStudyOptions: ['M.Tech in Production Engineering', 'MS in Production Management (Germany)'],
      governmentPublicSector: ['Indian Ordnance Factories', 'BHEL Heavy Plant Units', 'Rail Coach Factory (Kapurthala/Perambur)'],
      industryApplications: ['Automated car assembly factories, precision aerospace titanium machining, and high-volume injection molding.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Evergreen role on factory floors adopting IoT sensors, robotic cells, and smart factory digital twins.',
      salaryRange: 'Entry: Stable; Experienced: High value in manufacturing operations leadership.',
      topRecruiters: ['Tata Motors', 'Maruti Suzuki', 'Godrej & Boyce', 'Bharat Forge', 'Bosch'],
      recommendedProjects: ['CAM Toolpath Generation and CNC Machining of a Complex Turbine Impeller'],
      recommendedCertifications: ['Certified Manufacturing Engineer (CMfgE)'],
      recommendedLearningResources: ['Production Technology by R.K. Jain', 'Fundamentals of Modern Manufacturing by Groover'],
      relatedBranches: ['Manufacturing', 'Industrial', 'Mechanical'],
      mathRequirement: 'Moderate',
      codingRequirement: 'Basic',
      isPopular: false,
      isEmerging: false,
    ),

    // 29. Metallurgical & Materials Engineering
    BranchModel(
      id: 'metallurgy',
      name: 'Metallurgical & Materials Engineering',
      shortName: 'Materials',
      category: 'Chemical/Biotech',
      description: 'Studies the atomic structure, physical properties, heat treatment, and synthesis of metals, superalloys, semiconductors, ceramics, and nanomaterials.',
      whatYouStudy: [
        'Physical Metallurgy & Phase Transformation Diagrams',
        'Extractive Metallurgy (Iron, Steel, Aluminum & Copper)',
        'Mechanical Behavior, Fatigue, Creep & Fracture Mechanics',
        'Corrosion Engineering, Coatings & Surface Treatment',
        'Advanced Nanomaterials, Graphene & Semiconductor Crystals'
      ],
      coreSubjects: ['Physical Metallurgy', 'Thermodynamics of Materials', 'Iron & Steel Making', 'Corrosion Engineering', 'Characterization of Materials (SEM, XRD)'],
      importantSkills: ['Material Failure Analysis', 'Microscopy (SEM, TEM) & X-ray Diffraction (XRD)', 'Heat Treatment Recipe Formulation', 'Corrosion Testing', 'Non-Destructive Testing (NDT)'],
      beginnerSkills: ['Crystal Structures (FCC, BCC, HCP)', 'Iron-Carbon Phase Equilibrium Diagram', 'Hardness Testing (Rockwell, Brinell)', 'Basic Metallography & Etching'],
      intermediateSkills: ['Heat Treatment of Steels (Quenching, Tempering)', 'Scanning Electron Microscopy (SEM) Operation', 'Corrosion Rate Measurement', 'Tensile Stress-Strain Fracture Analysis'],
      advancedSkills: ['Failure Analysis & Fractography for Air Crashes', 'Single-Crystal Superalloy Solidification for Turbine Blades', 'Semiconductor Silicon Ingot Czochralski Growth', 'Solid-State Battery Electrolyte Material Synthesis'],
      programmingLanguages: ['Python', 'MATLAB'],
      softwareTools: ['Thermo-Calc', 'AutoCAD', 'ImageJ', 'ANSYS Mechanical'],
      careerDomains: ['Steel & Metal Producers', 'Aerospace Superalloys', 'Semiconductor Silicon Fabrication', 'Automotive Lightweight Materials'],
      careerPaths: [
        'Materials Engineer',
        'Metallurgist',
        'Failure Analysis Specialist',
        'Quality Assurance Engineer (Metals)',
        'Corrosion Prevention Consultant',
        'Semiconductor Materials Scientist',
        'Welding Technology Specialist'
      ],
      jobRoles: ['Materials Engineer', 'Metallurgist', 'Failure Analysis Specialist', 'Quality Assurance Engineer (Metals)', 'Corrosion Prevention Consultant'],
      industries: ['Primary Steel & Aluminum Producers', 'Aerospace Defense Materials', 'Semiconductor Silicon Fabs', 'Automotive Body-in-White Fabs'],
      higherStudyOptions: ['MS in Materials Science & Engineering (USA, Germany)', 'M.Tech in Metallurgical Engineering', 'PhD in 2D Nanomaterials / Superconductors'],
      governmentPublicSector: ['Steel Authority of India (SAIL via GATE MT)', 'Nuclear Fuel Complex (NFC)', 'BARC Materials Group', 'Defence Metallurgical Research Laboratory (DMRL Hyderabad)'],
      industryApplications: ['Forging high-temperature titanium turbine blades for jet engines, manufacturing semiconductor silicon wafers, and building earthquake-resistant steel reinforcement.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Fundamental enabler for next-generation solid-state batteries, aerospace composites, and quantum semiconductor materials.',
      salaryRange: 'Entry: Stable; Experienced: High in specialized metallurgical and aerospace industries.',
      topRecruiters: ['Tata Steel', 'JSW Steel', 'SAIL', 'Vedanta', 'Aditya Birla Group (Hindalco)', 'Boeing Materials Lab'],
      recommendedProjects: [
        'Comparative Corrosion Resistance Evaluation of Austenitic vs Duplex Stainless Steel',
        'Microstructural Phase Evolution of Heat-Treated Aerospace Aluminum Alloy'
      ],
      recommendedCertifications: ['ASNT Level II in Non-Destructive Testing (NDT)', 'NACE Corrosion Technologist'],
      recommendedLearningResources: ['Materials Science and Engineering by Callister', 'Physical Metallurgy Principles by Reed-Hill'],
      relatedBranches: ['Mechanical', 'Chemical', 'Mining'],
      mathRequirement: 'High',
      codingRequirement: 'Basic',
      isPopular: false,
      isEmerging: false,
    ),

    // 30. Mining Engineering
    BranchModel(
      id: 'mining',
      name: 'Mining Engineering',
      shortName: 'Mining',
      category: 'Specialized engineering',
      description: 'Focuses on the extraction, exploration, excavation, and processing of critical mineral resources, lithium, copper, ores, precious metals, and fossil fuels safely and economically.',
      whatYouStudy: [
        'Surface & Underground Mining Methods',
        'Rock Mechanics, Strata Control & Tunneling',
        'Mine Ventilation, Gas Safety & Disaster Prevention',
        'Drilling, Blasting & Explosives Technology',
        'Mineral Processing & Ore Beneficiation'
      ],
      coreSubjects: ['Rock Mechanics', 'Underground Mining Technology', 'Surface Mining Technology', 'Mine Surveying', 'Mine Environmental Engineering'],
      importantSkills: ['Mine Planning & Layout Design', 'Rock Stability Analysis', 'Explosive Blast Design', 'Surveying with GPS/LiDAR', 'Mine Safety Regulations'],
      beginnerSkills: ['Geology & Mineral Identification', 'Basic Mine Surveying', 'Safety Regulations & Mining Acts', 'Rock Types & Core Logging'],
      intermediateSkills: ['Rock Quality Designation (RQD) Calculations', 'Blast Hole Pattern Design', 'Mine Ventilation Airflow Modeling', 'Surpac Open-Pit Modeling'],
      advancedSkills: ['Underground Strata Control & Roof Bolting Optimization', 'Autonomous Haulage Fleet Dispatch Simulation', 'Critical Battery Minerals (Lithium/Nickel) Beneficiation', 'Mine Closure & Environmental Reclamation Planning'],
      programmingLanguages: ['Python', 'C'],
      softwareTools: ['Surpac', 'Datamine', 'AutoCAD', 'Rocscience', 'Micromine'],
      careerDomains: ['Mineral & Ore Mining Corporations', 'Tunnelling & Metro Excavation', 'Government Geological Surveys'],
      careerPaths: [
        'Mine Planning Engineer',
        'Geotechnical Rock Engineer',
        'Drilling & Blasting Specialist',
        'Mine Safety Manager',
        'Mineral Processing Metallurgist',
        'Tunnel Construction Engineer'
      ],
      jobRoles: ['Mine Planning Engineer', 'Geotechnical Rock Engineer', 'Drilling & Blasting Specialist', 'Mine Safety Manager'],
      industries: ['Coal & Lignite Mining', 'Base Metals (Iron, Copper, Zinc)', 'Critical Battery Minerals (Lithium)', 'Underground Metro & Hydro Tunnels'],
      higherStudyOptions: ['M.Tech in Mining Engineering', 'MS in Georesources Engineering (Australia, Canada)'],
      governmentPublicSector: ['Coal India Limited (CIL via GATE)', 'Directorate General of Mines Safety (DGMS)', 'National Mineral Development Corporation (NMDC)', 'Hindustan Copper Limited (HCL)'],
      industryApplications: ['Extracting lithium for EV batteries, copper for power grids, rare earths for microelectronics, and underground railway tunneling.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Vital for supplying lithium, cobalt, nickel, and copper required for the global electric vehicle and renewable energy transition.',
      salaryRange: 'Entry: High; Experienced: Very High in international mining hubs (Australia, Canada, Africa).',
      topRecruiters: ['Coal India Limited (CIL)', 'Vedanta Resources', 'Tata Steel Mining', 'BHP Billiton', 'Rio Tinto'],
      recommendedProjects: ['3D Open-Pit Mine Optimization and Haul Road Design using Surpac'],
      recommendedCertifications: ['First Class Mine Manager’s Certificate of Competency (DGMS)'],
      recommendedLearningResources: ['Introductory Mining Engineering by Hartman', 'Rock Mechanics for Underground Mining by Brady & Brown'],
      relatedBranches: ['Civil', 'Materials', 'Petroleum'],
      mathRequirement: 'High',
      codingRequirement: 'Basic',
      isPopular: false,
      isEmerging: false,
    ),

    // 31. Petroleum Engineering
    BranchModel(
      id: 'petroleum',
      name: 'Petroleum Engineering',
      shortName: 'Petroleum',
      category: 'Specialized engineering',
      description: 'Specializes in the exploration, drilling, reservoir simulation, and production extraction of crude oil, natural gas, and hydrocarbon fuels.',
      whatYouStudy: [
        'Petroleum Geology & Geophysics',
        'Drilling Engineering & Well Logging Technology',
        'Reservoir Simulation & Enhanced Oil Recovery (EOR)',
        'Natural Gas Processing, Transportation & Storage',
        'Offshore Subsea Production Systems'
      ],
      coreSubjects: ['Drilling Engineering', 'Reservoir Engineering', 'Petroleum Production Operations', 'Well Logging & Formation Evaluation', 'Natural Gas Engineering'],
      importantSkills: ['Reservoir Numerical Modeling', 'Well Log Analysis', 'Drilling Hydraulic Calculations', 'Petroleum Economics', 'Subsea Manifold Engineering'],
      beginnerSkills: ['Petroleum Geology Basics', 'Fluid Properties (Density, Viscosity)', 'Drilling Rig Components', 'Basic Wireline Logs'],
      intermediateSkills: ['Mud Hydraulics & Well Control Calculations', 'Gamma Ray & Resistivity Log Interpretation', 'Inflow Performance Relationship (IPR)', 'Petrel Reservoir Modeling'],
      advancedSkills: ['Enhanced Oil Recovery (EOR) Polymer/CO2 Injection', 'Directional & Horizontal Deepwater Drilling', 'Dynamic Multi-Phase Pipeline Flow Simulation (Pipesim)', 'Carbon Capture & Geological Sequestration (CCUS)'],
      programmingLanguages: ['Python', 'MATLAB'],
      softwareTools: ['Petrel', 'Eclipse Reservoir Simulator', 'Pipesim', 'Techlog'],
      careerDomains: ['Upstream Oil & Gas Operators', 'Drilling Services Providers', 'Offshore Energy Contractors'],
      careerPaths: [
        'Reservoir Engineer',
        'Drilling Engineer',
        'Production Technologist',
        'Well Log Analyst',
        'Offshore Installation Manager',
        'Subsea Pipeline Specialist',
        'Geothermal Energy Developer'
      ],
      jobRoles: ['Reservoir Engineer', 'Drilling Engineer', 'Production Technologist', 'Well Log Analyst'],
      industries: ['Upstream Oil & Gas Operators', 'Offshore Deepwater Platforms', 'Drilling Service Tech (Schlumberger, Halliburton)', 'Geothermal Energy'],
      higherStudyOptions: ['MS in Petroleum Engineering (USA, Norway, UAE)', 'M.Tech in Petroleum Technology'],
      governmentPublicSector: ['Oil and Natural Gas Corporation (ONGC via GATE)', 'Oil India Limited (OIL)', 'Directorate General of Hydrocarbons (DGH)', 'GAIL'],
      industryApplications: ['Deepwater ocean drilling platforms, natural gas liquefaction plants, and strategic national oil reserves.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Maintains critical role in global energy security while transitioning toward carbon capture and geothermal energy.',
      salaryRange: 'Entry: Among highest starting packages in engineering; Experienced: Exceptional worldwide compensation.',
      topRecruiters: ['ONGC', 'Schlumberger (SLB)', 'Halliburton', 'ExxonMobil', 'Shell', 'Saudi Aramco'],
      recommendedProjects: ['Numerical Reservoir Waterflooding Simulation in Petrel to Maximize Recovery'],
      recommendedCertifications: ['IWCF Well Control Certification', 'SPE Certified Petroleum Engineer'],
      recommendedLearningResources: ['Applied Petroleum Reservoir Engineering by Craft & Hawkins', 'Drilling Engineering by Bourgoyne'],
      relatedBranches: ['Chemical', 'Mining', 'Mechanical'],
      mathRequirement: 'High',
      codingRequirement: 'Basic',
      isPopular: false,
      isEmerging: false,
    ),

    // 32. Food Technology Engineering
    BranchModel(
      id: 'food_tech',
      name: 'Food Technology Engineering',
      shortName: 'Food Tech',
      category: 'Chemical/Biotech',
      description: 'Applies chemistry, microbiology, and process engineering to mass produce, preserve, package, and distribute safe, nutritious food products.',
      whatYouStudy: [
        'Food Chemistry & Nutritional Biochemistry',
        'Food Preservation, Thermal Processing & Freezing',
        'Packaging Engineering & Modified Atmosphere Packaging',
        'Food Safety Regulations (FSSAI, FDA, HACCP)',
        'Fermentation Technology & Dairy Processing'
      ],
      coreSubjects: ['Food Processing Engineering', 'Food Microbiology & Safety', 'Dairy & Beverage Technology', 'Food Quality Assurance & HACCP', 'Food Packaging Technology'],
      importantSkills: ['Food Quality Lab Analysis', 'HACCP Safety Auditing', 'Thermal Processing Calculations', 'Sensory Evaluation', 'Packaging Barrier Testing'],
      beginnerSkills: ['Food Composition (Carbs, Proteins, Lipids)', 'Microbiological Sterile Plating', 'Food Preservation Basics (Salting, Canning)', 'Good Manufacturing Practices (GMP)'],
      intermediateSkills: ['Thermal Death Time (D-value, z-value) Calculations', 'Pasteurization & Sterilization Sizing', 'Modified Atmosphere Packaging (MAP)', 'HACCP Plan Formulation'],
      advancedSkills: ['Aseptic Processing for Liquid Cartons', 'Spray Drying for Milk & Functional Powders', 'Plant-Based Meat Extrusion Processing', 'Food Safety Regulatory Compliance (FSSAI/FDA Audit)'],
      programmingLanguages: ['Python for Quality Data'],
      softwareTools: ['Minitab', 'AutoCAD P&ID', 'Excel Analytics'],
      careerDomains: ['FMCG Food Companies', 'Dairy Processing Plants', 'Beverage & Brewery Giants', 'Food Safety Regulatory Bodies'],
      careerPaths: [
        'Food Process Engineer',
        'Quality Assurance Technologist',
        'New Product Development (NPD) Specialist',
        'Food Safety Auditor',
        'Brewery Operations Specialist',
        'Packaging Development Engineer'
      ],
      jobRoles: ['Food Process Engineer', 'Quality Assurance Technologist', 'New Product Development (NPD) Specialist', 'Food Safety Auditor'],
      industries: ['Packaged Consumer Goods (Nestlé, PepsiCo)', 'Dairy Co-operatives (Amul)', 'Beverage Bottlers', 'Food Flavor & Ingredient Synthesizers'],
      higherStudyOptions: ['M.Tech in Food Technology', 'MS in Food Science (Netherlands, USA)'],
      governmentPublicSector: ['Food Safety and Standards Authority of India (FSSAI)', 'Food Corporation of India (FCI via GATE)', 'Central Food Technological Research Institute (CFTRI Mysore)'],
      industryApplications: ['Mass manufacturing packaged snacks, ultra-high-temperature milk processing, brewery fermentation, and infant nutritional formula.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Evergreen consumer demand growing rapidly with plant-based meats, fortified functional foods, and eco-friendly packaging.',
      salaryRange: 'Entry: Stable; Experienced: High in multinational food brands.',
      topRecruiters: ['Nestlé', 'PepsiCo', 'Amul', 'Mondelez International', 'Hindustan Unilever', 'ITC Limited'],
      recommendedProjects: ['Formulation and Shelf-Life Kinetic Analysis of a Fortified High-Protein Plant Beverage'],
      recommendedCertifications: ['HACCP Certified Professional', 'ISO 22000 Lead Auditor'],
      recommendedLearningResources: ['Food Science by Potter & Hotchkiss', 'Introduction to Food Engineering by Singh & Heldman'],
      relatedBranches: ['Biotechnology', 'Chemical', 'Agricultural'],
      mathRequirement: 'Moderate',
      codingRequirement: 'Basic',
      isPopular: false,
      isEmerging: false,
    ),

    // 33. Agricultural Engineering
    BranchModel(
      id: 'agricultural',
      name: 'Agricultural & Farm Machinery Engineering',
      shortName: 'Agricultural',
      category: 'Specialized engineering',
      description: 'Applies mechanical machinery, drone imaging, automated irrigation, and soil physics to modernize farming and food production efficiency.',
      whatYouStudy: [
        'Farm Tractors, Harvesters & Tillage Machinery Design',
        'Soil & Water Conservation Engineering & Hydrology',
        'Drip, Sprinkler & IoT-Automated Precision Irrigation',
        'Post-Harvest Processing & Grain Storage Silos',
        'Agricultural Drones & Remote Sensing for Crop Health'
      ],
      coreSubjects: ['Farm Machinery & Equipment', 'Soil & Water Engineering', 'Irrigation & Drainage Engineering', 'Post-Harvest Technology', 'Precision Agriculture & GIS'],
      importantSkills: ['Tractor Powertrain Analysis', 'Hydraulic Irrigation Network Design', 'Drone Multispectral Imagery Analysis', 'CAD Farm Equipment Modeling', 'Soil Moisture Sensors'],
      beginnerSkills: ['Tractor Power Transmission Basics', 'Soil Mechanics & Textures', 'Surveying for Agricultural Contours', 'AutoCAD Drafting'],
      intermediateSkills: ['Drip Irrigation Hydraulic Head Loss Calculations', 'Combine Harvester Threshing Mechanism Design', 'Multispectral NDVI Vegetation Index Processing', 'Post-Harvest Dryer Design'],
      advancedSkills: ['Autonomous GPS-Guided Tractor Steer-by-Wire', 'Variable Rate Fertilizer Spreading Technology', 'Watershed Runoff Modeling with SWAT', 'Smart Greenhouse Microclimate Automation'],
      programmingLanguages: ['Python', 'MATLAB'],
      softwareTools: ['SolidWorks', 'QGIS', 'AutoCAD', 'EPANET'],
      careerDomains: ['Farm Machinery Manufacturers', 'Micro-Irrigation Giants', 'Agri-Tech Startups', 'Government Soil Conservation'],
      careerPaths: [
        'Agricultural Machinery Engineer',
        'Irrigation Systems Designer',
        'Precision Agriculture Specialist',
        'Agri-Tech Product Lead',
        'Watershed Management Engineer',
        'Drone Agronomist'
      ],
      jobRoles: ['Agricultural Machinery Engineer', 'Irrigation Systems Designer', 'Precision Agriculture Specialist', 'Agri-Tech Product Lead'],
      industries: ['Tractor & Farm Equipment OEMs', 'Precision Drip Irrigation Providers', 'Agri-Fintech & Satellite Analytics', 'Government Watershed Agencies'],
      higherStudyOptions: ['M.Tech in Farm Machinery & Power', 'MS in Agricultural Engineering (USA, Israel)'],
      governmentPublicSector: ['GATE AG for NABARD Specialist Officer', 'Central Ground Water Board (CGWB)', 'Indian Council of Agricultural Research (ICAR / ARS)', 'State Agricultural Universities'],
      industryApplications: ['Autonomous GPS-guided harvest combines, automated smart greenhouse climate control, and drone pesticide spraying.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Crucial for sustainable food security, water conservation, and autonomous precision farming.',
      salaryRange: 'Entry: Stable; Experienced: High growth in global precision ag-tech.',
      topRecruiters: ['John Deere', 'Mahindra Tractors', 'Jain Irrigation Systems', 'Kubota', 'ITC Agri-Business'],
      recommendedProjects: ['IoT-Automated Soil Moisture Sensing and Drip Irrigation Valve Controller'],
      recommendedCertifications: ['Drone Pilot Certification (DGCA)', 'Certified Agricultural Irrigation Specialist'],
      recommendedLearningResources: ['Principles of Agricultural Engineering by Michael & Ojha', 'Tractors and Their Power Units by Liljedahl'],
      relatedBranches: ['Mechanical', 'Civil', 'Food Tech'],
      mathRequirement: 'Moderate',
      codingRequirement: 'Basic',
      isPopular: false,
      isEmerging: false,
    ),

    // 34. Textile Engineering
    BranchModel(
      id: 'textile',
      name: 'Textile & Smart Fabric Engineering',
      shortName: 'Textile',
      category: 'Specialized engineering',
      description: 'Focuses on polymer chemistry, yarn spinning, fabric weaving, dying, and functional nano-coatings for advanced technical fabrics.',
      whatYouStudy: [
        'Polymer Chemistry & Synthetic Fiber Production',
        'Yarn Spinning, Knitting & Weaving Technology',
        'Dyeing, Chemical Finishing & Color Measurement',
        'Technical Textiles (Medical, Aerospace & Fireproof Fabrics)',
        'Smart Wearable Electronic Textiles (e-Textiles)'
      ],
      coreSubjects: ['Fiber Science', 'Yarn Manufacture', 'Fabric Structure & Design', 'Chemical Processing of Textiles', 'Technical Textiles'],
      importantSkills: ['Textile Testing with Instron', 'Fabric CAD Pattern Design', 'Color Matching Spectrophotometry', 'Polymer Extrusion Monitoring'],
      beginnerSkills: ['Natural & Synthetic Fiber Identification', 'Spinning Processes & Twist Calculations', 'Fabric Weave Notation (Plain, Twill, Satin)', 'Color Matching Basics'],
      intermediateSkills: ['Automated Shuttleless Looms (Air-Jet / Water-Jet)', 'Textile Chemical Dyeing & Bleaching Recipes', 'Tensile Strength Testing on Instron', 'Knitting Structure CAD'],
      advancedSkills: ['Non-Woven Geotextile Fabrication', 'Nano-Coating for Hydrophobic & Fire-Retardant Fabrics', 'Carbon-Fiber Pre-Preg Composite Manufacturing', 'Conductive e-Textile Sensor Integration'],
      programmingLanguages: ['Python for Quality Data'],
      softwareTools: ['NedGraphics', 'AutoCAD', 'Datacolor Tools', 'Excel'],
      careerDomains: ['Technical & Industrial Textiles', 'Apparel & Fashion Conglomerates', 'Defense Ballistic Armor Fabrics', 'Medical Wearables'],
      careerPaths: [
        'Textile Technologist',
        'Technical Textiles Specialist',
        'Fabric Quality Manager',
        'Coloration & Dyeing Lead',
        'Apparel Production Specialist',
        'Composite Weaving Engineer'
      ],
      jobRoles: ['Textile Technologist', 'Technical Textiles Specialist', 'Fabric Quality Manager', 'Coloration & Dyeing Lead'],
      industries: ['Technical Textiles & Geotextiles', 'Defense Ballistic Armor Manufacturers', 'Apparel Export Houses', 'Automotive Upholstery'],
      higherStudyOptions: ['M.Tech in Textile Engineering', 'MS in Fiber & Polymer Science (USA, UK)'],
      governmentPublicSector: ['Defence Research & Development Organisation (DRDO DEBEL)', 'Ministry of Textiles (Textiles Committee)', 'National Institute of Fashion Technology (NIFT Technical)'],
      industryApplications: ['Bulletproof Kevlar vests, fire-resistant suits for firefighters, carbon-fiber aircraft wings, and smart athletic wearables.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'High expansion into technical textiles, medical wound-dressings, and aerospace carbon composites.',
      salaryRange: 'Entry: Stable; Experienced: High in specialized technical textile exporters.',
      topRecruiters: ['Arvind Limited', 'Raymond', 'Reliance Textiles', 'Welspun India', 'Aditya Birla (Grasim)'],
      recommendedProjects: ['Development and Hydrophobic Nano-Coating of Moisture-Wicking Athletic Fabric'],
      recommendedCertifications: ['Textile Institute UK Licentiateship (LTI)'],
      recommendedLearningResources: ['Physical Properties of Textile Fibres by Morton & Hearle', 'Technology of Yarn Production by Klein'],
      relatedBranches: ['Chemical', 'Materials'],
      mathRequirement: 'Moderate',
      codingRequirement: 'Basic',
      isPopular: false,
      isEmerging: false,
    ),

    // 35. Marine Engineering
    BranchModel(
      id: 'marine',
      name: 'Marine & Ocean Engineering',
      shortName: 'Marine',
      category: 'Mechanical',
      description: 'Focuses on the engineering design, power plants, navigation, propulsion, and maintenance of ocean-going cargo ships, submarines, and offshore oil rigs.',
      whatYouStudy: [
        'Naval Architecture & Ship Hydrodynamics',
        'Marine Diesel Engines & Steam Turbines',
        'Ship Stability, Buoyancy & Wave Mechanics',
        'Marine Electrical & Navigation Equipment',
        'Offshore Structures & Subsea Pipelines'
      ],
      coreSubjects: ['Naval Architecture', 'Marine Auxiliary Machinery', 'Marine Propulsion Systems', 'Ship Resistance & Propulsion', 'Maritime Safety & Maritime Law'],
      importantSkills: ['Marine Engine Overhaul', 'Ship Stability Calculations', 'Hydrodynamic Flow Modeling', 'Marine Safety Protocols', 'Subsea Pipeline Sizing'],
      beginnerSkills: ['Ship Terminology (Port, Starboard, Hull)', 'Diesel Cycle Basics', 'Workshop Tooling', 'Basic Maritime Safety & Firefighting (STCW)'],
      intermediateSkills: ['Two-Stroke Marine Diesel Engine Overhauling', 'Ship Hydrostatic Curves & Metacentric Height', 'Bilge & Ballast Pumping System Maintenance', 'Purifier & Boiler Operation'],
      advancedSkills: ['Chief Engineer Propulsion Plant Troubleshooting', 'Dry-Dock Ship Hull Inspection & Survey', 'High-Voltage Marine Switchboard Synchronization', 'Subsea Pipeline Dynamic Wave Stress Analysis'],
      programmingLanguages: ['MATLAB', 'C', 'Python'],
      softwareTools: ['Maxsurf', 'AutoCAD Marine', 'ANSYS Aqwa', 'SolidWorks'],
      careerDomains: ['Merchant Navy Commercial Fleet', 'Shipyards & Ship Building', 'Offshore Oil & Gas Extraction', 'Port Authorities'],
      careerPaths: [
        'Marine Engineer Officer',
        'Naval Architect',
        'Ship Surveyor',
        'Offshore Platform Maintenance Manager',
        'Port Technical Superintendent',
        'Marine Warranty Surveyor'
      ],
      jobRoles: ['Marine Engineer Officer', 'Naval Architect', 'Ship Surveyor', 'Offshore Platform Maintenance Manager'],
      industries: ['International Commercial Shipping', 'Shipyards (Cochin, Mazagon Dock)', 'Offshore Oil & Gas Drilling', 'Naval Defense'],
      higherStudyOptions: ['M.Tech in Naval Architecture & Ocean Engineering', 'MS in Marine Technology (Norway, UK)'],
      governmentPublicSector: ['Directorate General of Shipping (DGS)', 'Indian Navy (Technical Officer via INET/CDSE)', 'Cochin Shipyard Limited (CSL)', 'Mazagon Dock Shipbuilders Limited (MDL)'],
      industryApplications: ['Giant container cargo vessels, luxury passenger cruise ships, nuclear submarines, and offshore floating platforms.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Essential for global trade shipping, offshore wind turbine installation, and naval defense.',
      salaryRange: 'Entry: High (especially on international merchant vessels); Experienced: Very High with tax-free maritime options.',
      topRecruiters: ['Maersk', 'Mediterranean Shipping Company (MSC)', 'Cochin Shipyard', 'Indian Navy', 'Chevron Marine'],
      recommendedProjects: ['Hull Hydrodynamic Resistance Optimization using Computational Wave Simulation'],
      recommendedCertifications: ['Class IV Marine Engineer Officer Certificate of Competency (CoC)'],
      recommendedLearningResources: ['Pounder\'s Marine Diesel Engines and Gas Turbines', 'Basic Naval Architecture by K.J. Rawson'],
      relatedBranches: ['Mechanical', 'Civil'],
      mathRequirement: 'High',
      codingRequirement: 'Basic',
      isPopular: false,
      isEmerging: false,
    ),

    // 36. Instrumentation & Control Engineering (ICE)
    BranchModel(
      id: 'ice',
      name: 'Instrumentation & Control Engineering',
      shortName: 'ICE',
      category: 'Electronics',
      description: 'Focuses on measuring, sensing, and automated closed-loop controlling of industrial variables like pressure, temperature, flow, and chemical reaction rates.',
      whatYouStudy: [
        'Industrial Sensors, Transmitters & Transducers',
        'Closed-Loop Control Theory & PID Tuning',
        'Programmable Logic Controllers (PLC), SCADA & DCS',
        'Process Control Dynamics & Chemical Plant Automation',
        'Industrial Internet of Things (IIoT) & Fieldbus Protocols'
      ],
      coreSubjects: ['Industrial Instrumentation', 'Process Dynamics & Control', 'PLC & Distributed Control Systems (DCS)', 'Analytical Instrumentation', 'Modern Control Engineering'],
      importantSkills: ['PLC Ladder Logic Programming', 'SCADA Interface Design', 'Sensor Calibration & Loop Tuning', 'Industrial Fieldbus (Modbus, Profibus)', 'P&ID Diagram Interpretation'],
      beginnerSkills: ['Sensor Physics (RTD, Thermocouples, Flowmeters)', 'Basic Operational Amplifiers', 'Relay Logic & Ladder Diagram Basics', 'Loop Checking with Multimeter'],
      intermediateSkills: ['Siemens / Allen-Bradley PLC Programming', 'PID Tuning in Process Simulators', 'SCADA Screen Development (Wonderware/WinCC)', 'Piping & Instrumentation Diagram (P&ID) Drafting'],
      advancedSkills: ['Distributed Control System (DCS) Engineering (Yokogawa Centum)', 'Safety Instrumented Systems (SIS / SIL Verification)', 'Industrial Cyber Security for OT Networks', 'Batch Process Automation (ISA-88/95 Standards)'],
      programmingLanguages: ['Ladder Logic', 'Structured Text', 'C', 'Python', 'MATLAB'],
      softwareTools: ['Siemens TIA Portal', 'Allen-Bradley RSLogix', 'LabVIEW', 'Wonderware SCADA', 'MATLAB'],
      careerDomains: ['Oil Refineries & Petrochemicals', 'Pharmaceutical Automation', 'Power Plants', 'Automotive Manufacturing'],
      careerPaths: [
        'Instrumentation Engineer',
        'Process Automation Engineer',
        'PLC / SCADA Programmer',
        'Control Systems Technologist',
        'Plant Commissioning Specialist',
        'Safety Instrumented Systems (SIS) Lead'
      ],
      jobRoles: ['Instrumentation Engineer', 'Process Automation Engineer', 'PLC / SCADA Programmer', 'Control Systems Technologist', 'Plant Commissioning Specialist'],
      industries: ['Refineries & Petrochemicals', 'Pharmaceutical Manufacturing', 'Thermal & Nuclear Power Plants', 'Automotive Robotic Assembly'],
      higherStudyOptions: ['M.Tech in Process Control & Instrumentation', 'MS in Automation & Control'],
      governmentPublicSector: ['GATE IN for Maharatna PSUs (IOCL, NTPC, ONGC, GAIL, BHEL)', 'BARC Reactor Control Division', 'ISRO Satellite Telemetry'],
      industryApplications: ['Automating oil refinery distillation columns, nuclear power plant safety shutdowns, and pharmaceutical sterile batch production.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Evergreen role in continuous processing plants, semiconductor fabs, and transition to Industry 4.0 automated factories.',
      salaryRange: 'Entry: Stable; Experienced: High value in core energy and processing plants.',
      topRecruiters: ['Yokogawa', 'Honeywell', 'Emerson', 'ABB', 'Rockwell Automation', 'Reliance Industries'],
      recommendedProjects: [
        'Automated Four-Tank Liquid Level Control System with PID',
        'IoT-Enabled Industrial Furnace Temperature Controller with SCADA',
        'PLC-Based Bottle Filling and Capping Automation Model'
      ],
      recommendedCertifications: ['ISA Certified Automation Professional (CAP)', 'Siemens Automation Specialist'],
      recommendedLearningResources: ['Process Control Instrumentation Technology by Curtis Johnson', 'Modern Control Engineering by Katsuhiko Ogata'],
      relatedBranches: ['EEE', 'ECE', 'Chemical', 'Mechatronics'],
      mathRequirement: 'High',
      codingRequirement: 'Moderate',
      isPopular: false,
      isEmerging: false,
    ),

    // 37. Telecommunication Engineering
    BranchModel(
      id: 'telecom',
      name: 'Telecommunication Engineering',
      shortName: 'Telecom',
      category: 'Electronics',
      description: 'Focuses on transmission of information via microwave, optical fiber, satellite links, cellular networks, and digital communication protocols.',
      whatYouStudy: [
        'Satellite Communication & Orbital Constellations',
        'Optical Fiber Communications & WDM Technology',
        'Microwave Engineering & Radar Systems',
        'Cellular Standards (4G/5G/6G Architecture)',
        'Radio Frequency (RF) Filter & Antenna Design'
      ],
      coreSubjects: ['Analog & Digital Communications', 'Microwave & Radar Engineering', 'Optical Fiber Communication', 'Wireless Telephony & 5G', 'Antenna & Wave Propagation'],
      importantSkills: ['RF System Analysis', 'Spectrum Analyzer Operation', 'Network Routing Protocols', 'Optical Splice Testing', 'Cellular Base Station Tuning'],
      beginnerSkills: ['Signals & Frequency Spectra', 'Modulation Schemes (AM, FM, QAM)', 'Coaxial & Twisted Pair Cabling', 'MATLAB Signal Basics'],
      intermediateSkills: ['Link Budget Calculations for Satellite & Microwave', 'Optical Time Domain Reflectometer (OTDR) Testing', 'Antenna Radiation Pattern Measurement', 'Cellular Handover & Channel Modeling'],
      advancedSkills: ['5G New Radio (NR) Beamforming & Massive MIMO', 'Ansys HFSS Antenna Optimization', 'Network Slicing & Core Architecture', 'Satellite Phased-Array Transceiver Design'],
      programmingLanguages: ['C++', 'Python', 'MATLAB'],
      softwareTools: ['CST Studio Suite', 'MATLAB', 'Ansys HFSS', 'Wireshark', 'QualNet'],
      careerDomains: ['Telecom Operators (5G/6G)', 'Defense Communications', 'Satellite Broadcasters', 'Optical Subsea Networks'],
      careerPaths: [
        'Telecom Systems Engineer',
        'RF Optimization Specialist',
        'Satellite Uplink Controller',
        'Optical Fiber Network Planner',
        'Wireless Network Architect',
        'Microwave Link Engineer'
      ],
      jobRoles: ['Telecom Systems Engineer', 'RF Optimization Specialist', 'Satellite Uplink Controller', 'Optical Network Planner'],
      industries: ['Cellular Telecom Operators (Airtel, Jio)', 'Telecom Equipment Vendors (Ericsson, Nokia)', 'Satellite Communications', 'Defense Communications'],
      higherStudyOptions: ['M.Tech in Telecommunication Systems', 'MS in Wireless Communication'],
      governmentPublicSector: ['Bharat Sanchar Nigam Limited (BSNL / MTNL)', 'Centre for Development of Telematics (C-DOT)', 'Wireless Planning and Coordination (WPC Wing / DoT)', 'ISRO Satellite Telecommunication Division'],
      industryApplications: ['Cellular 5G mobile towers, trans-oceanic subsea fiber links, satellite weather radar, and deep space exploration telemetry.'],
      difficultyLevel: 'Advanced',
      futureScope: 'Expanding with satellite internet megaconstellations (Starlink), 6G standardization, and private enterprise 5G networks.',
      salaryRange: 'Entry: Competitive; Experienced: High in defense and global telecom equipment vendors.',
      topRecruiters: ['Qualcomm', 'ISRO', 'Ericsson', 'Nokia', 'Tata Communications', 'Cisco'],
      recommendedProjects: ['Design and Simulation of 28 GHz 5G Microstrip Patch Antenna in HFSS'],
      recommendedCertifications: ['Cisco Certified Network Associate (CCNA)', 'CWNA Certified Wireless Specialist'],
      recommendedLearningResources: ['Wireless Communications by Andrea Goldsmith', 'Electronic Communication Systems by Kennedy & Davis'],
      relatedBranches: ['ECE', 'Computer Engineering'],
      mathRequirement: 'Very High',
      codingRequirement: 'Moderate',
      isPopular: false,
      isEmerging: false,
    ),

    // 38. Internet of Things (IoT) Engineering
    BranchModel(
      id: 'iot',
      name: 'Internet of Things (IoT) Engineering',
      shortName: 'IoT',
      category: 'Emerging branches',
      description: 'Connects physical devices, smart appliances, sensors, and actuators to internet networks to enable automated monitoring and smart city infrastructure.',
      whatYouStudy: [
        'Sensor Technologies, Transducers & Data Acquisition',
        'Embedded Microcontrollers (Arduino, ESP32, Raspberry Pi)',
        'Wireless Protocols (MQTT, Zigbee, LoRaWAN, BLE)',
        'Edge Computing & Cloud IoT Platforms (AWS IoT, Azure IoT)',
        'IoT Device Security & Over-The-Air (OTA) Updates'
      ],
      coreSubjects: ['Sensors & Actuators', 'Microcontroller Architecture & Interfacing', 'Wireless Sensor Networks', 'IoT Cloud Architectures', 'Edge AI & Smart Systems'],
      importantSkills: ['Embedded C / C++ for Microcontrollers', 'Circuit Prototyping & Sensor Calibration', 'MQTT & WebSockets Protocols', 'Cloud IoT Gateway Integration', 'Low-Power Hardware Design'],
      beginnerSkills: ['Arduino IDE & C++ Syntax', 'Breadboard Sensor Hookups (DHT11, Ultrasonic)', 'Serial Monitor Debugging', 'Basic Python on Raspberry Pi'],
      intermediateSkills: ['ESP32 Wi-Fi & Bluetooth BLE Programming', 'MQTT Publish/Subscribe Brokers', 'KiCad Custom Sensor Shield PCB Layout', 'AWS IoT Core Device Shadow Integration'],
      advancedSkills: ['LoRaWAN Long-Range Mesh Networking', 'Ultra-Low-Power Sleep Optimization for Battery Devices', 'Edge AI Inference on Microcontrollers (TinyML)', 'Cryptographic Secure Boot & OTA Firmware Updates'],
      programmingLanguages: ['C', 'C++', 'Python', 'MicroPython', 'JavaScript'],
      softwareTools: ['Arduino IDE', 'PlatformIO', 'Node-RED', 'AWS IoT Core', 'Wireshark', 'KiCAD'],
      careerDomains: ['Smart Home Technology', 'Industrial IoT (Industry 4.0)', 'Smart Agriculture', 'Connected Healthcare', 'Fleet Telematics'],
      careerPaths: [
        'IoT Systems Engineer',
        'Embedded IoT Developer',
        'Smart Infrastructure Architect',
        'Firmware Specialist',
        'Industrial Automation Technologist',
        'Edge Computing Solutions Specialist',
        'IoT Security Consultant'
      ],
      jobRoles: ['IoT Systems Engineer', 'Embedded IoT Developer', 'Smart Infrastructure Architect', 'Firmware Specialist', 'Industrial Automation Technologist'],
      industries: ['Smart Home Appliance Brands', 'Industrial Factory Automation', 'Agritech Startups', 'Automotive Connected Vehicles'],
      higherStudyOptions: ['MS in Internet of Things / Smart Systems', 'M.Tech in Embedded Systems & IoT'],
      governmentPublicSector: ['Smart Cities Mission (Ministry of Housing and Urban Affairs)', 'C-DAC Smart IoT Solutions', 'State Water Resource Automated Metering'],
      industryApplications: ['Smart electricity meters, connected hospital cardiac monitors, precision automated agricultural irrigation, and automated factory assembly lines.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Rapid ongoing acceleration as 5G connectivity turns billions of everyday objects into intelligent interconnected devices.',
      salaryRange: 'Entry: Competitive; Experienced: High demand in hardware-software integration companies.',
      topRecruiters: ['Bosch', 'Schneider Electric', 'Honeywell', 'Siemens', 'Philips', 'Intel'],
      recommendedProjects: [
        'Smart Agriculture Soil & Climate Monitoring System with LoRaWAN',
        'Industrial Vibration & Temperature Monitor with Cloud Dashboard',
        'Home Energy Optimization System with ESP32 & MQTT'
      ],
      recommendedCertifications: ['AWS Certified IoT Specialist', 'Microsoft Certified: Azure IoT Developer Specialty'],
      recommendedLearningResources: ['Internet of Things: A Hands-On Approach by Bahga & Madisetti', 'TinyML by Pete Warden & Daniel Situnayake'],
      relatedBranches: ['ECE', 'CSE', 'Mechatronics', 'EEE'],
      mathRequirement: 'Moderate',
      codingRequirement: 'High',
      isPopular: true,
      isEmerging: true,
    ),

    // 39. Renewable Energy Engineering
    BranchModel(
      id: 'renewable_energy',
      name: 'Renewable Energy Engineering',
      shortName: 'Renewable',
      category: 'Specialized engineering',
      description: 'Specializes in the design, efficiency optimization, grid integration, and economics of clean energy technologies including solar photovoltaic, wind, green hydrogen, and battery storage.',
      whatYouStudy: [
        'Solar Photovoltaic Cell Physics & Solar Thermal Systems',
        'Wind Turbine Aerodynamics, Rotors & Generator Design',
        'Electrochemical Battery Storage (Lithium-Ion, Flow Batteries)',
        'Green Hydrogen Production & Fuel Cell Technology',
        'Clean Energy Grid Synchronization & Net Metering'
      ],
      coreSubjects: [
        'Solar Energy Engineering',
        'Wind Energy Systems',
        'Energy Storage Technologies',
        'Power Systems & Grid Integration',
        'Energy Economics & Carbon Auditing'
      ],
      importantSkills: ['Solar PV Sizing & Layout (PVsyst)', 'Wind Resource Assessment (WAsP)', 'Battery Energy Storage System (BESS) Sizing', 'Power Grid Integration', 'Levelized Cost of Energy (LCOE) Modeling'],
      beginnerSkills: ['Solar Irradiance Calculations', 'Basic Photovoltaic Cell Function', 'Wind Speed Measurement', 'Basic Electrical DC/AC Conversion'],
      intermediateSkills: ['PVsyst Solar Farm Shading & Yield Simulation', 'Inverter Sizing & Maximum Power Point Tracking (MPPT)', 'Wind Turbine Blade Pitch Control', 'Battery State-of-Charge (SoC) Estimation'],
      advancedSkills: ['Utility-Scale Battery Energy Storage System (BESS) Integration', 'Green Hydrogen Proton Exchange Membrane (PEM) Electrolyzer Modeling', 'Power Grid Stability Under High Renewable Penetration', 'Renewable Energy Power Purchase Agreement (PPA) Structuring'],
      programmingLanguages: ['MATLAB', 'Python'],
      softwareTools: ['PVsyst', 'HOMER Pro', 'MATLAB/Simulink', 'WAsP', 'AutoCAD'],
      careerDomains: ['Utility-Scale Solar Parks', 'Offshore & Onshore Wind Farms', 'Battery Storage (BESS)', 'Green Hydrogen Infrastructure', 'Clean Energy Consulting'],
      careerPaths: [
        'Solar PV Design Engineer',
        'Wind Turbine Systems Specialist',
        'Battery Storage (BESS) Engineer',
        'Renewable Grid Integration Specialist',
        'Clean Energy Financial Analyst',
        'Hydrogen Fuel Cell Developer',
        'Sustainability & Carbon Auditor'
      ],
      jobRoles: ['Solar PV Design Engineer', 'Wind Turbine Specialist', 'BESS Engineer', 'Renewable Grid Specialist', 'Clean Energy Consultant'],
      industries: ['Renewable Energy Independent Power Producers (IPPs)', 'Solar Panel & Inverter Manufacturers', 'Wind Turbine OEMs (Vestas, Suzlon)', 'Clean Tech Consultancies'],
      higherStudyOptions: ['MS in Renewable Energy Engineering (Germany, Denmark, USA)', 'M.Tech in Renewable Energy Technologies', 'MBA in Energy Transition'],
      governmentPublicSector: ['Solar Energy Corporation of India (SECI)', 'National Institute of Solar Energy (NISE)', 'National Institute of Wind Energy (NIWE)', 'NTPC Renewable Energy Limited (NTPC REL)'],
      industryApplications: ['Gigawatt-scale desert solar installations, offshore wind turbine fields, grid-scale battery storage containers, and green ammonia plants.'],
      difficultyLevel: 'Intermediate',
      futureScope: 'Immense global growth driven by international net-zero carbon treaties, massive government subsidies, and renewable generation mandates.',
      salaryRange: 'Entry: Competitive; Experienced: High value in clean tech IPPs and global consultancy firms.',
      topRecruiters: ['Adani Green Energy', 'Tata Power Renewable', 'ReNew Power', 'Vestas', 'Suzlon', 'First Solar'],
      recommendedProjects: [
        'Design and Annual Yield Simulation of a 10 MW Utility Solar PV Plant in PVsyst',
        'Wind Turbine Aerodynamic Power Curve Optimization using Blade Element Theory',
        'Techno-Economic Feasibility Analysis of a Solar-Hydrogen Microgrid with HOMER'
      ],
      recommendedCertifications: ['NABCEP Certified PV Installation Professional', 'Certified Energy Manager (CEM)'],
      recommendedLearningResources: ['Renewable Energy: Physics, Engineering, Environmental Impacts by Sorensen', 'Solar Engineering of Thermal Processes by Duffie & Beckman'],
      relatedBranches: ['EEE', 'Electrical Engineering', 'Mechanical', 'Environmental'],
      mathRequirement: 'High',
      codingRequirement: 'Moderate',
      isPopular: true,
      isEmerging: true,
    ),

    // 40. Nuclear Engineering
    BranchModel(
      id: 'nuclear',
      name: 'Nuclear Engineering',
      shortName: 'Nuclear',
      category: 'Specialized engineering',
      description: 'Focuses on the fission and fusion of atomic nuclei for clean carbon-free electricity generation, medical radioisotope production, and naval propulsion.',
      whatYouStudy: [
        'Nuclear Physics & Neutron Transport Theory',
        'Nuclear Reactor Core Thermal Hydraulics & Safety Systems',
        'Radiation Shielding, Health Physics & Dosimetry',
        'Nuclear Fuel Cycle & Radioactive Waste Management',
        'Small Modular Reactors (SMRs) & Fusion Energy (ITER)'
      ],
      coreSubjects: [
        'Nuclear Reactor Physics',
        'Reactor Thermal Hydraulics',
        'Radiation Detection & Measurement',
        'Nuclear Fuel Cycles & Materials',
        'Nuclear Safety & Regulatory Frameworks'
      ],
      importantSkills: ['Neutron Transport Simulation (MCNP)', 'Reactor Thermal Hydraulics', 'Radiation Dosimetry & Shielding Design', 'Criticality Safety Analysis', 'Nuclear Plant Operation Protocol'],
      beginnerSkills: ['Radioactive Decay Equations', 'Binding Energy & Mass Defect', 'Basic Nuclear Radiation (Alpha, Beta, Gamma, Neutron)', 'Radiation Survey Meter Operation'],
      intermediateSkills: ['Neutron Diffusion Equation Solutions', 'Control Rod Worth Calculations', 'Thermal Hydraulic Heat Exchanger Sizing for Reactors', 'MCNP Monte Carlo Shielding Simulation'],
      advancedSkills: ['Pressurized Heavy Water Reactor (PHWR) Core Physics', 'Loss of Coolant Accident (LOCA) Safety Analysis', 'Fast Breeder Reactor (FBR) Sodium Coolant Dynamics', 'Small Modular Reactor (SMR) Passive Safety Modeling'],
      programmingLanguages: ['Fortran', 'Python', 'C++', 'MATLAB'],
      softwareTools: ['MCNP', 'RELAP5', 'SCALE', 'MATLAB', 'AutoCAD'],
      careerDomains: ['Commercial Nuclear Power Plants', 'Medical Radioisotopes', 'Naval Nuclear Propulsion', 'National Defense Research'],
      careerPaths: [
        'Nuclear Reactor Core Physicist',
        'Thermal Hydraulics Safety Analyst',
        'Radiation Protection Officer (RPO)',
        'Nuclear Fuel Fabrication Engineer',
        'Decommissioning & Waste Management Specialist',
        'Medical Physicist (Radiotherapy)'
      ],
      jobRoles: ['Nuclear Reactor Physicist', 'Thermal Hydraulics Safety Analyst', 'Radiation Protection Officer (RPO)', 'Nuclear Fuel Engineer'],
      industries: ['Nuclear Power Corporations', 'Radiotherapy Medical Facilities', 'Submarine Nuclear Propulsion', 'National Research Labs'],
      higherStudyOptions: ['M.Tech in Nuclear Engineering (HBNI, IIT Kanpur)', 'MS in Nuclear Engineering (USA, France)', 'PhD in Plasma Physics / Fusion Energy'],
      governmentPublicSector: ['Bhabha Atomic Research Centre (BARC OCES/DGFS via GATE)', 'Nuclear Power Corporation of India Limited (NPCIL)', 'Atomic Energy Regulatory Board (AERB)', 'Indira Gandhi Centre for Atomic Research (IGCAR)'],
      industryApplications: ['Generating baseload clean electricity (Kudankulam, Tarapur), cancer radiotherapy isotopes (Cobalt-60), and naval nuclear submarine reactors.'],
      difficultyLevel: 'Advanced',
      futureScope: 'Strong resurgence worldwide driven by Small Modular Reactors (SMRs) providing firm zero-carbon electricity, clean hydrogen heat, and fusion progress.',
      salaryRange: 'Entry: High; Experienced: Exceptional prestige and lifetime stability in nuclear agencies.',
      topRecruiters: ['NPCIL', 'BARC', 'Westinghouse Electric', 'Framatome', 'Rosatom', 'EDF Energy'],
      recommendedProjects: [
        'Monte Carlo MCNP Simulation of Radiation Shielding for a Cobalt-60 Medical Source',
        'Thermal Hydraulic Core Sizing for a 100 MW Small Modular Reactor (SMR)',
        'Reactor Point Kinetics Simulation with Delayed Neutrons in MATLAB'
      ],
      recommendedCertifications: ['AERB Certified Radiological Safety Officer (RSO)', 'ASNT Radiation Safety Certification'],
      recommendedLearningResources: ['Introduction to Nuclear Engineering by Lamarsh & Baratta', 'Nuclear Reactor Analysis by Duderstadt & Hamilton'],
      relatedBranches: ['Mechanical', 'Chemical', 'Electrical Engineering'],
      mathRequirement: 'Very High',
      codingRequirement: 'Moderate',
      isPopular: false,
      isEmerging: true,
    ),
  ];

  // --- QUERY & UTILITY METHODS ---

  static List<BranchModel> getAllBranches() => List.unmodifiable(_branches);

  static BranchModel? getBranchById(String id) {
    final clean = id.toLowerCase().trim();
    try {
      return _branches.firstWhere(
        (b) => b.id.toLowerCase() == clean || b.shortName.toLowerCase() == clean,
      );
    } catch (_) {
      return null;
    }
  }

  static BranchModel? getBranchByCode(String code) => getBranchById(code);

  static List<String> getFilterCategories() {
    return [
      'All',
      'Popular branches',
      'Emerging branches',
      'Core engineering',
      'Computer/IT',
      'Electronics',
      'Mechanical',
      'Civil',
      'Chemical/Biotech',
      'Specialized engineering',
    ];
  }

  static List<String> getDifficultyLevels() => ['All', 'Beginner', 'Intermediate', 'Advanced'];

  static List<BranchModel> searchBranches(String query) {
    if (query.trim().isEmpty) return getAllBranches();
    final q = query.toLowerCase().trim();
    return _branches.where((b) {
      return b.name.toLowerCase().contains(q) ||
          b.shortName.toLowerCase().contains(q) ||
          b.category.toLowerCase().contains(q) ||
          b.description.toLowerCase().contains(q) ||
          b.importantSkills.any((s) => s.toLowerCase().contains(q)) ||
          b.careerDomains.any((d) => d.toLowerCase().contains(q)) ||
          b.careerPaths.any((p) => p.toLowerCase().contains(q)) ||
          b.softwareTools.any((t) => t.toLowerCase().contains(q)) ||
          b.jobRoles.any((r) => r.toLowerCase().contains(q));
    }).toList();
  }

  static List<BranchModel> filterBranches({
    String? category,
    String? difficulty,
    String? query,
  }) {
    var list = getAllBranches();

    if (category != null && category != 'All' && category.isNotEmpty) {
      if (category == 'Popular branches') {
        list = list.where((b) => b.isPopular).toList();
      } else if (category == 'Emerging branches') {
        list = list.where((b) => b.isEmerging).toList();
      } else {
        list = list.where((b) => b.category.toLowerCase() == category.toLowerCase()).toList();
      }
    }

    if (difficulty != null && difficulty != 'All' && difficulty.isNotEmpty) {
      list = list.where((b) => b.difficultyLevel.toLowerCase() == difficulty.toLowerCase()).toList();
    }

    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase().trim();
      list = list.where((b) {
        return b.name.toLowerCase().contains(q) ||
            b.shortName.toLowerCase().contains(q) ||
            b.description.toLowerCase().contains(q) ||
            b.importantSkills.any((s) => s.toLowerCase().contains(q)) ||
            b.careerDomains.any((d) => d.toLowerCase().contains(q)) ||
            b.careerPaths.any((p) => p.toLowerCase().contains(q));
      }).toList();
    }

    return list;
  }

  static List<BranchModel> compareBranches(List<String> branchIds) {
    final list = <BranchModel>[];
    for (final id in branchIds) {
      final b = getBranchById(id);
      if (b != null && !list.contains(b)) {
        list.add(b);
      }
    }
    return list;
  }

  static List<Map<String, dynamic>> recommendBranches(Map<String, int> interestScores) {
    final recommendations = <Map<String, dynamic>>[];

    for (final branch in _branches) {
      int matchScore = 0;
      final reasons = <String>[];

      final prog = interestScores['programming'] ?? 0;
      final elec = interestScores['electronics'] ?? 0;
      final mech = interestScores['machines'] ?? 0;
      final civil = interestScores['infrastructure'] ?? 0;
      final bio = interestScores['biology'] ?? 0;
      final math = interestScores['math'] ?? 0;
      final rob = interestScores['robotics'] ?? 0;
      final chem = interestScores['chemical'] ?? 0;

      if (branch.category == 'Computer/IT') {
        matchScore += (prog * 3) + (math * 2);
        if (prog >= 4) reasons.add('Matches your strong passion for software, programming & algorithms.');
      } else if (branch.category == 'Emerging branches') {
        matchScore += (prog * 2) + (math * 3) + (rob * 2);
        if (math >= 4) reasons.add('Strong alignment with modern automated algorithms & advanced technology.');
      } else if (branch.category == 'Electronics') {
        matchScore += (elec * 3) + (prog * 1) + (math * 2);
        if (elec >= 4) reasons.add('Matches your interest in circuits, microcontrollers, and microchips.');
      } else if (branch.category == 'Mechanical') {
        matchScore += (mech * 3) + (rob * 2);
        if (mech >= 4) reasons.add('Aligns with your interest in physical machines, vehicles, and CAD.');
      } else if (branch.category == 'Civil') {
        matchScore += (civil * 4) + (mech * 1);
        if (civil >= 4) reasons.add('Matches your enthusiasm for buildings, bridges, and infrastructure.');
      } else if (branch.category == 'Chemical/Biotech') {
        matchScore += (chem * 3) + (bio * 3);
        if (bio >= 4 || chem >= 4) reasons.add('Connects with your interest in biological systems, healthcare, or chemical processes.');
      } else if (branch.category == 'Specialized engineering') {
        matchScore += (mech * 2) + (civil * 2) + (chem * 2);
      }

      if ((branch.id == 'robotics' || branch.id == 'mechatronics') && rob >= 4) {
        matchScore += 8;
        reasons.add('High compatibility with your passion for autonomous robots & drones.');
      }
      if (branch.id == 'aiml' && math >= 4 && prog >= 4) {
        matchScore += 8;
        reasons.add('Direct fit for neural networks, deep learning, and AI research.');
      }
      if (branch.id == 'biomedical' && bio >= 4 && elec >= 3) {
        matchScore += 8;
        reasons.add('Great cross-discipline matching medicine, biology, and electronics.');
      }

      final percentage = (matchScore * 2.8).clamp(25.0, 98.0).round();

      recommendations.add({
        'branch': branch,
        'score': percentage,
        'reasons': reasons.isNotEmpty ? reasons : ['General engineering compatibility.'],
      });
    }

    recommendations.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
    return recommendations;
  }
}
