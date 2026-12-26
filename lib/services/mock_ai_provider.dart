import 'ai_provider_interface.dart';

class MockAiProvider implements AiProvider {
  @override
  Future<String> queryAi({
    required String prompt,
    required String mode,
    required String userBranch,
    required int userSemester,
    List<Map<String, String>>? history,
    String? careerGoal,
    List<String>? currentSkills,
    List<String>? completedSkills,
    String? currentRoadmapTarget,
    String? activeProject,
  }) async {
    // Simulate natural AI thinking latency
    await Future.delayed(const Duration(milliseconds: 300));

    final q = prompt.toLowerCase().trim();
    final mUpper = mode.toUpperCase();

    // 1. INFER PREVIOUS CONTEXT TOPIC FROM HISTORY
    String previousTopic = '';
    if (history != null && history.isNotEmpty) {
      for (final turn in history.reversed) {
        final content = (turn['content'] ?? '').toLowerCase();
        if (content.contains('python')) {
          previousTopic = 'python';
          break;
        } else if (content.contains('normalization') || content.contains('3nf') || content.contains('dbms') || content.contains('sql')) {
          previousTopic = 'normalization';
          break;
        } else if (content.contains('pandas') || content.contains('data science')) {
          previousTopic = 'pandas';
          break;
        } else if (content.contains('dsa') || content.contains('tree') || content.contains('graph') || content.contains('array')) {
          previousTopic = 'dsa';
          break;
        }
      }
    }

    // 2. CONTEXTUAL FOLLOW-UP INTELLIGENCE (Short follow-ups)
    if (q == 'explain loops' || (q.contains('loop') && previousTopic == 'python')) {
      return '''### 🔁 Python Loops (for & while)

In Python, loops are used to iterate over sequences (lists, tuples, strings, ranges) without requiring manual counter management.

#### 1. `for` Loop (Definite Iteration)
Used when the number of iterations is known in advance:
```python
# Iterating over a range of numbers 0 to 4
for i in range(5):
    print(f"Iteration: {i}")
```

#### 2. `while` Loop (Indefinite Iteration)
Executes as long as a Boolean condition remains `True`:
```python
count = 3
while count > 0:
    print(f"Countdown: {count}")
    count -= 1
```

**Key Tip:** Use `break` to exit prematurely, `continue` to skip to the next iteration, and Python's unique `else` clause which executes if the loop completes without encountering a `break`.''';
    }

    if (q == 'give me an example' || q == 'give an example' || q == 'example') {
      if (previousTopic == 'python' || q.contains('python')) {
        return '''### 💡 Practical Python Loop Example: Filtering Student Grades

Here is a clean Python loop iterating over a dictionary of student marks to filter passing grades (>= 40):

```python
student_marks = {
    "Aarav": 88,
    "Diya": 34,
    "Rahul": 76,
    "Ananya": 92,
    "Vikram": 39
}

passed_students = []

for student, marks in student_marks.items():
    if marks >= 40:
        passed_students.append(student)
        print(f"✅ {student} passed with {marks}%")
    else:
        print(f"❌ {student} needs revision ({marks}%)")

print("\nSummary Passed:", passed_students)
```

**Output:**
```text
✅ Aarav passed with 88%
❌ Diya needs revision (34%)
✅ Rahul passed with 76%
✅ Ananya passed with 92%
❌ Vikram needs revision (39%)

Summary Passed: ['Aarav', 'Rahul', 'Ananya']
```''';
      } else if (previousTopic == 'normalization') {
        return '''### 💡 Real-World 3NF Normalization Example

**Scenario:** University Course Registration

#### Initial Table (2NF with Transitive Dependency):
`StudentCourses(StudentID, StudentName, CourseID, DepartmentID, DepartmentHod)`
- Candidate Key: `(StudentID, CourseID)`
- Problem: `DepartmentHOD` depends on `DepartmentID`, which is NOT a candidate key (Transitive Dependency: `(StudentID, CourseID) -> DepartmentID -> DepartmentHOD`).

#### 3NF Decomposition (Eliminating Transitive Dependency):
We split the relation into two clean tables:
1. `CourseRegistration(StudentID, StudentName, CourseID, DepartmentID)`
2. `Departments(DepartmentID, DepartmentHOD)`

**Result:** Changing a Department HOD now only updates 1 row in `Departments`, preventing update anomalies across thousands of student records!''';
      }
    }

    if (q == '3nf' || q == '3nf?' || q.contains('third normal form') || (q.contains('3nf') && previousTopic == 'normalization')) {
      return '''### 🏛️ Third Normal Form (3NF)

A relation is in **Third Normal Form (3NF)** if and only if:
1. It is already in **Second Normal Form (2NF)**.
2. It contains **no transitive dependencies** for non-prime attributes.

#### Formal Condition:
For every functional dependency `X -> Y`:
- `X` is a Super Key, OR
- `Y` is a Prime Attribute (member of a candidate key).

#### Why 3NF Matters:
Transitive dependencies (where `A -> B` and `B -> C`) cause data anomalies. 3NF ensures non-key attributes depend *only* on the primary key, directly and non-transitively!''';
    }

    if (q == 'advantages?' || q == 'advantages' || q.contains('advantages of normalization')) {
      return '''### 🌟 Key Advantages of Database Normalization

1. **Elimination of Redundancy:** Prevents identical data from being duplicated across multiple tables, saving storage.
2. **Prevention of Anomalies:**
   - **Insertion Anomaly:** Allows adding an entity without requiring a dummy related record.
   - **Deletion Anomaly:** Deleting one record doesn't accidentally erase unrelated metadata.
   - **Update Anomaly:** Updating a value requires changing only a single row.
3. **Data Integrity & Consistency:** Foreign key relationships maintain relational constraints automatically.
4. **Improved Query Cache Efficiency:** Smaller, modular tables fit better in database RAM caches.''';
    }

    // 3. MINI-QUIZ ENGINE ("Quiz me")
    if (q.contains('quiz') || q.contains('test me')) {
      final topicName = previousTopic.isNotEmpty ? previousTopic.toUpperCase() : 'ENGINEERING CONCEPTS';
      return '''### 🧩 3-Question Rapid Quiz: $topicName

Test your understanding! Choose the correct answer:

---

#### Question 1 (Multiple Choice)
Which condition must be met for a relation to be in **Third Normal Form (3NF)**?
- **A)** Must contain repeating groups
- **B)** Must be in 2NF and have no transitive functional dependencies
- **C)** Must not have a primary key
- **D)** Must be denormalized for speed
*(Correct: **B**)*

---

#### Question 2 (True / False)
*In Python, variables inside a `for` loop have block scope and cannot be accessed after the loop ends.*
- **A)** True
- **B)** False
*(Correct: **B** — In Python, loops do not introduce a new local scope; loop variables remain accessible in the surrounding function scope!)*

---

#### Question 3 (Complexity Analysis)
What is the average time complexity of inserting an item into a Python list using `.append()` vs `.insert(0, val)`?
- **Answer:** `.append()` is **\$O(1)\$ amortized**, while `.insert(0, val)` is **\$O(N)\$** because all subsequent elements must be shifted in memory!''';
    }

    // 4. STUDY PLAN GENERATOR ("Create a study plan")
    if (q.contains('study plan') || q.contains('plan') || q.contains('schedule')) {
      return '''### 📅 7-Day Structured Engineering Study Plan ($userBranch - Sem $userSemester)

**Focus:** Core Conceptual Mastery & Exam Preparation
**Daily Commitment:** 2 Hours/Day

| Day | Primary Focus Area | Recommended Practice |
| :--- | :--- | :--- |
| **Day 1** | Language & Foundations | Syntax drills, OOP definitions, block diagrams |
| **Day 2** | Core Algorithms & Data Models | Implement Linear Data Structures (Arrays, Linked Lists) |
| **Day 3** | Non-Linear Structures & DB | Binary Search Trees, 1NF/2NF/3NF Normalization |
| **Day 4** | System Architecture | REST API principles, multi-tier client-server design |
| **Day 5** | Problem-Solving & Edge Cases | Solve 3 LeetCode/HackerRank easy-medium problems |
| **Day 6** | University Exam Revision | Write out 5-mark and 10-mark answers with labeled diagrams |
| **Day 7** | Mock Exam & Mini-Quiz | Timed self-assessment under 45 minutes |

> [!TIP]
> Use active recall and spaced repetition rather than passive rereading!''';
    }

    // 5. NEXT LEARNING STEP / ROADMAP AWARENESS
    if (q.contains('what next') || q.contains('what should i learn next') || q.contains('after python')) {
      return '''### 🗺️ Next Recommended Learning Milestones

Based on your engineering track (**$userBranch**) and current skill progress:

1. **Data Structures & Algorithms (DSA):**
   - Since you have programming fundamentals, master linear data structures (Stacks, Queues) and algorithmic complexity (\$O(N)\$, \$O(N \\log N)\$).
2. **Relational Database Design (SQL & PostgreSQL):**
   - Complement code logic with database modeling, ACID properties, and indexing.
3. **Hands-On Application Project:**
   - Put your knowledge into practice by starting the **Student Grade & CGPA Calculator CLI** or **Developer Portfolio Website** from the ENGIGUIDE Project Hub.

You can also launch the **Personalized Roadmap Wizard** to customize your full multi-phase curriculum!''';
    }

    // 6. 7 SPECIALIZED AI MODES HANDLING

    // --- MODE 1: DEBUG MODE ---
    if (mUpper.contains('DEBUG') || q.contains('debug') || q.contains('stack trace') || q.contains('error')) {
      return '''### 🛠️ Systematic Debugging Diagnosis

**Environment Note:** *I can analyze code logic and stack traces, but cannot execute code in this environment.*

#### 1. Problem Identification
- **Error Type:** Null Pointer / Unhandled Null Check Exception (`NoSuchMethodError`).
- **Severity:** High (causes application crash at runtime).

#### 2. Root Cause
Attempting to invoke member methods or properties on an object reference that resolved to `null` before initialization:
```dart
// ❌ Dangerous Code:
final String branchName = userProfile.branch.toUpperCase();
// Fails if userProfile is null!
```

#### 3. Recommended Fix
Use safe null-aware operators (`?.`) and fallback default values (`??`):
```dart
// ✅ Defensive Fix:
final String branchName = userProfile?.branch?.toUpperCase() ?? 'GENERAL';
```

#### 4. Explanation
The null-coalescing operator ensures that if `userProfile` is null, evaluation short-circuits gracefully without throwing an exception.

#### 5. Prevention Tip
Enable strict lint rules (`always_specify_types`, `avoid_null_checks_in_equality_operators`) and initialize models with sensible default values.''';
    }

    // --- MODE 2: CODING MODE ---
    if (mUpper.contains('CODING')) {
      return '''### 💻 Algorithm Implementation & Complexity Analysis

**Environment Note:** *I can analyze code logic and algorithms, but cannot execute code in this environment.*

Here is the clean, production-grade implementation:

```python
def find_two_sum(nums: list[int], target: int) -> list[int]:
    """
    Finds two indices in nums that add up to target.
    Utilizes a hash map for single-pass O(N) lookup.
    """
    lookup = {}
    
    for i, num in enumerate(nums):
        complement = target - num
        if complement in lookup:
            return [lookup[complement], i]
        lookup[num] = i
        
    return []
```

#### Complexity Metrics:
- **Time Complexity:** \$O(N)\$ — Single pass through the list with \$O(1)\$ hash table lookups.
- **Space Complexity:** \$O(N)\$ — Stores up to \$N\$ elements in the auxiliary dictionary.

#### Edge Cases Considered:
- Empty array or array with length < 2 (returns `[]`).
- Negative numbers and zero values.
- Duplicate numbers summing to target.''';
    }

    // --- MODE 3: EXAM MODE ---
    if (mUpper.contains('EXAM')) {
      return '''### 📝 University Academic Examination Format ($userBranch - Sem $userSemester)

**Topic:** $prompt
**Target Question Weight:** 10 Marks

#### 1. Formal Definition
Explain the fundamental operational theory and mathematical definition clearly in the opening paragraph.

#### 2. Architectural Block Diagram Description
```text
+-------------------+      Control Bus      +-------------------+
|   Input / Client  | ====================> | Processing Module |
+-------------------+                       +-------------------+
          |                                           |
          +------------ Data / Memory Bus ------------+
```
*(In your exam booklet, draw this block diagram clearly using a pencil and ruler, labeling input signals, control lines, and memory buffers).*

#### 3. Step-by-Step Working Principle
- **Phase A (Initialization):** System loads configuration parameters into registers.
- **Phase B (Execution):** State machine advances per clock cycle.
- **Phase C (Output Buffering):** Computed results written to destination addresses.

#### 4. Key Advantages & Limitations
- **Advantages:** High throughput, modular hardware architecture, deterministic latency.
- **Limitations:** Higher initial hardware cost, bounded memory capacity.

#### 5. Engineering Applications & Conclusion
Widely deployed in embedded control systems, automotive electronic control units (ECUs), and telecommunications switches.''';
    }

    // --- MODE 4: INTERVIEW MODE ---
    if (mUpper.contains('INTERVIEW')) {
      return '''### 🎯 Technical & Behavioral Interview Coach

**Interview Focus:** $prompt

#### STAR Behavioral Response Framework:
- **Situation:** *"During my 3rd semester engineering project, our team built an automated student portal..."*
- **Task:** *"We observed high database latency during concurrent mock tests, with queries taking over 1.8 seconds..."*
- **Action:** *"I profiled the slow queries, identified missing compound indices on (StudentID, TestID), and implemented Redis caching for frequently read leaderboard data..."*
- **Result:** *"Database query latency dropped by 74% to under 450ms, allowing 200 concurrent student submissions without timeouts."*

#### Recruiter Follow-up Questions to Prepare For:
1. *"What trade-offs did you consider before choosing Redis over in-memory server caching?"*
2. *"How did you handle cache invalidation when a student updated their submission?"*''';
    }

    // --- MODE 5: PROJECT MODE ---
    if (mUpper.contains('PROJECT')) {
      return '''### 🚀 Engineering Project Architecture Guide

**Project Focus:** $prompt

#### 1. System Architecture
- **Presentation Layer:** Flutter / React frontend client.
- **Business Logic Layer:** RESTful API with structured routing and middleware authentication.
- **Data Persistence:** Relational database (PostgreSQL) with ACID transaction guarantees.

#### 2. Core REST API Endpoints
- `POST /api/v1/resource` — Create new entity with JSON schema validation.
- `GET /api/v1/resource/:id` — Retrieve entity by primary key.
- `PUT /api/v1/resource/:id` — Update entity with optimistic concurrency check.
- `DELETE /api/v1/resource/:id` — Soft-delete entity record.

#### 3. Recommended GitHub README Checklist
- [ ] Project Title & 1-sentence elevator pitch.
- [ ] Architecture block diagram.
- [ ] Prerequisites & local environment setup commands.
- [ ] Automated unit test execution instructions.
- [ ] License and contributors section.''';
    }

    // --- MODE 6: CAREER MODE ---
    if (mUpper.contains('CAREER')) {
      final goal = careerGoal ?? 'Software Engineer';
      return '''### 💼 Career Intelligence & Skills Gap Analysis

**Branch:** $userBranch | **Target Career:** $goal

#### 1. Current Strengths
- Solid foundational programming skills.
- Understanding of core engineering principles and academic curriculum.

#### 2. Skills Gap to Close for Entry-Level Roles:
- **Relational Databases & SQL:** Master complex joins, window functions, and indexing.
- **Version Control & GitHub Collaboration:** Practice pull requests, code reviews, and Git rebasing.
- **Testing & Quality Assurance:** Write automated unit tests for core logic.

#### 3. Recommended Next Milestone:
Focus on the **Full-Stack / Software Engineering Roadmap** in the Career Hub and add at least two verified projects to your **Portfolio Dashboard**.''';
    }

    // --- MODE 7: STUDY MODE (Default) ---
    return '''### 📚 Concept Breakdown: $prompt

#### Level 1: Intuitive Everyday Analogy
Think of this concept like an airport baggage claim carousel. Bags arrive from incoming flights (input data), are sorted onto circular belts (processing queues), and passengers retrieve their specific tag (keyed lookup).

#### Level 2: Engineering Technical Definition
In engineering systems, **$prompt** refers to the structured methodology for organizing logic and data to maximize computational efficiency, minimize resource overhead, and maintain fault tolerance.

#### Level 3: Concrete Implementation Example
```text
Input Request ---> [ Validation Filter ] ---> [ Core Processing Engine ] ---> Formatted Response
```
- Ensures modular separation of concerns.
- Isolates unexpected errors from propagating through subsystems.

#### Level 4: Self-Check Review Question
*How does separating data validation from core computation improve software reliability?*
- **Answer:** It prevents malformed input from causing unhandled runtime exceptions inside critical business logic!''';
  }
}
