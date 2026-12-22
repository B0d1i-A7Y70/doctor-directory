import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/doctor.dart';
import '../../services/directory_repository.dart';
import '../../services/auth_service.dart';
import '../../services/launcher_helper.dart';
import 'edit_profile_screen.dart';
import 'doctor_profile_screen.dart';

class DoctorDashboardScreen extends StatelessWidget {
  const DoctorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final repo = context.watch<DirectoryRepository>();

    final doctorId = auth.currentDoctorId ?? 'doc_6';
    final doctor = repo.getDoctorById(doctorId) ??
        (repo.approvedDoctors.isNotEmpty ? repo.approvedDoctors.first : null);

    if (doctor == null) {
      return Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(title: const Text('لوحة تحكم الطبيب')),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primaryTeal),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('لوحة تحكم الطبيب'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              await repo.loadDoctorForDashboard(
                doctorId: auth.currentDoctorId,
                userId: auth.currentUserId,
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم تحديث البيانات')),
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Doctor Card Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundImage: NetworkImage(doctor.photoUrl),
                          onBackgroundImageError: (e, s) {},
                        ),
                        if (doctor.isVerified)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.verified, color: AppColors.primaryTeal, size: 20),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  doctor.name,
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            doctor.title,
                            style: const TextStyle(fontSize: 13, color: AppColors.primaryTealDark, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  doctor.address,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Account Status Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: doctor.status == DoctorStatus.approved
                    ? const Color(0xFF0F766E)
                    : (doctor.status == DoctorStatus.pending ? AppColors.warningAmber : AppColors.dangerRed),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_user_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    doctor.status == DoctorStatus.approved
                        ? 'الحساب معتمد ومفعل رسمياً (توثيق 2024)'
                        : 'الحساب قيد المراجعة والتدقيق',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Pending Sensitive Update Notice (if requested)
            if (doctor.sensitiveUpdatePending)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Icon(Icons.hourglass_bottom_rounded, color: AppColors.secondaryBlue, size: 22),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'طلب تعديل البيانات قيد التدقيق',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: AppColors.secondaryBlue),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'تم استلام طلب تحديث أوقات العمل وأرقام التواصل. يقوم فريق إدارة دليل أسوان الطبي بالتحقق من البيانات لضمان دقتها للمرضى، وسيتم النشر فور الاعتماد.',
                            style: TextStyle(fontSize: 11.5, height: 1.4, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Analytics Section: Patient Interactions
            const SizedBox(height: 6),
            Row(
              children: const [
                Icon(Icons.trending_up_rounded, color: AppColors.primaryTeal, size: 20),
                SizedBox(width: 6),
                Text(
                  'تفاعل المرضى مع العيادة (خلال هذا الشهر)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'زيارة للملف',
                    value: '${doctor.profileViews}',
                    change: '+18%',
                    icon: Icons.remove_red_eye_outlined,
                    color: AppColors.secondaryBlue,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatCard(
                    title: 'اتصال مباشر',
                    value: '${doctor.directCalls}',
                    change: '+24%',
                    icon: Icons.phone_in_talk_outlined,
                    color: AppColors.primaryTeal,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatCard(
                    title: 'محادثة واتساب',
                    value: '${doctor.whatsappChats}',
                    change: '+9%',
                    icon: Icons.chat_outlined,
                    color: AppColors.successGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Clinic Profile Management Options
            Row(
              children: const [
                Icon(Icons.bolt_rounded, color: AppColors.primaryTeal, size: 20),
                SizedBox(width: 6),
                Text(
                  'إدارة ملف العيادة',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Edit Profile CTA
            Card(
              color: AppColors.primaryTeal,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditProfileScreen(doctor: doctor),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.edit_note_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'تعديل بيانات الملف والعيادة',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'المواعيد، الهاتف، العنوان، والخدمات',
                              style: TextStyle(color: Colors.white70, fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 16),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Preview Public Profile Button
            Card(
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEFF6FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.visibility_outlined, color: AppColors.secondaryBlue, size: 20),
                ),
                title: const Text('معاينة الملف كما يظهر للمرضى في أسوان', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DoctorProfileScreen(doctor: doctor),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),

            // Working Hours Schedule Card
            Card(
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.access_time_rounded, color: AppColors.textPrimary, size: 20),
                ),
                title: const Text('جدول المواعيد وساعات العمل', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDBEAFE),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    doctor.workingDays,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.secondaryBlue),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Vacation Toggle Card
            Card(
              child: SwitchListTile(
                secondary: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: doctor.isVacation ? AppColors.warningAmberLight : const Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.event_busy_rounded,
                    color: doctor.isVacation ? AppColors.warningAmber : AppColors.textSecondary,
                    size: 20,
                  ),
                ),
                title: const Text('تفعيل إجازة عيادة مؤقتة (تنويه للمرضى)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                value: doctor.isVacation,
                activeThumbColor: AppColors.warningAmber,
                onChanged: (_) async {
                  final ok = await repo.toggleDoctorVacation(doctor.id);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? (doctor.isVacation ? 'تم تفعيل وضع إجازة العيادة' : 'تم إلغاء وضع الإجازة')
                            : (repo.errorMessage ?? 'تعذر تحديث حالة الإجازة'),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),

            // Syndicate Notice
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.verified_user_rounded, color: AppColors.secondaryBlue, size: 24),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('إشعار التدقيق النقابي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.secondaryBlue)),
                        SizedBox(height: 2),
                        Text(
                          'بيانات القيد والتخصص مطابقة رسمياً لسجلات نقابة أطباء أسوان لعام 2024. تظهر شارة الثقة الطبية تلقائياً في نتائج بحث المرضى لتعزيز الموثوقية.',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // WhatsApp Support Button
            ElevatedButton.icon(
              onPressed: () => LauncherHelper.openWhatsApp(context, '01000000000', message: 'مرحباً، أود التواصل مع فريق دعم أطباء دليل أسوان.'),
              icon: const Icon(Icons.support_agent_rounded, size: 20),
              label: const Text('التواصل المباشر مع دعم أطباء الدليل (واتساب)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryTealDark,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
            const SizedBox(height: 10),

            // Logout
            OutlinedButton.icon(
              onPressed: () async {
                await auth.logout();
                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              icon: const Icon(Icons.logout_rounded, size: 18, color: AppColors.dangerRed),
              label: const Text('تسجيل الخروج من الحساب', style: TextStyle(color: AppColors.dangerRed, fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFFECACA)),
                backgroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 46),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String change,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            change,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.successGreen),
          ),
        ],
      ),
    );
  }
}
