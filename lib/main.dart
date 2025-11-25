import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<TasksProvider>(
          create: (_) => TasksProvider(),
          lazy: true,
        ),
        Provider<String>.value(
          value: 'Список задач',
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class TasksProvider extends ChangeNotifier {
  final List<String> _tasks = [
    'Купить хлеб',
    'Сделать ДЗ по Flutter',
    'Позвонить другу',
    'Посмотреть фильм',
  ];

  List<String> get tasks => List.unmodifiable(_tasks);

  void reorder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final item = _tasks.removeAt(oldIndex);
    _tasks.insert(newIndex, item);
    notifyListeners();
  }

  void addTask(String title) {
    _tasks.add(title);
    notifyListeners();
  }

  void updateTask(int index, String title) {
    _tasks[index] = title;
    notifyListeners();
  }

  void removeTaskAt(int index) {
    _tasks.removeAt(index);
    notifyListeners();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appTitle = Provider.of<String>(context);

    return MaterialApp(
      title: appTitle,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(
              builder: (_) => const HomePage(),
            );
          case '/edit':
            final args = settings.arguments as EditTaskArgs?;
            return MaterialPageRoute(
              builder: (_) => EditTaskPage(args: args),
            );
          default:
            return MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(child: Text('Страница не найдена')),
              ),
            );
        }
      },
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final tasksProvider = context.watch<TasksProvider>();
    final tasks = tasksProvider.tasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои задачи'),
      ),
      body: ReorderableListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: tasks.length,
        onReorder: (oldIndex, newIndex) {
          tasksProvider.reorder(oldIndex, newIndex);
        },
        itemBuilder: (context, index) {
          final task = tasks[index];
          return Dismissible(
            key: ValueKey('task_$index'),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (_) {
              tasksProvider.removeTaskAt(index);
            },
            child: ListTile(
              title: Text(task),
              leading: const Icon(Icons.drag_handle),
              // редактирование и удаление теперь в trailing
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        '/edit',
                        arguments: EditTaskArgs(
                          index: index,
                          initialText: task,
                        ),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      tasksProvider.removeTaskAt(index);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed('/edit');
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class EditTaskArgs {
  final int? index;
  final String? initialText;

  EditTaskArgs({this.index, this.initialText});
}

class EditTaskPage extends StatefulWidget {
  final EditTaskArgs? args;

  const EditTaskPage({super.key, this.args});

  @override
  State<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends State<EditTaskPage> {
  late final TextEditingController _controller;
  bool get isEdit => widget.args?.index != null;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.args?.initialText ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final provider = context.read<TasksProvider>();

    if (isEdit) {
      provider.updateTask(widget.args!.index!, text);
    } else {
      provider.addTask(text);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Редактировать задачу' : 'Новая задача'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Название задачи',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(isEdit ? 'Сохранить' : 'Добавить'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
