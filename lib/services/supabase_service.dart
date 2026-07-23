import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/env.dart';
import '../models/app_user.dart';
import '../models/lawyer.dart';
import '../models/case.dart';
import '../models/hearing.dart';
import '../models/appointment.dart';
import '../models/chat_message.dart';
import '../models/ai_query.dart';
import '../models/notification.dart';
import '../models/complaint.dart';
import '../models/payment.dart';
import '../models/document.dart';

class SupabaseService extends ChangeNotifier {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  bool _initialized = false;
  bool _useMockMode = false;
  SupabaseClient? _client;

  // Currently logged in user profile
  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;

  bool get isLoggedIn => _currentUser != null;
  bool get useMockMode => _useMockMode;
  List<NotificationModel> get mockNotifications => _mockNotifications;

  // In-Memory Mock Database for offline demo fallback
  final List<AppUser> _mockUsers = [];
  final List<Lawyer> _mockLawyers = [];
  final List<CaseModel> _mockCases = [];
  final List<Hearing> _mockHearings = [];
  final List<Appointment> _mockAppointments = [];
  final List<Payment> _mockPayments = [];
  final List<DocumentModel> _mockDocuments = [];
  final List<ChatMessage> _mockMessages = [];
  final List<AiQuery> _mockAiQueries = [];
  final List<NotificationModel> _mockNotifications = [];
  final List<Complaint> _mockComplaints = [];

  Future<void> init() async {
    if (_initialized) return;

    final url = Env.supabaseUrl;
    final anonKey = Env.supabaseAnonKey;

    if (url.isEmpty || url.contains("your-project-id") || anonKey.isEmpty || anonKey.contains("anon-key")) {
      print("Supabase: Missing/invalid credentials in .env. Starting in Mock Mode.");
      _useMockMode = true;
      _seedMockData();
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
      return;
    }

    try {
      await Supabase.initialize(
        url: url,
        anonKey: anonKey,
      );
      _client = Supabase.instance.client;
      _initialized = true;
      print("Supabase: Initialized successfully in Cloud Mode.");

      // Check active session
      final session = _client!.auth.currentSession;
      if (session != null && session.user != null) {
        await fetchUserProfile(session.user.id);
      }
    } catch (e) {
      print("Supabase: Initialization failed: $e. Falling back to Mock Mode.");
      _useMockMode = true;
      _seedMockData();
      _initialized = true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }

  // Seed mock data for verification
  void _seedMockData() {
    // 1. Mock Lawyers
    final lawyerIds = [
      "lawyer-uuid-1",
      "lawyer-uuid-2",
      "lawyer-uuid-3",
      "lawyer-uuid-4"
    ];
    _mockLawyers.addAll([
      Lawyer(
        lawyerId: "lawyer-profile-1",
        userId: lawyerIds[0],
        barCouncilNo: "BAR/12345/2020",
        specialization: ["Criminal Law", "Constitutional Law"],
        experience: 12,
        qualification: "LL.M, Harvard Law School",
        consultationFee: 1500.0,
        officeAddress: "402 Supreme Court Chambers, Sector 3",
        city: "New Delhi",
        state: "Delhi",
        availabilityStatus: "Available",
        verificationStatus: "Verified",
        rating: 4.9,
        fullName: "Adv. Rajesh Kumar",
        profilePhoto: "https://images.unsplash.com/photo-1560250097-0b93528c311a?w=150",
      ),
      Lawyer(
        lawyerId: "lawyer-profile-2",
        userId: lawyerIds[1],
        barCouncilNo: "BAR/98765/2018",
        specialization: ["Family Law", "Civil Litigation"],
        experience: 8,
        qualification: "B.A. LL.B (Hons.), NLSIU Bangalore",
        consultationFee: 1000.0,
        officeAddress: "Flat 10B, Green Park View, Bandra West",
        city: "Mumbai",
        state: "Maharashtra",
        availabilityStatus: "Available",
        verificationStatus: "Verified",
        rating: 4.7,
        fullName: "Adv. Sneha Kulkarni",
        profilePhoto: "https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=150",
      ),
      Lawyer(
        lawyerId: "lawyer-profile-3",
        userId: lawyerIds[2],
        barCouncilNo: "BAR/54321/2015",
        specialization: ["Corporate Law", "Intellectual Property"],
        experience: 10,
        qualification: "LL.M, London School of Economics",
        consultationFee: 2500.0,
        officeAddress: "Cyber Towers, Phase 2, Hitec City",
        city: "Hyderabad",
        state: "Telangana",
        availabilityStatus: "Available",
        verificationStatus: "Verified",
        rating: 4.8,
        fullName: "Adv. Vikram Reddy",
        profilePhoto: "https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150",
      ),
      Lawyer(
        lawyerId: "lawyer-profile-4",
        userId: lawyerIds[3],
        barCouncilNo: "BAR/76543/2022",
        specialization: ["Labor & Employment Law", "Criminal Law"],
        experience: 4,
        qualification: "LL.B, Delhi University",
        consultationFee: 750.0,
        officeAddress: "Chamber 210, District Court Complex",
        city: "Noida",
        state: "Uttar Pradesh",
        availabilityStatus: "Available",
        verificationStatus: "Verified",
        rating: 4.5,
        fullName: "Adv. Amit Sharma",
        profilePhoto: "https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=150",
      ),
    ]);
  }

  // Fetch public.users profile details
  Future<AppUser?> fetchUserProfile(String userId) async {
    if (_useMockMode) {
      final match = _mockUsers.firstWhere(
        (u) => u.userId == userId,
        orElse: () => AppUser(
          userId: userId,
          fullName: "John Doe",
          email: "user@example.com",
          phone: "+91 99999 88888",
          gender: "Male",
          dob: DateTime(1995, 8, 15),
          address: "123, Park Avenue, Connaught Place, New Delhi",
          profilePhoto: "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150",
          role: "User",
          accountStatus: "Active",
          emailVerified: true,
          createdAt: DateTime.now(),
        ),
      );
      _currentUser = match;
      if (!_mockUsers.contains(match)) {
        _mockUsers.add(match);
      }
      notifyListeners();
      return _currentUser;
    }

    try {
      final data = await _client!
          .from('users')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (data != null) {
        _currentUser = AppUser.fromJson(data);
        notifyListeners();
        return _currentUser;
      }
    } catch (e) {
      print("Supabase: Fetch user profile failed: $e");
    }
    return null;
  }

  // ----------------------------------------------------------------------------
  // AUTH METHODS
  // ----------------------------------------------------------------------------

  // User Sign Up
  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    if (_useMockMode) {
      final mockId = "mock-user-uuid-${DateTime.now().millisecondsSinceEpoch}";
      final newUser = AppUser(
        userId: mockId,
        fullName: fullName,
        email: email,
        phone: phone,
        role: "User",
        accountStatus: "Active",
        emailVerified: false,
        createdAt: DateTime.now(),
      );
      _mockUsers.add(newUser);
      _currentUser = newUser;
      
      // Auto seed custom notification
      _mockNotifications.add(NotificationModel(
        notificationId: "notif-welcome",
        userId: mockId,
        title: "Welcome to JusticeConnect!",
        message: "Hello $fullName, thank you for registering. You can now use the AI legal assistant, upload documents and search for lawyers.",
        notificationType: "General",
        status: "unread",
        createdAt: DateTime.now(),
      ));

      notifyListeners();
      return true;
    }

    try {
      final response = await _client!.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'role': 'User',
        },
      );

      if (response.user != null) {
        // public.users gets populated automatically via trigger.
        // Wait a small delay and fetch it.
        await Future.delayed(const Duration(milliseconds: 1000));
        
        // Let's also update phone details in user profile since SignUp metadata does not map to database phone column directly
        await _client!.from('users').update({
          'phone': phone,
        }).eq('user_id', response.user!.id);
        
        await fetchUserProfile(response.user!.id);
        return true;
      }
    } catch (e) {
      print("Supabase: SignUp failed: $e");
      rethrow;
    }
    return false;
  }

  // User Sign In
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    if (_useMockMode) {
      final match = _mockUsers.firstWhere(
        (u) => u.email.toLowerCase() == email.toLowerCase(),
        orElse: () => AppUser(
          userId: "mock-user-login-uuid",
          fullName: "John Doe",
          email: email,
          phone: "+91 98765 43210",
          gender: "Male",
          dob: DateTime(1990, 1, 1),
          address: "Metro Chambers, New Delhi",
          role: "User",
          accountStatus: "Active",
          emailVerified: true,
          createdAt: DateTime.now(),
        ),
      );
      
      if (!_mockUsers.contains(match)) {
        _mockUsers.add(match);
      }
      _currentUser = match;
      notifyListeners();
      return true;
    }

    try {
      final response = await _client!.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        await fetchUserProfile(response.user!.id);
        
        // Update last login
        await _client!.from('users').update({
          'last_login': DateTime.now().toIso8601String(),
        }).eq('user_id', response.user!.id);

        return true;
      }
    } catch (e) {
      print("Supabase: Login failed: $e");
      rethrow;
    }
    return false;
  }

  // Password reset request
  Future<void> sendPasswordResetEmail(String email) async {
    if (_useMockMode) {
      // Simulate password reset email sent
      await Future.delayed(const Duration(milliseconds: 800));
      return;
    }
    try {
      await _client!.auth.resetPasswordForEmail(email);
    } catch (e) {
      print("Supabase: Reset password failed: $e");
      rethrow;
    }
  }

  // Sign Out
  Future<void> signOut() async {
    if (_useMockMode) {
      _currentUser = null;
      notifyListeners();
      return;
    }
    try {
      await _client!.auth.signOut();
      _currentUser = null;
      notifyListeners();
    } catch (e) {
      print("Supabase: Signout failed: $e");
    }
  }

  // ----------------------------------------------------------------------------
  // USER PROFILE METHODS
  // ----------------------------------------------------------------------------

  // Update profile
  Future<bool> updateProfile(AppUser updatedUser) async {
    if (_useMockMode) {
      final index = _mockUsers.indexWhere((u) => u.userId == updatedUser.userId);
      if (index != -index) {
        _mockUsers[index] = updatedUser;
      }
      _currentUser = updatedUser;
      notifyListeners();
      return true;
    }

    try {
      await _client!.from('users').update(updatedUser.toJson()).eq('user_id', updatedUser.userId);
      _currentUser = updatedUser;
      notifyListeners();
      return true;
    } catch (e) {
      print("Supabase: Profile update failed: $e");
      rethrow;
    }
  }

  // Upload photo
  Future<String> uploadProfilePhoto(File file) async {
    final fileName = "profile_${_currentUser?.userId}_${DateTime.now().millisecondsSinceEpoch}.jpg";
    if (_useMockMode) {
      await Future.delayed(const Duration(milliseconds: 1000));
      // Just return a local placeholder or online fallback
      final mockPhotoUrl = "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150";
      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(profilePhoto: mockPhotoUrl);
      }
      notifyListeners();
      return mockPhotoUrl;
    }

    try {
      // Upload to bucket 'avatars'
      final path = await _client!.storage.from('avatars').upload(
            fileName,
            file,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
          );

      final publicUrl = _client!.storage.from('avatars').getPublicUrl(fileName);
      if (_currentUser != null) {
        final updated = _currentUser!.copyWith(profilePhoto: publicUrl);
        await updateProfile(updated);
      }
      return publicUrl;
    } catch (e) {
      print("Supabase: Storage upload failed: $e");
      rethrow;
    }
  }

  // ----------------------------------------------------------------------------
  // LAWYER SEARCH METHODS
  // ----------------------------------------------------------------------------

  // Get list of verified lawyers
  Future<List<Lawyer>> searchLawyers({
    String? query,
    String? specialization,
    String? city,
    double? maxFee,
    double? minRating,
  }) async {
    if (_useMockMode) {
      Iterable<Lawyer> list = _mockLawyers;
      if (query != null && query.isNotEmpty) {
        list = list.where((l) =>
            l.fullName!.toLowerCase().contains(query.toLowerCase()) ||
            l.barCouncilNo.toLowerCase().contains(query.toLowerCase()));
      }
      if (specialization != null && specialization != 'All') {
        list = list.where((l) => l.specialization.any((s) => s.toLowerCase().contains(specialization.toLowerCase())));
      }
      if (city != null && city.isNotEmpty) {
        list = list.where((l) => l.city!.toLowerCase().contains(city.toLowerCase()));
      }
      if (maxFee != null) {
        list = list.where((l) => l.consultationFee <= maxFee);
      }
      if (minRating != null) {
        list = list.where((l) => l.rating >= minRating);
      }
      return list.toList();
    }

    try {
      var dbQuery = _client!
          .from('lawyer_profile')
          .select('*, users!inner(full_name, profile_photo)')
          .eq('verification_status', 'Verified');

      if (specialization != null && specialization != 'All') {
        dbQuery = dbQuery.contains('specialization', [specialization]);
      }
      if (city != null && city.isNotEmpty) {
        dbQuery = dbQuery.ilike('city', '%$city%');
      }
      if (maxFee != null) {
        dbQuery = dbQuery.lte('consultation_fee', maxFee);
      }

      final List data = await dbQuery;
      List<Lawyer> result = data.map((json) => Lawyer.fromJson(json)).toList();

      if (query != null && query.isNotEmpty) {
        result = result.where((l) => l.fullName!.toLowerCase().contains(query.toLowerCase())).toList();
      }
      if (minRating != null) {
        result = result.where((l) => l.rating >= minRating).toList();
      }
      return result;
    } catch (e) {
      print("Supabase: Lawyer search failed: $e");
      return [];
    }
  }

  // Get recommended lawyers by category
  Future<List<Lawyer>> getRecommendedLawyers(String category) async {
    final list = await searchLawyers();
    return list
        .where((l) => l.specialization.any((s) => s.toLowerCase().contains(category.toLowerCase())))
        .toList();
  }

  // ----------------------------------------------------------------------------
  // CASE & REQUEST WORKFLOW
  // ----------------------------------------------------------------------------

  // Send request / Create case
  Future<CaseModel> createCaseRequest({
    required String title,
    required String category,
    required String description,
    required String priority,
    required String lawyerId,
    List<File>? attachments,
  }) async {
    final userUuid = _currentUser?.userId ?? 'anonymous';
    if (_useMockMode) {
      final caseId = "mock-case-uuid-${DateTime.now().millisecondsSinceEpoch}";
      final lawyer = _mockLawyers.firstWhere((l) => l.lawyerId == lawyerId);

      final newCase = CaseModel(
        caseId: caseId,
        userId: userUuid,
        lawyerId: lawyerId,
        caseTitle: title,
        category: category,
        description: description,
        priority: priority,
        status: "Pending",
        createdDate: DateTime.now(),
        lawyerName: lawyer.fullName,
        lawyerPhoto: lawyer.profilePhoto,
      );
      _mockCases.add(newCase);

      // Welcome Notification for Case Request
      _mockNotifications.add(NotificationModel(
        notificationId: "notif-${caseId}",
        userId: userUuid,
        relatedCaseId: caseId,
        title: "Case Request Sent",
        message: "Your case request '${title}' has been successfully sent to ${lawyer.fullName}. You will be notified when they accept it.",
        notificationType: "Request",
        status: "unread",
        createdAt: DateTime.now(),
      ));

      // Mocking auto-acceptance for demo purposes after 3 seconds!
      Future.delayed(const Duration(seconds: 4), () {
        final idx = _mockCases.indexWhere((c) => c.caseId == caseId);
        if (idx != -1) {
          _mockCases[idx] = CaseModel(
            caseId: caseId,
            userId: userUuid,
            lawyerId: lawyerId,
            caseTitle: title,
            category: category,
            description: description,
            priority: priority,
            status: "Accepted",
            createdDate: newCase.createdDate,
            lawyerName: lawyer.fullName,
            lawyerPhoto: lawyer.profilePhoto,
            courtName: "District Court Complex, Saket",
            courtNumber: "Courtroom 3B",
          );
          _mockNotifications.add(NotificationModel(
            notificationId: "notif-accept-${caseId}",
            userId: userUuid,
            relatedCaseId: caseId,
            title: "Request Accepted!",
            message: "${lawyer.fullName} has accepted your legal assistance request for '${title}'. Secure chat and consultation booking are now active.",
            notificationType: "Request",
            status: "unread",
            createdAt: DateTime.now(),
          ));
          
          // Seed mock hearings
          _mockHearings.add(Hearing(
            hearingId: "hearing-${caseId}",
            caseId: caseId,
            hearingDate: DateTime.now().add(const Duration(days: 7)),
            hearingTime: "11:30 AM",
            courtroom: "Room 304, Saket Court",
            judgeName: "Hon'ble Judge M. C. Gupta",
            hearingStatus: "Scheduled",
          ));
        }
      });

      notifyListeners();
      return newCase;
    }

    try {
      final lawyer = await _client!.from('lawyer_profile').select('*, users(full_name, profile_photo)').eq('lawyer_id', lawyerId).single();
      final lawyerInfo = Lawyer.fromJson(lawyer);

      final insertData = {
        'user_id': userUuid,
        'lawyer_id': lawyerId,
        'case_title': title,
        'category': category,
        'description': description,
        'priority': priority,
        'status': 'Pending'
      };

      final data = await _client!.from('cases').insert(insertData).select().single();
      final caseObj = CaseModel.fromJson(data);

      // Handle file uploads if any
      if (attachments != null && attachments.isNotEmpty) {
        for (var file in attachments) {
          await uploadCaseDocument(caseId: caseObj.caseId, file: file, type: 'Evidence');
        }
      }

      // Add db notification
      await _client!.from('notifications').insert({
        'user_id': userUuid,
        'title': 'Case Request Sent',
        'message': 'Your request "${title}" was successfully submitted to ${lawyerInfo.fullName}.',
        'notification_type': 'Request',
        'related_case_id': caseObj.caseId
      });

      return caseObj;
    } catch (e) {
      print("Supabase: Create case failed: $e");
      rethrow;
    }
  }

  // Fetch current user cases
  Future<List<CaseModel>> getCases() async {
    final userUuid = _currentUser?.userId ?? '';
    if (_useMockMode) {
      return _mockCases.where((c) => c.userId == userUuid).toList();
    }
    try {
      final List data = await _client!
          .from('cases')
          .select('*, lawyer_profile(*, users(*))')
          .eq('user_id', userUuid)
          .order('created_date', ascending: false);

      return data.map((json) => CaseModel.fromJson(json)).toList();
    } catch (e) {
      print("Supabase: Fetch cases failed: $e");
      return [];
    }
  }

  // ----------------------------------------------------------------------------
  // HEARINGS
  // ----------------------------------------------------------------------------
  Future<List<Hearing>> getHearings(String caseId) async {
    if (_useMockMode) {
      return _mockHearings.where((h) => h.caseId == caseId).toList();
    }
    try {
      final List data = await _client!
          .from('hearings')
          .select()
          .eq('case_id', caseId)
          .order('hearing_date', ascending: true);

      return data.map((json) => Hearing.fromJson(json)).toList();
    } catch (e) {
      print("Supabase: Fetch hearings failed: $e");
      return [];
    }
  }

  Future<List<Hearing>> getUpcomingHearings() async {
    final userUuid = _currentUser?.userId ?? '';
    if (_useMockMode) {
      final myCaseIds = _mockCases.where((c) => c.userId == userUuid).map((c) => c.caseId).toList();
      return _mockHearings.where((h) => myCaseIds.contains(h.caseId) && h.hearingDate.isAfter(DateTime.now().subtract(const Duration(days: 1)))).toList();
    }
    try {
      final List data = await _client!
          .from('hearings')
          .select('*, cases!inner(*)')
          .eq('cases.user_id', userUuid)
          .gte('hearing_date', DateTime.now().toIso8601String().substring(0, 10))
          .order('hearing_date', ascending: true);

      return data.map((json) => Hearing.fromJson(json)).toList();
    } catch (e) {
      print("Supabase: Fetch upcoming hearings failed: $e");
      return [];
    }
  }

  // ----------------------------------------------------------------------------
  // DOCUMENT MANAGEMENT
  // ----------------------------------------------------------------------------
  Future<List<DocumentModel>> getCaseDocuments(String caseId) async {
    if (_useMockMode) {
      return _mockDocuments.where((d) => d.caseId == caseId).toList();
    }
    try {
      final List data = await _client!
          .from('documents')
          .select()
          .eq('case_id', caseId)
          .order('upload_date', ascending: false);

      return data.map((json) => DocumentModel.fromJson(json)).toList();
    } catch (e) {
      print("Supabase: Fetch documents failed: $e");
      return [];
    }
  }

  Future<DocumentModel> uploadCaseDocument({
    required String caseId,
    required File file,
    required String type,
  }) async {
    final userUuid = _currentUser?.userId ?? 'anonymous';
    final rawName = file.path.split(Platform.isWindows ? '\\' : '/').last;
    final fileName = "doc_${caseId}_${DateTime.now().millisecondsSinceEpoch}_$rawName";

    if (_useMockMode) {
      final newDoc = DocumentModel(
        documentId: "mock-doc-uuid-${DateTime.now().millisecondsSinceEpoch}",
        caseId: caseId,
        uploadedBy: userUuid,
        documentName: rawName,
        documentType: type,
        filePath: file.path,
        uploadDate: DateTime.now(),
        verificationStatus: "Pending",
      );
      _mockDocuments.add(newDoc);
      notifyListeners();
      return newDoc;
    }

    try {
      // Upload file to bucket 'documents'
      await _client!.storage.from('documents').upload(
            fileName,
            file,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
          );

      final filePath = _client!.storage.from('documents').getPublicUrl(fileName);

      final insertData = {
        'case_id': caseId,
        'uploaded_by': userUuid,
        'document_name': rawName,
        'document_type': type,
        'file_path': filePath,
        'verification_status': 'Pending'
      };

      final data = await _client!.from('documents').insert(insertData).select().single();
      return DocumentModel.fromJson(data);
    } catch (e) {
      print("Supabase: Upload case doc failed: $e");
      rethrow;
    }
  }

  Future<void> deleteDocument(String documentId) async {
    if (_useMockMode) {
      _mockDocuments.removeWhere((d) => d.documentId == documentId);
      notifyListeners();
      return;
    }
    try {
      await _client!.from('documents').delete().eq('document_id', documentId);
    } catch (e) {
      print("Supabase: Delete doc failed: $e");
      rethrow;
    }
  }

  // ----------------------------------------------------------------------------
  // APPOINTMENTS & PAYMENTS
  // ----------------------------------------------------------------------------
  Future<Appointment> bookAppointment({
    required String lawyerId,
    required String? caseId,
    required DateTime date,
    required String time,
    required String meetingType,
  }) async {
    final userUuid = _currentUser?.userId ?? '';
    if (_useMockMode) {
      final apptId = "appt-${DateTime.now().millisecondsSinceEpoch}";
      final lawyer = _mockLawyers.firstWhere((l) => l.lawyerId == lawyerId);

      final newAppt = Appointment(
        appointmentId: apptId,
        userId: userUuid,
        lawyerId: lawyerId,
        caseId: caseId,
        appointmentDate: date,
        appointmentTime: time,
        meetingType: meetingType,
        meetingLink: meetingType == 'Online' ? "https://meet.google.com/abc-defg-hij" : null,
        status: "Pending",
        lawyerName: lawyer.fullName,
        lawyerPhoto: lawyer.profilePhoto,
        caseTitle: caseId != null ? _mockCases.firstWhere((c) => c.caseId == caseId).caseTitle : null,
      );
      _mockAppointments.add(newAppt);
      notifyListeners();
      return newAppt;
    }

    try {
      final insertData = {
        'user_id': userUuid,
        'lawyer_id': lawyerId,
        'case_id': caseId,
        'appointment_date': date.toIso8601String().substring(0, 10),
        'appointment_time': time,
        'meeting_type': meetingType,
        'meeting_link': meetingType == 'Online' ? "https://meet.google.com/abc-defg-hij" : null,
        'status': 'Pending',
      };

      final data = await _client!.from('appointments').insert(insertData).select().single();
      return Appointment.fromJson(data);
    } catch (e) {
      print("Supabase: Book appt failed: $e");
      rethrow;
    }
  }

  Future<void> confirmPayment({
    required String appointmentId,
    required double amount,
    required String method,
    required String transactionId,
  }) async {
    final userUuid = _currentUser?.userId ?? '';
    if (_useMockMode) {
      final apptIdx = _mockAppointments.indexWhere((a) => a.appointmentId == appointmentId);
      if (apptIdx != -1) {
        final currentAppt = _mockAppointments[apptIdx];
        _mockAppointments[apptIdx] = Appointment(
          appointmentId: currentAppt.appointmentId,
          userId: currentAppt.userId,
          lawyerId: currentAppt.lawyerId,
          caseId: currentAppt.caseId,
          appointmentDate: currentAppt.appointmentDate,
          appointmentTime: currentAppt.appointmentTime,
          meetingType: currentAppt.meetingType,
          meetingLink: currentAppt.meetingLink,
          status: "Confirmed",
          lawyerName: currentAppt.lawyerName,
          lawyerPhoto: currentAppt.lawyerPhoto,
          caseTitle: currentAppt.caseTitle,
        );

        _mockPayments.add(Payment(
          paymentId: "pay-${DateTime.now().millisecondsSinceEpoch}",
          appointmentId: appointmentId,
          userId: userUuid,
          lawyerId: currentAppt.lawyerId,
          amount: amount,
          paymentMethod: method,
          transactionId: transactionId,
          paymentStatus: "Success",
          paymentDate: DateTime.now(),
        ));

        _mockNotifications.add(NotificationModel(
          notificationId: "notif-appt-confirm-${appointmentId}",
          userId: userUuid,
          relatedCaseId: currentAppt.caseId,
          title: "Appointment Confirmed!",
          message: "Payment of ₹${amount} successful. Your consultation with ${currentAppt.lawyerName} is confirmed for ${currentAppt.appointmentDate.toIso8601String().substring(0,10)} at ${currentAppt.appointmentTime}.",
          notificationType: "Appointment",
          status: "unread",
          createdAt: DateTime.now(),
        ));
      }
      notifyListeners();
      return;
    }

    try {
      final appt = await _client!.from('appointments').select().eq('appointment_id', appointmentId).single();
      final lawyerId = appt['lawyer_id'];

      // Write payment entry
      await _client!.from('payments').insert({
        'appointment_id': appointmentId,
        'user_id': userUuid,
        'lawyer_id': lawyerId,
        'amount': amount,
        'payment_method': method,
        'transaction_id': transactionId,
        'payment_status': 'Success'
      });

      // Update appointment status to Confirmed
      await _client!.from('appointments').update({'status': 'Confirmed'}).eq('appointment_id', appointmentId);

      // Add db notification
      await _client!.from('notifications').insert({
        'user_id': userUuid,
        'title': 'Appointment Confirmed',
        'message': 'Your appointment payment was successful. Session is confirmed.',
        'notification_type': 'Appointment',
        'related_case_id': appt['case_id']
      });

      notifyListeners();
    } catch (e) {
      print("Supabase: Confirm payment failed: $e");
      rethrow;
    }
  }

  Future<List<Appointment>> getAppointments() async {
    final userUuid = _currentUser?.userId ?? '';
    if (_useMockMode) {
      return _mockAppointments.where((a) => a.userId == userUuid).toList();
    }
    try {
      final List data = await _client!
          .from('appointments')
          .select('*, lawyer_profile(*, users(*)), cases(case_title)')
          .eq('user_id', userUuid)
          .order('appointment_date', ascending: false);

      return data.map((json) => Appointment.fromJson(json)).toList();
    } catch (e) {
      print("Supabase: Fetch appointments failed: $e");
      return [];
    }
  }

  Future<void> cancelAppointment(String appointmentId, String reason) async {
    if (_useMockMode) {
      final idx = _mockAppointments.indexWhere((a) => a.appointmentId == appointmentId);
      if (idx != -1) {
        final cur = _mockAppointments[idx];
        _mockAppointments[idx] = Appointment(
          appointmentId: cur.appointmentId,
          userId: cur.userId,
          lawyerId: cur.lawyerId,
          caseId: cur.caseId,
          appointmentDate: cur.appointmentDate,
          appointmentTime: cur.appointmentTime,
          meetingType: cur.meetingType,
          meetingLink: cur.meetingLink,
          status: "Cancelled",
          cancellationReason: reason,
          lawyerName: cur.lawyerName,
          lawyerPhoto: cur.lawyerPhoto,
          caseTitle: cur.caseTitle,
        );
      }
      notifyListeners();
      return;
    }
    try {
      await _client!.from('appointments').update({
        'status': 'Cancelled',
        'cancellation_reason': reason
      }).eq('appointment_id', appointmentId);
      notifyListeners();
    } catch (e) {
      print("Supabase: Cancel appt failed: $e");
      rethrow;
    }
  }

  // ----------------------------------------------------------------------------
  // REALTIME CHAT METHODS
  // ----------------------------------------------------------------------------
  Future<List<ChatMessage>> getChatMessages(String caseId) async {
    if (_useMockMode) {
      return _mockMessages.where((m) => m.caseId == caseId).toList();
    }
    try {
      final List data = await _client!
          .from('chat_messages')
          .select()
          .eq('case_id', caseId)
          .order('sent_time', ascending: true);

      return data.map((json) => ChatMessage.fromJson(json)).toList();
    } catch (e) {
      print("Supabase: Fetch chat failed: $e");
      return [];
    }
  }

  Future<ChatMessage> sendChatMessage({
    required String caseId,
    required String receiverId,
    required String message,
    String? attachmentUrl,
  }) async {
    final senderUuid = _currentUser?.userId ?? '';
    if (_useMockMode) {
      final newMsg = ChatMessage(
        messageId: "msg-${DateTime.now().millisecondsSinceEpoch}",
        senderId: senderUuid,
        receiverId: receiverId,
        caseId: caseId,
        message: message,
        fileAttachment: attachmentUrl,
        sentTime: DateTime.now(),
        messageStatus: "sent",
      );
      _mockMessages.add(newMsg);

      // Auto mock lawyer reply for demo purposes!
      Future.delayed(const Duration(seconds: 2), () {
        final responseMsg = ChatMessage(
          messageId: "msg-reply-${DateTime.now().millisecondsSinceEpoch}",
          senderId: receiverId,
          receiverId: senderUuid,
          caseId: caseId,
          message: "Thank you for the update. I have reviewed your case details and will follow up with you shortly.",
          sentTime: DateTime.now(),
          messageStatus: "sent",
        );
        _mockMessages.add(responseMsg);
        notifyListeners();
      });

      notifyListeners();
      return newMsg;
    }

    try {
      final insertData = {
        'sender_id': senderUuid,
        'receiver_id': receiverId,
        'case_id': caseId,
        'message': message,
        'file_attachment': attachmentUrl,
        'message_status': 'sent'
      };

      final data = await _client!.from('chat_messages').insert(insertData).select().single();
      return ChatMessage.fromJson(data);
    } catch (e) {
      print("Supabase: Send message failed: $e");
      rethrow;
    }
  }

  // Subscribe to real time updates (used in ChatRoom UI)
  RealtimeChannel subscribeToChat(String caseId, VoidCallback onMessageReceived) {
    if (_useMockMode) {
      // In mock mode, we trigger updates locally. RealtimeChannel is returned dummy.
      return _client != null 
        ? _client!.channel('dummy')
        : Supabase.instance.client.channel('dummy');
    }

    return _client!
        .channel('chat_room_$caseId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'chat_messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'case_id',
            value: caseId,
          ),
          callback: (payload) {
            onMessageReceived();
          },
        )
        .subscribe();
  }

  // ----------------------------------------------------------------------------
  // AI QUERIES
  // ----------------------------------------------------------------------------
  Future<List<AiQuery>> getAiQueries() async {
    final userUuid = _currentUser?.userId ?? '';
    if (_useMockMode) {
      return _mockAiQueries.where((q) => q.userId == userUuid).toList();
    }
    try {
      final List data = await _client!
          .from('ai_query')
          .select()
          .eq('user_id', userUuid)
          .order('query_time', ascending: false);

      return data.map((json) => AiQuery.fromJson(json)).toList();
    } catch (e) {
      print("Supabase: Fetch AI queries failed: $e");
      return [];
    }
  }

  Future<void> saveAiQuery({
    required String question,
    required String response,
    required String category,
    required List<String> documents,
    double score = 0.95,
  }) async {
    final userUuid = _currentUser?.userId ?? 'anonymous';
    if (_useMockMode) {
      _mockAiQueries.add(AiQuery(
        queryId: "ai-q-${DateTime.now().millisecondsSinceEpoch}",
        userId: userUuid,
        userQuestion: question,
        predictedCategory: category,
        suggestedDocuments: documents,
        aiResponse: response,
        confidenceScore: score,
        language: "en",
        queryTime: DateTime.now(),
      ));
      notifyListeners();
      return;
    }
    try {
      await _client!.from('ai_query').insert({
        'user_id': userUuid,
        'user_question': question,
        'ai_response': response,
        'predicted_category': category,
        'suggested_documents': documents,
        'confidence_score': score,
        'language': 'en'
      });
      notifyListeners();
    } catch (e) {
      print("Supabase: Save AI query failed: $e");
    }
  }

  // ----------------------------------------------------------------------------
  // NOTIFICATIONS
  // ----------------------------------------------------------------------------
  Future<List<NotificationModel>> getNotifications() async {
    final userUuid = _currentUser?.userId ?? '';
    if (_useMockMode) {
      return _mockNotifications.where((n) => n.userId == userUuid).toList();
    }
    try {
      final List data = await _client!
          .from('notifications')
          .select()
          .eq('user_id', userUuid)
          .order('created_at', ascending: false);

      return data.map((json) => NotificationModel.fromJson(json)).toList();
    } catch (e) {
      print("Supabase: Fetch notifications failed: $e");
      return [];
    }
  }

  Future<void> markNotificationRead(String notificationId) async {
    if (_useMockMode) {
      final idx = _mockNotifications.indexWhere((n) => n.notificationId == notificationId);
      if (idx != -1) {
        final cur = _mockNotifications[idx];
        _mockNotifications[idx] = NotificationModel(
          notificationId: cur.notificationId,
          userId: cur.userId,
          senderId: cur.senderId,
          relatedCaseId: cur.relatedCaseId,
          title: cur.title,
          message: cur.message,
          notificationType: cur.notificationType,
          status: 'read',
          createdAt: cur.createdAt,
        );
      }
      notifyListeners();
      return;
    }
    try {
      await _client!.from('notifications').update({'status': 'read'}).eq('notification_id', notificationId);
      notifyListeners();
    } catch (e) {
      print("Supabase: Mark notification read failed: $e");
    }
  }

  Future<void> markAllNotificationsRead() async {
    final userUuid = _currentUser?.userId ?? '';
    if (_useMockMode) {
      for (var i = 0; i < _mockNotifications.length; i++) {
        if (_mockNotifications[i].userId == userUuid) {
          final cur = _mockNotifications[i];
          _mockNotifications[i] = NotificationModel(
            notificationId: cur.notificationId,
            userId: cur.userId,
            senderId: cur.senderId,
            relatedCaseId: cur.relatedCaseId,
            title: cur.title,
            message: cur.message,
            notificationType: cur.notificationType,
            status: 'read',
            createdAt: cur.createdAt,
          );
        }
      }
      notifyListeners();
      return;
    }
    try {
      await _client!.from('notifications').update({'status': 'read'}).eq('user_id', userUuid);
      notifyListeners();
    } catch (e) {
      print("Supabase: Mark all read failed: $e");
    }
  }

  // ----------------------------------------------------------------------------
  // FEEDBACK & COMPLAINTS
  // ----------------------------------------------------------------------------
  Future<void> submitFeedback({
    required String caseId,
    required String lawyerId,
    required int rating,
    required String comments,
  }) async {
    final userUuid = _currentUser?.userId ?? '';
    if (_useMockMode) {
      _mockPayments.add(Payment(
        paymentId: "dummy-feed",
        appointmentId: "dummy",
        userId: userUuid,
        lawyerId: lawyerId,
        amount: 0.0,
        paymentMethod: "Feedback",
        transactionId: "feedback-${DateTime.now().millisecondsSinceEpoch}",
        paymentStatus: "Success",
        paymentDate: DateTime.now(),
      ));
      print("Feedback Seeded: Rating $rating comments: $comments");
      return;
    }
    try {
      await _client!.from('feedback').insert({
        'case_id': caseId,
        'user_id': userUuid,
        'lawyer_id': lawyerId,
        'rating': rating,
        'comments': comments
      });
    } catch (e) {
      print("Supabase: Feedback submission failed: $e");
      rethrow;
    }
  }

  Future<void> submitComplaint({
    required String subject,
    required String description,
  }) async {
    final userUuid = _currentUser?.userId ?? '';
    if (_useMockMode) {
      _mockComplaints.add(Complaint(
        complaintId: "complaint-${DateTime.now().millisecondsSinceEpoch}",
        userId: userUuid,
        subject: subject,
        description: description,
        status: "Open",
        createdAt: DateTime.now(),
      ));
      notifyListeners();
      return;
    }
    try {
      await _client!.from('complaints').insert({
        'user_id': userUuid,
        'subject': subject,
        'description': description,
        'status': 'Open'
      });
      notifyListeners();
    } catch (e) {
      print("Supabase: Complaint submission failed: $e");
      rethrow;
    }
  }

  Future<List<Complaint>> getComplaints() async {
    final userUuid = _currentUser?.userId ?? '';
    if (_useMockMode) {
      return _mockComplaints.where((c) => c.userId == userUuid).toList();
    }
    try {
      final List data = await _client!
          .from('complaints')
          .select()
          .eq('user_id', userUuid)
          .order('created_at', ascending: false);

      return data.map((json) => Complaint.fromJson(json)).toList();
    } catch (e) {
      print("Supabase: Fetch complaints failed: $e");
      return [];
    }
  }
}
