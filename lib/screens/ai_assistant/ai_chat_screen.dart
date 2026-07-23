import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import '../../core/constants.dart';
import '../../services/supabase_service.dart';
import '../../services/ai_service.dart';
import '../../models/ai_query.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({Key? key}) : super(key: key);

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  List<AiQuery> _chatHistory = [];
  bool _isLoading = false;
  bool _isAnalyzingDoc = false;
  String? _attachedFileName;
  File? _attachedFile;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final service = Provider.of<SupabaseService>(context, listen: false);
    final history = await service.getAiQueries();
    if (mounted) {
      setState(() {
        _chatHistory = history.reversed.toList();
      });
      _scrollToBottom();
    }
  }

  Future<void> _pickDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'txt', 'png', 'jpg'],
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          _attachedFile = File(result.files.single.path!);
          _attachedFileName = result.files.single.name;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Attached: $_attachedFileName"),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      print("File picker error: $e");
    }
  }

  void _removeAttachment() {
    setState(() {
      _attachedFile = null;
      _attachedFileName = null;
    });
  }

  Future<void> _sendMessage() async {
    final queryText = _messageController.text.trim();
    if (queryText.isEmpty && _attachedFile == null) return;

    _messageController.clear();
    
    // Construct local mock user query
    final userUuid = Provider.of<SupabaseService>(context, listen: false).currentUser?.userId ?? 'anonymous';
    final userQuery = AiQuery(
      queryId: "temp-${DateTime.now().millisecondsSinceEpoch}",
      userId: userUuid,
      userQuestion: _attachedFileName != null 
          ? "$queryText (Analyzed Document: $_attachedFileName)"
          : queryText,
      suggestedDocuments: [],
      aiResponse: "",
      confidenceScore: 0.0,
      language: "en",
      queryTime: DateTime.now(),
    );

    setState(() {
      _chatHistory.add(userQuery);
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final docName = _attachedFileName;
      _attachedFileName = null;
      _attachedFile = null;

      // Call LLM Analysis Service
      final promptText = docName != null 
          ? "I am uploading a document named '$docName'. Question: $queryText"
          : queryText;

      final aiRes = await AiService.analyzeQuestion(promptText);

      // Re-fetch history to get the saved database values
      await _loadHistory();
    } catch (e) {
      print("AI query error: $e");
      setState(() {
        _isLoading = false;
      });
    }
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

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Legal Disclaimer Header
            _buildDisclaimerBanner(),

            // Chat Window List
            Expanded(
              child: _chatHistory.isEmpty && !_isLoading
                  ? _buildEmptyState()
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      itemCount: _chatHistory.length + (_isLoading ? 1 : 0),
                      itemBuilder: (context, idx) {
                        if (idx == _chatHistory.length && _isLoading) {
                          return _buildTypingIndicator();
                        }
                        final item = _chatHistory[idx];
                        return _buildChatBubble(item);
                      },
                    ),
            ),

            // Attachment Banner if file chosen
            if (_attachedFileName != null) _buildAttachmentPreview(),

            // Input Row
            _buildInputRow(),
          ],
        ),
      ),
    );
  }

  Widget _buildDisclaimerBanner() {
    return Container(
      color: AppColors.warning.withOpacity(0.08),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "Disclaimer: AI-generated information is for general informational purposes only and does not constitute legal advice. Please consult a qualified lawyer for professional legal advice.",
              style: GoogleFonts.inter(
                fontSize: 10.5,
                color: AppColors.textSecondary,
                height: 1.3,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.psychology_rounded,
                size: 48,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "How can I assist you today?",
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Ask a legal question in plain text, or upload a legal document. I will classify the case category, suggest required files, and recommend matching lawyers.",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentPreview() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppColors.border.withOpacity(0.3),
      child: Row(
        children: [
          const Icon(Icons.attachment_rounded, size: 16, color: AppColors.primaryLight),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _attachedFileName!,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.cancel_outlined, size: 18, color: Colors.red),
            onPressed: _removeAttachment,
            constraints: const BoxConstraints(),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble(AiQuery item) {
    final isUser = item.aiResponse.isEmpty && item.confidenceScore == 0.0;
    
    if (isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
            ),
          ),
          constraints: const BoxConstraints(maxWidth: 300),
          child: Text(
            item.userQuestion,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ),
      );
    }

    // AI Response Card
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 6,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header tag
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.predictedCategory ?? 'General',
                      style: GoogleFonts.outfit(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Text(
                    "Score: ${(item.confidenceScore * 100).toInt()}%",
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Question reference
              Text(
                "Q: ${item.userQuestion}",
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const Divider(height: 16),

              // AI Answer
              Text(
                item.aiResponse,
                style: GoogleFonts.inter(fontSize: 14, color: AppColors.textPrimary, height: 1.45),
              ),
              
              // Document Recommendations list
              if (item.suggestedDocuments.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  "Suggested Documents Checklist:",
                  style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 6),
                ...item.suggestedDocuments.map((doc) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3.0),
                  child: Row(
                    children: [
                      const Icon(Icons.check_box_outlined, size: 16, color: AppColors.success),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          doc,
                          style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                )).toList(),
              ],

              // Specialization and Search button
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Icon(Icons.gavel_rounded, color: AppColors.accent, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Specialist Recommended:",
                            style: GoogleFonts.inter(fontSize: 10, color: AppColors.textLight),
                          ),
                          Text(
                            item.predictedCategory != null 
                              ? "${item.predictedCategory} Advocate"
                              : "Legal Practitioner",
                            style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(80, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {
                        // Switch page index of wrapper to Lawyers (index 2)
                        // Pre-fill search filter category if needed by resetting state in wrapper
                        final wrapper = context.findAncestorStateOfType<State>();
                        if (wrapper != null && wrapper.mounted) {
                          (wrapper as dynamic).setState(() {
                            (wrapper as dynamic)._currentIndex = 2;
                          });
                        }
                      },
                      child: const Text("Find Lawyers", style: TextStyle(fontSize: 11)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary)),
            ),
            const SizedBox(width: 12),
            Text(
              "AI Assistant is analyzing query...",
              style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputRow() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          // Attachment Button
          IconButton(
            icon: const Icon(Icons.attachment_rounded, color: AppColors.textSecondary),
            onPressed: _pickDocument,
          ),
          
          // Text Input Field
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                hintText: "Describe your legal query...",
                filled: true,
                fillColor: AppColors.background,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          
          // Send Button
          IconButton(
            icon: const Icon(Icons.send_rounded, color: AppColors.primary),
            onPressed: _sendMessage,
          ),
        ],
      ),
    );
  }
}
