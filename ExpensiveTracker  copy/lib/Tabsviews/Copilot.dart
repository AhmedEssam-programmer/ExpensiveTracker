import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:expensivetracker/Classes/Plan.dart';
import 'package:expensivetracker/Classes/ProgramLists.dart';
import 'package:expensivetracker/CopilotSevice/CopilotService.dart';
import 'package:expensivetracker/CopilotSevice/FinancialContextBuilder.dart';
import 'package:expensivetracker/StateManagement/StateManagementLogic.dart';

class Copilot extends StatefulWidget {
  static const int tabIndex = 5;

  const Copilot({super.key});

  @override
  State<Copilot> createState() => _CopilotState();
}

enum _CopilotStatus {
  idle,
  checking,
  ready,
  offlineCancelled,
}

class _ChatBubbleModel {
  final String text;
  final bool isUser;
  final Map<String, dynamic>? planAction;
  final CopilotErrorKind? errorKind;
  final String? retryText;

  _ChatBubbleModel({
    required this.text,
    required this.isUser,
    this.planAction,
    this.errorKind,
    this.retryText,
  });
}

class _CopilotState extends State<Copilot> {
  TabController? _tabController;
  StreamSubscription<List<ConnectivityResult>>? _connSub;
  _CopilotStatus _status = _CopilotStatus.idle;
  bool _dialogOpen = false;

  final CopilotService _service = CopilotService();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<_ChatBubbleModel> _messages = [];
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _connSub = Connectivity().onConnectivityChanged.listen(_onConnectivityChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tc = DefaultTabController.maybeOf(context);
    if (!identical(tc, _tabController)) {
      _tabController?.removeListener(_onTabChanged);
      _tabController = tc;
      _tabController?.addListener(_onTabChanged);
      _onTabChanged();
    }
  }

  @override
  void dispose() {
    _tabController?.removeListener(_onTabChanged);
    _connSub?.cancel();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    final tc = _tabController;
    if (tc == null) return;
    if (tc.index != Copilot.tabIndex) return;
    if (tc.indexIsChanging) return;

    _ensureReady();
  }

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    final online = results.any((r) => r != ConnectivityResult.none);
    final onTab = _tabController?.index == Copilot.tabIndex;
    if (online && onTab && _status == _CopilotStatus.offlineCancelled) {
      _ensureReady();
    }
  }

  Future<void> _ensureReady() async {
    if (_status == _CopilotStatus.ready) return;
    if (_dialogOpen) return;

    setState(() => _status = _CopilotStatus.checking);

    final online = await _hasInternet();

    if (!mounted) return;

    if (online) {
      _openChat();
      return;
    }

    _dialogOpen = true;
    final again = await _showOfflineDialog();
    _dialogOpen = false;

    if (!mounted) return;

    if (again == true) {
      _ensureReady();
    } else {
      setState(() => _status = _CopilotStatus.offlineCancelled);
    }
  }

  Future<bool> _hasInternet() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return false;
    }
  }

  void _openChat() {
    _service.reset();
    _messages
      ..clear()
      ..add(_ChatBubbleModel(
        isUser: false,
        text: "Hi! I'm your finance copilot. Ask me about your spending "
            "or income, or tell me you want a new plan and I'll walk you "
            "through it step by step.",
      ));
    setState(() => _status = _CopilotStatus.ready);
  }

  Future<bool?> _showOfflineDialog() {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.wifi_off, color: Color(0xFFF59E0B), size: 36),
        title: const Text("You're offline"),
        content: const Text(
          "Copilot needs an internet connection to chat.\n\n"
              "Please turn on Wi-Fi or mobile data, then tap \"Try again\".",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text("Try again"),
          ),
        ],
      ),
    );
  }

  Future<void> _send([String? presetText]) async {
    final text = (presetText ?? _controller.text).trim();
    if (text.isEmpty || _sending) return;

    if (presetText == null) _controller.clear();

    setState(() {
      _messages.add(_ChatBubbleModel(text: text, isUser: true));
      _sending = true;
    });
    _scrollToBottom();

    try {
      final reply = await _service.send(
        text,
        systemPrompt: FinancialContextBuilder.buildSystemPrompt(),
      );
      final action = _extractPlanAction(reply);
      setState(() {
        _messages.add(_ChatBubbleModel(
          text: _stripActionBlock(reply),
          isUser: false,
          planAction: action,
        ));
        _sending = false;
      });
    } on CopilotException catch (e) {
      setState(() {
        _messages.add(_ChatBubbleModel(
          text: e.message,
          isUser: false,
          errorKind: e.kind,
          retryText: text,
        ));
        _sending = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(_ChatBubbleModel(
          text: "Unexpected error: $e",
          isUser: false,
          errorKind: CopilotErrorKind.unknown,
          retryText: text,
        ));
        _sending = false;
      });
    }
    _scrollToBottom();
  }

  Map<String, dynamic>? _extractPlanAction(String reply) {
    final match = RegExp(r'```json\s*(\{.*?\})\s*```', dotAll: true)
        .firstMatch(reply);
    if (match == null) return null;
    try {
      final data = jsonDecode(match.group(1)!) as Map<String, dynamic>;
      if (data['action'] == 'create_plan') return data;
    } catch (_) {}
    return null;
  }

  String _stripActionBlock(String reply) => reply
      .replaceAll(RegExp(r'```json\s*\{.*?\}\s*```', dotAll: true), '')
      .trim();

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _createPlanFromAction(Map<String, dynamic> data) async {
    try {
      final start = DateTime.parse(data['startDate']);
      final end = DateTime.parse(data['endDate']);
      final limit = (data['expensesLimit'] as num).toDouble();

      final overlaps = ProgramLists.plansList.any(
            (p) => start.isBefore(p.endDate) && p.startDate.isBefore(end),
      );
      if (overlaps) {
        setState(() => _messages.add(_ChatBubbleModel(
          isUser: false,
          text: "That period overlaps an existing plan, so I didn't "
              "create it. Ask for a different range.",
        )));
        return;
      }

      await context.read<StateManagementLogic>().addPlan(
        Plan(startDate: start, endDate: end, expensesLimit: limit),
      );

      if (!mounted) return;
      setState(() => _messages.add(_ChatBubbleModel(
        isUser: false,
        text: "✅ Plan created: "
            "${start.toIso8601String().substring(0, 10)} → "
            "${end.toIso8601String().substring(0, 10)}, "
            "limit \$${limit.toStringAsFixed(2)}.",
      )));
    } catch (e) {
      if (!mounted) return;
      setState(() => _messages.add(
        _ChatBubbleModel(isUser: false, text: "Failed to create plan: $e"),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_status) {
      case _CopilotStatus.ready:
        return _buildChat();
      case _CopilotStatus.offlineCancelled:
        return _buildOfflinePlaceholder();
      case _CopilotStatus.idle:
      case _CopilotStatus.checking:
        return _buildLoading();
    }
  }

  Widget _buildLoading() {
    return const Scaffold(
      backgroundColor: Color(0xFF0F172A),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF3B82F6)),
            SizedBox(height: 16),
            Text(
              "Checking connection…",
              style: TextStyle(color: Color(0xFF94A3B8)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfflinePlaceholder() {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.wifi_off,
                      color: Color(0xFFF59E0B), size: 40),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Copilot is offline",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Turn on Wi-Fi or mobile data, then tap Try again.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _ensureReady,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text("Try again"),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 22, vertical: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChat() {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length + (_sending ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i == _messages.length && _sending) {
                        return const _TypingIndicator();
                      }
                      final m = _messages[i];
                      return Column(
                        crossAxisAlignment: m.isUser
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        children: [
                          _Bubble(text: m.text, isUser: m.isUser),
                          if (m.planAction != null)
                            _PlanActionCard(
                              data: m.planAction!,
                              onCreate: () =>
                                  _createPlanFromAction(m.planAction!),
                            ),
                          if (m.errorKind != null && m.retryText != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2, bottom: 6),
                              child: Row(
                                children: [
                                  const Icon(Icons.wifi_off,
                                      size: 16, color: Color(0xFFF59E0B)),
                                  const SizedBox(width: 6),
                                  TextButton.icon(
                                    onPressed: _sending
                                        ? null
                                        : () => _send(m.retryText),
                                    icon: const Icon(Icons.refresh, size: 16),
                                    label: const Text("Retry"),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                _InputBar(
                  controller: _controller,
                  onSend: _send,
                  enabled: !_sending,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final String text;
  final bool isUser;
  const _Bubble({required this.text, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 560),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF3B82F6) : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
        ),
        child: SelectableText(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white70,
              ),
            ),
            SizedBox(width: 8),
            Text("Thinking…",
                style: TextStyle(color: Colors.white70, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool enabled;
  const _InputBar({
    required this.controller,
    required this.onSend,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: enabled,
              minLines: 1,
              maxLines: 5,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Ask about your money…",
                hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                filled: true,
                fillColor: const Color(0xFF1E293B),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: enabled ? onSend : null,
            icon: const Icon(Icons.send),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanActionCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onCreate;
  const _PlanActionCard({required this.data, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6, bottom: 8),
      padding: const EdgeInsets.all(14),
      constraints: const BoxConstraints(maxWidth: 560),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.flag_outlined, color: Color(0xFF3B82F6), size: 18),
            SizedBox(width: 6),
            Text("Suggested Plan",
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 8),
          Text("Period: ${data['startDate']} → ${data['endDate']}",
              style: const TextStyle(
                  color: Color(0xFF94A3B8), fontSize: 13)),
          Text(
            "Limit: \$${(data['expensesLimit'] as num).toStringAsFixed(2)}",
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.check, size: 16),
              label: const Text("Create Plan"),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E),
              ),
            ),
          ),
        ],
      ),
    );
  }
}