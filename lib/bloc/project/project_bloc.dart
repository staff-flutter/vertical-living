import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/bloc/project/project_event.dart';
import 'package:vertical_living/bloc/project/project_state.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


class ProjectBloc extends Bloc<ProjectEvent, ProjectState> {
  final ApiService _apiService = ApiService();

  ProjectBloc() : super(ProjectInitial()) {
    on<GetAllProjects>(_onGetAllProjects);
    on<CreateProject>(_onCreateProject);
    on<GetWorkersByProject>(_onGetWorkersByProject);
    on<InviteWorkerToProject>(_onInviteWorkerToProject);
    on<RemoveWorkerFromProject>(_onRemoveWorkerFromProject);
    on<GetClientsByProject>(_onGetClientsByProject);
    on<InviteClientToProject>(_onInviteClientToProject);
    on<DeleteProject>(_onDeleteProject);
    on<UpdateProject>(_onUpdateProject);
    on<GetPrerequisitesDetails>(_onGetPrerequisitesDetails);
    on<UpdatePrerequisitesNotes>(_onUpdatePrerequisitesNotes);
    on<UpdatePrerequisitesBoolean>(_onUpdatePrerequisitesBoolean);
  }

  Future<void> _onGetAllProjects(
      GetAllProjects event,
      Emitter<ProjectState> emit,
      ) async {
    emit(ProjectLoading());
    try {
      final response = await _apiService.getProjects(event.orgId);
      if (response.success && response.data != null) {
        final projects = response.data!.map((e) => e as Map<String, dynamic>).toList();
        emit(ProjectsLoaded(projects));
      } else {
        emit(ProjectError(response.message));
      }
    } catch (e) {
      emit(ProjectError(e.toString()));
    }
  }

  Future<void> _onCreateProject(
      CreateProject event,
      Emitter<ProjectState> emit,
      ) async {
    emit(ProjectLoading());
    try {
      final response = await _apiService.createProject(
        organizationId: event.organizationId,
        projectName: event.name,
        description: event.description ?? '',
        tags: event.tags ?? [],
        startDate: event.startDate,
        endDate: event.endDate ?? event.startDate.add(Duration(days: event.durationDays)),
        dueDate: event.dueDate ?? event.startDate.add(Duration(days: event.durationDays)),
        durationInDays: event.durationDays,
        priority: event.priority,
        status: event.status,
      );

      if (response.success && response.data != null) {
        emit(ProjectCreated(response.data!));

        // ✅ AUTOMATICALLY RELOAD PROJECTS AFTER CREATING
        add(GetAllProjects(event.organizationId));
      } else {
        emit(ProjectError(response.message));
      }
    } catch (e) {
      emit(ProjectError(e.toString()));
    }
  }


  Future<void> _onGetWorkersByProject(
      GetWorkersByProject event,
      Emitter<ProjectState> emit,
      ) async {
    emit(ProjectLoading());
    try {
      final response = await _apiService.getWorkersByProject(
        projectId: event.projectId,
      );
      if (response.success && response.data != null) {
        emit(WorkersLoaded(response.data!));
      } else {
        emit(ProjectError(response.message));
      }
    } catch (e) {
      emit(ProjectError(e.toString()));
    }
  }

  Future<void> _onInviteWorkerToProject(
      InviteWorkerToProject event,
      Emitter<ProjectState> emit,
      ) async {
    emit(ProjectLoading());
    try {
      final response = await _apiService.inviteWorkerToProject(
        organizationId: event.organizationId,
        projectId: event.projectId,
      );
      if (response.success && response.data != null) {
        final inviteLink = response.data!['inviteLink'] as String;
        emit(WorkerInviteLinkGenerated(inviteLink));
      } else {
        emit(ProjectError(response.message));
      }
    } catch (e) {
      emit(ProjectError(e.toString()));
    }
  }

  Future<void> _onRemoveWorkerFromProject(
      RemoveWorkerFromProject event,
      Emitter<ProjectState> emit,
      ) async {
    emit(ProjectLoading());
    try {
      final response = await _apiService.removeWorkerFromProject(
        orgId: event.orgId,
        workerId: event.workerId,
        projectId: event.projectId,
      );
      if (response.success) {
        emit(WorkerRemoved());
      } else {
        emit(ProjectError(response.message));
      }
    } catch (e) {
      emit(ProjectError(e.toString()));
    }
  }

  Future<void> _onGetClientsByProject(
      GetClientsByProject event,
      Emitter<ProjectState> emit,
      ) async {
    emit(ProjectLoading());
    try {
      final response = await _apiService.getClientsByProject(
        orgId: event.orgId,
        projectId: event.projectId,
      );
      if (response.success && response.data != null) {
        emit(ClientsLoaded(response.data!));
      } else {
        emit(ProjectError(response.message));
      }
    } catch (e) {
      emit(ProjectError(e.toString()));
    }
  }

  Future<void> _onInviteClientToProject(
      InviteClientToProject event,
      Emitter<ProjectState> emit,
      ) async {
    emit(ProjectLoading());
    try {
      final response = await _apiService.inviteClientToProject(
        projectId: event.projectId,
        organizationId: event.organizationId,
      );
      if (response.success && response.data != null) {
        final inviteLink = response.data!['inviteLink'] as String;
        emit(ClientInviteLinkGenerated(inviteLink));
      } else {
        emit(ProjectError(response.message));
      }
    } catch (e) {
      emit(ProjectError(e.toString()));
    }
  }

  Future<void> _onDeleteProject(
      DeleteProject event,
      Emitter<ProjectState> emit,
      ) async {
    emit(ProjectLoading());
    try {
      final response = await _apiService.deleteProject(event.projectId);
      if (response.success) {
        emit(ProjectDeleted());
      } else {
        emit(ProjectError(response.message));
      }
    } catch (e) {
      emit(ProjectError(e.toString()));
    }
  }

  Future<void> _onUpdateProject(
      UpdateProject event,
      Emitter<ProjectState> emit,
      ) async {
    emit(ProjectLoading());
    try {
      final response = await _apiService.updateProject(
        projectId: event.projectId,
        projectName: event.name,
        description: event.description ?? '',
        tags: event.tags ?? [],
        startDate: event.startDate,
        endDate: event.endDate ?? event.startDate.add(Duration(days: event.durationDays)),
        dueDate: event.dueDate ?? event.startDate.add(Duration(days: event.durationDays)),
        durationInDays: event.durationDays,
        priority: event.priority,
        status: event.status,
      );
      if (response.success) {
        emit(ProjectUpdated());
      } else {
        emit(ProjectError(response.message));
      }
    } catch (e) {
      emit(ProjectError(e.toString()));
    }
  }

  Future<void> _onGetPrerequisitesDetails(
      GetPrerequisitesDetails event,
      Emitter<ProjectState> emit,
      ) async {
    emit(ProjectLoading());
    try {
      final response = await ApiService.getPrerequisites(projectId: event.projectId);
      if (response.success && response.data != null) {
        emit(PrerequisitesLoaded(response.data!));
      } else {
        emit(ProjectError(response.message));
      }
    } catch (e) {
      emit(ProjectError('Failed to load prerequisites: ${e.toString()}'));
    }
  }

  Future<void> _onUpdatePrerequisitesNotes(
      UpdatePrerequisitesNotes event,
      Emitter<ProjectState> emit,
      ) async {
    try {
      final response = await ApiService.updatePrerequisitesNotes(
        id: event.prerequisitesId,
        section: event.section,
        notes: event.notes,
      );
      if (response.success && response.data != null) {
        emit(PrerequisitesUpdated(response.data!));
      } else {
        emit(ProjectError(response.message));
      }
    } catch (e) {
      emit(ProjectError('Failed to update prerequisites notes: ${e.toString()}'));
    }
  }

  Future<void> _onUpdatePrerequisitesBoolean(
      UpdatePrerequisitesBoolean event,
      Emitter<ProjectState> emit,
      ) async {
    try {
      final response = await ApiService.updatePrerequisitesBoolean(
        id: event.prerequisitesId,
        section: event.section,
        isRequired: event.isRequired,
      );
      if (response.success && response.data != null) {
        emit(PrerequisitesUpdated(response.data!));
      } else {
        emit(ProjectError(response.message));
      }
    } catch (e) {
      emit(ProjectError('Failed to update prerequisites: ${e.toString()}'));
    }
  }
}
