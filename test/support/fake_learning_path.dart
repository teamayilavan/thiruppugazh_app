import 'package:thiruppugazh/services/learning_path_service.dart';

/// Three levels over songs 1 to 6: [1, 2], [3] and [5, 6].
const String testLearningPathJson = '{"levels": [[1, 2], [3], [5, 6]]}';

LearningPathService fakeLearningPathService([String? json]) =>
    LearningPathService(load: () async => json ?? testLearningPathJson);
