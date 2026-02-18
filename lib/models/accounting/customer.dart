
import 'dart:convert';

Customer customerFromJson(String str) => Customer.fromJson(json.decode(str));

String customerToJson(Customer data) => json.encode(data.toJson());

class Customer {
    final String id;
    final String organizationId;
    final String firstName;
    final String companyName;
    final String email;
    final Phone phone;
    final String language;
    final String pan;
    final String tan;
    final String gstin;
    final String currency;
    final String bankAccNo;
    final String accHolderName;
    final String bankName;
    final String bankBranch;
    final String ifscCode;
    final dynamic mainImage;
    final List<Document> documents;
    final DateTime createdAt;
    final DateTime updatedAt;

    Customer({
        required this.id,
        required this.organizationId,
        required this.firstName,
        required this.companyName,
        required this.email,
        required this.phone,
        required this.language,
        required this.pan,
        required this.tan,
        required this.gstin,
        required this.currency,
        required this.bankAccNo,
        required this.accHolderName,
        required this.bankName,
        required this.bankBranch,
        required this.ifscCode,
        required this.mainImage,
        required this.documents,
        required this.createdAt,
        required this.updatedAt,
    });

    factory Customer.fromJson(Map<String, dynamic> json) => Customer(
        id: json["_id"] ?? '',
        organizationId: json["organizationId"] ?? '',
        firstName: json["firstName"] ?? '',
        companyName: json["companyName"] ?? '',
        email: json["email"] ?? '',
        phone: json["phone"] != null ? Phone.fromJson(json["phone"]) : Phone(work: '', mobile: ''),
        language: json["language"] ?? '',
        pan: json["pan"] ?? '',
        tan: json["tan"] ?? '',
        gstin: json["gstin"] ?? '',
        currency: json["currency"] ?? '',
        bankAccNo: json["bankAccNo"] ?? '',
        accHolderName: json["accHolderName"] ?? '',
        bankName: json["bankName"] ?? '',
        bankBranch: json["bankBranch"] ?? '',
        ifscCode: json["ifscCode"] ?? '',
        mainImage: json["mainImage"],
        documents: json["documents"] != null ? List<Document>.from(json["documents"].map((x) => Document.fromJson(x))) : [],
        createdAt: json["createdAt"] != null ? DateTime.parse(json["createdAt"]) : DateTime.now(),
        updatedAt: json["updatedAt"] != null ? DateTime.parse(json["updatedAt"]) : DateTime.now(),
    );

    Map<String, dynamic> toJson() => {
        "_id": id,
        "organizationId": organizationId,
        "firstName": firstName,
        "companyName": companyName,
        "email": email,
        "phone": phone.toJson(),
        "language": language,
        "pan": pan,
        "tan": tan,
        "gstin": gstin,
        "currency": currency,
        "bankAccNo": bankAccNo,
        "accHolderName": accHolderName,
        "bankName": bankName,
        "bankBranch": bankBranch,
        "ifscCode": ifscCode,
        "mainImage": mainImage,
        "documents": List<dynamic>.from(documents.map((x) => x.toJson())),
        "createdAt": createdAt.toIso8601String(),
        "updatedAt": updatedAt.toIso8601String(),
    };
}

class Document {
    final String type;
    final String url;
    final String originalName;
    final DateTime uploadedAt;
    final String id;

    Document({
        required this.type,
        required this.url,
        required this.originalName,
        required this.uploadedAt,
        required this.id,
    });

    factory Document.fromJson(Map<String, dynamic> json) => Document(
        type: json["type"] ?? '',
        url: json["url"] ?? '',
        originalName: json["originalName"] ?? '',
        uploadedAt: json["uploadedAt"] != null ? DateTime.parse(json["uploadedAt"]) : DateTime.now(),
        id: json["_id"] ?? '',
    );

    Map<String, dynamic> toJson() => {
        "type": type,
        "url": url,
        "originalName": originalName,
        "uploadedAt": uploadedAt.toIso8601String(),
        "_id": id,
    };
}

class Phone {
    final String work;
    final String mobile;

    Phone({
        required this.work,
        required this.mobile,
    });

    factory Phone.fromJson(Map<String, dynamic> json) => Phone(
        work: json["work"] ?? '',
        mobile: json["mobile"] ?? '',
    );

    Map<String, dynamic> toJson() => {
        "work": work,
        "mobile": mobile,
    };
}
