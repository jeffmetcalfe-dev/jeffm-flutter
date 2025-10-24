import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:collection/collection.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  final TextEditingController _controller = TextEditingController();
  late Box taskBox;

  String sortMode = 'recent';
  String selectedPriority = 'Medium';

  @override
  void initState() {
    super.initState();
    taskBox = Hive.box('tasks');
  }

  void addTask() {
    if (_controller.text.trim().isEmpty) return;

    final task = {
      'title': _controller.text.trim(),
      'priority': selectedPriority,
      'createdAt': DateTime.now().toIso8601String(),
    };

    taskBox.add(task);
    _controller.clear();
    setState(() {});
  }

  void removeTask(int index) {
    taskBox.deleteAt(index);
    setState(() {});
  }

  List<Map<String, dynamic>> get sortedTasks {
    final rawList = taskBox.values
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    switch (sortMode) {
      case 'priority':
        const order = {'High': 3, 'Medium': 2, 'Low': 1};
        rawList.sort(
          (a, b) => order[b['priority']]!.compareTo(order[a['priority']]!),
        );
        break;
      case 'alpha':
        rawList.sort((a, b) => compareNatural(a['title'], b['title']));
        break;
      case 'recent':
      default:
        rawList.sort(
          (a, b) => DateTime.parse(
            b['createdAt'],
          ).compareTo(DateTime.parse(a['createdAt'])),
        );
    }

    return rawList;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Tracker'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (value) => setState(() => sortMode = value),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'recent', child: Text('Sort by Recent')),
              PopupMenuItem(value: 'priority', child: Text('Sort by Priority')),
              PopupMenuItem(value: 'alpha', child: Text('Sort A–Z')),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(labelText: 'New Task'),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: selectedPriority,
                  items: const [
                    DropdownMenuItem(value: 'High', child: Text('High')),
                    DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                    DropdownMenuItem(value: 'Low', child: Text('Low')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedPriority = value);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: addTask, child: const Text('Add Task')),
            const SizedBox(height: 20),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: taskBox.listenable(),
                builder: (context, box, _) {
                  final items = sortedTasks;
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final task = items[index];
                      return Card(
                        child: ListTile(
                          title: Text(task['title']),
                          subtitle: Text('Priority: ${task['priority']}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => removeTask(index),
                          ),
                        ),
                      );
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
}
