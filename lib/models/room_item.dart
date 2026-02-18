class RoomItem {
  final String id;
  final String itemName;
  final int quantity;
  final String unit;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  RoomItem({
    required this.id,
    required this.itemName,
    required this.quantity,
    required this.unit,
    this.createdAt,
    this.updatedAt,
  });

  factory RoomItem.fromMap(Map<String, dynamic> map) {
    return RoomItem(
      id: map['_id']?.toString() ?? '',
      itemName: map['itemName']?.toString() ?? '',
      quantity: map['quantity'] ?? 0,
      unit: map['unit']?.toString() ?? '',
      createdAt: map['createdAt'] != null ? DateTime.tryParse(map['createdAt']) : null,
      updatedAt: map['updatedAt'] != null ? DateTime.tryParse(map['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'itemName': itemName,
      'quantity': quantity,
      'unit': unit,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}

class ProjectRoom {
  final String id;
  final String roomName;
  final List<RoomItem> items;
  final List<UploadedFile> files;
  final DateTime? createdAt;
  final double? length;
  final double? breadth;
  final double? height;

  ProjectRoom({
    required this.id,
    required this.roomName,
    this.items = const [],
    this.files = const [],
    this.createdAt,
    this.length,
    this.breadth,
    this.height,
  });

  ProjectRoom copyWith({
    String? id,
    String? roomName,
    List<RoomItem>? items,
    List<UploadedFile>? files,
    DateTime? createdAt,
    double? length,
    double? breadth,
    double? height,
  }) {
    return ProjectRoom(
      id: id ?? this.id,
      roomName: roomName ?? this.roomName,
      items: items ?? this.items,
      files: files ?? this.files,
      createdAt: createdAt ?? this.createdAt,
      length: length ?? this.length,
      breadth: breadth ?? this.breadth,
      height: height ?? this.height,
    );
  }

  factory ProjectRoom.fromMap(dynamic map) {
    if (map is! Map<String, dynamic>) {
      throw ArgumentError('Expected Map<String, dynamic>, got ${map.runtimeType}');
    }
    
    List<UploadedFile> filesList = [];
    try {
      final filesData = map['files'] ?? map['uploads'];
      if (filesData != null && filesData is List) {
        filesList = filesData
            .where((item) => item != null && item is Map)
            .map((file) => UploadedFile.fromMap(Map<String, dynamic>.from(file as Map)))
            .toList();
      }
    } catch (e) {
      
    }
    
    return ProjectRoom(
      id: map['_id']?.toString() ?? '',
      roomName: map['roomName']?.toString() ?? map['name']?.toString() ?? '',
      items: (map['items'] as List<dynamic>?)
          ?.map((item) => RoomItem.fromMap(item as Map<String, dynamic>))
          .toList() ?? [],
      files: filesList,
      createdAt: map['createdAt'] != null ? DateTime.tryParse(map['createdAt']) : null,
      length: map['length']?.toDouble(),
      breadth: map['breadth']?.toDouble(),
      height: map['height']?.toDouble(),
    );
  }

  factory ProjectRoom.fromJson(Map<String, dynamic> json) => ProjectRoom.fromMap(json);

  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'roomName': roomName,
      'items': items.map((item) => item.toMap()).toList(),
      'files': files.map((file) => file.toMap()).toList(),
      'createdAt': createdAt?.toIso8601String(),
      'length': length,
      'breadth': breadth,
      'height': height,
    };
  }
}

class UploadedFile {
  final String id;
  final String fileName;
  final String fileUrl;
  final String fileType;
  final int fileSize;
  final DateTime? uploadedAt;

  UploadedFile({
    required this.id,
    required this.fileName,
    required this.fileUrl,
    required this.fileType,
    required this.fileSize,
    this.uploadedAt,
  });

  factory UploadedFile.fromMap(Map<String, dynamic> map) {
    return UploadedFile(
      id: map['_id']?.toString() ?? '',
      fileName: map['originalName']?.toString() ?? map['fileName']?.toString() ?? '',
      fileUrl: map['url']?.toString() ?? map['fileUrl']?.toString() ?? '',
      fileType: map['type']?.toString() ?? map['fileType']?.toString() ?? '',
      fileSize: (map['fileSize'] is int) ? map['fileSize'] : (int.tryParse(map['fileSize']?.toString() ?? '0') ?? 0),
      uploadedAt: map['uploadedAt'] != null ? DateTime.tryParse(map['uploadedAt']) : null,
    );
  }

  factory UploadedFile.fromJson(Map<String, dynamic> json) => UploadedFile.fromMap(json);

  Map<String, dynamic> toMap() {
    return {
      '_id': id,
      'originalName': fileName,
      'url': fileUrl,
      'type': fileType,
      'fileSize': fileSize,
      'uploadedAt': uploadedAt?.toIso8601String(),
    };
  }
}

class ClientData {
  final String clientName;
  final String email;
  final String whatsapp;
  final String location;

  ClientData({
    required this.clientName,
    required this.email,
    required this.whatsapp,
    required this.location,
  });

  factory ClientData.fromMap(Map<String, dynamic> map) {
    return ClientData(
      clientName: map['clientName']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      whatsapp: map['whatsapp']?.toString() ?? '',
      location: map['location']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'clientName': clientName,
      'email': email,
      'whatsapp': whatsapp,
      'location': location,
    };
  }
}
