import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../models/doctor.dart';
import '../../services/directory_repository.dart';

class EditProfileScreen extends StatefulWidget {
  final Doctor doctor;

  const EditProfileScreen({super.key, required this.doctor});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  late String _photoUrl;
  String? _syndicateCardPath;
  bool _isUploadingPhoto = false;
  bool _isUploadingCard = false;
  late TextEditingController _phoneController;
  late TextEditingController _whatsappController;
  late TextEditingController _landlineController;
  late TextEditingController _addressController;
  late TextEditingController _morningHoursController;
  late TextEditingController _eveningHoursController;

  @override
  void initState() {
    super.initState();
    _photoUrl = widget.doctor.photoUrl;
    _syndicateCardPath = widget.doctor.syndicateCardImage;
    _phoneController = TextEditingController(text: widget.doctor.phone);
    _whatsappController = TextEditingController(text: widget.doctor.whatsapp);
    _landlineController = TextEditingController(text: widget.doctor.landline ?? '');
    _addressController = TextEditingController(text: widget.doctor.address);
    _morningHoursController = TextEditingController(text: widget.doctor.workingHoursMorning);
    _eveningHoursController = TextEditingController(text: widget.doctor.workingHoursEvening);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _whatsappController.dispose();
    _landlineController.dispose();
    _addressController.dispose();
    _morningHoursController.dispose();
    _eveningHoursController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadPhoto() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;

    setState(() => _isUploadingPhoto = true);
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    final repo = context.read<DirectoryRepository>();
    final url = await repo.uploadDoctorPhoto(
      doctorId: widget.doctor.id,
      bytes: bytes,
      fileName: picked.name,
    );
    if (!mounted) return;
    setState(() {
      _isUploadingPhoto = false;
      if (url != null) _photoUrl = url;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          url != null
              ? 'تم رفع وحفظ الصورة الشخصية بنجاح'
              : (repo.errorMessage ?? 'تعذر رفع الصورة'),
        ),
        backgroundColor: url != null ? AppColors.successGreen : AppColors.dangerRed,
      ),
    );
  }

  Future<void> _pickAndUploadSyndicateCard() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1400,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;

    setState(() => _isUploadingCard = true);
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    final repo = context.read<DirectoryRepository>();
    final path = await repo.uploadSyndicateCard(
      doctorId: widget.doctor.id,
      bytes: bytes,
      fileName: picked.name,
    );
    if (!mounted) return;
    setState(() {
      _isUploadingCard = false;
      if (path != null) _syndicateCardPath = path;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          path != null
              ? 'تم رفع صورة كارنيه النقابة وحفظها بنجاح'
              : (repo.errorMessage ?? 'تعذر رفع صورة الكارنيه'),
        ),
        backgroundColor: path != null ? AppColors.successGreen : AppColors.dangerRed,
      ),
    );
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    final repo = context.read<DirectoryRepository>();
    final ok = await repo.updateDoctorProfile(
      widget.doctor.id,
      phone: _phoneController.text.trim(),
      whatsapp: _whatsappController.text.trim(),
      landline: _landlineController.text.trim().isEmpty
          ? null
          : _landlineController.text.trim(),
      address: _addressController.text.trim(),
      morningHours: _morningHoursController.text.trim(),
      eveningHours: _eveningHoursController.text.trim(),
    );

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ التغييرات بنجاح وتحديث بيانات العيادة فوراً'),
          backgroundColor: AppColors.successGreen,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(repo.errorMessage ?? 'تعذر حفظ التغييرات'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  void _requestSensitiveUpdateDialog() {
    final noteController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: const [
              Icon(Icons.shield_rounded, color: AppColors.primaryTeal),
              SizedBox(width: 8),
              Text('طلب تعديل البيانات المحمية', style: TextStyle(fontSize: 16)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'اكتب التعديلات المطلوبة على (اسم الطبيب الرسمي، التخصص المقيد، أو اسم المنشأة) وسيتم رفعها لفريق إدارة دليل أسوان للتحقق من شهادات القيد.',
                style: TextStyle(fontSize: 12.5, height: 1.4),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'اكتب تفاصيل التعديل المطلوب وسبب التغيير...',
                ),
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
                final details = noteController.text.trim();
                if (details.isEmpty) return;
                final repo = context.read<DirectoryRepository>();
                final ok = await repo.requestSensitiveUpdate(
                  widget.doctor.id,
                  details,
                );
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok
                          ? 'تم إرسال طلب التعديل إلى إدارة الدليل بنجاح'
                          : (repo.errorMessage ?? 'تعذر إرسال الطلب'),
                    ),
                    backgroundColor:
                        ok ? AppColors.primaryTeal : AppColors.dangerRed,
                  ),
                );
              },
              child: const Text('إرسال الطلب للإدارة'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('تعديل الملف'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Row(
                      children: [
                        Icon(Icons.verified_user_rounded, color: AppColors.primaryTeal, size: 22),
                        SizedBox(width: 8),
                        Text(
                          'تعديل بيانات العيادة والطبيب',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primaryTealDark),
                        ),
                      ],
                    ),
                    SizedBox(height: 6),
                    Text(
                      'بياناتك مسجلة رسمياً لدى منصة أطباء أسوان. وفقاً لسياسة حماية البيانات والتحقق المهني، تخضع التعديلات الجوهرية للتدقيق لضمان سلامة المرضى ودقة الدليل الطبي المعتمد.',
                      style: TextStyle(fontSize: 11.5, height: 1.4, color: AppColors.textSecondary),
                    ),
                    SizedBox(height: 6),
                    Text(
                      '• البيانات المهنية موثقة بنقابة أطباء أسوان',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryTeal),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Doctor Photo Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 36,
                            backgroundImage: NetworkImage(_photoUrl),
                            onBackgroundImageError: (e, s) {},
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.primaryTeal,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 14),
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    widget.doctor.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondaryBlueLight,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text('تحديث فوري', style: TextStyle(fontSize: 10, color: AppColors.secondaryBlue, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'يفضل استخدام صورة رسمية بملابس العمل الطبية وبخلفية واضحة ومضاءة جيداً. JPG أو PNG حد أقصى 5MB',
                              style: TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.3),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: _isUploadingPhoto ? null : _pickAndUploadPhoto,
                                  icon: _isUploadingPhoto
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        )
                                      : const Icon(Icons.photo_library_outlined, size: 16),
                                  label: Text(
                                    _isUploadingPhoto ? 'جاري الرفع...' : 'تغيير الصورة',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: _isUploadingCard ? null : _pickAndUploadSyndicateCard,
                                  icon: _isUploadingCard
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        )
                                      : Icon(
                                          _syndicateCardPath != null && _syndicateCardPath!.isNotEmpty
                                              ? Icons.verified_outlined
                                              : Icons.badge_outlined,
                                          size: 16,
                                        ),
                                  label: Text(
                                    _isUploadingCard
                                        ? 'جاري الرفع...'
                                        : (_syndicateCardPath != null && _syndicateCardPath!.isNotEmpty
                                            ? 'تحديث كارنيه النقابة'
                                            : 'رفع كارنيه النقابة'),
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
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
              const SizedBox(height: 16),

              // Locked Official Fields Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.lock_outline_rounded, color: AppColors.textPrimary, size: 20),
                                SizedBox(width: 8),
                                Text('البيانات الرسمية المقفلة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              ],
                            ),
                            const Text('غير قابلة للتعديل المباشر', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                          ],
                        ),
                      ),
                      const Divider(height: 20),

                      _buildLockedField(
                        label: 'اسم الطبيب الرسمي بالنقابة',
                        value: widget.doctor.name,
                        hint: 'الاسم مطابق لكارنيه نقابة أطباء مصر الفرعية بأسوان.',
                      ),
                      const SizedBox(height: 12),

                      _buildLockedField(
                        label: 'اسم العيادة أو المركز الطبي الرسمي',
                        value: widget.doctor.clinicName,
                        hint: 'الاسم المسجل في رخصة المنشأة الطبية بمديرية الصحة.',
                      ),
                      const SizedBox(height: 12),

                      _buildLockedField(
                        label: 'التخصص الطبي المقيد بالنقابة',
                        value: widget.doctor.title,
                        hint: 'يتطلب تقديم شهادة التخصص للإدارة لتعديله.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Direct Editable Contact & Availability Fields
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.edit_road_rounded, color: AppColors.primaryTeal, size: 20),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'بيانات التواصل والتواجد',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                          Spacer(),
                          Text('تعديل فوري', style: TextStyle(fontSize: 11, color: AppColors.successGreen, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const Divider(height: 20),

                      _buildInputLabel('رقم الهاتف المباشر للعيادة (للحالات والمواعيد) *'),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.phone_rounded, color: AppColors.primaryTeal, size: 20),
                        ),
                        validator: (v) => v!.isEmpty ? 'يرجى إدخال رقم الهاتف' : null,
                      ),
                      const SizedBox(height: 14),

                      _buildInputLabel('رقم واتساب المباشر للاستفسارات *'),
                      TextFormField(
                        controller: _whatsappController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.chat_bubble_outline_rounded, color: AppColors.successGreen, size: 20),
                        ),
                        validator: (v) => v!.isEmpty ? 'يرجى إدخال رقم واتساب' : null,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'يتم تحويل مرضى أسوان مباشرة لمحادثة الواتساب دون وسيط.',
                        style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 14),

                      _buildInputLabel('رقم الهاتف الأرضي (اختياري)'),
                      TextFormField(
                        controller: _landlineController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          hintText: '0972314567',
                          prefixIcon: Icon(Icons.call_rounded, color: AppColors.textSecondary, size: 20),
                        ),
                      ),
                      const SizedBox(height: 14),

                      _buildInputLabel('العنوان التفصيلي وأقرب علامة مميزة بأسوان *'),
                      TextFormField(
                        controller: _addressController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.location_on_outlined, color: AppColors.primaryTeal, size: 20),
                        ),
                        validator: (v) => v!.isEmpty ? 'يرجى إدخال العنوان التفصيلي' : null,
                      ),
                      const SizedBox(height: 14),

                      _buildInputLabel('مواعيد وساعات العمل الصباحية'),
                      TextFormField(
                        controller: _morningHoursController,
                        decoration: const InputDecoration(
                          hintText: 'من 10:00 صباحاً حتى 02:00 ظهراً',
                          prefixIcon: Icon(Icons.wb_sunny_outlined, color: AppColors.warningAmber, size: 20),
                        ),
                      ),
                      const SizedBox(height: 14),

                      _buildInputLabel('مواعيد وساعات العمل المسائية'),
                      TextFormField(
                        controller: _eveningHoursController,
                        decoration: const InputDecoration(
                          hintText: 'من 06:00 مساءً حتى 10:30 مساءً',
                          prefixIcon: Icon(Icons.nights_stay_outlined, color: AppColors.secondaryBlue, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Save & Cancel Buttons
              ElevatedButton.icon(
                onPressed: context.watch<DirectoryRepository>().isSubmitting
                    ? null
                    : _saveChanges,
                icon: context.watch<DirectoryRepository>().isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle_outline_rounded, size: 20),
                label: Text(
                  context.watch<DirectoryRepository>().isSubmitting
                      ? 'جاري الحفظ...'
                      : 'حفظ التغييرات',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text('إلغاء'),
              ),
              const SizedBox(height: 20),

              // Request Sensitive Data Update Banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.assignment_outlined, color: AppColors.secondaryBlue, size: 20),
                        SizedBox(width: 8),
                        Text('طلب تعديل البيانات المحمية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: AppColors.secondaryBlue)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'لتغيير اسم العيادة أو اللقب التخصصي، يرجى تقديم طلب رسمي للإدارة مع إرفاق بطاقة القيد بنقابة الأطباء عبر مكتب الدعم الفني بأسوان أو البريد المعتمد.',
                      style: TextStyle(fontSize: 11.5, height: 1.4, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: TextButton.icon(
                        onPressed: _requestSensitiveUpdateDialog,
                        icon: const Icon(Icons.arrow_back_rounded, size: 16),
                        label: const Text('تقديم طلب ترقية تخصصي', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLockedField({required String label, required String value, required String hint}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.lock_rounded, size: 13, color: AppColors.warningAmber),
                    SizedBox(width: 4),
                    Text('يتطلب موافقة الإدارة', style: TextStyle(fontSize: 10.5, color: AppColors.warningAmber, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            hint,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
      ),
    );
  }
}
