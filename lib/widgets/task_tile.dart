import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';

class _TaskTile extends StatefulWidget {
  final Task task;
  final TaskService service;
  const _TaskTile({required this.task, required this.service});
  @override
  State<_TaskTile> createState() => _TaskTileState();
}

class _TaskTileState extends State<_TaskTile> {
  final TextEditingController _subController = TextEditingController();
  bool _expanded = false;

  @override
  void dispose() {
    _subController.dispose();
    super.dispose();
  }

  void _addSubtask() {
    final text = _subController.text.trim();
    if (text.isEmpty) return;
    final updated = [
      ...widget.task.subtasks,
      {'title': text, 'isCompleted': false}
    ];
    widget.service.updateSubtasks(widget.task.id, updated);
    _subController.clear();
  }

  void _removeSubtask(int index) {
    final updated = List<Map<String, dynamic>>.from(widget.task.subtasks)
      ..removeAt(index);
    widget.service.updateSubtasks(widget.task.id, updated);
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('Delete "${widget.task.title}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true) widget.service.deleteTask(widget.task.id);
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        children: [
          ListTile(
            leading: Checkbox(
              value: task.isCompleted,
              onChanged: (_) => widget.service.toggleTask(task),
            ),
            title: Text(
              task.title,
              style: TextStyle(
                decoration: task.isCompleted
                    ? TextDecoration.lineThrough
                    : TextDecoration.none,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more),
                  onPressed: () =>
                      setState(() => _expanded = !_expanded),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDelete(context),
                ),
              ],
            ),
          ),
          // ── Subtask section ─────────────────────────────────
          if (_expanded) ...[
            const Divider(height: 1),
            ...task.subtasks.asMap().entries.map((e) => ListTile(
                  dense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 24),
                  leading: const Icon(Icons.subdirectory_arrow_right,
                      size: 16),
                  title: Text(e.value['title'] ?? ''),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: () => _removeSubtask(e.key),
                  ),
                )),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: _subController,
                    decoration: const InputDecoration(
                      hintText: 'Add subtask...',
                      isDense: true,
                    ),
                    onSubmitted: (_) => _addSubtask(),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                    onPressed: _addSubtask, child: const Text('Add')),
              ]),
            ),
          ],
        ],
      ),
    );
  }
}