class TaskModel {
  int? id;
  String title;
  String description;
  String time;
  int groupId;
  int isCompleted;

  TaskModel({
    this.id,
    required this.title,
    required this.description,
    required this.time,
    required this.groupId,
    this.isCompleted = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'time': time,
      'group_id': groupId,
      'isCompleted': isCompleted,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      time: map['time'],
      groupId: map['group_id'],
      isCompleted: map['isCompleted'],
    );
  }
}