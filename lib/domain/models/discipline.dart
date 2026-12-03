enum AssessmentType {
  credit,
  creditWithGrade,
  exam,
}

class Discipline {
  final String title;
  final int hours;
  final AssessmentType assessmentType;

  const Discipline(
      {required this.title, required this.hours, required this.assessmentType});

  String get assessmentTypeString {
    return assessmentType == AssessmentType.credit
        ? 'Зачет'
        : assessmentType == AssessmentType.creditWithGrade
            ? 'Зачет с оценкой'
            : 'Экзамен';
  }

  // Метод для преобразования строки в тип аттестации
  static AssessmentType assessmentTypeFromString(String type) {
    switch (type.toLowerCase()) {
      case "credit":
        return AssessmentType.credit;
      case "creditwithgrade":
        return AssessmentType.creditWithGrade;
      case "exam":
        return AssessmentType.exam;
      default:
        throw ArgumentError('Недопустимый тип аттестации: $type');
    }
  }
}
