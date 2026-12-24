import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/admin_request.dart';
import '../../services/auth_service.dart';
import '../../services/directory_repository.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedFilterTab = 0; // 0: Pending, 1: Approved, 2: Rejected, 3: All

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<DirectoryRepository>().loadAdminData();
      }
    });
  }

  void _showSyndicateCardDialog(BuildContext context, AdminRequest request) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Flexible(
                      child: Text(
                        'وثيقة ترخيص النقابة',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  height: 180,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: request.syndicateCardImage != null &&
                          request.syndicateCardImage!.isNotEmpty
                      ? FutureBuilder<String?>(
                          future: context
                              .read<DirectoryRepository>()
                              .getSyndicateCardSignedUrl(request.syndicateCardImage!),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(color: AppColors.primaryTeal),
                              );
                            }
                            final url = snapshot.data;
                            if (url == null || url.isEmpty) {
                              return const Center(
                                child: Text('تعذر تحميل صورة كارنيه النقابة'),
                              );
                            }
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(13),
                              child: Image.network(
                                url,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: 180,
                                errorBuilder: (_, _, _) => const Center(
                                  child: Text('تعذر عرض صورة كارنيه النقابة'),
                                ),
                              ),
                            );
                          },
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.badge_outlined, size: 54, color: AppColors.primaryTeal),
                            const SizedBox(height: 8),
                            Text(
                              request.doctorName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'ترخيص نقابة الأطباء: ${request.syndicateLicenseNumber}',
                              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 14),
                Text(
                  request.syndicateCardImage != null &&
                          request.syndicateCardImage!.isNotEmpty
                      ? 'صورة الكارنيه المرفقة: ${request.syndicateCardImage}'
                      : 'لم يتم إرفاق صورة كارنيه إلكترونية — تتم المراجعة عبر رقم القيد النقابي (${request.syndicateLicenseNumber}).',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إغلاق المعاينة'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showManageSpecialtiesDialog(BuildContext context, DirectoryRepository repo) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final specs =
            context.watch<DirectoryRepository>().specialties.where((s) => s.id != 'all').toList();
        return AlertDialog(
          title: const Text('إدارة التخصصات الطبية'),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: specs.isEmpty
                ? const Center(child: Text('لا توجد تخصصات مسجلة حالياً'))
                : ListView.separated(
                    itemCount: specs.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final spec = specs[index];
                      return ListTile(
                        dense: true,
                        leading: Text(spec.iconEmoji, style: const TextStyle(fontSize: 18)),
                        title: Text(spec.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        trailing: IconButton(
                          tooltip: 'حذف التخصص',
                          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.dangerRed),
                          onPressed: () async {
                            final affectedDoctors = repo.allDoctors
                                .where((d) => d.specialty == spec.name)
                                .toList();
                            final warningText = affectedDoctors.isEmpty
                                ? 'هل تريد حذف تخصص "${spec.name}" من الدليل؟'
                                : 'تحذير: يوجد ${affectedDoctors.length} طبيب مرتبط بهذا التخصص (${affectedDoctors.take(3).map((d) => d.name).join('، ')}${affectedDoctors.length > 3 ? ' ...' : ''}).\n\nسيتم فك ارتباطهم بالتخصص عند الحذف. هل تريد المتابعة؟';

                            final confirmed = await showDialog<bool>(
                              context: dialogContext,
                              builder: (confirmCtx) => AlertDialog(
                                title: const Text('تأكيد حذف التخصص'),
                                content: Text(warningText),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(confirmCtx, false),
                                    child: const Text('إلغاء'),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.dangerRed,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: () => Navigator.pop(confirmCtx, true),
                                    child: const Text('حذف'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed != true) return;
                            final ok = await repo.removeSpecialty(spec.id);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok
                                      ? 'تم حذف تخصص "${spec.name}" بنجاح'
                                      : (repo.errorMessage ?? 'تعذر حذف التخصص'),
                                ),
                                backgroundColor:
                                    ok ? AppColors.successGreen : AppColors.dangerRed,
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إغلاق'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext);
                _showAddSpecialtyDialog(context, repo);
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('إضافة تخصص'),
            ),
          ],
        );
      },
    );
  }

  void _showAddSpecialtyDialog(BuildContext context, DirectoryRepository repo) {
    final nameController = TextEditingController();
    final emojiController = TextEditingController(text: '🩺');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('إضافة تخصص طبي جديد'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'اسم التخصص (مثال: مخ وأعصاب)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emojiController,
                decoration: const InputDecoration(labelText: 'الرمز التعبيري (Emoji)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final emoji = emojiController.text.trim();
                if (name.isEmpty) return;
                final ok = await repo.addSpecialty(name, emoji);
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok
                          ? 'تمت إضافة التخصص بنجاح إلى الدليل'
                          : (repo.errorMessage ?? 'تعذر إضافة التخصص'),
                    ),
                  ),
                );
              },
              child: const Text('إضافة التخصص'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<DirectoryRepository>();

    List<AdminRequest> displayedRequests;
    if (_selectedFilterTab == 0) {
      displayedRequests = repo.pendingRequests;
    } else if (_selectedFilterTab == 1) {
      displayedRequests = repo.allRequests.where((r) => r.status == RequestStatus.approved).toList();
    } else if (_selectedFilterTab == 2) {
      displayedRequests = repo.allRequests.where((r) => r.status == RequestStatus.rejected).toList();
    } else {
      displayedRequests = repo.allRequests;
    }

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('لوحة تحكم الأدمن'),
        actions: [
          IconButton(
            tooltip: 'إدارة التخصصات الطبية',
            icon: const Icon(Icons.category_outlined),
            onPressed: () => _showManageSpecialtiesDialog(context, repo),
          ),
          IconButton(
            tooltip: 'تسجيل الخروج',
            icon: const Icon(Icons.logout_rounded, color: AppColors.dangerRed),
            onPressed: () async {
              await context.read<AuthService>().logout();
              if (context.mounted) {
                Navigator.pop(context);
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
            // Top Badge & Title
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFCCFBF1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.shield_rounded, size: 14, color: AppColors.primaryTealDark),
                  SizedBox(width: 4),
                  Text(
                    'بوابة الرقابة والاعتماد الطبي • محافظة أسوان',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryTealDark),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'لوحة إدارة ومراجعة الأطباء - أسوان',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'تدقيق الوثائق النقابية والتراخيص المهنية للعيادات الميدانية قبل النشر الفوري للأهالي.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),

            // Metrics Counters Row
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: 'طلبات معلقة',
                    value: '${repo.pendingCount}',
                    color: AppColors.dangerRed,
                    icon: Icons.pending_actions_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricCard(
                    title: 'أطباء معتمدون',
                    value: '${repo.approvedDoctorsCount}',
                    color: AppColors.successGreen,
                    icon: Icons.verified_user_rounded,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMetricCard(
                    title: 'غير نشطين',
                    value: '${repo.inactiveCount}',
                    color: AppColors.textMuted,
                    icon: Icons.person_off_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Filter Tabs
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildTabChip(label: 'بانتظار التدقيق (${repo.pendingCount})', index: 0),
                  const SizedBox(width: 8),
                  _buildTabChip(label: 'المعتمدين', index: 1),
                  const SizedBox(width: 8),
                  _buildTabChip(label: 'المرفوضين', index: 2),
                  const SizedBox(width: 8),
                  _buildTabChip(label: 'الكل (${repo.allRequests.length + repo.approvedDoctorsCount})', index: 3),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Requests Section Title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Flexible(
                        child: Text(
                          'طلبات تسجيل جديدة',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.warningAmberLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${displayedRequests.length} بالمراجعة',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.warningAmber),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => repo.loadAdminData(),
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('تحديث', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Requests List
            if (repo.isLoading && repo.allRequests.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: CircularProgressIndicator(color: AppColors.primaryTeal),
                ),
              )
            else if (displayedRequests.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: const [
                      Icon(Icons.done_all_rounded, size: 48, color: AppColors.successGreen),
                      SizedBox(height: 10),
                      Text('لا توجد طلبات في هذا القسم حالياً', style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              )
            else
              ...displayedRequests.map((req) => _buildRequestCard(context, req, repo)),

            const SizedBox(height: 16),

            // Integrity Pledge Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.shield_rounded, color: AppColors.primaryTeal, size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ميثاق دقة البيانات الصحية في أسوان',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: AppColors.primaryTealDark),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'الاعتماد يضمن ظهور الطبيب فوراً للمواطنين في حالات الطوارئ والبحث المباشر دون وسطاء.',
                          style: TextStyle(fontSize: 11.5, height: 1.4, color: AppColors.textSecondary),
                        ),
                      ],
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

  Widget _buildMetricCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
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
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildTabChip({required String label, required int index}) {
    final isSelected = _selectedFilterTab == index;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.primaryTeal,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        fontSize: 12.5,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: BorderSide(color: isSelected ? AppColors.primaryTeal : AppColors.borderLight),
      onSelected: (_) => setState(() => _selectedFilterTab = index),
    );
  }

  Widget _buildRequestCard(BuildContext context, AdminRequest req, DirectoryRepository repo) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.borderLight),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primaryTealLight,
                  child: const Icon(Icons.person, color: AppColors.primaryTeal, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              req.doctorName,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              req.timeAgo,
                              style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        req.specialty,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primaryTealDark),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              req.address,
                              style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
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
            const SizedBox(height: 12),

            // Syndicate License View Button
            OutlinedButton.icon(
              onPressed: () => _showSyndicateCardDialog(context, req),
              icon: const Icon(Icons.badge_outlined, size: 16, color: AppColors.primaryTeal),
              label: const Text(
                'عرض صورة كارنيه النقابة / ترخيص العيادة',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryTeal),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFFF0FDFA),
                side: const BorderSide(color: Color(0xFF99F6E4)),
                minimumSize: const Size(double.infinity, 38),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 10),

            // Contact & Hours row
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('مواعيد الكشف', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                        const SizedBox(height: 2),
                        Text(req.workingHours, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 30, color: AppColors.borderLight),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('هاتف التواصل', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                        const SizedBox(height: 2),
                        Text(req.phone, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Action Buttons
            if (req.status == RequestStatus.pending)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final ok = await repo.approveRequest(req.id);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? 'تم اعتماد د. ${req.doctorName} ونشره فوراً في الدليل العام'
                                  : (repo.errorMessage ?? 'تعذر اعتماد الطلب'),
                            ),
                            backgroundColor:
                                ok ? AppColors.successGreen : AppColors.dangerRed,
                          ),
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                      label: const Text('موافقة واعتماد'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 42),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final ok = await repo.rejectRequest(req.id);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? 'تم رفض طلب د. ${req.doctorName}'
                                  : (repo.errorMessage ?? 'تعذر رفض الطلب'),
                            ),
                            backgroundColor: AppColors.dangerRed,
                          ),
                        );
                      },
                      icon: const Icon(Icons.cancel_outlined, size: 18),
                      label: const Text('رفض الطلب'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.dangerRed,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 42),
                      ),
                    ),
                  ),
                ],
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: req.status == RequestStatus.approved ? AppColors.successGreenLight : AppColors.dangerRedLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    req.status == RequestStatus.approved ? 'تمت الموافقة والاعتماد' : 'تم الرفض',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: req.status == RequestStatus.approved ? AppColors.successGreen : AppColors.dangerRed,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
