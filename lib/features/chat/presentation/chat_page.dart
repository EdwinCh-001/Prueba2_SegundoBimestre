import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/press_scale.dart';
import '../../shared/domain/app_state.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({
    super.key,
    required this.appState,
    required this.currentRole,
  });

  final AppState appState;
  final String currentRole;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int _lastMessageCount = 0;
  ChatMessage? _lastMessage;

  @override
  void initState() {
    super.initState();
    _updateMessageSnapshot();
    widget.appState.addListener(_onMessagesChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToLatest());
  }

  void _onMessagesChanged() {
    if (!mounted) return;
    final messages = widget.appState.messages;
    final latestMessage = messages.isEmpty ? null : messages.last;
    if (_lastMessageCount == messages.length &&
        identical(_lastMessage, latestMessage)) {
      return;
    }
    _updateMessageSnapshot();
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToLatest());
  }

  void _updateMessageSnapshot() {
    final messages = widget.appState.messages;
    _lastMessageCount = messages.length;
    _lastMessage = messages.isEmpty ? null : messages.last;
  }

  void _scrollToLatest() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    await widget.appState.sendMessage(sender: widget.currentRole, text: text);
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onMessagesChanged);
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.appState.messages;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 64,
        titleSpacing: 12,
        title: Row(
          children: [
            PressScale(
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back, size: 20),
                label: const Text('Volver'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.deep,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ),
            const SizedBox(
              height: 28,
              child: VerticalDivider(color: AppColors.border),
            ),
            const SizedBox(width: 8),
            Text(
              'Chat',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              itemCount: messages.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final message = messages[index];
                final key = ValueKey(
                  '${message.createdAt.microsecondsSinceEpoch}-$index',
                );
                if (message.isSystem) {
                  return FadeSlideIn(
                    key: key,
                    child: Center(
                      child: Container(
                        width: MediaQuery.sizeOf(context).width * 0.86,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.systemBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.systemBorder),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: AppColors.alertAccent,
                              size: 21,
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Sistema',
                              style: TextStyle(
                                color: AppColors.ink,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              message.text,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _formatTime(message.createdAt),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                final isOwn = message.sender == widget.currentRole;
                return FadeSlideIn(
                  key: key,
                  child: Align(
                    alignment: isOwn
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 0.8,
                      ),
                      child: Column(
                        crossAxisAlignment: isOwn
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: 4,
                              left: 3,
                              right: 3,
                            ),
                            child: Text(
                              message.sender,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            decoration: BoxDecoration(
                              color: isOwn ? AppColors.deep : AppColors.soft,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(14),
                                topRight: const Radius.circular(14),
                                bottomLeft: Radius.circular(isOwn ? 14 : 4),
                                bottomRight: Radius.circular(isOwn ? 4 : 14),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    message.text,
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: isOwn
                                          ? Colors.white
                                          : AppColors.ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatTime(message.createdAt),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isOwn
                                        ? Colors.white70
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
                color: AppColors.surface,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Escribir mensaje...',
                        hintStyle: const TextStyle(
                          color: AppColors.textSecondary,
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        filled: true,
                        fillColor: AppColors.background,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.deep),
                        ),
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  PressScale(
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: IconButton(
                        onPressed: _send,
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.deep,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        icon: const Icon(Icons.send, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
