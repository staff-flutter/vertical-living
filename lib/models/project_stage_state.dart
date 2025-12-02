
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
  final bool productDeliveryCompleted;
  final bool installationCompleted;
  final bool QualityCheckCompleted;
  final bool CleaningCompleted;

  // Stage completion dates
  final DateTime? CleaningCompletedDate;
  final DateTime? QualityCheckCompletedDate;
  final DateTime? installationCompletedDate;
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
  final DateTime? productDeliveryCompletedDate;

  const ProjectStageState( {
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
    this.ticketsOperationCompleted = false,
    this.paymentCompleted = false,
    this.modularUnitsCompleted = false,
    this.orderingMaterialCompleted = false,
    this.materialArrivalCompleted = false,
    this.productDeliveryCompleted = false,
    this.installationCompleted = false,
    this.QualityCheckCompleted = false,
    this.CleaningCompleted = false,
    this.CleaningCompletedDate,
    this.QualityCheckCompletedDate, this.installationCompletedDate,
    this.prerequisitesCompletedDate,
    this.clientRequirementsCompletedDate,
    this.siteMeasurementCompletedDate,
    this.sampleDesignCompletedDate,
    this.workScheduleCompletedDate,
    this.techConsultationCompletedDate,
    this.paymentCompletedDate,
    this.modularUnitsCompletedDate,
    this.orderingMaterialCompletedDate,
    this.materialArrivalCompletedDate,
    this.ticketsOperationCompletedDate,
    this.productDeliveryCompletedDate,
  });

  // ✅ ================== ADD THIS FACTORY CONSTRUCTOR ==================
  factory ProjectStageState.fromJson(Map<String, dynamic> json) {
    // Helper function to safely parse dates
    DateTime? _parseDate(String? dateString) {
      return dateString == null ? null : DateTime.tryParse(dateString);
    }

    return ProjectStageState(
      projectId: json['projectId'] ?? '',
      currentStage: json['currentStage'] ?? 0,
      selectedPrerequisites: Map<String, bool>.from(json['selectedPrerequisites'] ?? {}),
      prerequisitesData: Map<String, dynamic>.from(json['prerequisitesData'] ?? {}),
      siteMeasurementFiles: List<String>.from(json['siteMeasurementFiles'] ?? []),
      designRooms: List<Map<String, dynamic>>.from(json['designRooms'] ?? []),
      clientRequirements: Map<String, dynamic>.from(json['clientRequirements'] ?? {}),
      projectWorkers: List<Map<String, dynamic>>.from(json['projectWorkers'] ?? []),
      projectClients: List<Map<String, dynamic>>.from(json['projectClients'] ?? []),
      techConsultationData: Map<String, dynamic>.from(json['techConsultationData'] ?? {}),
      workScheduleData: Map<String, dynamic>.from(json['workScheduleData'] ?? {}),

      // --- FIX: Add '?? false' to all boolean fields to prevent the null error ---
      prerequisitesCompleted: json['prerequisitesCompleted'] ?? false,
      clientRequirementsCompleted: json['clientRequirementsCompleted'] ?? false,
      siteMeasurementCompleted: json['siteMeasurementCompleted'] ?? false,
      sampleDesignCompleted: json['sampleDesignCompleted'] ?? false,
      workScheduleCompleted: json['workScheduleCompleted'] ?? false,
      techConsultationCompleted: json['techConsultationCompleted'] ?? false,
      ticketsOperationCompleted: json['ticketsOperationCompleted'] ?? false,
      paymentCompleted: json['paymentCompleted'] ?? false,
      modularUnitsCompleted: json['modularUnitsCompleted'] ?? false,
      orderingMaterialCompleted: json['orderingMaterialCompleted'] ?? false,
      materialArrivalCompleted: json['materialArrivalCompleted'] ?? false,
      productDeliveryCompleted: json['productDeliveryCompleted'] ?? false,
      installationCompleted: json['installationCompleted'] ?? false,
      QualityCheckCompleted: json['QualityCheckCompleted'] ?? false,
      CleaningCompleted: json['CleaningCompleted'] ?? false,
      // Safely parse all date fields
      prerequisitesCompletedDate: _parseDate(json['prerequisitesCompletedDate']),
      clientRequirementsCompletedDate: _parseDate(json['clientRequirementsCompletedDate']),
      siteMeasurementCompletedDate: _parseDate(json['siteMeasurementCompletedDate']),
      sampleDesignCompletedDate: _parseDate(json['sampleDesignCompletedDate']),
      workScheduleCompletedDate: _parseDate(json['workScheduleCompletedDate']),
      techConsultationCompletedDate: _parseDate(json['techConsultationCompletedDate']),
      paymentCompletedDate: _parseDate(json['paymentCompletedDate']),
      modularUnitsCompletedDate: _parseDate(json['modularUnitsCompletedDate']),
      orderingMaterialCompletedDate: _parseDate(json['orderingMaterialCompletedDate']),
      materialArrivalCompletedDate: _parseDate(json['materialArrivalCompletedDate']),
      ticketsOperationCompletedDate: _parseDate(json['ticketsOperationCompletedDate']),
      productDeliveryCompletedDate: _parseDate(json['productDeliveryCompletedDate']),
      installationCompletedDate: _parseDate(json['installationCompletedDate']),
      CleaningCompletedDate: _parseDate(json['CleaningCompletedDate']),
      QualityCheckCompletedDate: _parseDate(json['QualityCheckCompletedDate'])
    );
  }
  // ✅ ================== END OF ADDED CODE ==================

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
    bool? ticketsOperationCompleted,
    bool? paymentCompleted,
    bool? modularUnitsCompleted,
    bool? orderingMaterialCompleted,
    bool? materialArrivalCompleted,
    bool? productDeliveryCompleted,
    bool? installationCompleted,
    bool? CleaningCompleted,
    bool? QualityCheckCompleted,
    DateTime? installationCompletedDate,
    DateTime? CleaningCompletedDate,
    DateTime? QualityCheckCompletedDate,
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
    DateTime? ticketsOperationCompletedDate,
    DateTime? productDeliveryCompletedDate,
  }) {
    return ProjectStageState(
      projectId: projectId ?? this.projectId,
      currentStage: currentStage ?? this.currentStage,
      selectedPrerequisites:
      selectedPrerequisites ?? this.selectedPrerequisites,
      prerequisitesData: prerequisitesData ?? this.prerequisitesData,
      siteMeasurementFiles: siteMeasurementFiles ?? this.siteMeasurementFiles,
      designRooms: designRooms ?? this.designRooms,
      clientRequirements: clientRequirements ?? this.clientRequirements,
      projectWorkers: projectWorkers ?? this.projectWorkers,
      projectClients: projectClients ?? this.projectClients,
      techConsultationData: techConsultationData ?? this.techConsultationData,
      workScheduleData: workScheduleData ?? this.workScheduleData,
      prerequisitesCompleted:
      prerequisitesCompleted ?? this.prerequisitesCompleted,
      clientRequirementsCompleted:
      clientRequirementsCompleted ?? this.clientRequirementsCompleted,
      siteMeasurementCompleted:
      siteMeasurementCompleted ?? this.siteMeasurementCompleted,
      sampleDesignCompleted:
      sampleDesignCompleted ?? this.sampleDesignCompleted,
      workScheduleCompleted:
      workScheduleCompleted ?? this.workScheduleCompleted,
      techConsultationCompleted:
      techConsultationCompleted ?? this.techConsultationCompleted,
      ticketsOperationCompleted:
      ticketsOperationCompleted ?? this.ticketsOperationCompleted,
      paymentCompleted: paymentCompleted ?? this.paymentCompleted,
      modularUnitsCompleted:
      modularUnitsCompleted ?? this.modularUnitsCompleted,
      orderingMaterialCompleted:
      orderingMaterialCompleted ?? this.orderingMaterialCompleted,
      materialArrivalCompleted:
      materialArrivalCompleted ?? this.materialArrivalCompleted,
      productDeliveryCompleted:
      productDeliveryCompleted ?? this.productDeliveryCompleted,
      prerequisitesCompletedDate:
      prerequisitesCompletedDate ?? this.prerequisitesCompletedDate,
      clientRequirementsCompletedDate:
      clientRequirementsCompletedDate ??
          this.clientRequirementsCompletedDate,
      siteMeasurementCompletedDate:
      siteMeasurementCompletedDate ?? this.siteMeasurementCompletedDate,
      sampleDesignCompletedDate:
      sampleDesignCompletedDate ?? this.sampleDesignCompletedDate,
      workScheduleCompletedDate:
      workScheduleCompletedDate ?? this.workScheduleCompletedDate,
      techConsultationCompletedDate:
      techConsultationCompletedDate ??
          this.techConsultationCompletedDate,
      paymentCompletedDate:
      paymentCompletedDate ?? this.paymentCompletedDate,
      modularUnitsCompletedDate:
      modularUnitsCompletedDate ?? this.modularUnitsCompletedDate,
      orderingMaterialCompletedDate: orderingMaterialCompletedDate ??
          this.orderingMaterialCompletedDate,
      materialArrivalCompletedDate:
      materialArrivalCompletedDate ?? this.materialArrivalCompletedDate,
      ticketsOperationCompletedDate:
      ticketsOperationCompletedDate ?? this.ticketsOperationCompletedDate,
      productDeliveryCompletedDate:
      productDeliveryCompletedDate ?? this.productDeliveryCompletedDate,
      installationCompleted: installationCompleted ?? this.installationCompleted,
      installationCompletedDate: installationCompletedDate ?? this.installationCompletedDate,
      QualityCheckCompleted: QualityCheckCompleted ?? this.QualityCheckCompleted,
      QualityCheckCompletedDate: QualityCheckCompletedDate ?? this.QualityCheckCompletedDate,
      CleaningCompleted: CleaningCompleted ?? this.CleaningCompleted,
      CleaningCompletedDate: CleaningCompletedDate ?? this.CleaningCompletedDate,
    );
  }
}
