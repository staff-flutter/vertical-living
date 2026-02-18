# Vertical Living - Flutter App

A comprehensive Flutter application for managing construction projects, orders, materials, and procurement processes with role-based access control.

## 📱 App Overview

Vertical Living is a construction management app that handles:
- **Multi-role Authentication**: Owner, CTO, Staff, Worker, Client access
- **Organization Management**: Create and manage multiple organizations
- **Project Lifecycle**: From requirements to delivery
- **Material Management**: Ordering, procurement, and tracking
- **Staff & Task Management**: Assignment and progress tracking
- **Quality Control**: Checks and reporting at each stage
- **Real-time Updates**: Live project status and notifications

## 🏗️ Architecture & Design Patterns

### Project Structure
```
lib/
├── bloc/                    # BLoC state management
│   ├── login_bloc.dart     # Authentication logic
│   ├── organization/       # Organization management
│   ├── project/           # Project state management
│   └── loading/           # Global loading states
├── models/                 # Data models & entities
│   ├── user_role.dart     # Role-based access definitions
│   ├── organization.dart  # Organization data structure
│   └── project.dart       # Project models
├── services/              # API & business logic layer
│   ├── core/              # Core API services
│   │   ├── api_service_auth.dart  # Main API client
│   │   └── session_manager.dart   # Session handling
│   ├── orders/            # Order management APIs
│   ├── project/           # Project-related services
│   └── staff/             # Staff management
├── utils/                 # Helper utilities
│   ├── responsive_helper.dart     # Screen adaptation
│   ├── toast_helper.dart         # User notifications
│   └── validators.dart           # Form validation
├── views/                 # UI screens & pages
│   ├── auth/              # Authentication screens
│   ├── dashboard/         # Main dashboard views
│   ├── orders/            # Order management UI
│   └── project/           # Project management UI
├── widgets/               # Reusable UI components
└── main.dart             # App entry point with BLoC setup
```

### Architecture Patterns

#### 1. **BLoC Pattern** (Business Logic Component)
- **Purpose**: Separates business logic from UI
- **Implementation**: `flutter_bloc` package
- **Key BLoCs**:
  - `LoginBloc`: Handles authentication flow
  - `OrganizationBloc`: Manages organization CRUD operations
  - `ProjectBloc`: Project lifecycle management
  - `LoadingBloc`: Global loading state management

#### 2. **Repository Pattern**
- **API Services**: Centralized data access layer
- **Error Handling**: Consistent error management across services
- **Response Wrapper**: `ApiResponse<T>` for standardized API responses

#### 3. **Responsive Design Pattern**
- **ResponsiveHelper**: Adaptive UI measurements
- **Breakpoint System**: Mobile, tablet, desktop layouts
- **Scalable Components**: Auto-adjusting fonts, spacing, and layouts

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.8.1+)
- Dart SDK
- Android Studio / VS Code
- Device/Emulator for testing

### Installation
```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd vertical_living

# Install dependencies
flutter pub get

# Run the app
flutter run
```

## 🔐 Authentication Flow

### User Roles & Access Levels
```dart
enum UserRole {
  owner,    // Full system access
  cto,      // Technical oversight
  staff,    // Project management
  worker,   // Task execution
  client,   // Project viewing
}
```

### Authentication Process
1. **Role Selection**: User selects their role on login screen
2. **Credential Validation**: Email/password verification via role-specific endpoints
3. **Session Management**: Cookie-based session with auto-refresh
4. **Role-based Navigation**: Different dashboards per role

### Login Endpoints by Role
```dart
// Owner/Admin
POST /api/auth/login

// CTO
POST /api/auth/CTO/login

// Staff
POST /api/auth/staff/login

// Worker
POST /api/auth/worker/login

// Client
POST /api/auth/client/login
```

## 🏢 Organization Management Flow

### Organization Lifecycle
```
Create Organization → Invite Members → Manage Projects → Track Progress
```

### Key Features
- **Multi-organization Support**: Users can belong to multiple organizations
- **Role-based Invitations**: Generate invite links for different roles
- **Organization Dashboard**: Centralized management interface

### Organization APIs
```dart
// Create organization
POST /api/orgs/createorganziation

// Get organizations
GET /api/orgs/getorganizations

// Update organization
PUT /api/orgs/updateorganization/{orgId}

// Delete organization
DELETE /api/orgs/deleteorganization/{orgId}
```

## 📋 Project Management Flow

### Project Stages
```
1. Requirements Form → 2. Site Measurement → 3. Sample Design → 
4. Technical Consultation → 5. Payment Confirmation → 6. Material Ordering → 
7. Material Arrival → 8. Work Tasks → 9. Installation → 
10. Quality Check → 11. Cleaning → 12. Project Delivery
```

### Stage Management
Each stage has:
- **Timer Tracking**: Start/stop timers for duration monitoring
- **Completion Status**: Mark stages as complete
- **File Uploads**: Attach relevant documents/images
- **Notes System**: Add stage-specific notes

### Project APIs
```dart
// Create project
POST /api/project/createproject/{organizationId}

// Get projects
GET /api/project/getprojects/{organizationId}

// Update project
PUT /api/project/updateproject/{projectId}

// Delete project
DELETE /api/project/deleteproject/{projectId}
```

## 📦 Order Management System

### Common Order Flow
```
Create Order → Add Items → Upload Files → Submit → Send to Procurement → Generate PDF
```

### Order Management Features
- **Sub-item Management**: Add/update/delete order items
- **File Attachments**: Upload images and PDFs
- **Procurement Integration**: Send orders to procurement team
- **PDF Generation**: Create order summaries

### Order APIs
```dart
// Get single order item
GET /api/commonorder/{orderId}/{orderItemId}/getsingleordereditem

// Add sub-item
POST /api/commonorder/{orderId}/unit/addsubitem

// Send to procurement
PUT /api/commonorder/{orderId}/{orderItemId}/{organizationId}/senttoprocurement

// Generate PDF
PATCH /api/commonorder/generatelink/{orderId}/{organizationId}/{orderItemId}
```

## 👥 Staff & Team Management

### Team Structure
- **Organization Owner**: Full administrative access
- **CTO**: Technical oversight and project management
- **Staff**: Project execution and task management
- **Workers**: On-site task completion
- **Clients**: Project viewing and feedback

### Invitation System
```dart
// Generate invite links
POST /api/orgs/invitestafftoorganization
POST /api/orgs/invitectotoorganization
POST /api/orgs/inviteworker/
POST /api/orgs/inviteclienttoproject
```

## 🎨 UI/UX Guidelines

### Design System
- **Primary Color**: `Color(0xFF3B82F6)` (Blue)
- **Success**: `Color(0xFF10B981)` (Green)
- **Warning**: `Color(0xFFF59E0B)` (Orange)
- **Error**: `Color(0xFFEF4444)` (Red)
- **Background**: `Color(0xFFF8FAFC)` (Light Gray)

### Responsive Design Implementation
```dart
final r = ResponsiveHelper(context);

// Responsive font size
Text('Title', style: TextStyle(fontSize: r.getFontSize(18)))

// Responsive spacing
SizedBox(height: r.getSpacing(16))

// Responsive padding
Container(padding: r.getPagePadding())
```

### Component Guidelines
- **Cards**: White background with subtle shadows
- **Buttons**: Gradient backgrounds with rounded corners
- **Forms**: Consistent input styling with validation
- **Loading**: CircularProgressIndicator with branded colors

## 🔧 Adding New Features

### 1. Create New API Service
```dart
// lib/services/your_feature/your_feature_apis.dart
class YourFeatureService {
  static final Dio _dio = ApiService.dio;
  
  static Future<ApiResponse<Map<String, dynamic>>> yourMethod() async {
    try {
      final response = await _dio.get('/api/your-endpoint');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }
}
```

### 2. Create BLoC for State Management
```dart
// lib/bloc/your_feature/your_feature_bloc.dart
class YourFeatureBloc extends Bloc<YourFeatureEvent, YourFeatureState> {
  YourFeatureBloc() : super(YourFeatureInitial()) {
    on<LoadYourFeature>(_onLoadYourFeature);
  }

  Future<void> _onLoadYourFeature(
    LoadYourFeature event,
    Emitter<YourFeatureState> emit,
  ) async {
    emit(YourFeatureLoading());
    try {
      final response = await YourFeatureService.yourMethod();
      if (response.success) {
        emit(YourFeatureLoaded(response.data));
      } else {
        emit(YourFeatureError(response.message));
      }
    } catch (e) {
      emit(YourFeatureError(e.toString()));
    }
  }
}
```

### 3. Create UI Page
```dart
// lib/views/your_feature/your_page.dart
class YourPage extends StatefulWidget {
  @override
  State<YourPage> createState() => _YourPageState();
}

class _YourPageState extends State<YourPage> {
  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(title: Text('Your Page')),
      body: BlocBuilder<YourFeatureBloc, YourFeatureState>(
        builder: (context, state) {
          if (state is YourFeatureLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is YourFeatureLoaded) {
            return SingleChildScrollView(
              padding: r.getPagePadding(),
              child: Column(
                children: [
                  // Your UI components
                ],
              ),
            );
          }
          if (state is YourFeatureError) {
            return Center(child: Text(state.message));
          }
          return const SizedBox();
        },
      ),
    );
  }
}
```

## 🔍 Debugging & Troubleshooting

### Debug Statements
Add debug prints for API calls:
```dart
print('DEBUG: API call started');
print('DEBUG: Response: $response');
print('DEBUG: Error: $error');
```

### Common Issues & Solutions

#### 1. Authentication Errors
- **Issue**: 401 Unauthorized responses
- **Solution**: Check session validity, refresh tokens, or redirect to login

#### 2. Navigation Issues
- **Issue**: Missing required parameters
- **Solution**: Verify all required parameters are passed in navigation

#### 3. UI Overflow
- **Issue**: RenderFlex overflow errors
- **Solution**: Use ResponsiveHelper for proper spacing and sizing

#### 4. API Errors
- **Issue**: Network connectivity or endpoint errors
- **Solution**: Use `ApiService.getDetailedErrorMessage()` for user-friendly errors

### Error Handling Pattern
```dart
try {
  final response = await ApiService.yourApiCall();
  if (response.success) {
    // Handle success
  } else {
    ToastHelper.showError(response.message);
  }
} catch (e) {
  final errorMessage = ApiService.getDetailedErrorMessage(e);
  ToastHelper.showError(errorMessage);
}
```

## 📱 Testing Guidelines

### Manual Testing Checklist
- [ ] Test on different screen sizes (phone, tablet)
- [ ] Test orientation changes (portrait/landscape)
- [ ] Test network connectivity issues
- [ ] Test all user roles and permissions
- [ ] Test error scenarios and edge cases

### Key Test Scenarios
- **Authentication Flow**: Login/logout for all roles
- **Organization Management**: Create, update, delete organizations
- **Project Lifecycle**: Complete project from start to finish
- **Order Management**: Create orders, add items, generate PDFs
- **File Operations**: Upload, view, delete files
- **Navigation**: All screen transitions and back navigation

## 🚀 Deployment

### Build Commands
```bash
# Android APK
flutter build apk --release

# Android App Bundle (recommended for Play Store)
flutter build appbundle --release

# iOS (requires macOS and Xcode)
flutter build ios --release
```

### Environment Configuration
- **API Base URL**: Configure in `lib/services/core/api_service_auth.dart`
- **App Icons**: Update in `assets/icons/app_icon.png`
- **App Name**: Configure in `pubspec.yaml` and platform-specific files

## 📚 Key Dependencies

### Core Packages
```yaml
dependencies:
  flutter_bloc: ^9.1.1          # State management
  dio: ^5.3.2                   # HTTP client
  dio_cookie_manager: ^3.1.1    # Cookie management
  shared_preferences: ^2.5.3    # Local storage
  responsive_sizer: ^3.3.1      # Responsive design
  
  # UI & UX
  fluttertoast: ^9.0.0         # Toast notifications
  cached_network_image: ^3.3.1  # Image caching
  photo_view: ^0.15.0          # Image viewer
  
  # File & Media
  image_picker: ^1.0.0         # Camera/gallery access
  file_picker: ^8.0.0+1        # File selection
  url_launcher: ^6.2.0         # External URLs
  
  # Utilities
  intl: ^0.20.2                # Internationalization
  form_field_validator: ^1.1.0 # Form validation
```

## 🤝 Contributing Guidelines

### Code Style
- Use meaningful variable and function names
- Add comments for complex business logic
- Follow Flutter/Dart naming conventions
- Use ResponsiveHelper for all UI measurements

### Git Workflow
1. Create feature branch from main
2. Implement changes with proper testing
3. Ensure no breaking changes
4. Create pull request with detailed description
5. Code review and merge

### Development Best Practices
- **State Management**: Use BLoC for complex state, StatefulWidget for simple local state
- **API Calls**: Always use try-catch with proper error handling
- **UI Components**: Create reusable widgets for common UI patterns
- **Performance**: Use const constructors where possible
- **Security**: Never hardcode sensitive data, use environment variables

## 📞 Support & Documentation

### Getting Help
1. Check existing code patterns for similar implementations
2. Review API documentation for endpoint specifications
3. Test on multiple devices and screen sizes
4. Use debug statements for troubleshooting
5. Follow the established architecture patterns

### Code Examples
The app contains comprehensive examples of:
- **Authentication Flow**: `lib/views/auth/common_login_page.dart`
- **BLoC Implementation**: `lib/bloc/organization/organization_bloc.dart`
- **API Service**: `lib/services/core/api_service_auth.dart`
- **Responsive UI**: `lib/views/dashboard/organization_dashboard.dart`
- **Order Management**: `lib/views/orders/export_order_material_page.dart`

---

## 🔄 Recent Updates & Features

### Latest Enhancements
- **Multi-BLoC Architecture**: Improved state management with separate BLoCs
- **Enhanced Error Handling**: User-friendly error messages with detailed logging
- **Responsive Design System**: Consistent UI across all screen sizes
- **Session Management**: Automatic token refresh and session validation
- **File Upload System**: Support for images and PDFs with progress tracking
- **Real-time Updates**: Live project status and notification system

This README serves as a comprehensive guide for developers to understand, maintain, and extend the Vertical Living application effectively.