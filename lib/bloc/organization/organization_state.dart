import 'package:equatable/equatable.dart';

import 'package:vertical_living/models/organization.dart';

abstract class OrganizationState extends Equatable {
  @override
  List<Object?> get props => [];
}

class OrganizationInitial extends OrganizationState {}

class OrganizationLoading extends OrganizationState {}

class OrganizationEmpty extends OrganizationState {}

class OrganizationLoaded extends OrganizationState {
  final List<Organization> organizations;

  OrganizationLoaded(this.organizations);

  @override
  List<Object?> get props => [organizations];
}

class OrganizationCreated extends OrganizationState {}

class OrganizationUpdated extends OrganizationState {}

class OrganizationDeleted extends OrganizationState {}

class OrganizationError extends OrganizationState {
  final String message;

  OrganizationError(this.message);

  @override
  List<Object?> get props => [message];
}
// ===================== STAFF STATES =====================

class StaffLoaded extends OrganizationState {
  final List<Map<String, dynamic>> staffs;

   StaffLoaded(this.staffs);

  @override
  List<Object?> get props => [staffs];
}

class StaffInviteLinkGenerated extends OrganizationState {
  final String inviteLink;

   StaffInviteLinkGenerated(this.inviteLink);

  @override
  List<Object?> get props => [inviteLink];
}

class StaffRemoved extends OrganizationState {
   StaffRemoved();

  @override
  List<Object?> get props => [];
}

// ===================== CTO STATES =====================

class CTOLoaded extends OrganizationState {
  final List<Map<String, dynamic>> ctos;

  CTOLoaded(this.ctos);

  @override
  List<Object?> get props => [ctos];
}

class CTOInviteLinkGenerated extends OrganizationState {
  final String inviteLink;

  CTOInviteLinkGenerated(this.inviteLink);

  @override
  List<Object?> get props => [inviteLink];
}

class CTORemoved extends OrganizationState {
  CTORemoved();

  @override
  List<Object?> get props => [];
}

// ===================== WORKER STATES =====================

class WorkersOfOrgLoaded extends OrganizationState {
  final List<Map<String, dynamic>> workers;

  WorkersOfOrgLoaded(this.workers);

  @override
  List<Object?> get props => [workers];
}

// ===================== CLIENT STATES =====================

class ClientsOfOrgLoaded extends OrganizationState {
  final List<Map<String, dynamic>> clients;

  ClientsOfOrgLoaded(this.clients);

  @override
  List<Object?> get props => [clients];
}

