import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: const HomePage(),
    );
  }
}

// One task: a title and whether it is done
class Task {
  Task(this.title);
  String title;
  bool done = false;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String _filter = 'All'; // All, Active, or Completed

  // A few sample tasks so the list isn't empty at first
  final List<Task> _tasks = [
    Task('Finish Flutter assignment'),
    Task('Push code to GitHub'),
    Task('Submit link on the LMS'),
  ];

  // ---------- Helpers ----------
  int get _doneCount => _tasks.where((t) => t.done).length;
  int get _activeCount => _tasks.length - _doneCount;

  // Tasks shown in the body, based on the filter chosen in the burger menu
  List<Task> get _visibleTasks {
    if (_filter == 'Active') return _tasks.where((t) => !t.done).toList();
    if (_filter == 'Completed') return _tasks.where((t) => t.done).toList();
    return _tasks;
  }

  // ---------- Actions ----------
  void _selectFilter(String filter) {
    setState(() => _filter = filter);
    Navigator.pop(context); // close the drawer
  }

  void _clearCompleted() {
    setState(() => _tasks.removeWhere((t) => t.done));
  }

  // One dialog used for both adding and editing a task
  Future<void> _showTaskDialog({Task? task}) async {
    final controller = TextEditingController(text: task?.title ?? '');

    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(task == null ? 'New Task' : 'Edit Task'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'What do you need to do?'),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(task == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    );

    if (title == null || title.trim().isEmpty) return;
    setState(() {
      if (task == null) {
        _tasks.add(Task(title.trim()));
      } else {
        task.title = title.trim();
      }
    });
  }

  // One pill-shaped item in the burger menu
  Widget _drawerItem(IconData icon, String label, int count) {
    final selected = _filter == label;
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        selected: selected,
        selectedTileColor: colors.primaryContainer,
        leading: Icon(icon),
        title: Text(
          label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        trailing: CircleAvatar(
          radius: 13,
          backgroundColor: selected ? colors.primary : Colors.grey.shade300,
          child: Text(
            '$count',
            style: TextStyle(
              fontSize: 12,
              color: selected ? colors.onPrimary : Colors.black87,
            ),
          ),
        ),
        onTap: () => _selectFilter(label),
      ),
    );
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    final tasks = _visibleTasks;
    final progress = _tasks.isEmpty ? 0.0 : _doneCount / _tasks.length;

    return Scaffold(
      key: _scaffoldKey,

      // ================= APP BAR =================
      appBar: AppBar(
        title: Text('$_filter Tasks'),
        // IconButton: burger menu (opens the drawer)
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: 'Menu',
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        actions: [
          // IconButton: remove all completed tasks
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Clear completed',
            onPressed: _clearCompleted,
          ),
          // IconButton: add a new task
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add task',
            onPressed: () => _showTaskDialog(),
          ),
        ],
      ),

      // ================= BURGER MENU (DRAWER) =================
      drawer: Drawer(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            // Gradient header with profile info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.teal.shade700, Colors.teal.shade300],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 34,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 40, color: Colors.teal),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Justin Figura',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'figurajustin@gmail.com',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  Chip(
                    avatar: const Icon(Icons.task_alt, size: 18),
                    label: Text('$_activeCount tasks left'),
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                  ),
                ],
              ),
            ),

            // Menu items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 12),
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(28, 4, 16, 8),
                    child: Text(
                      'MY TASKS',
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  _drawerItem(Icons.list_alt, 'All', _tasks.length),
                  _drawerItem(
                      Icons.radio_button_unchecked, 'Active', _activeCount),
                  _drawerItem(Icons.check_circle_outline, 'Completed', _doneCount),
                ],
              ),
            ),

            // Footer button
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.delete_sweep),
                  label: const Text('Clear completed'),
                  onPressed: () {
                    _clearCompleted();
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
          ],
        ),
      ),

      // ================= BODY =================
      body: Column(
        children: [
          // Progress summary
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$_doneCount of ${_tasks.length} tasks completed',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: progress, minHeight: 8),
              ],
            ),
          ),

          // Task list
          Expanded(
            child: tasks.isEmpty
                ? const Center(child: Text('No tasks here. Tap + to add one.'))
                : ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        child: ListTile(
                          // IconButton: mark done / not done
                          leading: IconButton(
                            tooltip: task.done ? 'Mark as active' : 'Mark as done',
                            icon: Icon(
                              task.done
                                  ? Icons.check_circle
                                  : Icons.circle_outlined,
                              color: task.done ? Colors.green : null,
                            ),
                            onPressed: () =>
                                setState(() => task.done = !task.done),
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              decoration: task.done
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.done ? Colors.grey : null,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // IconButton: edit this task
                              IconButton(
                                icon: const Icon(Icons.edit),
                                tooltip: 'Edit',
                                onPressed: () => _showTaskDialog(task: task),
                              ),
                              // IconButton: delete this task
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                tooltip: 'Delete',
                                onPressed: () =>
                                    setState(() => _tasks.remove(task)),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}