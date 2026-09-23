class CopilotService {
  static final CopilotService instance = CopilotService._internal();

  factory CopilotService() {
    return instance;
  }

  CopilotService._internal();

  String? pendingDescription;

  bool get hasPendingDescription => pendingDescription != null && pendingDescription!.isNotEmpty;

  String popPendingDescription() {
    final desc = pendingDescription!;
    pendingDescription = null; // Clear it after reading
    return desc;
  }
}