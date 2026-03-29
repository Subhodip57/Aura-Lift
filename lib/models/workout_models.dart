class SetEntry {
  String id;
  String weight;
  String reps;
  
  SetEntry({String? id, this.weight = '', this.reps = ''}) 
    : id = id ?? DateTime.now().microsecondsSinceEpoch.toString();

  Map<String, dynamic> toJson() => {
    'id': id,
    'weight': weight,
    'reps': reps,
  };

  factory SetEntry.fromJson(Map<String, dynamic> json) => SetEntry(
    id: json['id'] as String?,
    weight: json['weight'] as String? ?? '',
    reps: json['reps'] as String? ?? '',
  );
}

class CustomExercise {
  String id;
  String name;
  List<SetEntry> sets;

  CustomExercise({String? id, required this.name, required this.sets}) 
    : id = id ?? DateTime.now().microsecondsSinceEpoch.toString();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'sets': sets.map((s) => s.toJson()).toList(),
  };

  factory CustomExercise.fromJson(Map<String, dynamic> json) => CustomExercise(
    id: json['id'] as String?,
    name: json['name'] as String? ?? '',
    sets: (json['sets'] as List<dynamic>?)
        ?.map((s) => SetEntry.fromJson(s as Map<String, dynamic>))
        .toList() ?? [],
  );
}

class WorkoutHistoryLog {
  String id;
  DateTime date;
  String dayName;
  List<CustomExercise> exercises;

  WorkoutHistoryLog({
    String? id, 
    required this.date, 
    required this.dayName, 
    required this.exercises,
  }) : id = id ?? DateTime.now().microsecondsSinceEpoch.toString();

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'dayName': dayName,
    'exercises': exercises.map((e) => e.toJson()).toList(),
  };

  factory WorkoutHistoryLog.fromJson(Map<String, dynamic> json) => WorkoutHistoryLog(
    id: json['id'] as String?,
    date: DateTime.parse(json['date'] as String),
    dayName: json['dayName'] as String,
    exercises: (json['exercises'] as List<dynamic>?)
        ?.map((e) => CustomExercise.fromJson(e as Map<String, dynamic>))
        .toList() ?? [],
  );
}

class UserProfile {
  String name;
  String age;
  String heightCm;
  String weightKg;
  String imagePath;

  UserProfile({
    this.name = '',
    this.age = '',
    this.heightCm = '',
    this.weightKg = '',
    this.imagePath = '',
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'age': age,
    'heightCm': heightCm,
    'weightKg': weightKg,
    'imagePath': imagePath,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: json['name'] as String? ?? '',
    age: json['age'] as String? ?? '',
    heightCm: json['heightCm'] as String? ?? '',
    weightKg: json['weightKg'] as String? ?? '',
    imagePath: json['imagePath'] as String? ?? '',
  );
}