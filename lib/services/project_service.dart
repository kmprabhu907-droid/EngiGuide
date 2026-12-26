import '../models/project_model.dart';

class ProjectService {
  // All 22 Project Categories
  static const List<String> allCategories = [
    'All',
    'Programming',
    'Web Development',
    'Mobile Development',
    'Data Science',
    'Machine Learning',
    'Artificial Intelligence',
    'Generative AI',
    'Cybersecurity',
    'Cloud',
    'DevOps',
    'Database',
    'IoT',
    'Embedded Systems',
    'Robotics',
    'Automation',
    'ECE',
    'EEE',
    'Mechanical',
    'Civil',
    'Biotechnology',
    'Data Analytics',
    'Software Engineering',
  ];

  static const List<String> difficultyLevels = [
    'All Difficulties',
    'Beginner',
    'Intermediate',
    'Advanced',
    'Expert',
  ];

  // ==========================================
  // COMPREHENSIVE PROJECT REPOSITORY
  // ==========================================
  static final List<ProjectModel> _projects = [
    // --- 1. PROGRAMMING: CLI Grade Calculator ---
    ProjectModel(
      id: 'proj_grade_calc',
      title: 'Student Grade & CGPA Calculator CLI',
      shortDescription: 'Command-line tool computing SGPA, CGPA, and conversion percentage with input validation and file exports.',
      fullDescription: 'Build an engineering calculation tool in Python/C++ implementing real grading scales, credit weighting, error handling for invalid input, and CSV export of semester marksheets.',
      category: 'Programming',
      difficulty: 'Beginner',
      estimatedTime: '8-12 Hours',
      requiredSkills: ['Python', 'Data Structures', 'File Handling'],
      recommendedSkills: ['OOP', 'Unit Testing'],
      relatedBranches: ['CSE', 'ISE', 'ECE', 'Mechanical', 'Civil'],
      relatedCareers: ['Software Developer'],
      relatedDomains: ['Software Engineering'],
      prerequisites: ['Basic Python or C++ syntax', 'Loops & Conditionals'],
      technologies: ['Python', 'C++', 'CSV Module', 'Argparse'],
      learningObjectives: [
        'Understand weighted average algorithms and GPA formulas',
        'Implement robust CLI arguments and exception handling',
        'Read and write structured marksheet records to local storage',
      ],
      features: [
        'Multi-semester course and credit input',
        'Automatic letter-grade to grade-point conversion',
        'Semester GPA and Cumulative GPA calculation',
        'Export marksheet report to CSV file',
      ],
      milestones: [
        ProjectMilestoneModel(id: 'm1', title: 'Problem Analysis', description: 'Define grade scale mapping and credit weighting formula.'),
        ProjectMilestoneModel(id: 'm2', title: 'Data Structure Setup', description: 'Create subject, course, and semester data structures.'),
        ProjectMilestoneModel(id: 'm3', title: 'CLI Input Validation', description: 'Build interactive loop with error handling for non-numeric input.'),
        ProjectMilestoneModel(id: 'm4', title: 'Math Calculation Engine', description: 'Implement Sum(Credit * Grade) / Sum(Credit) calculation.'),
        ProjectMilestoneModel(id: 'm5', title: 'CSV Report Exporter', description: 'Write formatted semester results to persistent CSV file.'),
        ProjectMilestoneModel(id: 'm6', title: 'Unit Testing', description: 'Test boundary edge cases (zero credits, negative grades).'),
        ProjectMilestoneModel(id: 'm7', title: 'Documentation & GitHub', description: 'Add README with run commands and publish to GitHub.'),
      ],
      deliverables: ['GitHub repository with clean CLI script and sample marksheet CSV.'],
      expectedOutput: 'An interactive CLI program outputting accurate CGPA summaries with exported CSV logs.',
      resources: ['https://docs.python.org/3/tutorial/inputoutput.html'],
    ),

    // --- 2. WEB DEVELOPMENT: Developer Portfolio Website ---
    ProjectModel(
      id: 'proj_portfolio_web',
      title: 'Modern Developer Portfolio Website',
      shortDescription: 'Responsive portfolio showcasing engineering projects, live demos, skills radar, and contact form.',
      fullDescription: 'Architect a high-performance personal developer website with dark/light theme switching, responsive design, project cards, and clean SEO meta tags.',
      category: 'Web Development',
      difficulty: 'Beginner',
      estimatedTime: '12-18 Hours',
      requiredSkills: ['HTML/CSS', 'JavaScript', 'Responsive Design'],
      recommendedSkills: ['Tailwind CSS', 'Git/GitHub'],
      relatedBranches: ['CSE', 'ISE', 'IT', 'AI & DS'],
      relatedCareers: ['Full-Stack Developer', 'Frontend Developer'],
      relatedDomains: ['Web Development'],
      prerequisites: ['HTML tags', 'CSS flexbox/grid', 'Basic JavaScript DOM'],
      technologies: ['HTML5', 'CSS3', 'JavaScript', 'Tailwind CSS', 'GitHub Pages'],
      learningObjectives: [
        'Master responsive mobile-first web layout techniques',
        'Implement interactive dark mode toggle using CSS variables',
        'Deploy static sites to GitHub Pages or Netlify',
      ],
      features: [
        'Hero section with animated introduction',
        'Interactive project showcase with filtering by tech stack',
        'Skills mastery indicators and timeline of education',
        'Working contact form with client-side validation',
      ],
      milestones: [
        ProjectMilestoneModel(id: 'm1', title: 'Design & Wireframing', description: 'Sketch layout wireframe for mobile and desktop screens.'),
        ProjectMilestoneModel(id: 'm2', title: 'Semantic HTML Structure', description: 'Write clean accessible semantic HTML tags.'),
        ProjectMilestoneModel(id: 'm3', title: 'CSS Styling & Themes', description: 'Implement dark/light themes with CSS custom variables.'),
        ProjectMilestoneModel(id: 'm4', title: 'JavaScript Interactivity', description: 'Add mobile drawer toggle, theme switcher, and smooth scrolling.'),
        ProjectMilestoneModel(id: 'm5', title: 'Projects Grid & Modals', description: 'Render responsive project cards with live links and modals.'),
        ProjectMilestoneModel(id: 'm6', title: 'Performance & Lighthouse Audit', description: 'Optimize image assets for 95+ Core Web Vitals score.'),
        ProjectMilestoneModel(id: 'm7', title: 'Deployment to GitHub Pages', description: 'Deploy site to public URL on GitHub Pages with custom domain.'),
      ],
      deliverables: ['Live deployed portfolio website and public GitHub repository.'],
      expectedOutput: 'A fully responsive live developer portfolio passing web accessibility standards.',
      resources: ['https://developer.mozilla.org/en-US/docs/Learn/Getting_started_with_the_web'],
    ),

    // --- 3. DATA SCIENCE: House Price Prediction Pipeline ---
    ProjectModel(
      id: 'proj_house_price',
      title: 'House Price Prediction & Feature Engineering Pipeline',
      shortDescription: 'End-to-end regression machine learning pipeline with EDA, imputation, outlier removal, and model evaluation.',
      fullDescription: 'Build an end-to-end machine learning system on housing dataset predicting real estate valuations. Execute comprehensive exploratory data analysis (EDA), engineer interaction features, train multiple regression models (Ridge, Random Forest, XGBoost), and benchmark metrics (RMSE, MAE, R²).',
      category: 'Data Science',
      difficulty: 'Intermediate',
      estimatedTime: '20-30 Hours',
      requiredSkills: ['Python', 'Pandas', 'NumPy', 'Scikit-learn', 'Data Visualization'],
      recommendedSkills: ['Matplotlib', 'Seaborn', 'Statistics'],
      relatedBranches: ['CSE', 'AI & DS', 'Data Science'],
      relatedCareers: ['Data Scientist', 'Machine Learning Engineer'],
      relatedDomains: ['Data Science & Analytics', 'Artificial Intelligence'],
      prerequisites: ['Python basics', 'Linear Algebra & Statistics', 'Pandas DataFrame manipulation'],
      technologies: ['Python', 'Jupyter', 'Pandas', 'NumPy', 'Scikit-learn', 'Matplotlib', 'Seaborn'],
      learningObjectives: [
        'Execute exploratory data analysis and correlate target features',
        'Handle missing values, skewed distributions, and categorical encodings',
        'Train regression algorithms and evaluate test set generalizations',
      ],
      features: [
        'Automated data cleaning and missing value imputation pipeline',
        'Outlier detection using Interquartile Range (IQR) method',
        'One-Hot Encoding and feature scaling via Scikit-Learn Pipeline',
        'Cross-validation model benchmarking across Linear, Ridge, and Random Forest',
      ],
      milestones: [
        ProjectMilestoneModel(id: 'm1', title: 'Dataset Acquisition', description: 'Download housing dataset (e.g. Ames Housing or Boston dataset).'),
        ProjectMilestoneModel(id: 'm2', title: 'Exploratory Data Analysis', description: 'Plot correlation heatmaps, feature histograms, and scatter matrices.'),
        ProjectMilestoneModel(id: 'm3', title: 'Data Cleaning & Preprocessing', description: 'Handle missing data, drop high-cardinality features, scale values.'),
        ProjectMilestoneModel(id: 'm4', title: 'Feature Engineering', description: 'Construct total square footage, house age, and interaction terms.'),
        ProjectMilestoneModel(id: 'm5', title: 'Model Training & Hyperparameter Tuning', description: 'Train Ridge, Lasso, Random Forest, and evaluate with 5-fold CV.'),
        ProjectMilestoneModel(id: 'm6', title: 'Evaluation & Residual Analysis', description: 'Compute RMSE, MAE, R2 scores and plot residual distribution.'),
        ProjectMilestoneModel(id: 'm7', title: 'Documentation & GitHub Release', description: 'Package into reproducible Jupyter notebook with markdown commentary.'),
      ],
      deliverables: ['Jupyter Notebook with EDA plots, trained model weights, and benchmark summary.'],
      expectedOutput: 'A trained regression pipeline achieving high R² score with documented residual plots.',
      resources: ['https://scikit-learn.org/stable/modules/linear_model.html'],
    ),

    // --- 4. MACHINE LEARNING: Email Spam Classifier ---
    ProjectModel(
      id: 'proj_spam_classifier',
      title: 'Email Spam Classification NLP Engine',
      shortDescription: 'Natural Language Processing pipeline using TF-IDF tokenization and Naive Bayes to classify incoming messages.',
      fullDescription: 'Develop an NLP text classifier identifying spam vs ham emails. Clean raw text, tokenize, remove stopwords, extract TF-IDF vector matrices, train a Multinomial Naive Bayes classifier, and export a serialized pipeline.',
      category: 'Machine Learning',
      difficulty: 'Intermediate',
      estimatedTime: '15-22 Hours',
      requiredSkills: ['Python', 'NLP', 'Scikit-learn', 'Machine Learning'],
      recommendedSkills: ['NLTK', 'Regex'],
      relatedBranches: ['CSE', 'AI & ML', 'AI & DS'],
      relatedCareers: ['Machine Learning Engineer', 'Data Scientist'],
      relatedDomains: ['Artificial Intelligence'],
      prerequisites: ['Python basics', 'Probability theory', 'Vector math'],
      technologies: ['Python', 'NLTK', 'Scikit-learn', 'Joblib', 'Streamlit'],
      learningObjectives: [
        'Implement text preprocessing: lowercasing, punctuation stripping, stemming',
        'Convert text into numerical matrices using CountVectorizer and TF-IDF',
        'Train and evaluate Naive Bayes and Support Vector Machine models',
      ],
      features: [
        'Robust regex text cleaning and lemmatization pipeline',
        'TF-IDF n-gram feature extraction',
        'Precision, Recall, F1-Score, and Confusion Matrix visualization',
        'Interactive Streamlit web demo for real-time text classification',
      ],
      milestones: [
        ProjectMilestoneModel(id: 'm1', title: 'Dataset Ingestion', description: 'Load SMS/Email spam dataset and verify label balance.'),
        ProjectMilestoneModel(id: 'm2', title: 'Text Preprocessing', description: 'Apply tokenization, stopword removal, and Porter stemming.'),
        ProjectMilestoneModel(id: 'm3', title: 'Feature Vectorization', description: 'Fit TF-IDF vectorizer on training split and transform test split.'),
        ProjectMilestoneModel(id: 'm4', title: 'Classifier Training', description: 'Train MultinomialNB and SGDClassifier algorithms.'),
        ProjectMilestoneModel(id: 'm5', title: 'Model Evaluation', description: 'Plot confusion matrix and benchmark 95%+ precision on spam class.'),
        ProjectMilestoneModel(id: 'm6', title: 'Interactive Web UI', description: 'Build lightweight Streamlit interface for live text input testing.'),
        ProjectMilestoneModel(id: 'm7', title: 'Code Repository & README', description: 'Publish to GitHub with installation steps and model explanations.'),
      ],
      deliverables: ['GitHub repository containing preprocessing scripts, model pickle file, and Streamlit demo.'],
      expectedOutput: 'A working NLP classification engine accurately categorizing text inputs with live confidence scores.',
      resources: ['https://scikit-learn.org/stable/modules/feature_extraction.html#text-feature-extraction'],
    ),

    // --- 5. GENERATIVE AI: RAG Document Q&A Assistant ---
    ProjectModel(
      id: 'proj_rag_assistant',
      title: 'Retrieval-Augmented Generation (RAG) Document Assistant',
      shortDescription: 'AI assistant using vector embeddings and LLM contextual retrieval to answer questions over PDF documents.',
      fullDescription: 'Construct a production-style RAG pipeline capable of ingesting PDF textbooks or engineering documentation, chunking text, computing dense vector embeddings, storing in a vector store, and retrieving grounded context to generate cited answers.',
      category: 'Generative AI',
      difficulty: 'Advanced',
      estimatedTime: '25-35 Hours',
      requiredSkills: ['Python', 'Generative AI', 'Vector Databases', 'Prompt Engineering'],
      recommendedSkills: ['LangChain', 'OpenAI / Gemini API', 'FastAPI'],
      relatedBranches: ['CSE', 'AI & ML', 'AI & DS'],
      relatedCareers: ['AI Engineer', 'Machine Learning Engineer'],
      relatedDomains: ['Artificial Intelligence', 'Software Engineering'],
      prerequisites: ['Python intermediate', 'Basic understanding of LLMs and embeddings'],
      technologies: ['Python', 'LangChain', 'ChromaDB', 'Gemini / OpenAI API', 'FastAPI'],
      learningObjectives: [
        'Understand semantic search vs keyword search principles',
        'Implement recursive character chunking and overlap strategies',
        'Construct prompt templates grounding answers strictly in retrieved context',
      ],
      features: [
        'PDF and markdown file text extraction and chunking',
        'Dense vector embeddings generation using state-of-the-art embedding models',
        'Vector similarity search with cosine distance filtering',
        'Hallucination prevention guardrails citing exact source page numbers',
      ],
      milestones: [
        ProjectMilestoneModel(id: 'm1', title: 'Architecture Planning', description: 'Design chunking strategy, vector store choice, and API workflow.'),
        ProjectMilestoneModel(id: 'm2', title: 'Document Parsing & Chunking', description: 'Extract text from PDFs with LangChain PyPDF loader and recursive splitter.'),
        ProjectMilestoneModel(id: 'm3', title: 'Embedding Computation', description: 'Generate vector embeddings and persist inside ChromaDB vector store.'),
        ProjectMilestoneModel(id: 'm4', title: 'Similarity Retrieval', description: 'Query ChromaDB with user questions to retrieve top-k relevant chunks.'),
        ProjectMilestoneModel(id: 'm5', title: 'Prompt Augmentation', description: 'Construct grounded prompt injecting context chunks into LLM prompt.'),
        ProjectMilestoneModel(id: 'm6', title: 'FastAPI Backend Endpoint', description: 'Expose POST /api/chat endpoint returning answers and source citations.'),
        ProjectMilestoneModel(id: 'm7', title: 'Testing & Documentation', description: 'Run test queries, benchmark retrieval latency, and document in README.'),
      ],
      deliverables: ['GitHub repository with FastAPI backend, vector database script, and sample document test suite.'],
      expectedOutput: 'An operational RAG pipeline answering questions strictly based on user-supplied PDF documents with citations.',
      resources: ['https://python.langchain.com/docs/tutorials/rag/'],
    ),

    // --- 6. MOBILE DEVELOPMENT: EngiGuide Student Companion App ---
    ProjectModel(
      id: 'proj_engiguide_app',
      title: 'EngiGuide Engineering Student Portal App',
      shortDescription: 'Cross-platform mobile application featuring GPA calculator, attendance tracker, and offline resource cache.',
      fullDescription: 'Architect a Flutter multi-screen utility app for engineering students. Implement Provider state management, local device persistence, responsive Material 3 UI, and offline-first data caching.',
      category: 'Mobile Development',
      difficulty: 'Intermediate',
      estimatedTime: '25-35 Hours',
      requiredSkills: ['Flutter', 'Dart', 'State Management', 'Mobile App Development'],
      recommendedSkills: ['Material 3', 'Firebase', 'Clean Architecture'],
      relatedBranches: ['CSE', 'ISE', 'IT', 'ECE'],
      relatedCareers: ['Mobile App Developer', 'Software Developer'],
      relatedDomains: ['Mobile Development'],
      prerequisites: ['Dart programming syntax', 'Flutter Widget tree basics'],
      technologies: ['Dart', 'Flutter', 'Provider', 'SharedPreferences', 'Material 3'],
      learningObjectives: [
        'Build structured layered Flutter architectures (UI, Logic, Model)',
        'Manage app state and notify listeners using ChangeNotifier Provider',
        'Persist user data locally across device restarts using SharedPreferences',
      ],
      features: [
        'Responsive bottom navigation shell with 4 primary feature screens',
        'SGPA/CGPA percentage calculator with dynamic course adding',
        'Target attendance tracker estimating classes safe to miss or needed',
        'Dark mode and light mode theme switcher with persistent preference',
      ],
      milestones: [
        ProjectMilestoneModel(id: 'm1', title: 'Project Scaffold', description: 'Setup Flutter project structure with app theme and typography tokens.'),
        ProjectMilestoneModel(id: 'm2', title: 'State Management Setup', description: 'Implement Providers for CGPA math, attendance, and theme.'),
        ProjectMilestoneModel(id: 'm3', title: 'CGPA Calculator UI', description: 'Build dynamic list of courses, credits, and grade inputs.'),
        ProjectMilestoneModel(id: 'm4', title: 'Attendance Tracker UI', description: 'Build interactive sliders and percentage status indicators.'),
        ProjectMilestoneModel(id: 'm5', title: 'Local Data Persistence', description: 'Save user input and marksheet items to SharedPreferences.'),
        ProjectMilestoneModel(id: 'm6', title: 'Unit & Widget Testing', description: 'Write automated unit tests verifying mathematical formulas.'),
        ProjectMilestoneModel(id: 'm7', title: 'Release Build & APK', description: 'Compile release APK with ProGuard rules and publish code on GitHub.'),
      ],
      deliverables: ['Flutter source code repository with clean architecture and compiled release APK.'],
      expectedOutput: 'A fully functional Android/iOS mobile application with offline persistence.',
      resources: ['https://docs.flutter.dev/get-started/codelab'],
    ),

    // --- 7. CLOUD & DEVOPS: Containerized Microservice & CI/CD Pipeline ---
    ProjectModel(
      id: 'proj_docker_app',
      title: 'Containerized Microservice Web App with Automated CI/CD',
      shortDescription: 'Multi-container web application with Docker multi-stage builds, Docker Compose, and GitHub Actions automated pipeline.',
      fullDescription: 'Containerize a web backend and PostgreSQL database using Docker multi-stage builds to minimize image sizes. Orchestrate using Docker Compose and automate linting, testing, and container registry publishing with GitHub Actions.',
      category: 'Cloud',
      difficulty: 'Intermediate',
      estimatedTime: '15-25 Hours',
      requiredSkills: ['Docker', 'Linux', 'CI/CD', 'Git/GitHub'],
      recommendedSkills: ['DevOps', 'PostgreSQL'],
      relatedBranches: ['CSE', 'ISE', 'IT'],
      relatedCareers: ['DevOps Engineer', 'Cloud Engineer', 'Backend Developer'],
      relatedDomains: ['Cloud Computing', 'Software Engineering'],
      prerequisites: ['Linux command line', 'Basic web server concept', 'Git branching'],
      technologies: ['Docker', 'Docker Compose', 'GitHub Actions', 'Node.js / Python', 'PostgreSQL'],
      learningObjectives: [
        'Write production Dockerfiles using multi-stage compilation',
        'Configure network isolation and volume persistence in Docker Compose',
        'Write GitHub Actions YAML workflows running automated tests on pull requests',
      ],
      features: [
        'Optimized Alpine Linux multi-stage container build under 150MB',
        'Docker Compose setup connecting backend API to PostgreSQL database',
        'Automated GitHub Actions CI workflow triggered on every git push',
        'Health check endpoints and environment variable configuration',
      ],
      milestones: [
        ProjectMilestoneModel(id: 'm1', title: 'App Implementation', description: 'Build lightweight REST API with database CRUD endpoints.'),
        ProjectMilestoneModel(id: 'm2', title: 'Dockerfile Creation', description: 'Write multi-stage Dockerfile separating build and runtime layers.'),
        ProjectMilestoneModel(id: 'm3', title: 'Docker Compose Setup', description: 'Configure docker-compose.yml for API, database, and volume mapping.'),
        ProjectMilestoneModel(id: 'm4', title: 'Local Testing', description: 'Test container start, database migration, and inter-service networking.'),
        ProjectMilestoneModel(id: 'm5', title: 'GitHub Actions Workflow', description: 'Create .github/workflows/ci.yml running lint and unit tests.'),
        ProjectMilestoneModel(id: 'm6', title: 'Container Registry Push', description: 'Build and push versioned images to GitHub Container Registry (GHCR).'),
        ProjectMilestoneModel(id: 'm7', title: 'Documentation & Architecture', description: 'Document deployment commands and architecture in README.'),
      ],
      deliverables: ['GitHub repository with Dockerfile, docker-compose.yml, CI workflow, and documentation.'],
      expectedOutput: 'A fully automated pipeline where code pushes trigger container builds and test suites.',
      resources: ['https://docs.docker.com/get-started/'],
    ),

    // --- 8. CYBERSECURITY: Network Packet Sniffer & Traffic Analyzer ---
    ProjectModel(
      id: 'proj_network_sniffer',
      title: 'Real-Time Network Packet Sniffer & Protocol Analyzer',
      shortDescription: 'Python network inspection tool capturing live TCP/UDP packets, extracting headers, and alerting on anomalies.',
      fullDescription: 'Build an educational network traffic monitoring program using Python raw sockets or Scapy. Capture live packets across local network interfaces, parse Ethernet, IP, TCP, and UDP headers, calculate packet velocity, and detect SYN-flood anomalies.',
      category: 'Cybersecurity',
      difficulty: 'Intermediate',
      estimatedTime: '18-25 Hours',
      requiredSkills: ['Python', 'Computer Networks', 'Cybersecurity', 'Linux'],
      recommendedSkills: ['Wireshark', 'Socket Programming'],
      relatedBranches: ['CSE', 'Cyber Security', 'IT'],
      relatedCareers: ['Cybersecurity Analyst', 'Network Security Engineer'],
      relatedDomains: ['Cybersecurity', 'Computer Systems & Networks'],
      prerequisites: ['TCP/IP protocol stack', 'OSI layers', 'Python syntax'],
      technologies: ['Python', 'Scapy', 'Raw Sockets', 'Wireshark', 'Matplotlib'],
      learningObjectives: [
        'Understand binary protocol packet structure and header byte offsets',
        'Capture and dissect live packets on network interfaces',
        'Identify common port scanning patterns and flag unusual traffic bursts',
      ],
      features: [
        'Live packet capture with BPF (Berkeley Packet Filter) syntax filtering',
        'Header parsing: IP Source/Destination, Ports, TTL, Sequence numbers',
        'Statistical summary of top protocols and talkative IP addresses',
        'Anomaly detector alerting on rapid SYN packets without ACK responses',
      ],
      milestones: [
        ProjectMilestoneModel(id: 'm1', title: 'Socket Architecture', description: 'Study packet structure and configure administrative capture permissions.'),
        ProjectMilestoneModel(id: 'm2', title: 'Live Sniffer Setup', description: 'Implement basic packet listener using Python Scapy library.'),
        ProjectMilestoneModel(id: 'm3', title: 'Header Dissection Engine', description: 'Extract IP addresses, protocols (TCP/UDP/ICMP), and payload sizes.'),
        ProjectMilestoneModel(id: 'm4', title: 'Protocol Filter Implementation', description: 'Allow users to filter traffic by port number, host, or protocol.'),
        ProjectMilestoneModel(id: 'm5', title: 'Anomaly Detection Logic', description: 'Implement sliding-window detection for potential port scan behavior.'),
        ProjectMilestoneModel(id: 'm6', title: 'CLI Dashboard & Logs', description: 'Format real-time terminal output with colored alerts and PCAP file export.'),
        ProjectMilestoneModel(id: 'm7', title: 'Ethics & Safety Documentation', description: 'Add README with educational disclaimer, permissions guide, and Wireshark verification.'),
      ],
      deliverables: ['Python script repository with PCAP parsing examples and network security documentation.'],
      expectedOutput: 'An operational CLI network monitoring tool parsing live packets and generating traffic reports.',
      resources: ['https://scapy.readthedocs.io/en/latest/introduction.html'],
    ),

    // --- 9. IOT & EMBEDDED: ESP32 Smart Environmental Telemetry Node ---
    ProjectModel(
      id: 'proj_esp32_iot',
      title: 'ESP32 Smart Environmental Telemetry & MQTT Node',
      shortDescription: 'IoT embedded sensor station reading temperature, humidity, and air quality, transmitting data via MQTT protocol.',
      fullDescription: 'Design an embedded IoT telemetry node using an ESP32 microcontroller connected to DHT22/BME280 sensors. Read analog and digital sensor telemetry, serialize to JSON, and transmit over Wi-Fi using MQTT protocol to an IoT cloud dashboard.',
      category: 'IoT',
      difficulty: 'Intermediate',
      estimatedTime: '18-26 Hours',
      requiredSkills: ['Embedded C/C++', 'Microcontrollers', 'IoT', 'C/C++'],
      recommendedSkills: ['MQTT', 'Circuit Design', 'Arduino IDE / ESP-IDF'],
      relatedBranches: ['ECE', 'EEE', 'CSE', 'Instrumentation'],
      relatedCareers: ['IoT Engineer', 'Embedded Systems Engineer'],
      relatedDomains: ['IoT & Embedded Systems', 'Hardware & Semiconductor'],
      prerequisites: ['Basic C/C++', 'Ohm\'s Law & Breadboard wiring', 'Microcontroller basics'],
      technologies: ['ESP32', 'C++', 'Arduino IDE / PlatformIO', 'MQTT', 'DHT22 Sensor'],
      learningObjectives: [
        'Interface digital and I2C/SPI sensors with microcontrollers',
        'Handle Wi-Fi reconnection routines and non-blocking sensor reading',
        'Publish lightweight telemetry using MQTT publish/subscribe model',
      ],
      features: [
        'Sensor reading with outlier smoothing algorithm',
        'Automatic Wi-Fi auto-reconnect and watchdog timer recovery',
        'Publishing structured JSON payloads to MQTT broker (e.g. HiveMQ / Mosquitto)',
        'Low-power deep sleep mode for extended battery operation',
      ],
      milestones: [
        ProjectMilestoneModel(id: 'm1', title: 'Circuit Schematics', description: 'Design wiring diagram connecting ESP32 to DHT22/BME280 on breadboard.'),
        ProjectMilestoneModel(id: 'm2', title: 'Sensor Driver Code', description: 'Write non-blocking C++ code reading temperature and humidity values.'),
        ProjectMilestoneModel(id: 'm3', title: 'Wi-Fi Connection Manager', description: 'Implement robust Wi-Fi connection handling with status LED indicators.'),
        ProjectMilestoneModel(id: 'm4', title: 'MQTT Broker Integration', description: 'Establish secure MQTT client connection and publish sensor payloads.'),
        ProjectMilestoneModel(id: 'm5', title: 'Telemetry Visualization', description: 'Subscribe to MQTT topic and visualize live graphs on dashboard.'),
        ProjectMilestoneModel(id: 'm6', title: 'Deep Sleep Optimization', description: 'Program ESP32 timer wakeup to reduce idle current consumption.'),
        ProjectMilestoneModel(id: 'm7', title: 'Repository & Schematics', description: 'Upload code, circuit diagrams, and parts list to GitHub.'),
      ],
      deliverables: ['GitHub repository with C++ firmware code, schematic diagrams, and serial monitor logs.'],
      expectedOutput: 'A working ESP32 microcontroller continuously publishing accurate sensor readings over Wi-Fi.',
      resources: ['https://randomnerdtutorials.com/esp32-mqtt-publish-subscribe-arduino-ide/'],
    ),

    // --- 10. ROBOTICS & AUTOMATION: Autonomous Line Following Robot ---
    ProjectModel(
      id: 'proj_robot_line',
      title: 'Autonomous Line Following Robot with PID Control',
      shortDescription: 'Robotics platform utilizing an array of infrared reflectance sensors and PID feedback control for smooth line tracking.',
      fullDescription: 'Build an autonomous mobile robot chassis using an Arduino or STM32 controller and an array of IR sensors. Implement a Proportional-Integral-Derivative (PID) control algorithm to adjust dual DC motor speeds via PWM, achieving stable navigation across tight curves.',
      category: 'Robotics',
      difficulty: 'Intermediate',
      estimatedTime: '20-30 Hours',
      requiredSkills: ['Robotics', 'C/C++', 'Microcontrollers', 'Control Systems'],
      recommendedSkills: ['PID Control', 'Motor Drivers'],
      relatedBranches: ['Robotics', 'ECE', 'EEE', 'Mechanical'],
      relatedCareers: ['Robotics Engineer', 'Automation Engineer'],
      relatedDomains: ['Robotics & Automation', 'Hardware & Semiconductor'],
      prerequisites: ['Basic electronics', 'C++ syntax', 'PWM motor control principles'],
      technologies: ['Arduino / STM32', 'C++', 'L298N Motor Driver', 'IR Sensor Array', 'PID Control'],
      learningObjectives: [
        'Implement closed-loop feedback systems using error calculation',
        'Tune Proportional, Integral, and Derivative (Kp, Ki, Kd) gain constants',
        'Control dual H-Bridge motor drivers using variable PWM signals',
      ],
      features: [
        '5-channel infrared sensor array reading line positions',
        'Discrete PID error computation maintaining robot center alignment',
        'Differential steering logic adjusting left and right motor RPM',
        'Emergency stop routine when robot leaves the tracking boundary',
      ],
      milestones: [
        ProjectMilestoneModel(id: 'm1', title: 'Chassis Assembly', description: 'Assemble dual-wheel robotic chassis, caster wheel, and motor drivers.'),
        ProjectMilestoneModel(id: 'm2', title: 'Sensor Calibration', description: 'Calibrate IR sensor analog/digital thresholds on white and black surfaces.'),
        ProjectMilestoneModel(id: 'm3', title: 'Motor Driver PWM Control', description: 'Write PWM motor routines controlling forward, reverse, and turning speeds.'),
        ProjectMilestoneModel(id: 'm4', title: 'PID Math Implementation', description: 'Code error formula: error = target - current position, compute output.'),
        ProjectMilestoneModel(id: 'm5', title: 'Field Tuning & Testing', description: 'Tune Kp, Ki, Kd coefficients iteratively on curvy test tracks.'),
        ProjectMilestoneModel(id: 'm6', title: 'Obstacle Detection Fallback', description: 'Add ultrasonic sensor stopping robot if obstacle detected ahead.'),
        ProjectMilestoneModel(id: 'm7', title: 'Documentation & Demo Video', description: 'Record video demo, document tuning curves, and publish to GitHub.'),
      ],
      deliverables: ['GitHub repository with firmware code, schematic wiring, and video demonstration link.'],
      expectedOutput: 'An autonomous robot smoothly tracking complex curved lines with PID-dampened steering.',
      resources: ['https://en.wikipedia.org/wiki/Proportional%E2%80%93integral%E2%80%93derivative_controller'],
    ),

    // --- 11. MECHANICAL: Finite Element 2D Stress Analysis Simulator ---
    ProjectModel(
      id: 'proj_fem_stress',
      title: '2D Truss Finite Element (FEA) Stress & Deformation Simulator',
      shortDescription: 'Engineering computational tool analyzing structural node displacements and internal axial stress under external loading.',
      fullDescription: 'Develop an engineering simulation program in Python implementing the Direct Stiffness Method for 2D structural trusses. Calculate element stiffness matrices, assemble the global stiffness matrix, apply boundary conditions, solve system displacements, and calculate axial stresses.',
      category: 'Mechanical',
      difficulty: 'Advanced',
      estimatedTime: '22-32 Hours',
      requiredSkills: ['Python', 'Finite Element Analysis', 'Linear Algebra', 'NumPy'],
      recommendedSkills: ['Matplotlib', 'Solid Mechanics'],
      relatedBranches: ['Mechanical', 'Civil', 'Aerospace'],
      relatedCareers: ['Structural Engineer', 'Design Engineer', 'Mechanical Engineer'],
      relatedDomains: ['Automobile & Mechanical Systems', 'Civil & Infrastructure Systems'],
      prerequisites: ['Statics and Mechanics of Materials', 'Matrix operations in Python'],
      technologies: ['Python', 'NumPy', 'SciPy', 'Matplotlib'],
      learningObjectives: [
        'Understand finite element formulation and element coordinate transformations',
        'Assemble global stiffness matrices from elemental transformation matrices',
        'Solve large linear systems [K]{u} = {F} under pinned and roller boundary constraints',
      ],
      features: [
        'User-defined truss geometry: nodes, member connectivity, and Young\'s modulus',
        'Automated local to global transformation matrix computation',
        'Linear system solver computing displacement vectors at all degrees of freedom',
        'Visual deformation plot comparing original vs deformed truss geometries',
      ],
      milestones: [
        ProjectMilestoneModel(id: 'm1', title: 'Theoretical Formulation', description: 'Review stiffness matrix equations for 2-node 2D bar elements.'),
        ProjectMilestoneModel(id: 'm2', title: 'Input Parser Setup', description: 'Create data classes for Nodes (x, y), Elements (nodes, E, A), and Loads.'),
        ProjectMilestoneModel(id: 'm3', title: 'Element Matrix Computation', description: 'Compute 4x4 local stiffness and transformation matrices for each member.'),
        ProjectMilestoneModel(id: 'm4', title: 'Global Matrix Assembly', description: 'Assemble individual member matrices into the global structural matrix [K].'),
        ProjectMilestoneModel(id: 'm5', title: 'Boundary Constraint Reduction', description: 'Apply displacement boundary conditions and solve for unknowns using NumPy.'),
        ProjectMilestoneModel(id: 'm6', title: 'Stress Calculation & Visuals', description: 'Compute tensile/compressive stresses and plot colored deformation diagrams.'),
        ProjectMilestoneModel(id: 'm7', title: 'Validation & Documentation', description: 'Validate results against standard textbook benchmark problems and upload to GitHub.'),
      ],
      deliverables: ['GitHub repository containing Python solver, Matplotlib plotting engine, and benchmark verification docs.'],
      expectedOutput: 'A verified FEA solver outputting exact member stresses and visual deformation diagrams.',
      resources: ['https://en.wikipedia.org/wiki/Direct_stiffness_method'],
    ),

    // --- 12. CIVIL: Structural Beam Deflection & Bending Moment Calculator ---
    ProjectModel(
      id: 'proj_beam_deflection',
      title: 'Structural Beam Shear Force & Bending Moment (SFD/BMD) Analyzer',
      shortDescription: 'Civil engineering analysis tool computing shear force and bending moment diagrams for simply supported and cantilever beams.',
      fullDescription: 'Build a structural mechanics tool in Python computing reactions, Shear Force Diagrams (SFD), Bending Moment Diagrams (BMD), and maximum elastic deflections for beams subject to point loads and uniformly distributed loads (UDL).',
      category: 'Civil',
      difficulty: 'Intermediate',
      estimatedTime: '15-22 Hours',
      requiredSkills: ['Python', 'Structural Analysis', 'NumPy', 'Data Visualization'],
      recommendedSkills: ['Matplotlib', 'Mechanics of Solids'],
      relatedBranches: ['Civil', 'Mechanical'],
      relatedCareers: ['Structural Engineer', 'Civil Engineer'],
      relatedDomains: ['Civil & Infrastructure Systems'],
      prerequisites: ['Engineering Mechanics', 'Bending moments & Shear stress principles'],
      technologies: ['Python', 'NumPy', 'Matplotlib'],
      learningObjectives: [
        'Solve static equilibrium equations for support reactions',
        'Construct continuous shear and bending moment functions across beam spans',
        'Plot engineering-grade SFD and BMD diagrams with critical max/min values labeled',
      ],
      features: [
        'Support for simply supported, cantilever, and overhanging beam conditions',
        'Handles combinations of point loads, uniformly distributed loads (UDL), and moments',
        'Calculates points of contraflexure and location of maximum bending moment',
        'Interactive Matplotlib plots displaying beam diagram, SFD, and BMD aligned vertically',
      ],
      milestones: [
        ProjectMilestoneModel(id: 'm1', title: 'Equilibrium Formulation', description: 'Formulate static equilibrium equations (Sigma Fy = 0, Sigma M = 0).'),
        ProjectMilestoneModel(id: 'm2', title: 'Reaction Calculation Engine', description: 'Write functions computing reaction forces at pinned and roller supports.'),
        ProjectMilestoneModel(id: 'm3', title: 'Sectional Internal Forces', description: 'Compute shear force V(x) and bending moment M(x) across discrete intervals.'),
        ProjectMilestoneModel(id: 'm4', title: 'Critical Point Detection', description: 'Locate zero-shear points and compute maximum moment and inflection points.'),
        ProjectMilestoneModel(id: 'm5', title: 'Diagram Visualization', description: 'Plot 3-panel synchronized visual showing load diagram, SFD, and BMD.'),
        ProjectMilestoneModel(id: 'm6', title: 'Test Case Verification', description: 'Verify against standard civil engineering handbook problems.'),
        ProjectMilestoneModel(id: 'm7', title: 'README & Open Source', description: 'Publish repository with sample problems and user guide.'),
      ],
      deliverables: ['Python code repository with sample beam configurations and verification outputs.'],
      expectedOutput: 'An automated tool outputting precise reaction values and publication-quality SFD/BMD diagrams.',
      resources: ['https://en.wikipedia.org/wiki/Shear_and_moment_diagram'],
    ),
  ];

  // ==========================================
  // QUERY & RECOMMENDATION METHODS
  // ==========================================

  static List<ProjectModel> getAllProjects() => List.unmodifiable(_projects);

  static ProjectModel? getProjectById(String id) {
    try {
      return _projects.firstWhere((p) => p.id == id || p.id.toLowerCase() == id.toLowerCase());
    } catch (_) {
      return null;
    }
  }

  static List<ProjectModel> searchAndFilterProjects({
    String? query,
    String? category,
    String? difficulty,
    String? branch,
    String? career,
    String? skill,
    String? sortBy = 'recommended',
  }) {
    var result = List<ProjectModel>.from(_projects);

    // 1. Text Search (title, technology, skill, career, branch, category)
    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase().trim();
      result = result.where((p) {
        return p.title.toLowerCase().contains(q) ||
            p.shortDescription.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q) ||
            p.technologies.any((t) => t.toLowerCase().contains(q)) ||
            p.requiredSkills.any((s) => s.toLowerCase().contains(q)) ||
            p.relatedBranches.any((b) => b.toLowerCase().contains(q)) ||
            p.relatedCareers.any((c) => c.toLowerCase().contains(q));
      }).toList();
    }

    // 2. Category Filter
    if (category != null && category.isNotEmpty && category != 'All') {
      result = result.where((p) => p.category.toLowerCase() == category.toLowerCase()).toList();
    }

    // 3. Difficulty Filter
    if (difficulty != null && difficulty.isNotEmpty && difficulty != 'All Difficulties' && difficulty != 'All') {
      result = result.where((p) => p.difficulty.toLowerCase() == difficulty.toLowerCase()).toList();
    }

    // 4. Branch Filter
    if (branch != null && branch.isNotEmpty && branch != 'All Branches') {
      final bClean = branch.toLowerCase();
      result = result.where((p) => p.relatedBranches.any((b) => b.toLowerCase().contains(bClean))).toList();
    }

    // 5. Career Filter
    if (career != null && career.isNotEmpty && career != 'All Careers') {
      final cClean = career.toLowerCase();
      result = result.where((p) => p.relatedCareers.any((c) => c.toLowerCase().contains(cClean))).toList();
    }

    // 6. Skill Filter
    if (skill != null && skill.isNotEmpty && skill != 'All') {
      final sClean = skill.toLowerCase();
      result = result.where((p) => p.requiredSkills.any((s) => s.toLowerCase().contains(sClean))).toList();
    }

    // 7. Sorting
    switch (sortBy) {
      case 'beginner':
        result.sort((a, b) => _difficultyWeight(a.difficulty).compareTo(_difficultyWeight(b.difficulty)));
        break;
      case 'advanced':
        result.sort((a, b) => _difficultyWeight(b.difficulty).compareTo(_difficultyWeight(a.difficulty)));
        break;
      case 'title':
        result.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'recommended':
      default:
        // Keep natural balanced ordering
        break;
    }

    return result;
  }

  static int _difficultyWeight(String diff) {
    switch (diff.toLowerCase()) {
      case 'beginner':
        return 1;
      case 'intermediate':
        return 2;
      case 'advanced':
        return 3;
      case 'expert':
        return 4;
      default:
        return 2;
    }
  }

  /// Recommends projects for a student based on their branch, career goal, and acquired skills
  static List<ProjectModel> getRecommendedProjects({
    String? branchId,
    String? careerId,
    List<String>? currentSkills,
    int limit = 5,
  }) {
    final all = List<ProjectModel>.from(_projects);
    final scored = <Map<String, dynamic>>[];

    final bClean = branchId?.toLowerCase() ?? '';
    final cClean = careerId?.toLowerCase() ?? '';
    final skillsSet = (currentSkills ?? []).map((s) => s.toLowerCase()).toSet();

    for (final p in all) {
      int score = 0;

      // Branch match
      if (bClean.isNotEmpty && p.relatedBranches.any((b) => b.toLowerCase().contains(bClean))) {
        score += 3;
      }

      // Career match
      if (cClean.isNotEmpty && p.relatedCareers.any((c) => c.toLowerCase().contains(cClean))) {
        score += 4;
      }

      // Skills match
      for (final skill in p.requiredSkills) {
        if (skillsSet.contains(skill.toLowerCase())) {
          score += 2;
        }
      }

      scored.add({'project': p, 'score': score});
    }

    scored.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));

    return scored.take(limit).map((m) => m['project'] as ProjectModel).toList();
  }
}
