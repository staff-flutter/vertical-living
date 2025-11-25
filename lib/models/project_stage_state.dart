class ProjectStageState {
  final String projectId;
  final int currentStage;

  // Prerequisites
  final Map<String, bool> selectedPrerequisites;
  final Map<String, dynamic> prerequisitesData;

  // Site Measurement
  final List<String> siteMeasurementFiles;

  // Sample Design Files
  final List<Map<String, dynamic>> designRooms;

  // Client Requirements
  final Map<String, dynamic> clientRequirements;

  // Workers & Clients
  final List<Map<String, dynamic>> projectWorkers;
  final List<Map<String, dynamic>> projectClients;

  // Technical Consultation
  final Map<String, dynamic> techConsultationData;

  // Work Schedule
  final Map<String, dynamic> workScheduleData;

  // Stage completion status - All project stages
  final bool prerequisitesCompleted;
  final bool clientRequirementsCompleted;
  final bool siteMeasurementCompleted;
  final bool sampleDesignCompleted;
  final bool workScheduleCompleted;
  final bool techConsultationCompleted;
  final bool ticketsOperationCompleted;
  final bool paymentCompleted;
  final bool modularUnitsCompleted;
  final bool orderingMaterialCompleted;
  final bool materialArrivalCompleted;

  // Stage completion dates
  final DateTime? prerequisitesCompletedDate;
  final DateTime? clientRequirementsCompletedDate;
  final DateTime? siteMeasurementCompletedDate;
  final DateTime? sampleDesignCompletedDate;
  final DateTime? workScheduleCompletedDate;
  final DateTime? techConsultationCompletedDate;
  final DateTime? paymentCompletedDate;
  final DateTime? modularUnitsCompletedDate;
  final DateTime? orderingMaterialCompletedDate;
  final DateTime? materialArrivalCompletedDate;
  final DateTime? ticketsOperationCompletedDate;

  ProjectStageState({
    required this.projectId,
    this.currentStage = 0,
    this.selectedPrerequisites = const {},
    this.prerequisitesData = const {},
    this.siteMeasurementFiles = const [],
    this.designRooms = const [],
    this.clientRequirements = const {},
    this.projectWorkers = const [],
    this.projectClients = const [],
    this.techConsultationData = const {},
    this.workScheduleData = const {},
    this.prerequisitesCompleted = false,
    this.clientRequirementsCompleted = false,
    this.siteMeasurementCompleted = false,
    this.sampleDesignCompleted = false,
    this.workScheduleCompleted = false,
    this.techConsultationCompleted = false,
    this.paymentCompleted = false,
    this.modularUnitsCompleted = false,
    this.orderingMaterialCompleted = false,
    this.materialArrivalCompleted = false,
    this.prerequisitesCompletedDate,
    this.clientRequirementsCompletedDate,
    this.siteMeasurementCompletedDate,
    this.sampleDesignCompletedDate,
    this.workScheduleCompletedDate,
    this.techConsultationCompletedDate,
    this.paymentCompletedDate,
    this.modularUnitsCompletedDate,
    this.orderingMaterialCompletedDate,
    this.materialArrivalCompletedDate,this.ticketsOperationCompleted=false,
    this.ticketsOperationCompletedDate,
  });

  ProjectStageState copyWith({
    String? projectId,
    int? currentStage,
    Map<String, bool>? selectedPrerequisites,
    Map<String, dynamic>? prerequisitesData,
    List<String>? siteMeasurementFiles,
    List<Map<String, dynamic>>? designRooms,
    Map<String, dynamic>? clientRequirements,
    List<Map<String, dynamic>>? projectWorkers,
    List<Map<String, dynamic>>? projectClients,
    Map<String, dynamic>? techConsultationData,
    Map<String, dynamic>? workScheduleData,
    bool? prerequisitesCompleted,
    bool? clientRequirementsCompleted,
    bool? siteMeasurementCompleted,
    bool? sampleDesignCompleted,
    bool? workScheduleCompleted,
    bool? techConsultationCompleted,
    bool? paymentCompleted,
    bool? modularUnitsCompleted,
    bool? orderingMaterialCompleted,
    bool? materialArrivalCompleted,
    DateTime? prerequisitesCompletedDate,
    DateTime? clientRequirementsCompletedDate,
    DateTime? siteMeasurementCompletedDate,
    DateTime? sampleDesignCompletedDate,
    DateTime? workScheduleCompletedDate,
    DateTime? techConsultationCompletedDate,
    DateTime? paymentCompletedDate,
    DateTime? modularUnitsCompletedDate,
    DateTime? orderingMaterialCompletedDate,
    DateTime? materialArrivalCompletedDate,
  }) {
    return ProjectStageState(
      projectId: projectId ?? this.projectId,
      currentStage: currentStage ?? this.currentStage,
      selectedPrerequisites: selectedPrerequisites ?? this.selectedPrerequisites,
      prerequisitesData: prerequisitesData ?? this.prerequisitesData,
      siteMeasurementFiles: siteMeasurementFiles ?? this.siteMeasurementFiles,
      designRooms: designRooms ?? this.designRooms,
      clientRequirements: clientRequirements ?? this.clientRequirements,
      projectWorkers: projectWorkers ?? this.projectWorkers,
      projectClients: projectClients ?? this.projectClients,
      techConsultationData: techConsultationData ?? this.techConsultationData,
      workScheduleData: workScheduleData ?? this.workScheduleData,
      prerequisitesCompleted: prerequisitesCompleted ?? this.prerequisitesCompleted,
      clientRequirementsCompleted: clientRequirementsCompleted ?? this.clientRequirementsCompleted,
      siteMeasurementCompleted: siteMeasurementCompleted ?? this.siteMeasurementCompleted,
      sampleDesignCompleted: sampleDesignCompleted ?? this.sampleDesignCompleted,
      workScheduleCompleted: workScheduleCompleted ?? this.workScheduleCompleted,
      techConsultationCompleted: techConsultationCompleted ?? this.techConsultationCompleted,
      ticketsOperationCompleted: ticketsOperationCompleted ?? this.ticketsOperationCompleted,
      paymentCompleted: paymentCompleted ?? this.paymentCompleted,
      modularUnitsCompleted: modularUnitsCompleted ?? this.modularUnitsCompleted,
      orderingMaterialCompleted: orderingMaterialCompleted ?? this.orderingMaterialCompleted,
      materialArrivalCompleted: materialArrivalCompleted ?? this.materialArrivalCompleted,
      prerequisitesCompletedDate: prerequisitesCompletedDate ?? this.prerequisitesCompletedDate,
      clientRequirementsCompletedDate: clientRequirementsCompletedDate ?? this.clientRequirementsCompletedDate,
      siteMeasurementCompletedDate: siteMeasurementCompletedDate ?? this.siteMeasurementCompletedDate,
      sampleDesignCompletedDate: sampleDesignCompletedDate ?? this.sampleDesignCompletedDate,
      workScheduleCompletedDate: workScheduleCompletedDate ?? this.workScheduleCompletedDate,
      techConsultationCompletedDate: techConsultationCompletedDate ?? this.techConsultationCompletedDate,
      paymentCompletedDate: paymentCompletedDate ?? this.paymentCompletedDate,
      modularUnitsCompletedDate: modularUnitsCompletedDate ?? this.modularUnitsCompletedDate,
      orderingMaterialCompletedDate: orderingMaterialCompletedDate ?? this.orderingMaterialCompletedDate,
      materialArrivalCompletedDate: materialArrivalCompletedDate ?? this.materialArrivalCompletedDate,
    );
  }
}
