import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:to_do_list/data.dart';
import 'package:to_do_list/main.dart' show secondaryTextColor, CheckBox;

class EditTaskScreen extends StatefulWidget {
  final Task task;
  const EditTaskScreen({super.key, required this.task});

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Edit Task",
          style: GoogleFonts.acme(
            textStyle: Theme.of(context).textTheme.titleSmall,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (_controller.text == "") {
            widget.task.name = widget.task.name;
          } else {
            widget.task.name = _controller.text;
          }

          widget.task.priority = widget.task.priority;
          if (widget.task.isInBox) {
            widget.task.save();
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
                    isSelected: widget.task.priority == Priority.high
                        ? true
                        : false,
                    onTap: () {
                      setState(() {
                        widget.task.priority = Priority.high;
                      });
                    },
                  ),
                ),
                SizedBox(width: 4),
                Expanded(
                  child: TaskPriority(
                    taskPriority: "Normal",
                    isSelected: widget.task.priority == Priority.normal
                        ? true
                        : false,
                    onTap: () {
                      setState(() {
                        widget.task.priority = Priority.normal;
                      });
                    },
                  ),
                ),
                SizedBox(width: 4),
                Expanded(
                  child: TaskPriority(
                    taskPriority: "Low",
                    isSelected: widget.task.priority == Priority.low
                        ? true
                        : false,
                    onTap: () {
                      setState(() {
                        widget.task.priority = Priority.low;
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
              child: CheckBox(value: isSelected),
            ),
            Center(child: Text(taskPriority)),
          ],
        ),
        // child: Text(taskPriority, style: GoogleFonts.acme(fontSize: 15)),
      ),
    );
  }
}
