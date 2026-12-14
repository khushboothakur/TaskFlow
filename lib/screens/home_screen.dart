
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final user = FirebaseAuth.instance.currentUser;

  static const Color purple = Color(0xFF7041C5);
  static const Color darkPurple = Color(0xFF32145F);
  static const Color background = Color(0xFFF6F3FB);

  CollectionReference get tasksCollection {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('tasks');
  }

  Future<void> addTask() async {
    await showDialog(
      context: context,
      builder: (_) => _TaskDialog(
        title: 'Create New Task',
        buttonText: 'Add Task',
        onSubmit: (title) async {
          await tasksCollection.add({
            'title': title,
            'completed': false,
            'createdAt': FieldValue.serverTimestamp(),
          });
        },
      ),
    );
  }

  Future<void> editTask(String taskId, String oldTitle) async {
    await showDialog(
      context: context,
      builder: (_) => _TaskDialog(
        title: 'Edit Task',
        buttonText: 'Save Changes',
        initialTitle: oldTitle,
        onSubmit: (newTitle) async {
          await tasksCollection.doc(taskId).update({
            'title': newTitle,
          });
        },
      ),
    );
  }

  Future<void> deleteTask(String taskId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: const Text('Delete Task?'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await tasksCollection.doc(taskId).delete();
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
  }

  Widget summaryCard(
    String title,
    int count,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.10)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              height: 39,
              width: 39,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(height: 10),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF89809A),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF302044),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF96909F),
          ),
        ),
      ],
    );
  }

  Widget welcomeHeader() {
    final displayName = user?.displayName?.trim();
    final name = (displayName != null && displayName.isNotEmpty)
        ? displayName.split(' ').first
        : 'there';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 12, 18, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [purple, darkPurple],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned(
              right: -25,
              top: -35,
              child: Container(
                height: 145,
                width: 145,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.07),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'SMART TASK MANAGER',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          letterSpacing: 2.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.more_horiz_rounded,
                        color: Colors.white,
                        size: 27,
                      ),
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      onSelected: (value) {
                        if (value == 'logout') logout();
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'logout',
                          child: Row(
                            children: [
                              Icon(Icons.logout, color: purple, size: 20),
                              SizedBox(width: 10),
                              Text('Logout'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Hello, $name! 👋',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Let’s make today count.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 14),
                const Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xFFFFD98A),
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Stay focused and keep going!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget progressCard(int total, int completed) {
    final progress = total == 0 ? 0.0 : completed / total;
    final percentage = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7041C5), Color(0xFF4C2690)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: purple.withValues(alpha: 0.20),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Daily Progress',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.17),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$percentage%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            total == 0
                ? 'Add your first task to get started!'
                : '$completed of $total tasks completed',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: Colors.white.withValues(alpha: 0.20),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFFFD98A),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            total > 0 && completed == total
                ? 'Amazing! All tasks completed ✨'
                : 'Keep going, you are doing great!',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget taskCard(QueryDocumentSnapshot task) {
    final data = task.data() as Map<String, dynamic>;
    final title = data['title']?.toString() ?? '';
    final isCompleted = data['completed'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: isCompleted
              ? const Color(0xFFE6E0EF)
              : purple.withValues(alpha: 0.09),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Checkbox(
            value: isCompleted,
            activeColor: purple,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            onChanged: (value) async {
              await tasksCollection.doc(task.id).update({
                'completed': value ?? false,
              });
            },
          ),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isCompleted
                    ? const Color(0xFFAAA3B5)
                    : const Color(0xFF302044),
                decoration: isCompleted
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Edit',
            onPressed: () => editTask(task.id, title),
            icon: const Icon(
              Icons.edit_outlined,
              color: purple,
              size: 20,
            ),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: () => deleteTask(task.id),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFFE57373),
              size: 21,
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 45),
        child: Column(
          children: [
            Container(
              height: 105,
              width: 105,
              decoration: BoxDecoration(
                color: const Color(0xFFECE4FA),
                borderRadius: BorderRadius.circular(32),
              ),
              child: const Icon(
                Icons.checklist_rounded,
                color: purple,
                size: 52,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Nothing on your list yet',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF302044),
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Add a task and make your day productive.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF96909F),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: StreamBuilder<QuerySnapshot>(
        stream: tasksCollection.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: purple),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Something went wrong. Please try again.'),
            );
          }

          final taskDocs = snapshot.data?.docs ?? [];

          final completed = taskDocs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return data['completed'] == true;
          }).length;

          final pending = taskDocs.length - completed;

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: welcomeHeader(),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    progressCard(taskDocs.length, completed),
                    const SizedBox(height: 20),

                    sectionTitle(
                      'Your Overview',
                      'A little progress every day adds up.',
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        summaryCard(
                          'Total',
                          taskDocs.length,
                          Icons.grid_view_rounded,
                          purple,
                        ),
                        const SizedBox(width: 10),
                        summaryCard(
                          'Pending',
                          pending,
                          Icons.schedule_rounded,
                          const Color(0xFFE9A23B),
                        ),
                        const SizedBox(width: 10),
                        summaryCard(
                          'Done',
                          completed,
                          Icons.check_circle_outline_rounded,
                          const Color(0xFF48A887),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    Row(
                      children: [
                        Expanded(
                          child: sectionTitle(
                            'My Tasks',
                            'Your goals, one task at a time.',
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECE4FA),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${taskDocs.length} tasks',
                            style: const TextStyle(
                              color: purple,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 17),

                    if (taskDocs.isEmpty)
                      emptyState()
                    else
                      ...taskDocs.map((task) => taskCard(task)),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addTask,
        backgroundColor: purple,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        icon: const Icon(Icons.add_rounded, size: 25),
        label: const Text(
          'Add New Task',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

// ADD AND EDIT TASK DIALOG

class _TaskDialog extends StatefulWidget {
  final String title;
  final String buttonText;
  final String? initialTitle;
  final Future<void> Function(String title) onSubmit;

  const _TaskDialog({
    required this.title,
    required this.buttonText,
    required this.onSubmit,
    this.initialTitle,
  });

  @override
  State<_TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends State<_TaskDialog> {
  late final TextEditingController _controller;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialTitle ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _controller.text.trim();

    if (title.isEmpty || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      await widget.onSubmit(title);

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      setState(() => _isSubmitting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save task. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25),
      ),
      title: Text(
        widget.title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF302044),
        ),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          hintText: 'What do you need to do?',
          prefixIcon: const Icon(
            Icons.edit_note_rounded,
            color: Color(0xFF7041C5),
          ),
          filled: true,
          fillColor: const Color(0xFFF6F3FB),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(color: Colors.grey),
          ),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF7041C5),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _isSubmitting
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(widget.buttonText),
        ),
      ],
    );
  }
}
