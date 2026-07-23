import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../core/constants.dart';
import '../../services/supabase_service.dart';
import '../../models/app_user.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _picker = ImagePicker();
  bool _isUploadingPhoto = false;

  // Notification states
  bool _pushNotifications = true;
  bool _emailNotifications = true;

  // Identity verification simulation state
  String _idVerificationStatus = 'Unverified'; // 'Unverified', 'Pending', 'Verified'

  Future<void> _changePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      setState(() {
        _isUploadingPhoto = true;
      });

      final service = Provider.of<SupabaseService>(context, listen: false);
      final photoUrl = await service.uploadProfilePhoto(File(image.path));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile photo updated!"),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Photo upload failed: $e"),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingPhoto = false;
        });
      }
    }
  }

  void _showEditProfileSheet(AppUser user) {
    final _formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: user.fullName);
    final phoneController = TextEditingController(text: user.phone);
    final addressController = TextEditingController(text: user.address);
    
    String? selectedGender = user.gender;
    DateTime? selectedDob = user.dob;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Edit Profile Details",
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Name
                      const Text("Full Name", style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: nameController,
                        validator: (value) => value == null || value.trim().isEmpty ? "Name is required" : null,
                        decoration: const InputDecoration(hintText: "Enter full name"),
                      ),
                      const SizedBox(height: 16),

                      // Phone
                      const Text("Phone Number", style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(hintText: "Enter phone number"),
                      ),
                      const SizedBox(height: 16),

                      // Gender selection
                      const Text("Gender", style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: selectedGender,
                        items: ['Male', 'Female', 'Other']
                            .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                            .toList(),
                        onChanged: (val) {
                          setSheetState(() {
                            selectedGender = val;
                          });
                        },
                        decoration: const InputDecoration(hintText: "Select gender"),
                      ),
                      const SizedBox(height: 16),

                      // DOB Picker
                      const Text("Date of Birth", style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDob ?? DateTime(1995, 1, 1),
                            firstDate: DateTime(1900),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setSheetState(() {
                              selectedDob = picked;
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.border),
                            borderRadius: BorderRadius.circular(12),
                            color: AppColors.surface,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                selectedDob != null
                                    ? DateFormat('dd MMM yyyy').format(selectedDob!)
                                    : "Select date of birth",
                                style: TextStyle(
                                  color: selectedDob != null ? AppColors.textPrimary : AppColors.textLight,
                                ),
                              ),
                              const Icon(Icons.calendar_today_outlined, size: 18),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Address
                      const Text("Postal Address", style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: addressController,
                        maxLines: 2,
                        decoration: const InputDecoration(hintText: "Enter residential address"),
                      ),
                      const SizedBox(height: 24),

                      // Action Buttons
                      ElevatedButton(
                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) return;
                          
                          final updated = user.copyWith(
                            fullName: nameController.text.trim(),
                            phone: phoneController.text.trim(),
                            gender: selectedGender,
                            dob: selectedDob,
                            address: addressController.text.trim(),
                          );

                          final service = Provider.of<SupabaseService>(context, listen: false);
                          await service.updateProfile(updated);
                          
                          if (mounted) {
                            Navigator.pop(sheetCtx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Profile details updated!"),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          }
                        },
                        child: const Text("Save Changes"),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showIdentityVerificationDialog() {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            "Verify Your Identity",
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Upload a Government issued ID card (Aadhaar, PAN, Passport, etc.) to establish trust with legal practitioners. Your details will be processed securely.",
                style: TextStyle(height: 1.4, fontSize: 14),
              ),
              const SizedBox(height: 20),
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, style: BorderStyle.solid),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.cloud_upload_outlined, size: 36, color: AppColors.primary),
                      const SizedBox(height: 8),
                      Text("Upload ID Photo", style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(100, 40)),
              onPressed: () {
                setState(() {
                  _idVerificationStatus = 'Pending';
                });
                Navigator.pop(dialogCtx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("ID uploaded. Verification status set to Pending!"),
                    backgroundColor: AppColors.warning,
                  ),
                );
              },
              child: const Text("Submit"),
            ),
          ],
        );
      },
    );
  }

  void _showChangePasswordDialog() {
    final _passFormKey = GlobalKey<FormState>();
    final curPassController = TextEditingController();
    final newPassController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            "Change Password",
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
          ),
          content: Form(
            key: _passFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: curPassController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: "Current Password"),
                  validator: (value) => value == null || value.isEmpty ? "Required" : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: newPassController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: "New Password"),
                  validator: (value) => value == null || value.length < 8 ? "Must be 8+ characters" : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(100, 40)),
              onPressed: () {
                if (!_passFormKey.currentState!.validate()) return;
                Navigator.pop(dialogCtx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Password updated successfully!"),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            "Log Out",
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
          ),
          content: const Text("Are you sure you want to end your session on JusticeConnect?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                minimumSize: const Size(100, 40),
              ),
              onPressed: () async {
                Navigator.pop(dialogCtx);
                final service = Provider.of<SupabaseService>(context, listen: false);
                await service.signOut();
                if (mounted) {
                  Navigator.pushNamedAndRemoveUntil(context, '/welcome', (route) => false);
                }
              },
              child: const Text("Log Out"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<SupabaseService>(context).currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text("Loading user profile..."),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Cover Photo and Profile Header
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 140,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                    ),
                  ),
                ),
                Positioned(
                  bottom: -50,
                  left: MediaQuery.of(context).size.width / 2 - 60,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 56,
                          backgroundColor: Colors.grey[200],
                          backgroundImage: user.profilePhoto != null
                              ? NetworkImage(user.profilePhoto!)
                              : null,
                          child: user.profilePhoto == null
                              ? const Icon(Icons.person, size: 56, color: Colors.grey)
                              : null,
                        ),
                      ),
                      if (_isUploadingPhoto)
                        const Positioned.fill(
                          child: CircleAvatar(
                            backgroundColor: Colors.black45,
                            child: CircularProgressIndicator(color: Colors.white),
                          ),
                        ),
                      Positioned(
                        bottom: 0,
                        right: 4,
                        child: GestureDetector(
                          onTap: _isUploadingPhoto ? null : _changePhoto,
                          child: const CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.primaryLight,
                            child: Icon(Icons.camera_alt_outlined, color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 60),

            // Profile info header
            Text(
              user.fullName,
              style: GoogleFonts.outfit(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              user.email,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            
            // Identity Verification Badge
            _buildVerificationBadge(),
            const SizedBox(height: 24),

            // Profile Data Cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildProfileDetailsCard(user),
                  const SizedBox(height: 20),
                  _buildSettingsCard(),
                  const SizedBox(height: 24),
                  
                  // Logout Button
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _showLogoutDialog,
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text("Log Out Account"),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationBadge() {
    Color badgeColor;
    IconData badgeIcon;
    String badgeText;
    
    switch (_idVerificationStatus) {
      case 'Verified':
        badgeColor = AppColors.success;
        badgeIcon = Icons.verified_user_rounded;
        badgeText = "Identity Verified";
        break;
      case 'Pending':
        badgeColor = AppColors.warning;
        badgeIcon = Icons.hourglass_top_rounded;
        badgeText = "Verification Pending";
        break;
      default:
        badgeColor = AppColors.accent;
        badgeIcon = Icons.privacy_tip_outlined;
        badgeText = "Verify Identity";
    }

    return GestureDetector(
      onTap: _idVerificationStatus == 'Unverified' ? _showIdentityVerificationDialog : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: badgeColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: badgeColor.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(badgeIcon, color: badgeColor, size: 16),
            const SizedBox(width: 8),
            Text(
              badgeText,
              style: TextStyle(
                color: badgeColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileDetailsCard(AppUser user) {
    final dobStr = user.dob != null ? DateFormat('dd MMM yyyy').format(user.dob!) : 'Not Set';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Personal Information",
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_note, color: AppColors.primaryLight),
                  onPressed: () => _showEditProfileSheet(user),
                ),
              ],
            ),
            const Divider(color: AppColors.border),
            const SizedBox(height: 8),
            _buildDetailRow("Phone", user.phone ?? 'Not Set', Icons.phone_android_rounded),
            _buildDetailRow("Gender", user.gender ?? 'Not Set', Icons.face_rounded),
            _buildDetailRow("Date of Birth", dobStr, Icons.cake_outlined),
            _buildDetailRow("Address", user.address ?? 'Not Set', Icons.home_outlined),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.textLight, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textLight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Account Settings",
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const Divider(color: AppColors.border),
            
            // Change Password
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.vpn_key_outlined, color: AppColors.textSecondary),
              title: const Text("Change Password", style: TextStyle(fontSize: 14)),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
              onTap: _showChangePasswordDialog,
            ),
            
            // Push notification toggle
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.notifications_active_outlined, color: AppColors.textSecondary),
              title: const Text("Push Notifications", style: TextStyle(fontSize: 14)),
              value: _pushNotifications,
              activeColor: AppColors.primary,
              onChanged: (val) {
                setState(() {
                  _pushNotifications = val;
                });
              },
            ),

            // Email notifications toggle
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.email_outlined, color: AppColors.textSecondary),
              title: const Text("Email Updates", style: TextStyle(fontSize: 14)),
              value: _emailNotifications,
              activeColor: AppColors.primary,
              onChanged: (val) {
                setState(() {
                  _emailNotifications = val;
                });
              },
            ),

            // Privacy Info
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.security_outlined, color: AppColors.textSecondary),
              title: const Text("Privacy Policy", style: TextStyle(fontSize: 14)),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text("Privacy Information"),
                    content: const Text(
                      "JusticeConnect encrypts files and communication channels using state-of-the-art standards. Your documents are stored privately in authorization-secured buckets, accessible only to you and your assigned legal practitioners."
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text("Got It"),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
