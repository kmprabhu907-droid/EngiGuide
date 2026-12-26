import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/subject_model.dart';
import '../models/quiz_model.dart';
import '../models/dsa_topic_model.dart';
import '../models/project_model.dart';
import '../models/college_model.dart';
import '../models/resume_model.dart';
import '../models/personalized_roadmap_model.dart';
import 'college_service.dart';
import 'project_service.dart';

class FirestoreService {
  late final FirebaseFirestore _db;

  FirestoreService({FirebaseFirestore? firestore}) {
    try {
      _db = firestore ?? FirebaseFirestore.instance;
    } catch (_) {
      // Allows unit testing without requiring a live Firebase app instance
    }
  }

  // Collections
  CollectionReference get usersRef => _db.collection('users');
  CollectionReference get subjectsRef => _db.collection('subjects');
  CollectionReference get quizzesRef => _db.collection('quizzes');
  CollectionReference get projectsRef => _db.collection('projects');
  CollectionReference get roadmapsRef => _db.collection('roadmaps');
  CollectionReference get collegesRef => _db.collection('colleges');
  CollectionReference get announcementsRef => _db.collection('announcements');
  CollectionReference get progressRef => _db.collection('user_progress');
  CollectionReference get bookmarksRef => _db.collection('bookmarks');
  CollectionReference get resumesRef => _db.collection('resumes');

  // --- USER PROFILE ---
  Future<void> createUserProfile(UserModel user) async {
    try {
      await usersRef.doc(user.uid).set(user.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('FirestoreService createUserProfile error: $e');
    }
  }

  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final doc = await usersRef.doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
    } catch (e) {
      debugPrint('FirestoreService getUserProfile error: $e');
    }
    return null;
  }

  Future<void> updateUserProfile(UserModel user) async {
    try {
      await usersRef.doc(user.uid).update(user.toMap());
    } catch (e) {
      debugPrint('FirestoreService updateUserProfile error: $e');
    }
  }

  // --- USER PROGRESS & STREAK SYNCHRONIZATION ---
  Future<void> saveUserProgress(String uid, Map<String, dynamic> data) async {
    try {
      await progressRef.doc(uid).set(data, SetOptions(merge: true));
    } catch (e) {
      debugPrint('FirestoreService saveUserProgress error: $e');
    }
  }

  Future<Map<String, dynamic>?> getUserProgress(String uid) async {
    try {
      final doc = await progressRef.doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return doc.data() as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('FirestoreService getUserProgress error: $e');
    }
    return null;
  }

  // --- QUIZ HISTORY ---
  Future<void> saveQuizAttempt(String uid, Map<String, dynamic> attempt) async {
    try {
      await _db.collection('quiz_history').doc(uid).collection('attempts').add({
        ...attempt,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('FirestoreService saveQuizAttempt error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getQuizHistory(String uid) async {
    try {
      final snapshot = await _db
          .collection('quiz_history')
          .doc(uid)
          .collection('attempts')
          .orderBy('timestamp', descending: true)
          .get();
      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      debugPrint('FirestoreService getQuizHistory error: $e');
      return [];
    }
  }

  // --- BOOKMARKS ---
  Future<void> saveBookmarks(String uid, List<String> bookmarkedIds) async {
    try {
      await bookmarksRef.doc(uid).set({'bookmarkedIds': bookmarkedIds}, SetOptions(merge: true));
    } catch (e) {
      debugPrint('FirestoreService saveBookmarks error: $e');
    }
  }

  Future<List<String>> getBookmarks(String uid) async {
    try {
      final doc = await bookmarksRef.doc(uid).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data() as Map<String, dynamic>;
        return List<String>.from(data['bookmarkedIds'] ?? []);
      }
    } catch (e) {
      debugPrint('FirestoreService getBookmarks error: $e');
    }
    return [];
  }

  // --- RESUME DATA SYNCHRONIZATION ---
  Future<void> saveResumeData(String uid, ResumeModel resume) async {
    try {
      await resumesRef.doc(uid).set(resume.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('FirestoreService saveResumeData error: $e');
    }
  }

  Future<ResumeModel?> getResumeData(String uid) async {
    try {
      final doc = await resumesRef.doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return ResumeModel.fromMap(doc.data() as Map<String, dynamic>);
      }
    } catch (e) {
      debugPrint('FirestoreService getResumeData error: $e');
    }
    return null;
  }

  // --- MOCK / INITIAL DATA PROVIDERS (GUARANTEES FUNCTIONAL EXPERIENCE) ---

  List<SubjectModel> getMockSubjects(String branch, int semester) {
    return [
      SubjectModel(
        id: 'sub_1',
        branch: branch,
        semester: semester,
        code: 'CS501',
        name: 'Data Structures & Algorithms',
        credits: 4,
        topics: [
          TopicModel(
            id: 'top_1',
            title: 'Arrays & Dynamic Array Memory Allocation',
            explanation:
                'Arrays store contiguous elements in memory. A dynamic array automatically resizes when capacity is exceeded by creating a new array of double size and copying elements.',
            importantConcepts: [
              'Contiguous Memory Layout',
              'O(1) Index-based Random Access',
              'O(N) Insertion/Deletion in Middle',
              'Amortized O(1) Push Back'
            ],
            practiceQuestions: [
              'How to find the duplicate number in an array of N+1 integers?',
              'Implement Kadane Algorithm for maximum subarray sum.',
              'Rotate an array by K steps to the right.'
            ],
            recommendedResources: [
              'YouTube: Abdul Bari - Array Operations & Memory',
              'GeeksforGeeks: Array Data Structure Guide',
              'LeetCode: Array Practice Problems'
            ],
          ),
          TopicModel(
            id: 'top_2',
            title: 'Singly & Doubly Linked Lists',
            explanation:
                'Linked lists contain nodes storing data and pointers to subsequent nodes. Doubly linked lists retain pointers to both next and previous nodes for bidirectional traversal.',
            importantConcepts: [
              'Pointer Manipulation & Head/Tail references',
              'O(1) Insertion/Deletion when Node Pointer is known',
              'No contiguous memory requirement',
              'Two-Pointer Technique (Fast & Slow Pointers)'
            ],
            practiceQuestions: [
              'Reverse a Singly Linked List iteratively and recursively.',
              'Detect cycle in a Linked List using Floyd Cycle Detection Algorithm.',
              'Merge two sorted linked lists into one.'
            ],
            recommendedResources: [
              'YouTube: NeetCode - Linked List Deep Dive',
              'OpenDSA: Linked Data Structures'
            ],
          ),
        ],
      ),
      SubjectModel(
        id: 'sub_2',
        branch: branch,
        semester: semester,
        code: 'CS502',
        name: 'Database Management Systems (DBMS)',
        credits: 4,
        topics: [
          TopicModel(
            id: 'top_3',
            title: 'Relational Model & SQL Normalization',
            explanation:
                'Normalization eliminates data redundancy and prevents insertion, update, and deletion anomalies. Forms include 1NF, 2NF, 3NF, and BCNF.',
            importantConcepts: [
              'Functional Dependencies & Candidate Keys',
              '1NF (Atomic Values), 2NF (Full Functional Dependency)',
              '3NF (No Transitive Dependency), BCNF (Strict 3NF)',
              'ACID Properties in Database Transactions'
            ],
            practiceQuestions: [
              'Find candidate keys given a set of functional dependencies.',
              'Normalize a table from 1NF to BCNF step by step.',
              'Write SQL queries using INNER JOIN, LEFT JOIN, and GROUP BY.'
            ],
            recommendedResources: [
              'YouTube: Gate Smashers - DBMS Normalization',
              'SQLZoo Interactive Tutorial'
            ],
          ),
        ],
      ),
      SubjectModel(
        id: 'sub_3',
        branch: branch,
        semester: semester,
        code: 'CS503',
        name: 'Operating Systems & System Architecture',
        credits: 3,
        topics: [
          TopicModel(
            id: 'top_4',
            title: 'Process Management, Threads & CPU Scheduling',
            explanation:
                'Operating Systems manage CPU execution through process state transitions, thread concurrency, context switching, and scheduling algorithms like FCFS, SJF, and Round Robin.',
            importantConcepts: [
              'Process State Diagram (New, Ready, Running, Waiting, Terminated)',
              'Preemptive vs Non-Preemptive Scheduling',
              'Race Conditions, Semaphores & Mutex Locks',
              'Deadlock Handling (Banker Algorithm)'
            ],
            practiceQuestions: [
              'Calculate average waiting time and turnaround time for Round Robin (Quantum = 2ms).',
              'Explain Producer-Consumer Problem using Semaphores.',
              'Differentiate between Multithreading and Multiprocessing.'
            ],
            recommendedResources: [
              'YouTube: NPTEL Operating Systems',
              'OS-Dev Wiki Resource'
            ],
          ),
        ],
      ),
    ];
  }

  List<DsaTopicModel> getDsaTopics() {
    return [
      DsaTopicModel(
        id: 'dsa_arrays',
        title: 'Arrays & Dynamic Arrays',
        concept:
            'Linear data structure storing elements in contiguous memory slots. Allows instant O(1) random index access.',
        algorithm:
            'Prefix Sums, Two Pointers, Sliding Window, Kadane Algorithm for maximum subarray sum.',
        timeComplexity: 'Access: O(1) | Search: O(N) | Insertion: O(N)',
        spaceComplexity: 'O(N)',
        difficulty: 'Easy',
        codeSnippets: {
          'Python': '''def max_subarray_sum(arr):
    max_so_far = arr[0]
    curr_max = arr[0]
    for i in range(1, len(arr)):
        curr_max = max(arr[i], curr_max + arr[i])
        max_so_far = max(max_so_far, curr_max)
    return max_so_far''',
          'C': '''int maxSubArray(int* nums, int numsSize) {
    int max_so_far = nums[0];
    int curr_max = nums[0];
    for(int i = 1; i < numsSize; i++) {
        curr_max = (nums[i] > curr_max + nums[i]) ? nums[i] : curr_max + nums[i];
        if(curr_max > max_so_far) max_so_far = curr_max;
    }
    return max_so_far;
}''',
          'C++': '''int maxSubArray(vector<int>& nums) {
    int max_so_far = nums[0], curr_max = nums[0];
    for(size_t i = 1; i < nums.size(); ++i) {
        curr_max = max(nums[i], curr_max + nums[i]);
        max_so_far = max(max_so_far, curr_max);
    }
    return max_so_far;
}''',
          'Java': '''public int maxSubArray(int[] nums) {
    int maxSoFar = nums[0], currMax = nums[0];
    for (int i = 1; i < nums.length; i++) {
        currMax = Math.max(nums[i], currMax + nums[i]);
        maxSoFar = Math.max(maxSoFar, currMax);
    }
    return maxSoFar;
}'''
        },
        practiceQuestions: [
          'Two Sum (LeetCode #1)',
          'Best Time to Buy and Sell Stock',
          'Contains Duplicate',
          'Product of Array Except Self'
        ],
      ),
      DsaTopicModel(
        id: 'dsa_linked_lists',
        title: 'Linked Lists',
        concept:
            'Sequential data structure composed of nodes where each node contains data and a pointer reference to the next node.',
        algorithm:
            'Fast and Slow Pointer (Tortoise & Hare), Reversing List, Cycle Detection, Merging sorted lists.',
        timeComplexity: 'Access: O(N) | Search: O(N) | Insertion at Head: O(1)',
        spaceComplexity: 'O(N)',
        difficulty: 'Medium',
        codeSnippets: {
          'Python': '''class ListNode:
    def __init__(self, val=0, next=None):
        self.val = val
        self.next = next

def reverse_list(head):
    prev, curr = None, head
    while curr:
        nxt = curr.next
        curr.next = prev
        prev = curr
        curr = nxt
    return prev''',
          'C': '''struct ListNode* reverseList(struct ListNode* head) {
    struct ListNode *prev = NULL, *curr = head, *nxt = NULL;
    while(curr != NULL) {
        nxt = curr->next;
        curr->next = prev;
        prev = curr;
        curr = nxt;
    }
    return prev;
}''',
          'C++': '''ListNode* reverseList(ListNode* head) {
    ListNode *prev = nullptr, *curr = head;
    while(curr) {
        ListNode* nxt = curr->next;
        curr->next = prev;
        prev = curr;
        curr = nxt;
    }
    return prev;
}''',
          'Java': '''public ListNode reverseList(ListNode head) {
    ListNode prev = null, curr = head;
    while (curr != null) {
        ListNode nxt = curr.next;
        curr.next = prev;
        prev = curr;
        curr = nxt;
    }
    return prev;
}'''
        },
        practiceQuestions: [
          'Reverse Linked List (LeetCode #206)',
          'Linked List Cycle Detection',
          'Merge Two Sorted Lists',
          'Remove Nth Node From End of List'
        ],
      ),
      DsaTopicModel(
        id: 'dsa_trees',
        title: 'Binary Trees & BST',
        concept:
            'Hierarchical non-linear structure with a root node and at most two child nodes (left & right). BST enforces left < root < right.',
        algorithm:
            'Inorder, Preorder, Postorder Traversal, Level Order Traversal (BFS), Height of Tree, Lowest Common Ancestor.',
        timeComplexity: 'Search BST: O(log N) average, O(N) worst case',
        spaceComplexity: 'O(H) recursion stack height',
        difficulty: 'Medium',
        codeSnippets: {
          'Python': '''def inorder_traversal(root):
    res = []
    def dfs(node):
        if not node: return
        dfs(node.left)
        res.append(node.val)
        dfs(node.right)
    dfs(root)
    return res''',
          'C': '''void inorder(struct TreeNode* root, int* arr, int* returnSize) {
    if (root == NULL) return;
    inorder(root->left, arr, returnSize);
    arr[(*returnSize)++] = root->val;
    inorder(root->right, arr, returnSize);
}''',
          'C++': '''vector<int> inorderTraversal(TreeNode* root) {
    vector<int> res;
    function<void(TreeNode*)> dfs = [&](TreeNode* node) {
        if (!node) return;
        dfs(node->left);
        res.push_back(node->val);
        dfs(node->right);
    };
    dfs(root);
    return res;
}''',
          'Java': '''public List<Integer> inorderTraversal(TreeNode root) {
    List<Integer> res = new ArrayList<>();
    helper(root, res);
    return res;
}
private void helper(TreeNode node, List<Integer> res) {
    if (node == null) return;
    helper(node.left, res);
    res.add(node.val);
    helper(node.right, res);
}'''
        },
        practiceQuestions: [
          'Maximum Depth of Binary Tree',
          'Validate Binary Search Tree',
          'Binary Tree Level Order Traversal',
          'Lowest Common Ancestor of a BST'
        ],
      ),
      DsaTopicModel(
        id: 'dsa_graphs',
        title: 'Graphs & Graph Algorithms',
        concept:
            'Collection of vertices connected by edges. Can be directed/undirected, weighted/unweighted.',
        algorithm:
            'Breadth-First Search (BFS), Depth-First Search (DFS), Dijkstra Algorithm, Topological Sort, Kruskal / Prim MST.',
        timeComplexity: 'BFS/DFS: O(V + E)',
        spaceComplexity: 'O(V + E) for adjacency list',
        difficulty: 'Hard',
        codeSnippets: {
          'Python': '''from collections import deque
def bfs(graph, start):
    visited = {start}
    queue = deque([start])
    while queue:
        node = queue.popleft()
        for neighbor in graph[node]:
            if neighbor not in visited:
                visited.add(neighbor)
                queue.append(neighbor)''',
          'C': '''// Adjacency Matrix BFS snippet
void bfs(int graph[V][V], int startNode) {
    int visited[V] = {0};
    int queue[V], front = 0, rear = 0;
    visited[startNode] = 1;
    queue[rear++] = startNode;
    while(front < rear) {
        int curr = queue[front++];
        for(int i = 0; i < V; i++) {
            if(graph[curr][i] == 1 && !visited[i]) {
                visited[i] = 1;
                queue[rear++] = i;
            }
        }
    }
}''',
          'C++': '''void bfs(int start, const vector<vector<int>>& adj) {
    vector<bool> visited(adj.size(), false);
    queue<int> q;
    visited[start] = true;
    q.push(start);
    while(!q.empty()) {
        int u = q.front(); q.pop();
        for(int v : adj[u]) {
            if(!visited[v]) {
                visited[v] = true;
                q.push(v);
            }
        }
    }
}''',
          'Java': '''public void bfs(int start, List<List<Integer>> adj) {
    boolean[] visited = new boolean[adj.size()];
    Queue<Integer> q = new LinkedList<>();
    visited[start] = true;
    q.add(start);
    while(!q.isEmpty()) {
        int curr = q.poll();
        for(int nbr : adj.get(curr)) {
            if(!visited[nbr]) {
                visited[nbr] = true;
                q.add(nbr);
            }
        }
    }
}'''
        },
        practiceQuestions: [
          'Number of Islands (BFS/DFS)',
          'Course Schedule (Topological Sort)',
          'Network Delay Time (Dijkstra)',
          'Clone Graph'
        ],
      ),
      DsaTopicModel(
        id: 'dsa_dp',
        title: 'Dynamic Programming (DP)',
        concept:
            'Algorithmic technique solving complex optimization problems by breaking them into overlapping subproblems and storing subproblem results.',
        algorithm:
            'Memoization (Top-Down), Tabulation (Bottom-Up), 0/1 Knapsack, Longest Common Subsequence (LCS).',
        timeComplexity: 'Dependent on state count: O(N*W), O(N^2)',
        spaceComplexity: 'O(N) or O(N*M)',
        difficulty: 'Hard',
        codeSnippets: {
          'Python': '''def climbing_stairs(n):
    if n <= 2: return n
    dp = [0] * (n + 1)
    dp[1], dp[2] = 1, 2
    for i in range(3, n + 1):
        dp[i] = dp[i-1] + dp[i-2]
    return dp[n]''',
          'C': '''int climbStairs(int n) {
    if(n <= 2) return n;
    int prev2 = 1, prev1 = 2, curr = 0;
    for(int i = 3; i <= n; i++) {
        curr = prev1 + prev2;
        prev2 = prev1;
        prev1 = curr;
    }
    return curr;
}''',
          'C++': '''int climbStairs(int n) {
    if (n <= 2) return n;
    int a = 1, b = 2;
    for (int i = 3; i <= n; ++i) {
        int temp = a + b;
        a = b;
        b = temp;
    }
    return b;
}''',
          'Java': '''public int climbStairs(int n) {
    if (n <= 2) return n;
    int a = 1, b = 2;
    for (int i = 3; i <= n; i++) {
        int sum = a + b;
        a = b;
        b = sum;
    }
    return b;
}'''
        },
        practiceQuestions: [
          'Climbing Stairs (LeetCode #70)',
          'Coin Change Problem',
          'Longest Increasing Subsequence',
          '0/1 Knapsack Problem'
        ],
      ),
    ];
  }

  List<QuizQuestion> getMockQuizQuestions(String category) {
    return [
      QuizQuestion(
        id: 'q1',
        category: category,
        difficulty: 'Easy',
        questionText: 'What is the time complexity of searching an element in a balanced Binary Search Tree (BST)?',
        options: ['O(1)', 'O(log N)', 'O(N)', 'O(N log N)'],
        correctIndex: 1,
        explanation: 'In a balanced BST, each comparison reduces the search space by half, resulting in O(log N) time complexity.',
      ),
      QuizQuestion(
        id: 'q2',
        category: category,
        difficulty: 'Medium',
        questionText: 'Which SQL command is used to alter an existing table structure?',
        options: ['UPDATE TABLE', 'MODIFY TABLE', 'ALTER TABLE', 'CHANGE TABLE'],
        correctIndex: 2,
        explanation: 'ALTER TABLE is the standard DDL command used to add, modify, or delete columns in an existing database table.',
      ),
      QuizQuestion(
        id: 'q3',
        category: category,
        difficulty: 'Medium',
        questionText: 'In Operating Systems, what does a Page Fault signify?',
        options: [
          'A hardware memory breakdown error',
          'Accessing a page not currently residing in main memory (RAM)',
          'Illegal access to another process address space',
          'An overflow in the CPU instruction queue'
        ],
        correctIndex: 1,
        explanation: 'A Page Fault occurs when a program requests a memory page that is valid but not currently loaded into physical RAM, triggering the OS to fetch it from secondary disk storage.',
      ),
      QuizQuestion(
        id: 'q4',
        category: category,
        difficulty: 'Hard',
        questionText: 'Which algorithm is guaranteed to find the shortest path in a weighted graph without negative weight edges?',
        options: ['Depth-First Search (DFS)', 'Prim Algorithm', 'Dijkstra Algorithm', 'Kruskal Algorithm'],
        correctIndex: 2,
        explanation: 'Dijkstra algorithm uses a greedy priority queue approach to find single-source shortest paths in graphs with non-negative edge weights.',
      ),
      QuizQuestion(
        id: 'q5',
        category: category,
        difficulty: 'Easy',
        questionText: 'Which data structure follows the Last-In, First-Out (LIFO) principle?',
        options: ['Queue', 'Stack', 'Array', 'Linked List'],
        correctIndex: 1,
        explanation: 'A Stack is a LIFO data structure where elements are pushed and popped from the top.',
      ),
    ];
  }

  List<ProjectModel> getMockProjects() {
    return ProjectService.getAllProjects();
  }

  Future<List<ProjectModel>> getProjects() async {
    try {
      final snapshot = await projectsRef.get();
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs
            .map((doc) => ProjectModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList();
      }
    } catch (e) {
      debugPrint('FirestoreService getProjects error: $e');
    }
    return ProjectService.getAllProjects();
  }

  List<CollegeModel> getMockColleges() {
    return CollegeService.getAllColleges();
  }

  Future<List<CollegeModel>> getColleges() async {
    try {
      final snapshot = await collegesRef.get();
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs
            .map((doc) => CollegeModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList();
      }
    } catch (e) {
      debugPrint('FirestoreService getColleges error: $e');
    }
    return CollegeService.getAllColleges();
  }

  // --- PERSONALIZED ROADMAPS ---
  Future<void> saveUserRoadmap(String uid, PersonalizedRoadmapModel roadmap) async {
    try {
      await roadmapsRef.doc(uid).collection('personal').doc(roadmap.roadmapId).set(
        roadmap.toMap(),
        SetOptions(merge: true),
      );
      // Also update primary active pointer
      await roadmapsRef.doc(uid).set({
        'activeRoadmapId': roadmap.roadmapId,
        'updatedAt': DateTime.now().toIso8601String(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('FirestoreService saveUserRoadmap error: $e');
      rethrow;
    }
  }

  Future<PersonalizedRoadmapModel?> getUserRoadmap(String uid) async {
    try {
      final userDoc = await roadmapsRef.doc(uid).get();
      if (!userDoc.exists || userDoc.data() == null) return null;

      final data = userDoc.data() as Map<String, dynamic>;
      final activeId = data['activeRoadmapId'] as String?;
      if (activeId == null) return null;

      final roadmapDoc = await roadmapsRef.doc(uid).collection('personal').doc(activeId).get();
      if (roadmapDoc.exists && roadmapDoc.data() != null) {
        return PersonalizedRoadmapModel.fromMap(roadmapDoc.data() as Map<String, dynamic>);
      }
    } catch (e) {
      debugPrint('FirestoreService getUserRoadmap error: $e');
    }
    return null;
  }
}
