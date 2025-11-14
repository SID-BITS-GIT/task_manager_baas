import 'package:flutter/material.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import '../services/parse_service.dart';
import 'task_form_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  List<ParseObject> pendingTasks = [];
  List<ParseObject> completedTasks = [];
  bool loading = true;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  Future<void> _loadTasks() async {
    setState(() => loading = true);

    final allTasks = await ParseService.getTasks();

    pendingTasks = allTasks.where((t) {
      final c = t.get<String>('completed');
      return c == null || c == "no";
    }).toList();

    completedTasks = allTasks.where((t) {
      final c = t.get<String>('completed');
      return c == "yes";
    }).toList();

    setState(() => loading = false);
  }

  @override
  void initState() {
    super.initState();
    _loadTasks();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _controller.forward();
    });
  }

  Future<void> _logout() async {
    await ParseService.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  // ---------------------------------------------------------------------
  // GLASS CARD TEMPLATE
  // ---------------------------------------------------------------------
  Widget _glassCard({required Widget child, double padding = 18}) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withOpacity(0.12),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withOpacity(0.15),
            blurRadius: 18,
            offset: const Offset(0, 4),
          )
        ],
      ),
      padding: EdgeInsets.all(padding),
      child: child,
    );
  }

  // ---------------------------------------------------------------------
  // HEADER BAR
  // ---------------------------------------------------------------------
  Widget _headerBar() {
    return _glassCard(
      padding: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "My Tasks",
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),

          // Logout pill button
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _logout,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primary.withOpacity(.85),
                    Theme.of(context).colorScheme.secondary.withOpacity(.85),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color:
                        Theme.of(context).colorScheme.primary.withOpacity(.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: const Row(
                children: [
                  Icon(Icons.logout, color: Colors.white, size: 18),
                  SizedBox(width: 6),
                  Text(
                    "Logout",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // EMPTY STATE WIDGET
  // ---------------------------------------------------------------------
  Widget _emptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.hourglass_empty_rounded,
          size: 70,
          color: Theme.of(context).colorScheme.primary.withOpacity(.4),
        ),
        const SizedBox(height: 12),
        Text(
          "No tasks yet",
          style: TextStyle(
            fontSize: 18,
            color:
                Theme.of(context).colorScheme.onSurface.withOpacity(.7),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // PENDING TASK CARD
  // ---------------------------------------------------------------------
  Widget _pendingCard(ParseObject task) {
    return _glassCard(
      padding: 14,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          task.get<String>('title') ?? '',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
        subtitle: Text(
          task.get<String>('description') ?? '',
          style: TextStyle(
            color:
                Theme.of(context).colorScheme.onSurface.withOpacity(.65),
          ),
        ),

        // ✔ Complete + Delete buttons
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // COMPLETE BUTTON
            IconButton(
              icon: const Icon(Icons.check_circle, color: Colors.green),
              onPressed: () async {
                await ParseService.markTaskCompleted(task.objectId!);
                _loadTasks();
              },
            ),

            // DELETE BUTTON
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                await ParseService.deleteTask(task.objectId!);
                _loadTasks();
              },
            ),
          ],
        ),

        onTap: () async {
          final updated = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TaskFormScreen(task: task),
            ),
          );
          if (updated == true) _loadTasks();
        },
      ),
    );
  }

  // ---------------------------------------------------------------------
  // COMPLETED TASK CARD
  // ---------------------------------------------------------------------
  Widget _completedCard(ParseObject task) {
    return _glassCard(
      padding: 14,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          task.get<String>('title') ?? '',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.lineThrough,
            color: Colors.grey,
            fontSize: 17,
          ),
        ),
        subtitle: Text(
          task.get<String>('description') ?? '',
          style: TextStyle(
            color:
                Theme.of(context).colorScheme.onSurface.withOpacity(.5),
          ),
        ),

        // Undo completion
        trailing: IconButton(
          icon: const Icon(Icons.restart_alt, color: Colors.orange),
          onPressed: () async {
            await ParseService.markTaskIncomplete(task.objectId!);
            _loadTasks();
          },
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),

      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _headerBar(),
              const SizedBox(height: 16),

              Expanded(
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // -----------------------------
                            // PENDING TASKS
                            // -----------------------------
                            const Text(
                              "Pending Tasks",
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 10),

                            pendingTasks.isEmpty
                                ? _emptyState()
                                : ListView.separated(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: pendingTasks.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 14),
                                    itemBuilder: (context, index) =>
                                        _pendingCard(
                                            pendingTasks[index]),
                                  ),

                            const SizedBox(height: 30),

                            // -----------------------------
                            // COMPLETED TASKS
                            // -----------------------------
                            const Text(
                              "Completed Tasks",
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green),
                            ),
                            const SizedBox(height: 10),

                            completedTasks.isEmpty
                                ? const Text(
                                    "No completed tasks yet.",
                                    style:
                                        TextStyle(color: Colors.grey),
                                  )
                                : ListView.separated(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: completedTasks.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 14),
                                    itemBuilder: (context, index) =>
                                        _completedCard(
                                            completedTasks[index]),
                                  ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TaskFormScreen()),
          );
          if (result == true) _loadTasks();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
