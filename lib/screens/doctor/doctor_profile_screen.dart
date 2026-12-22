import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/doctor.dart';
import '../../services/directory_repository.dart';
import '../../services/launcher_helper.dart';
import '../common/widgets/status_badge.dart';

class DoctorProfileScreen extends StatefulWidget {
  final Doctor doctor;

  const DoctorProfileScreen({super.key, required this.doctor});

  @override
  State<DoctorProfileScreen> createState() => _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends State<DoctorProfileScreen> {
  Doctor get doctor => widget.doctor;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<DirectoryRepository>().trackMetric(doctor.id, 'profile_views');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('الملف التعريفي للطبيب'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم نسخ رابط ملف الطبيب بنجاح')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Profile Card Header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 48,
                          backgroundColor: AppColors.primaryTealLight,
                          backgroundImage: NetworkImage(doctor.photoUrl),
                          onBackgroundImageError: (e, s) {},
                        ),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.verified_rounded,
                            color: AppColors.primaryTeal,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      doctor.name,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      doctor.title,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.primaryTealDark,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (doctor.isOpenNow)
                          StatusBadge.openNow()
                        else
                          StatusBadge.closedNow(),
                        const SizedBox(width: 8),
                        StatusBadge.verified(),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          '${doctor.rating}',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          ' (${doctor.reviewsCount} تقييم من أهالي أسوان)',
                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Big Contact Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.read<DirectoryRepository>().trackMetric(doctor.id, 'direct_calls');
                      LauncherHelper.makePhoneCall(context, doctor.phone);
                    },
                    icon: const Icon(Icons.phone_in_talk_rounded, size: 20),
                    label: const Text('اتصال بالعيادة'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTeal,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 50),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.read<DirectoryRepository>().trackMetric(doctor.id, 'whatsapp_chats');
                      LauncherHelper.openWhatsApp(
                        context,
                        doctor.whatsapp,
                        message: 'مرحباً د. ${doctor.name}، أود الاستفسار عن مواعيد الكشف.',
                      );
                    },
                    icon: const Icon(Icons.chat_bubble_rounded, size: 20),
                    label: const Text('مراسلة واتساب'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.successGreen,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 50),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => LauncherHelper.openMaps(context, doctor.address),
              icon: const Icon(Icons.directions_rounded, size: 20, color: AppColors.secondaryBlue),
              label: const Text(
                'عرض موقع العيادة (Google Maps)',
                style: TextStyle(color: AppColors.secondaryBlue, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.secondaryBlueLight, width: 1.5),
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
            const SizedBox(height: 16),

            // Clinic & Address Details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.location_city_rounded, color: AppColors.primaryTeal, size: 22),
                        SizedBox(width: 8),
                        Text('بيانات العيادة والتواصل', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const Divider(height: 24),
                    _buildInfoRow(
                      icon: Icons.local_hospital_outlined,
                      label: 'اسم المركز / العيادة',
                      value: doctor.clinicName,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      icon: Icons.place_outlined,
                      label: 'العنوان التفصيلي',
                      value: doctor.address,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      icon: Icons.phone_android_rounded,
                      label: 'رقم الموبايل المباشر',
                      value: doctor.phone,
                    ),
                    if (doctor.landline != null) ...[
                      const SizedBox(height: 12),
                      _buildInfoRow(
                        icon: Icons.call_outlined,
                        label: 'رقم الهاتف الأرضي',
                        value: doctor.landline!,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Working Hours & Schedule
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.schedule_rounded, color: AppColors.primaryTeal, size: 22),
                        SizedBox(width: 8),
                        Text('مواعيد وساعات العمل', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const Divider(height: 24),
                    _buildInfoRow(
                      icon: Icons.wb_sunny_outlined,
                      label: 'الفترة الصباحية',
                      value: doctor.workingHoursMorning,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      icon: Icons.nights_stay_outlined,
                      label: 'الفترة المسائية',
                      value: doctor.workingHoursEvening,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      icon: Icons.calendar_month_outlined,
                      label: 'أيام العمل',
                      value: doctor.workingDays,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Syndicate License & Bio
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.workspace_premium_outlined, color: AppColors.primaryTeal, size: 22),
                        SizedBox(width: 8),
                        Text('الاعتماد النقابي والنبذة المهنية', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const Divider(height: 24),
                    _buildInfoRow(
                      icon: Icons.badge_outlined,
                      label: 'رقم القيد والترخيص',
                      value: doctor.syndicateLicenseNumber,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      doctor.bio,
                      style: const TextStyle(fontSize: 13.5, height: 1.6, color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Zero friction notice
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.info_rounded, color: AppColors.warningAmber, size: 22),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'تنبيه: لا يوجد نظام حجز مسبق عبر التطبيق. يرجى الاتصال المباشر بالعيادة للتأكد من مواعيد الكشف قبل الحضور.',
                      style: TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF92400E)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({required IconData icon, required String label, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}
