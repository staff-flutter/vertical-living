import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'organization_event.dart';
import 'organization_state.dart';

class OrganizationBloc extends Bloc<OrganizationEvent, OrganizationState> {
  static final ApiService apiService = ApiService();

  // Cache keys
  static const String _staffCacheKey = 'cached_staff_';
  static const String _ctoCacheKey = 'cached_cto_';
  static const String _workerCacheKey = 'cached_worker_';
  static const String _clientCacheKey = 'cached_client_';
  static const String _cacheTimestampKey = '_timestamp';

  // Cache duration (5 minutes)
  static const Duration _cacheDuration = Duration(minutes: 5);

  OrganizationBloc() : super(OrganizationInitial()) {
    on<LoadOrganizations>(_onLoadOrganizations);
    on<CreateOrganization>(_onCreateOrganization);
    on<UpdateOrganization>(_onUpdateOrganization);
    on<UpdateOrganizationField>(_onUpdateOrganizationField);
    on<DeleteOrganization>(_onDeleteOrganization);
    on<GetStaffsOfOrganization>(_onGetStaffsOfOrganization);
    on<InviteStaffToOrganization>(_onInviteStaffToOrganization);
    on<RemoveStaffFromOrganization>(_onRemoveStaffFromOrganization);
    on<GetCTOsOfOrganization>(_onGetCTOsOfOrganization);
    on<InviteCTOToOrganization>(_onInviteCTOToOrganization);
    on<RemoveCTOFromOrganization>(_onRemoveCTOFromOrganization);
    on<GetWorkersOfOrganization>(_onGetWorkersOfOrganization);
    on<GetClientsOfOrganization>(_onGetClientsOfOrganization);
    on<RefreshStaffsOfOrganization>(_onRefreshStaffsOfOrganization);
    on<RefreshCTOsOfOrganization>(_onRefreshCTOsOfOrganization);
    on<RefreshWorkersOfOrganization>(_onRefreshWorkersOfOrganization);
    on<RefreshClientsOfOrganization>(_onRefreshClientsOfOrganization);
  }

  // ===================== LOAD ORGANIZATIONS =====================
  Future<void> _onLoadOrganizations(
    LoadOrganizations event,
    Emitter<OrganizationState> emit,
  ) async {
    //  print('🔄 OrganizationBloc: Loading organizations started');
    emit(OrganizationLoading());
    try {
      // print('📡 OrganizationBloc: Making API call to get organizations');
      final response = await apiService.getOrganizations();
      //print('📡 OrganizationBloc: API response received - success: ${response.success}');

      if (response.success && response.data != null) {
        final orgList = response.data as List<dynamic>;
        final organizations = orgList
            .map((e) => Organization.fromJson(e as Map<String, dynamic>))
            .toList();
        print(
          '✅ OrganizationBloc: ${organizations.length} organizations loaded successfully',
        );

        if (organizations.isEmpty) {
          print(
            '📭 OrganizationBloc: No organizations found - emitting OrganizationEmpty',
          );
          emit(OrganizationEmpty());
        } else {
          print(
            '📋 OrganizationBloc: Emitting OrganizationLoaded with ${organizations.length} organizations',
          );
          emit(OrganizationLoaded(organizations));
        }
      } else {
        print('❌ OrganizationBloc: API call failed - ${response.message}');

        // Check if it's a session expiry error
        if (response.message.toLowerCase().contains('session expired') ||
            response.message.toLowerCase().contains('unauthorized') ||
            response.message.toLowerCase().contains('401')) {
          print('🔐 OrganizationBloc: Session expired detected');
          emit(OrganizationError('Session expired. Please login again.'));
        } else {
          emit(OrganizationError(response.message));
        }
      }
    } catch (e) {
      print('💥 OrganizationBloc: Exception occurred - ${e.toString()}');

      // Check if it's a session expiry error
      final errorMessage = e.toString();
      if (errorMessage.toLowerCase().contains('session expired') ||
          errorMessage.toLowerCase().contains('unauthorized') ||
          errorMessage.toLowerCase().contains('401')) {
        print('🔐 OrganizationBloc: Session expired detected in exception');
        emit(OrganizationError('Session expired. Please login again.'));
      } else {
        emit(OrganizationError('Failed to load organizations: $e'));
      }
    }
  }

  // ===================== CREATE ORGANIZATION =====================
  Future<void> _onCreateOrganization(
    CreateOrganization event,
    Emitter<OrganizationState> emit,
  ) async {
    emit(OrganizationLoading());
    try {
      final response = await apiService.createOrganization(
        organizationName: event.organizationName,
        type: event.type,
        address: event.address,
        logoUrl: event.logoUrl,
        organizationPhoneNo: event.organizationPhoneNo,
      );

      if (response.success) {
        emit(OrganizationCreated());
        add(LoadOrganizations()); // Reload organizations
      } else {
        emit(
          OrganizationError(
            'Failed to create organization: ${response.message}',
          ),
        );
      }
    } catch (e) {
      emit(OrganizationError('Error creating organization: $e'));
    }
  }

  // ===================== UPDATE ORGANIZATION =====================
  Future<void> _onUpdateOrganization(
    UpdateOrganization event,
    Emitter<OrganizationState> emit,
  ) async {
    emit(OrganizationLoading());
    try {
      final response = await apiService.updateOrganization(
        orgId: event.orgId,
        organizationName: event.organizationName,
        address: event.address,
        organizationPhoneNo: event.organizationPhoneNo,
      );

      if (response.success) {
        emit(OrganizationUpdated());
        add(LoadOrganizations()); // Reload organizations
      } else {
        emit(
          OrganizationError(
            'Failed to update organization: ${response.message}',
          ),
        );
      }
    } catch (e) {
      emit(OrganizationError('Error updating organization: $e'));
    }
  }

  // ===================== UPDATE ORGANIZATION FIELD =====================
  Future<void> _onUpdateOrganizationField(
    UpdateOrganizationField event,
    Emitter<OrganizationState> emit,
  ) async {
    emit(OrganizationLoading());
    try {
      final response = await apiService.updateOrganizationField(
        orgId: event.orgId,
        fieldName: event.fieldName,
        fieldValue: event.fieldValue,
      );

      if (response.success) {
        emit(OrganizationUpdated());
        add(LoadOrganizations()); // Reload to show updated data
      } else {
        emit(OrganizationError('Failed to update: ${response.message}'));
      }
    } catch (e) {
      emit(OrganizationError('Error updating organization field: $e'));
    }
  }

  // ===================== DELETE ORGANIZATION =====================
  Future<void> _onDeleteOrganization(
    DeleteOrganization event,
    Emitter<OrganizationState> emit,
  ) async {
    emit(OrganizationLoading());
    try {
      final response = await apiService.deleteOrganization(event.orgId);

      if (response.success) {
        emit(OrganizationDeleted());
        add(LoadOrganizations()); // Reload organizations
      } else {
        emit(
          OrganizationError(
            'Failed to delete organization: ${response.message}',
          ),
        );
      }
    } catch (e) {
      emit(OrganizationError('Error deleting organization: $e'));
    }
  }

  // ===================== STAFF HANDLERS =====================

  // Future<void> _onGetStaffsOfOrganization(
  //     GetStaffsOfOrganization event,
  //     Emitter<OrganizationState> emit,
  //     ) async {
  //   try {
  //     final response = await apiService.getStaffsOfOrganization(orgId: event.orgId);
  //     if (response.success && response.data != null) {
  //       await _saveToCache(_staffCacheKey + event.orgId, response.data!);
  //       emit(StaffLoaded(response.data!));
  //     } else {
  //       emit(StaffLoaded([]));
  //     }
  //   } catch (e) {
  //     final cachedData = await _loadFromCache(_staffCacheKey + event.orgId, ignoreExpiry: true);
  //     emit(StaffLoaded(cachedData ?? []));
  //   }
  // }
  Future<void> _onGetStaffsOfOrganization(
    GetStaffsOfOrganization event,
    Emitter<OrganizationState> emit,
  ) async {
    try {
      final response = await apiService.getStaffsOfOrganization(
        orgId: event.orgId,
      );
      if (response.success && response.data != null) {
        final List<Map<String, dynamic>> staffs = (response.data as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        await _saveToCache(_staffCacheKey + event.orgId, staffs);
        emit(StaffLoaded(staffs));
      } else {
        emit(StaffLoaded([]));
      }
    } catch (e) {
      final cachedData = await _loadFromCache(
        _staffCacheKey + event.orgId,
        ignoreExpiry: true,
      );
      emit(StaffLoaded(cachedData ?? []));
    }
  }

  Future<void> _onInviteStaffToOrganization(
    InviteStaffToOrganization event,
    Emitter<OrganizationState> emit,
  ) async {
    emit(OrganizationLoading());
    try {
      final response = await apiService.inviteStaffToOrganization(
        organizationId: event.organizationId,
        specificRole: event.specificRole,
      );
      if (response.success && response.data != null) {
        final inviteLink = response.data!['inviteLink'] as String? ?? '';
        emit(StaffInviteLinkGenerated(inviteLink));
      } else {
        emit(
          OrganizationError(
            'Failed to generate invite link: ${response.message}',
          ),
        );
      }
    } catch (e) {
      emit(OrganizationError('Error generating invite link: $e'));
    }
  }

  Future<void> _onRemoveStaffFromOrganization(
    RemoveStaffFromOrganization event,
    Emitter<OrganizationState> emit,
  ) async {
    emit(OrganizationLoading());
    try {
      final response = await apiService.removeStaffFromOrganization(
        staffId: event.staffId,
        orgId: event.orgId,
      );
      if (response.success) {
        await _clearCache(_staffCacheKey + event.orgId);
        emit(StaffRemoved());
        add(GetStaffsOfOrganization(event.orgId));
      } else {
        emit(OrganizationError('Failed to remove staff: ${response.message}'));
      }
    } catch (e) {
      emit(OrganizationError('Error removing staff: $e'));
    }
  }

  // ===================== CTO HANDLERS =====================

  Future<void> _onGetCTOsOfOrganization(
    GetCTOsOfOrganization event,
    Emitter<OrganizationState> emit,
  ) async {
    try {
      final cachedData = await _loadFromCache(_ctoCacheKey + event.orgId);
      if (cachedData != null) {
        emit(CTOLoaded(cachedData));
        return;
      }

      final response = await apiService.getCTOsOfOrganization(
        orgId: event.orgId,
      );
      if (response.success && response.data != null) {
        await _saveToCache(_ctoCacheKey + event.orgId, response.data!);
        emit(CTOLoaded(response.data!));
      } else {
        emit(CTOLoaded([]));
      }
    } catch (e) {
      final cachedData = await _loadFromCache(
        _ctoCacheKey + event.orgId,
        ignoreExpiry: true,
      );
      emit(CTOLoaded(cachedData ?? []));
    }
  }

  Future<void> _onInviteCTOToOrganization(
    InviteCTOToOrganization event,
    Emitter<OrganizationState> emit,
  ) async {
    emit(OrganizationLoading());
    try {
      final response = await apiService.inviteCTOToOrganization(
        organizationId: event.organizationId,
      );
      if (response.success && response.data != null) {
        final inviteLink = response.data!['inviteLink'] as String? ?? '';
        emit(CTOInviteLinkGenerated(inviteLink));
      } else {
        emit(
          OrganizationError(
            'Failed to generate CTO invite link: ${response.message}',
          ),
        );
      }
    } catch (e) {
      emit(OrganizationError('Error generating CTO invite link: $e'));
    }
  }

  Future<void> _onRemoveCTOFromOrganization(
    RemoveCTOFromOrganization event,
    Emitter<OrganizationState> emit,
  ) async {
    emit(OrganizationLoading());
    try {
      final response = await apiService.removeCTOFromOrganization(
        ctoId: event.ctoId,
        orgId: event.orgId,
      );
      if (response.success) {
        emit(CTORemoved());
        add(GetCTOsOfOrganization(event.orgId)); // Reload CTOs
      } else {
        emit(OrganizationError('Failed to remove CTO: ${response.message}'));
      }
    } catch (e) {
      emit(OrganizationError('Error removing CTO: $e'));
    }
  }

  // ===================== WORKER HANDLERS =====================

  Future<void> _onGetWorkersOfOrganization(
    GetWorkersOfOrganization event,
    Emitter<OrganizationState> emit,
  ) async {
    try {
      final cachedData = await _loadFromCache(_workerCacheKey + event.orgId);
      if (cachedData != null) {
        emit(WorkersOfOrgLoaded(cachedData));
        return;
      }

      // Use organization-specific worker endpoint if available
      final response = await ApiService.getUsersByRole(
        organizationId: event.orgId,
        role: 'worker',
      );
      if (response.success && response.data != null) {
        final workers = response.data!
            .map((e) => e as Map<String, dynamic>)
            .toList();
        await _saveToCache(_workerCacheKey + event.orgId, workers);
        emit(WorkersOfOrgLoaded(workers));
      } else {
        emit(WorkersOfOrgLoaded([]));
      }
    } catch (e) {
      final cachedData = await _loadFromCache(
        _workerCacheKey + event.orgId,
        ignoreExpiry: true,
      );
      emit(WorkersOfOrgLoaded(cachedData ?? []));
    }
  }

  // ===================== CLIENT HANDLERS =====================

  Future<void> _onGetClientsOfOrganization(
    GetClientsOfOrganization event,
    Emitter<OrganizationState> emit,
  ) async {
    try {
      final cachedData = await _loadFromCache(_clientCacheKey + event.orgId);
      if (cachedData != null) {
        emit(ClientsOfOrgLoaded(cachedData));
        return;
      }

      final response = await ApiService.getUsersByRole(
        organizationId: event.orgId,
        role: 'client',
      );
      if (response.success && response.data != null) {
        final clients = response.data!
            .map((e) => e as Map<String, dynamic>)
            .toList();
        await _saveToCache(_clientCacheKey + event.orgId, clients);
        emit(ClientsOfOrgLoaded(clients));
      } else {
        emit(ClientsOfOrgLoaded([]));
      }
    } catch (e) {
      final cachedData = await _loadFromCache(
        _clientCacheKey + event.orgId,
        ignoreExpiry: true,
      );
      emit(ClientsOfOrgLoaded(cachedData ?? []));
    }
  }

  // ===================== REFRESH HANDLERS =====================

  Future<void> _onRefreshStaffsOfOrganization(
    RefreshStaffsOfOrganization event,
    Emitter<OrganizationState> emit,
  ) async {
    try {
      await _clearCache(_staffCacheKey + event.orgId);
      final response = await apiService.getStaffsOfOrganization(
        orgId: event.orgId,
      );
      if (response.success && response.data != null) {
        await _saveToCache(_staffCacheKey + event.orgId, response.data!);
        emit(StaffLoaded(response.data!));
      } else {
        emit(StaffLoaded([]));
      }
    } catch (e) {
      emit(StaffLoaded([]));
    }
  }

  Future<void> _onRefreshCTOsOfOrganization(
    RefreshCTOsOfOrganization event,
    Emitter<OrganizationState> emit,
  ) async {
    try {
      await _clearCache(_ctoCacheKey + event.orgId);
      final response = await apiService.getCTOsOfOrganization(
        orgId: event.orgId,
      );
      if (response.success && response.data != null) {
        await _saveToCache(_ctoCacheKey + event.orgId, response.data!);
        emit(CTOLoaded(response.data!));
      } else {
        emit(CTOLoaded([]));
      }
    } catch (e) {
      emit(CTOLoaded([]));
    }
  }

  Future<void> _onRefreshWorkersOfOrganization(
    RefreshWorkersOfOrganization event,
    Emitter<OrganizationState> emit,
  ) async {
    try {
      await _clearCache(_workerCacheKey + event.orgId);
      final response = await ApiService.getUsersByRole(
        organizationId: event.orgId,
        role: 'worker',
      );
      if (response.success && response.data != null) {
        final workers = response.data!
            .map((e) => e as Map<String, dynamic>)
            .toList();
        await _saveToCache(_workerCacheKey + event.orgId, workers);
        emit(WorkersOfOrgLoaded(workers));
      } else {
        emit(WorkersOfOrgLoaded([]));
      }
    } catch (e) {
      emit(WorkersOfOrgLoaded([]));
    }
  }

  Future<void> _onRefreshClientsOfOrganization(
    RefreshClientsOfOrganization event,
    Emitter<OrganizationState> emit,
  ) async {
    try {
      await _clearCache(_clientCacheKey + event.orgId);
      final response = await ApiService.getUsersByRole(
        organizationId: event.orgId,
        role: 'client',
      );
      if (response.success && response.data != null) {
        final clients = response.data!
            .map((e) => e as Map<String, dynamic>)
            .toList();
        await _saveToCache(_clientCacheKey + event.orgId, clients);
        emit(ClientsOfOrgLoaded(clients));
      } else {
        emit(ClientsOfOrgLoaded([]));
      }
    } catch (e) {
      emit(ClientsOfOrgLoaded([]));
    }
  }

  // ===================== CACHE HELPER METHODS =====================

  Future<List<Map<String, dynamic>>?> _loadFromCache(
    String key, {
    bool ignoreExpiry = false,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(key);
      final timestampKey = key + _cacheTimestampKey;
      final timestamp = prefs.getInt(timestampKey);

      if (cachedJson == null || timestamp == null) return null;

      if (!ignoreExpiry) {
        final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
        final now = DateTime.now();
        if (now.difference(cacheTime) > _cacheDuration) return null;
      }

      final List<dynamic> decoded = jsonDecode(cachedJson);
      return decoded.map((e) => e as Map<String, dynamic>).toList();
    } catch (e) {
      return null;
    }
  }

  Future<void> _saveToCache(String key, List<Map<String, dynamic>> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(data);
      final timestampKey = key + _cacheTimestampKey;

      await prefs.setString(key, jsonString);
      await prefs.setInt(timestampKey, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      // Ignore cache save errors
    }
  }

  Future<void> _clearCache(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final timestampKey = key + _cacheTimestampKey;
      await prefs.remove(key);
      await prefs.remove(timestampKey);
    } catch (e) {
      // Ignore cache clear errors
    }
  }
}
