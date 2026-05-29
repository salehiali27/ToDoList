import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:to_do_list/data.dart';
import 'package:to_do_list/main.dart';

// ignore: must_be_immutable
class AddTaskScreen extends StatefulWidget {
  Priority taskPriority;

  AddTaskScreen({super.key , required this.taskPriority});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final TextEditingController _controller = TextEditingController();

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Add Task",
          style: GoogleFonts.acme(
            textStyle: Theme.of(context).textTheme.titleSmall,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final task = Task();
          task.name = _controller.text;
          task.priority =  widget.taskPriority ;
          if (task.isInBox) {
            task.save();
          } else {
            final Box<Task> box = Hive.box("Tasks");
            box.add(task);
          }

          Navigator.of(context).pop();
        },
        label: Row(
          children: [
            Text("Save Changes", style: GoogleFonts.acme()),
            SizedBox(width: 6),
            Icon(CupertinoIcons.plus_circle_fill, size: 16),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 25),
        child: Column(
          children: [
            Flex(
              direction: Axis.horizontal,
              children: [
                Expanded(
                  child: TaskPriority(
                    taskPriority: "High",
                    isSelected:  widget.taskPriority == Priority.high ? true : false,
                    onTap: () {
                      setState(() {
                        widget.taskPriority = Priority.high;
                      });
                    },
                  ),
                ),
                SizedBox(width: 4),
                Expanded(
                  child: TaskPriority(
                    taskPriority: "Normal",
                    isSelected: widget.taskPriority == Priority.normal ? true : false,
                    onTap: () {
                      setState(() {
                        widget.taskPriority = Priority.normal;
                      });
                    },
                  ),
                ),
                SizedBox(width: 4),
                Expanded(
                  child: TaskPriority(
                    taskPriority: "Low",
                    isSelected: widget.taskPriority == Priority.low ? true : false,
                    onTap: () {
                      setState(() {
                         widget.taskPriority = Priority.low;
                      });
                    },
                  ),
                ),
              ],
            ),
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                label: Text("add a new task for today..."),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskPriority extends StatelessWidget {
  const TaskPriority({
    super.key,
    required this.taskPriority,
    required this.isSelected,
    required this.onTap,
  });

  final String taskPriority;
  final bool isSelected;
  final Function() onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        height: 40,
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            width: 2,
            color: secondaryTextColor.withValues(alpha: 0.2),
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: CheckBox(value: isSelected ),
            ),
            Center(child: Text(taskPriority)),
          ],
        ),
        // child: Text(taskPriority, style: GoogleFonts.acme(fontSize: 15)),
      ),
    );
  }
}
