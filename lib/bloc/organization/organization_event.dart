import 'package:equatable/equatable.dart';
abstract class OrganizationEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadOrganizations extends OrganizationEvent {}

class CreateOrganization extends OrganizationEvent {
  final String organizationName;
  final String type;
  final String address;
  final String logoUrl;
  final String organizationPhoneNo;

  CreateOrganization({
    required this.organizationName,
    required this.type,
    required this.address,
    required this.logoUrl,
    required this.organizationPhoneNo,
  });

  @override
  List<Object?> get props => [organizationName, type, address, logoUrl, organizationPhoneNo];
}

class UpdateOrganization extends OrganizationEvent {
  final String orgId;
  final String organizationName;
  final String address;
  final String organizationPhoneNo;
  final String projectId;

  UpdateOrganization({
    required this.projectId,
    required this.orgId,
    required this.organizationName,
    required this.address,
    required this.organizationPhoneNo,
  });

  @override
  List<Object?> get props => [orgId, organizationName, address, organizationPhoneNo];
}
class UpdateOrganizationField extends OrganizationEvent {
  final String orgId;
  final String fieldName;
  final String fieldValue;

   UpdateOrganizationField({
    required this.orgId,
    required this.fieldName,
    required this.fieldValue,
  });

  @override
  List<Object?> get props => [orgId, fieldName, fieldValue];
}
class DeleteOrganization extends OrganizationEvent {
  final String orgId;

  DeleteOrganization(this.orgId);

  @override
  List<Object?> get props => [orgId];
}

// ===================== STAFF EVENTS =====================

class GetStaffsOfOrganization extends OrganizationEvent {
  final String orgId;

   GetStaffsOfOrganization(this.orgId);

  @override
  List<Object?> get props => [orgId];
}

class InviteStaffToOrganization extends OrganizationEvent {
  final String organizationId;
  final String specificRole;

   InviteStaffToOrganization({
    required this.organizationId,
    required this.specificRole,
  });

  @override
  List<Object?> get props => [organizationId, specificRole];
}

class RemoveStaffFromOrganization extends OrganizationEvent {
  final String staffId;
  final String orgId;

   RemoveStaffFromOrganization({
    required this.staffId,
    required this.orgId,
  });

  @override
  List<Object?> get props => [staffId, orgId];
}

// ===================== CTO EVENTS =====================

class GetCTOsOfOrganization extends OrganizationEvent {
  final String orgId;

   GetCTOsOfOrganization(this.orgId);

  @override
  List<Object?> get props => [orgId];
}

class InviteCTOToOrganization extends OrganizationEvent {
  final String organizationId;

  InviteCTOToOrganization(this.organizationId);

  @override
  List<Object?> get props => [organizationId];
}

class RemoveCTOFromOrganization extends OrganizationEvent {
  final String ctoId;
  final String orgId;

   RemoveCTOFromOrganization({
    required this.ctoId,
    required this.orgId,
  });

  @override
  List<Object?> get props => [ctoId, orgId];
}

// ===================== WORKER EVENTS =====================

class GetWorkersOfOrganization extends OrganizationEvent {
  final String orgId;

  GetWorkersOfOrganization(this.orgId);

  @override
  List<Object?> get props => [orgId];
}

// ===================== CLIENT EVENTS =====================

class GetClientsOfOrganization extends OrganizationEvent {
  final String orgId;

  GetClientsOfOrganization(this.orgId);

  @override
  List<Object?> get props => [orgId];
}

// ===================== REFRESH EVENTS =====================

class RefreshStaffsOfOrganization extends OrganizationEvent {
  final String orgId;

  RefreshStaffsOfOrganization(this.orgId);

  @override
  List<Object?> get props => [orgId];
}

class RefreshCTOsOfOrganization extends OrganizationEvent {
  final String orgId;

  RefreshCTOsOfOrganization(this.orgId);

  @override
  List<Object?> get props => [orgId];
}

class RefreshWorkersOfOrganization extends OrganizationEvent {
  final String orgId;

  RefreshWorkersOfOrganization(this.orgId);

  @override
  List<Object?> get props => [orgId];
}

class RefreshClientsOfOrganization extends OrganizationEvent {
  final String orgId;

  RefreshClientsOfOrganization(this.orgId);

  @override
  List<Object?> get props => [orgId];
}
