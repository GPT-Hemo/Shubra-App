import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/place.dart';
import '../../../domain/entities/category.dart';
import '../../providers/app_providers.dart';

class AddPlaceScreen extends ConsumerStatefulWidget {
  const AddPlaceScreen({super.key});

  @override
  ConsumerState<AddPlaceScreen> createState() => _AddPlaceScreenState();
}

class _AddPlaceScreenState extends ConsumerState<AddPlaceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();

  String? _selectedCategory;
  String? _selectedDistrict;
  final List<XFile> _images = [];
  bool _loading = false;
  int _step = 0;

  final _steps = ['المعلومات الأساسية', 'التفاصيل', 'الصور'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _whatsappCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('إضافة مكان جديد'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          _buildStepIndicator(),
          Expanded(
            child: Form(
              key: _formKey,
              child: IndexedStack(
                index: _step,
                children: [
                  _buildStep1(),
                  _buildStep2(),
                  _buildStep3(),
                ],
              ),
            ),
          ),
          _buildNavButtons(),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: List.generate(_steps.length, (i) {
          final active = i == _step;
          final done = i < _step;
          return Expanded(
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done || active ? AppColors.orange : AppColors.surface,
                    border: Border.all(
                      color: active ? AppColors.orange : AppColors.border,
                    ),
                  ),
                  child: Center(
                    child: done
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'Cairo',
                              color: active ? Colors.white : AppColors.textHint,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
                if (i < _steps.length - 1)
                  Expanded(
                    child: Container(
                      height: 2,
                      color: done ? AppColors.orange : AppColors.border,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('المعلومات الأساسية', style: AppTextStyles.titleLarge),
          const SizedBox(height: 4),
          Text('أدخل البيانات الأساسية للمكان', style: AppTextStyles.bodySmall),
          const SizedBox(height: 24),
          _label('اسم المكان *'),
          TextFormField(
            controller: _nameCtrl,
            style: AppTextStyles.bodyMedium,
            decoration: const InputDecoration(hintText: 'مثال: مطعم الوليد'),
            validator: (v) => v?.isEmpty == true ? 'الاسم مطلوب' : null,
          ),
          const SizedBox(height: 16),
          _label('القسم *'),
          DropdownButtonFormField<String>(
            value: _selectedCategory,
            dropdownColor: AppColors.card,
            decoration: const InputDecoration(hintText: 'اختر القسم'),
            items: DefaultCategories.data
                .map((c) => DropdownMenuItem<String>(
                      value: c['id'] as String,
                      child: Text(
                        '${c['icon']} ${c['name']}',
                        style: const TextStyle(fontFamily: 'Cairo', color: AppColors.textPrimary),
                      ),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _selectedCategory = v),
            validator: (v) => v == null ? 'القسم مطلوب' : null,
          ),
          const SizedBox(height: 16),
          _label('المنطقة *'),
          DropdownButtonFormField<String>(
            value: _selectedDistrict,
            dropdownColor: AppColors.card,
            decoration: const InputDecoration(hintText: 'اختر المنطقة'),
            items: AppShobra.districts
                .map((d) => DropdownMenuItem<String>(
                      value: d,
                      child: Text(d, style: const TextStyle(fontFamily: 'Cairo', color: AppColors.textPrimary)),
                    ))
                .toList(),
            onChanged: (v) => setState(() => _selectedDistrict = v),
            validator: (v) => v == null ? 'المنطقة مطلوبة' : null,
          ),
          const SizedBox(height: 16),
          _label('العنوان الكامل *'),
          TextFormField(
            controller: _addressCtrl,
            style: AppTextStyles.bodyMedium,
            maxLines: 2,
            decoration: const InputDecoration(hintText: 'شارع، حي، مبنى...'),
            validator: (v) => v?.isEmpty == true ? 'العنوان مطلوب' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('بيانات التواصل', style: AppTextStyles.titleLarge),
          const SizedBox(height: 24),
          _label('رقم الهاتف *'),
          TextFormField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            style: AppTextStyles.bodyMedium,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(
              hintText: '01X XXXX XXXX',
              prefixIcon: Icon(Icons.phone, size: 18, color: AppColors.orange),
            ),
            validator: (v) => v?.isEmpty == true ? 'الهاتف مطلوب' : null,
          ),
          const SizedBox(height: 16),
          _label('واتساب (اختياري)'),
          TextFormField(
            controller: _whatsappCtrl,
            keyboardType: TextInputType.phone,
            style: AppTextStyles.bodyMedium,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(
              hintText: '+20 1XX XXXX XXXX',
              prefixIcon: Icon(Icons.chat, size: 18, color: Color(0xFF25D366)),
            ),
          ),
          const SizedBox(height: 16),
          _label('وصف المكان'),
          TextFormField(
            controller: _descCtrl,
            style: AppTextStyles.bodyMedium,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'اكتب وصفاً مختصراً عن المكان وخدماته...',
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.orange.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.orange, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'سيتم مراجعة المكان من قِبل الإدارة قبل النشر',
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.orange),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('صور المكان', style: AppTextStyles.titleLarge),
          const SizedBox(height: 4),
          Text('أضف صوراً واضحة تعبر عن المكان', style: AppTextStyles.bodySmall),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: _images.length + 1,
            itemBuilder: (_, i) {
              if (i == _images.length) {
                return GestureDetector(
                  onTap: _pickImages,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border, style: BorderStyle.solid),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_photo_alternate, color: AppColors.orange, size: 28),
                        const SizedBox(height: 4),
                        Text('إضافة', style: AppTextStyles.labelSmall.copyWith(color: AppColors.orange)),
                      ],
                    ),
                  ),
                );
              }
              return Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(File(_images[i].path), fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => setState(() => _images.removeAt(i)),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                        child: const Icon(Icons.close, size: 12, color: Colors.white),
                      ),
                    ),
                  ),
                  if (i == 0)
                    Positioned(
                      bottom: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.orange,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('رئيسية', style: TextStyle(fontSize: 9, color: Colors.white, fontFamily: 'Cairo')),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: AppTextStyles.labelLarge.copyWith(color: AppColors.textPrimary)),
    );
  }

  Widget _buildNavButtons() {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (_step > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _step--),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('السابق', style: TextStyle(color: AppColors.textPrimary, fontFamily: 'Cairo')),
              ),
            ),
          if (_step > 0) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _loading ? null : _next,
              child: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text(_step == _steps.length - 1 ? 'إرسال للمراجعة' : 'التالي'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(imageQuality: 80);
    if (picked.isNotEmpty) {
      setState(() => _images.addAll(picked.take(5 - _images.length)));
    }
  }

  void _next() {
    if (_step < _steps.length - 1) {
      if (_formKey.currentState?.validate() ?? false) {
        setState(() => _step++);
      }
    } else {
      _submit();
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final user = ref.read(currentUserProvider);
    setState(() => _loading = true);

    try {
      final categoryData = DefaultCategories.data.firstWhere((c) => c['id'] == _selectedCategory);
      final place = Place(
        id: '',
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        categoryId: _selectedCategory!,
        categoryName: categoryData['name'] as String,
        address: _addressCtrl.text.trim(),
        district: _selectedDistrict!,
        lat: AppConstants.shobraLat,
        lng: AppConstants.shobraLng,
        phone: _phoneCtrl.text.trim(),
        whatsapp: _whatsappCtrl.text.trim().isEmpty ? null : _whatsappCtrl.text.trim(),
        images: [],
        workingHours: {},
        rating: 0,
        reviewCount: 0,
        isVerified: false,
        isFeatured: false,
        isPremium: false,
        status: 'pending',
        addedBy: user?.id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await ref.read(placeRepositoryProvider).addPlace(place);

      if (mounted) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            backgroundColor: AppColors.card,
            title: const Text('تم الإرسال! 🎉', style: TextStyle(fontFamily: 'Cairo', color: AppColors.textPrimary)),
            content: const Text(
              'تم إرسال المكان للمراجعة. سيتم نشره بعد موافقة الإدارة.',
              style: TextStyle(fontFamily: 'Cairo', color: AppColors.textSecondary),
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  context.go(AppRoutes.home);
                },
                child: const Text('حسناً'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل الإرسال: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
}
