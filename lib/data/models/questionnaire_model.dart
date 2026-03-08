/// The root model defining a complete Questionnaire event.
class QuestionnaireModel {
  /// Top-level identifier for the questionnaire format.
  final String id;

  /// The user-facing overarching title string.
  final String title;

  /// Extra detail providing context about what the user will be answering.
  final String description;

  /// A hierarchical list containing all distinct [QuestionModel]s under this parent.
  final List<QuestionModel> questions;

  QuestionnaireModel({
    required this.id,
    required this.title,
    required this.description,
    required this.questions,
  });

  /// A powerful recursive factory logic for unpacking the local JSON payloads
  /// into dart-native instances gracefully mapping deep child lists sequentially.
  factory QuestionnaireModel.fromJson(Map<String, dynamic> json) {
    return QuestionnaireModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      questions:
          (json['questions'] as List<dynamic>?)
              ?.map(
                (e) =>
                    QuestionModel.fromJson(Map<String, dynamic>.from(e as Map)),
              )
              .toList() ??
          [],
    );
  }
}

/// Represents a single independent Question inside a [QuestionnaireModel] parent.
class QuestionModel {
  /// Defines exactly which question object this maps to during Submission mapping.
  final String id;

  /// The literal text of the question (e.g. "How was your day?")
  final String text;

  /// A grouped collection of multiple-choice Options users can select from.
  final List<OptionModel> options;

  QuestionModel({required this.id, required this.text, required this.options});

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] as String,
      text: json['text'] as String,
      options:
          (json['options'] as List<dynamic>?)
              ?.map(
                (e) =>
                    OptionModel.fromJson(Map<String, dynamic>.from(e as Map)),
              )
              .toList() ??
          [],
    );
  }
}

/// The smallest primitive answering option available inside a [QuestionModel].
class OptionModel {
  /// The index or unique pointer to the Option.
  final String id;

  /// The localized output (e.g. "A) Great", "B) Terrible").
  final String text;

  OptionModel({required this.id, required this.text});

  factory OptionModel.fromJson(Map<String, dynamic> json) {
    return OptionModel(id: json['id'] as String, text: json['text'] as String);
  }
}
