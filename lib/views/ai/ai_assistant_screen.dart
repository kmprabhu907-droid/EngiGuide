import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import '../../app/app_theme.dart';
import '../../app/constants.dart';
import '../../providers/user_provider.dart';
import '../../services/ai_assistant_service.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final AiAssistantService _aiService = AiAssistantService();
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _selectedMode = AppConstants.aiModeStudy;
  bool _isGenerating = false;
  
  List<AiChatSession> _savedSessions = [];
  AiChatSession? _currentSession;

  final List<String> _promptSuggestions = const [
    'Explain DBMS normalization with a simple real-world example.',
    'Create a 7-day study plan for my upcoming semester exams.',
    'Debug my Python code and explain how to fix null pointer errors.',
    'Give me top technical interview questions for Data Structures.',
    'Summarize key concepts in Computer Networks and Operating Systems.',
  ];

  @override
  void initState() {
    super.initState();
    _loadHistorySessions();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadHistorySessions() async {
    final sessions = await _aiService.loadSessions();
    setState(() {
      _savedSessions = sessions;
      if (_savedSessions.isNotEmpty && _currentSession == null) {
        _currentSession = _savedSessions.first;
        _selectedMode = _currentSession!.mode;
      } else if (_currentSession == null) {
        _createNewSession(switchUi: true);
      }
    });
  }

  void _createNewSession({bool switchUi = true}) {
    final newSession = AiChatSession(
      title: 'New Engineering Chat',
      timestamp: DateTime.now(),
      mode: _selectedMode,
      messages: [],
    );
    setState(() {
      if (switchUi) {
        _currentSession = newSession;
      }
    });
  }

  Future<void> _persistCurrentSession() async {
    if (_currentSession == null) return;
    
    // Auto-generate title from first user prompt if still default
    if (_currentSession!.messages.isNotEmpty && _currentSession!.title == 'New Engineering Chat') {
      final firstUserMsg = _currentSession!.messages.firstWhere(
        (m) => m.sender == 'user',
        orElse: () => _currentSession!.messages.first,
      );
      _currentSession!.title = firstUserMsg.message.length > 30
          ? '${firstUserMsg.message.substring(0, 30)}...'
          : firstUserMsg.message;
    }

    final index = _savedSessions.indexWhere((s) => s.id == _currentSession!.id);
    if (index >= 0) {
      _savedSessions[index] = _currentSession!;
    } else {
      _savedSessions.insert(0, _currentSession!);
    }

    await _aiService.saveSessions(_savedSessions);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage([String? customPrompt]) async {
    final queryText = (customPrompt ?? _inputController.text).trim();
    if (queryText.isEmpty || _isGenerating) return;

    if (customPrompt == null) {
      _inputController.clear();
    }

    final user = context.read<UserProvider>().userProfile;

    if (_currentSession == null) {
      _createNewSession();
    }

    final userMsg = AiChatMessage(
      sender: 'user',
      message: queryText,
      timestamp: DateTime.now(),
      mode: _selectedMode,
    );

    setState(() {
      _currentSession!.messages.add(userMsg);
      _isGenerating = true;
    });

    _scrollToBottom();

    // Build conversation history for memory context
    final history = _currentSession!.messages
        .where((m) => !m.isError)
        .map((m) => {
              'role': m.sender == 'user' ? 'user' : 'assistant',
              'content': m.message,
            })
        .toList();

    try {
      final aiReply = await _aiService.queryAiAssistant(
        prompt: queryText,
        mode: _selectedMode,
        userBranch: user.branch,
        userSemester: user.semester,
        history: history,
      );

      final aiMsg = AiChatMessage(
        sender: 'ai',
        message: aiReply,
        timestamp: DateTime.now(),
        mode: _selectedMode,
      );

      if (mounted) {
        setState(() {
          _currentSession!.messages.add(aiMsg);
          _isGenerating = false;
        });
        await _persistCurrentSession();
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        final errorMsg = AiChatMessage(
          sender: 'ai',
          message: '⚠️ ${e.toString().replaceAll('Exception:', '').trim()}',
          timestamp: DateTime.now(),
          mode: _selectedMode,
          isError: true,
        );
        setState(() {
          _currentSession!.messages.add(errorMsg);
          _isGenerating = false;
        });
        _scrollToBottom();
      }
    }
  }

  void _confirmNewChat() {
    if (_currentSession != null && _currentSession!.messages.isNotEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Start New Chat?'),
          content: const Text('Your current conversation will be saved in your chat history.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _createNewSession();
              },
              child: const Text('New Chat'),
            ),
          ],
        ),
      );
    } else {
      _createNewSession();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final messages = _currentSession?.messages ?? [];

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.psychology_rounded, color: AppColors.primaryBlue, size: 22),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'EngiGuide AI',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: -0.3),
                ),
                Row(
                  children: [
                    Text(
                      _selectedMode,
                      style: TextStyle(fontSize: 11, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Powered by Google Gemini',
                        style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_comment_outlined),
            tooltip: 'New Chat',
            onPressed: _confirmNewChat,
          ),
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'Chat History',
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),
      endDrawer: _buildHistoryDrawer(context),
      body: SafeArea(
        child: Column(
          children: [
            // 1. COMPACT MODE SELECTOR CHIPS
            _buildModeSelector(isDark),

            // 2. CHAT VIEWPORT / STARTING SCREEN
            Expanded(
              child: messages.isEmpty
                  ? _buildStartingScreen(isDark)
                  : ListView.builder(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                      itemCount: messages.length + (_isGenerating ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == messages.length && _isGenerating) {
                          return _buildGeneratingIndicator(isDark);
                        }
                        return _buildMessageBubble(messages[index], isDark);
                      },
                    ),
            ),

            // 3. CHAT COMPOSER
            _buildChatComposer(isDark),
          ],
        ),
      ),
    );
  }

  // --- MODE SELECTOR ---
  Widget _buildModeSelector(bool isDark) {
    final modes = [
      AppConstants.aiModeStudy,
      AppConstants.aiModeCoding,
      AppConstants.aiModeExam,
      AppConstants.aiModeInterview,
    ];

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: modes.length,
        itemBuilder: (context, index) {
          final mode = modes[index];
          final isSelected = mode == _selectedMode;
          return Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: ChoiceChip(
              label: Text(mode, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
              selected: isSelected,
              selectedColor: AppColors.primaryBlue.withValues(alpha: 0.2),
              onSelected: (selected) {
                if (selected) {
                  setState(() => _selectedMode = mode);
                }
              },
            ),
          );
        },
      ),
    );
  }

  // --- STARTING SCREEN WITH PROMPT SUGGESTIONS ---
  Widget _buildStartingScreen(bool isDark) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome_rounded, size: 48, color: AppColors.primaryBlue),
          ),
          const SizedBox(height: 16),
          const Text(
            'EngiGuide AI Companion',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: -0.4),
          ),
          const SizedBox(height: 6),
          Text(
            'Your intelligent 24/7 engineering study, coding & interview assistant.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
          ),
          const SizedBox(height: 32),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Suggested Prompts',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.5, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 12),
          Column(
            children: _promptSuggestions.map((prompt) {
              return Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _sendMessage(prompt),
                  style: OutlinedButton.styleFrom(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
                    side: BorderSide(color: isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb_outline_rounded, size: 18, color: AppColors.accentAmber),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          prompt,
                          style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : Colors.black87),
                        ),
                      ),
                      const Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.grey),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // --- MESSAGE BUBBLE RENDERING WITH MARKDOWN & CODE COPY ---
  Widget _buildMessageBubble(AiChatMessage msg, bool isDark) {
    final isUser = msg.sender == 'user';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.15),
              child: const Icon(Icons.smart_toy_rounded, size: 18, color: AppColors.primaryBlue),
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser
                    ? AppColors.primaryBlue
                    : (isDark ? AppColors.darkSurface : const Color(0xFFF1F5F9)),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                border: !isUser ? Border.all(color: isDark ? AppColors.darkSurfaceBorder : Colors.transparent) : null,
              ),
              child: isUser
                  ? Text(
                      msg.message,
                      style: const TextStyle(fontSize: 14, color: Colors.white, height: 1.4),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MarkdownBody(
                          data: msg.message,
                          selectable: true,
                          styleSheet: MarkdownStyleSheet(
                            p: TextStyle(fontSize: 14, height: 1.5, color: isDark ? Colors.white70 : Colors.black87),
                            h1: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            h2: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            h3: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            code: TextStyle(
                              backgroundColor: isDark ? Colors.black45 : Colors.black.withValues(alpha: 0.06),
                              fontFamily: 'monospace',
                              fontSize: 12.5,
                            ),
                            codeblockPadding: const EdgeInsets.all(12),
                            codeblockDecoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        if (msg.message.contains('```'))
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () {
                                  // Extract code blocks and copy
                                  final exp = RegExp(r'```(?:\w+)?\n([\s\S]*?)```');
                                  final matches = exp.allMatches(msg.message);
                                  final code = matches.map((m) => m.group(1)).join('\n\n');
                                  if (code.isNotEmpty) {
                                    Clipboard.setData(ClipboardData(text: code));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Code copied to clipboard!'), duration: Duration(seconds: 2)),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.copy_rounded, size: 14),
                                label: const Text('Copy Code', style: TextStyle(fontSize: 11)),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }

  // --- GENERATING TYPING INDICATOR ---
  Widget _buildGeneratingIndicator(bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.15),
            child: const Icon(Icons.smart_toy_rounded, size: 18, color: AppColors.primaryBlue),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryBlue),
                ),
                SizedBox(width: 10),
                Text('EngiGuide AI is thinking...', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- CHAT COMPOSER ---
  Widget _buildChatComposer(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        border: Border(top: BorderSide(color: isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _inputController,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
              decoration: InputDecoration(
                hintText: 'Ask EngiGuide AI anything...',
                hintStyle: TextStyle(fontSize: 14, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  borderSide: BorderSide(color: isDark ? AppColors.darkSurfaceBorder : AppColors.lightSurfaceBorder),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 22,
            backgroundColor: _isGenerating ? Colors.grey : AppColors.primaryBlue,
            child: IconButton(
              icon: Icon(_isGenerating ? Icons.stop_rounded : Icons.arrow_upward_rounded, color: Colors.white, size: 20),
              onPressed: _isGenerating ? () => setState(() => _isGenerating = false) : () => _sendMessage(),
            ),
          ),
        ],
      ),
    );
  }

  // --- CHAT HISTORY DRAWER ---
  Widget _buildHistoryDrawer(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Chat History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.add_rounded),
                    onPressed: () {
                      Navigator.pop(context);
                      _confirmNewChat();
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _savedSessions.isEmpty
                  ? const Center(child: Text('No saved conversations.', style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                      itemCount: _savedSessions.length,
                      itemBuilder: (context, index) {
                        final session = _savedSessions[index];
                        final isSelected = _currentSession?.id == session.id;

                        return ListTile(
                          selected: isSelected,
                          selectedTileColor: AppColors.primaryBlue.withValues(alpha: 0.12),
                          leading: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
                          title: Text(
                            session.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
                          ),
                          subtitle: Text(
                            '${session.mode} • ${session.messages.length} msgs',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (val) {
                              if (val == 'delete') {
                                setState(() {
                                  _savedSessions.removeAt(index);
                                  if (_currentSession?.id == session.id) {
                                    _currentSession = _savedSessions.isNotEmpty ? _savedSessions.first : null;
                                  }
                                });
                                _aiService.saveSessions(_savedSessions);
                              } else if (val == 'rename') {
                                _showRenameDialog(session);
                              }
                            },
                            itemBuilder: (ctx) => [
                              const PopupMenuItem(value: 'rename', child: Text('Rename')),
                              const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: Colors.red))),
                            ],
                          ),
                          onTap: () {
                            setState(() {
                              _currentSession = session;
                              _selectedMode = session.mode;
                            });
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRenameDialog(AiChatSession session) {
    final controller = TextEditingController(text: session.title);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename Conversation'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Conversation Title'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                session.title = controller.text.trim();
              });
              _persistCurrentSession();
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
