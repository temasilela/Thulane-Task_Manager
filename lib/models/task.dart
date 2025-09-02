class Task {
  final int id;
  String title;
  bool isDone;

  Task({
    required this.id,
    required this.title,
    this.isDone = false,
  });

  factory Task.fromMap(Map<String, dynamic> map) => Task(
        id: map['id'] as int,
        title: map['title'] as String,
        isDone: map['isDone'] == true || map['isDone'] == 1,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'isDone': isDone,
      };
}
