class WorkEvent {
  final String id;
  final String date;  // YYYY-MM-DD string for consistency
  final String unit;  // Or room
  final String description;
  final String startTime;
  final String endTime;
  final String materials;
  final String manpower;
  final String status;
  final String? scheduleId;  // The main schedule ID for updates
  final List<String>? uploadedImages;  // Store uploaded image URLs

  WorkEvent({
    required this.id,
    required this.date,
    required this.unit,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.materials,
    required this.manpower,
    this.status = 'planned',
    this.scheduleId,
    this.uploadedImages,
  });

  DateTime get parsedDate => DateTime.parse(date);
  Map<String, dynamic> toJson() => {
    '_id': id,
    'datePlanned': _convertDateToISO(date),
    'room': unit,
    'workDescription': description,
    'startTime': startTime,
    'endTime': endTime,
    'materialsNeeded': materials.split(', ').where((m) => m.isNotEmpty).toList(),
    'manpower': int.tryParse(manpower) ?? 1,
    'status': status,
    'uploadedImages': [],
  };
  
  String _convertDateToISO(String dateStr) {
    try {
      // If already in ISO format, return as-is
      if (dateStr.contains('T') && dateStr.contains('Z')) {
        return dateStr;
      }
      
      // Handle different date formats
      if (dateStr.contains('-')) {
        final parts = dateStr.split('-');
        if (parts.length == 3) {
          // Check if first part is year (4 digits)
          if (parts[0].length == 4) {
            // Already yyyy-mm-dd format
            return '${parts[0]}-${parts[1].padLeft(2, '0')}-${parts[2].padLeft(2, '0')}T00:00:00.000Z';
          } else {
            // Convert dd-mm-yyyy to yyyy-mm-dd
            // parts[0] = day, parts[1] = month, parts[2] = year
            return '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}T00:00:00.000Z';
          }
        }
      }
      
      // Try to parse as DateTime if it's a valid date string
      final parsed = DateTime.parse(dateStr);
      return parsed.toIso8601String();
    } catch (e) {
      // If all else fails, return current date
      return DateTime.now().toIso8601String();
    }
  }
}