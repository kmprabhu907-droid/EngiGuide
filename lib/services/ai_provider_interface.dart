abstract class AiProvider {
  Future<String> queryAi({
    required String prompt,
    required String mode,
    required String userBranch,
    required int userSemester,
    List<Map<String, String>>? history,
  });
}
