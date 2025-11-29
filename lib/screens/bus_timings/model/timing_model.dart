class BusTimingModel {
  String? id;
  String morningStart;
  String morningEnd;
  String morningReturnStart;
  String morningReturnEnd;
  String eveningStart;
  String eveningEnd;
  String eveningReturnStart;
  String eveningReturnEnd;

  BusTimingModel({
    this.id,
    required this.morningStart,
    required this.morningEnd,
    required this.morningReturnStart,
    required this.morningReturnEnd,
    required this.eveningStart,
    required this.eveningEnd,
    required this.eveningReturnStart,
    required this.eveningReturnEnd,
  });

  factory BusTimingModel.fromMap(Map<String, dynamic> map, String id) {
    return BusTimingModel(
      id: id,
      morningStart: map['morningStart'] ?? '06:00',
      morningEnd: map['morningEnd'] ?? '08:00',
      morningReturnStart: map['morningReturnStart'] ?? '12:30',
      morningReturnEnd: map['morningReturnEnd'] ?? '13:30',
      eveningStart: map['eveningStart'] ?? '14:30',
      eveningEnd: map['eveningEnd'] ?? '15:30',
      eveningReturnStart: map['eveningReturnStart'] ?? '17:00',
      eveningReturnEnd: map['eveningReturnEnd'] ?? '19:30',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'morningStart': morningStart,
      'morningEnd': morningEnd,
      'morningReturnStart': morningReturnStart,
      'morningReturnEnd': morningReturnEnd,
      'eveningStart': eveningStart,
      'eveningEnd': eveningEnd,
      'eveningReturnStart': eveningReturnStart,
      'eveningReturnEnd': eveningReturnEnd,
    };
  }
}
