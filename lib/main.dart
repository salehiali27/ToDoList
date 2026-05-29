import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:to_do_list/data.dart';
import 'package:to_do_list/add_task.dart';
import 'package:to_do_list/edit_task.dart';

const taskName = 'Tasks';
void main() async {
  await Hive.initFlutter();
  Hive.registerAdapter(TaskAdapter());
  Hive.registerAdapter(PriorityAdapter());
  await Hive.openBox<Task>(taskName);
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(statusBarColor: primaryColor),
  );
  runApp(MyApp());
}

const Color primaryColor = Color(0xff794CFF);
const Color secondaryTextColor = Color(0xffAFBED0);

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final Color primaryTextColor = Color(0xff1D2830);

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        textTheme: TextTheme(
          titleSmall: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        inputDecorationTheme: InputDecorationThemeData(
          prefixIconColor: secondaryTextColor,
          labelStyle: TextStyle(color: secondaryTextColor),
          border: InputBorder.none,
        ),
        colorScheme: ColorScheme.light(
          primary: primaryColor,
          onPrimary: Colors.white,
          onPrimaryFixedVariant: Color(0xff5C0AFF),
          surface: Color(0xffF3F5F8),
          secondary: Colors.white,
          onSecondary: secondaryTextColor,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Task>(taskName);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>
                  AddTaskScreen(taskPriority: Task().priority),
            ),
          );
        },
        label: Row(
          children: [
            Text("Add New Task", style: GoogleFonts.acme()),
            SizedBox(width: 6),
            Icon(CupertinoIcons.plus_circle_fill, size: 16),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.onPrimaryFixedVariant,
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 20, 10, 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "To Do List",
                        style: GoogleFonts.acme(
                          textStyle: Theme.of(
                            context,
                          ).textTheme.titleSmall!.apply(color: Colors.white),
                        ),
                      ),

                      Icon(
                        CupertinoIcons.share,
                        size: 17,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Container(
                    height: 38,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                      color: Colors.white,
                    ),
                    child: TextField(
                      controller: controller,
                      onChanged: (value) {
                        setState(() {});
                      },
                      decoration: InputDecoration(
                        prefixIcon: Icon(CupertinoIcons.search, size: 18),
                        label: Text(
                          "Search tasks...",
                          style: TextStyle(fontSize: 15),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: ValueListenableBuilder(
              valueListenable: box.listenable(),
              builder: (context, box, child) {
                final items;
                if (controller.text.isEmpty) {
                  items = box.values;
                } else {
                  items = box.values.where(
                    (item) => item.name.contains(controller.text),
                  );
                }
                if (box.isNotEmpty) {
                  return ListView.builder(
                    padding: EdgeInsets.fromLTRB(12, 20, 12, 100),
                    itemCount: items.length + 1,
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "today",
                                  style: GoogleFonts.acme(
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .titleSmall!
                                        .copyWith(fontSize: 16),
                                  ),
                                ),
                                SizedBox(height: 3),
                                Container(
                                  width: 50,
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: primaryColor,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ],
                            ),
                            MaterialButton(
                              color: Color(0xffEAEFF5),
                              elevation: 0,
                              textColor: secondaryTextColor,
                              onPressed: () {
                                box.clear();
                              },
                              child: Row(
                                children: [
                                  Text(
                                    "Delete all",
                                    style: GoogleFonts.acme(
                                      textStyle: TextStyle(fontSize: 15),
                                    ),
                                  ),
                                  SizedBox(width: 3),
                                  Icon(CupertinoIcons.delete, size: 16),
                                ],
                              ),
                            ),
                          ],
                        );
                      } else {
                        final Task task = items.toList()[index - 1];
                        return TaskItem(task: task, value: task.isCompleted);
                      }
                    },
                  );
                } else {
                  return EmptyState();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ignore: must_be_immutable
class TaskItem extends StatefulWidget {
  final Task task;
  bool value;
  TaskItem({super.key, required this.task, required this.value});

  @override
  State<TaskItem> createState() => _TaskItemState();
}

class _TaskItemState extends State<TaskItem> {
  String taskPriorityText() {
    String text = "";
    switch (widget.task.priority) {
      case Priority.low:
        text = "Low";
        break;
      case Priority.normal:
        text = "Normal";
        break;
      case Priority.high:
        text = "High";
        break;
    }
    return text;
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => EditTaskScreen(task: widget.task),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(top: 12),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              blurRadius: 30,
              color: const Color.fromARGB(
                255,
                153,
                153,
                153,
              ).withValues(alpha: 0.1),
            ),
          ],
        ),
        child: Row(
          children: [
            InkWell(
              onTap: () {
                setState(() {
                  widget.value = !widget.value;
                });
              },
              onLongPress: () {
                widget.task.delete();
              },
              child: CheckBox(value: widget.value),
            ),

            SizedBox(width: 8),
            Expanded(
              child: Text(
                overflow: TextOverflow.ellipsis,
                widget.task.name,
                style: GoogleFonts.workSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  decoration: widget.value ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            SizedBox(width: 3),
            Container(
              alignment: Alignment.centerRight,
              child: Container(
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: secondaryTextColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  taskPriorityText(),
                  style: TextStyle(color: secondaryTextColor),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CheckBox extends StatelessWidget {
  final bool value;

  const CheckBox({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    return !value
        ? Container(
            height: 20,
            width: 20,
            decoration: BoxDecoration(
              color: secondaryTextColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              height: 20,
              width: 20,
              margin: EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          )
        : Container(
            height: 20,
            width: 20,
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              CupertinoIcons.check_mark,
              size: 13,
              color: Colors.white,
            ),
          );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset("assets/img/empty.svg", width: 200),
        SizedBox(height: 12),
        Text(
          "You have no tasks. Add new one",
          style: GoogleFonts.acme(fontSize: 18),
        ),
      ],
    );
  }
}
