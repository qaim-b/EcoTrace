import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../models/activity.dart';
import '../../providers/auth_provider.dart';
import '../../providers/activity_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_button.dart';

// screen for logging a new activity
// user picks a category, then a specific activity type, enters quantity

class AddActivityScreen extends StatefulWidget {
  const AddActivityScreen({super.key});

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  ActivityCategory? _selectedCategory;
  ActivityType? _selectedType;
  final _quantityController = TextEditingController();
  final _noteController = TextEditingController();
  bool _isLoading = false;

  // preview of carbon impact
  double get _previewCarbon {
    if (_selectedType == null || _quantityController.text.isEmpty) return 0;
    final qty = double.tryParse(_quantityController.text) ?? 0;
    final factor =
        AppConstants.emissionFactors[_selectedType!.emissionKey] ?? 0;
    return qty * factor;
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_selectedType == null) {
      Helpers.showSnackBar(context, 'Please select an activity type',
          isError: true);
      return;
    }

    final qty = double.tryParse(_quantityController.text);
    if (qty == null || qty <= 0) {
      Helpers.showSnackBar(context, 'Please enter a valid quantity',
          isError: true);
      return;
    }

    setState(() => _isLoading = true);

    final auth = context.read<AuthProvider>();
    final activityProvider = context.read<ActivityProvider>();

    final xpEarned = await activityProvider.logActivity(
      userId: auth.user!.id,
      type: _selectedType!,
      quantity: qty,
      note: _noteController.text.isNotEmpty ? _noteController.text : null,
    );

    if (xpEarned > 0) {
      auth.addXp(xpEarned);
      auth.incrementActivities();

      // check for new badges
      final newBadges = auth.checkForNewBadges();
      if (newBadges.isNotEmpty && mounted) {
        // show badge earned dialog
        _showBadgeDialog(newBadges.first.name, newBadges.first.icon);
      }
    }

    setState(() => _isLoading = false);

    if (mounted) {
      Helpers.showSnackBar(
        context,
        'Activity logged! +$xpEarned XP',
      );
      Navigator.pop(context);
    }
  }

  void _showBadgeDialog(String badgeName, String badgeIcon) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusLarge),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Text(badgeIcon, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            const Text(
              'Badge Earned!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppTheme.xpGold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              badgeName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 16),
            CustomButton(
              label: 'Awesome!',
              onPressed: () => Navigator.pop(ctx),
              backgroundColor: AppTheme.xpGold,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // get activity types for the selected category
    final typesForCategory = _selectedCategory != null
        ? ActivityType.values
            .where((t) => t.category == _selectedCategory)
            .toList()
        : <ActivityType>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Activity'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // step 1: pick category
            const Text(
              'What type of activity?',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 12),
            _buildCategoryPicker(),

            // step 2: pick specific type
            if (_selectedCategory != null) ...[
              const SizedBox(height: 24),
              const Text(
                'Select activity',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 12),
              _buildTypePicker(typesForCategory),
            ],

            // step 3: quantity input
            if (_selectedType != null) ...[
              const SizedBox(height: 24),
              Text(
                'How much? (${_selectedType!.unit})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _quantityController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Enter amount in ${_selectedType!.unit}',
                  suffixText: _selectedType!.unit,
                ),
              ),

              const SizedBox(height: 16),

              // optional note
              TextField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Add a note (optional)',
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 20),

              // carbon preview
              if (_previewCarbon > 0)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTeal.withOpacity(0.06),
                    borderRadius: AppTheme.radiusMedium,
                    border: Border.all(
                      color: AppTheme.primaryTeal.withOpacity(0.15),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.eco,
                        color: AppTheme.primaryTeal,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Estimated Carbon Impact',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textLight,
                              ),
                            ),
                            Text(
                              Helpers.formatCarbon(_previewCarbon),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryTeal,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.xpGold.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '+${AppConstants.xpLogActivity} XP',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.xpGold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              // submit button
              CustomButton(
                label: 'Log Activity',
                onPressed: _handleSubmit,
                isLoading: _isLoading,
                icon: Icons.check,
              ),
            ],

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryPicker() {
    final categories = [
      (ActivityCategory.transport, '🚗', 'Transport'),
      (ActivityCategory.food, '🍽️', 'Food'),
      (ActivityCategory.energy, '⚡', 'Energy'),
      (ActivityCategory.shopping, '🛍️', 'Shopping'),
      (ActivityCategory.digital, '📱', 'Digital'),
    ];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: categories.map((cat) {
        final isSelected = _selectedCategory == cat.$1;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedCategory = cat.$1;
              _selectedType = null;
              _quantityController.clear();
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primaryTeal
                  : AppTheme.surfaceCard,
              borderRadius: AppTheme.radiusMedium,
              border: isSelected
                  ? null
                  : Border.all(color: AppTheme.textHint.withOpacity(0.2)),
              boxShadow: isSelected ? AppTheme.softShadow : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(cat.$2, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 6),
                Text(
                  cat.$3,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : AppTheme.textDark,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTypePicker(List<ActivityType> types) {
    return Column(
      children: types.map((type) {
        final isSelected = _selectedType == type;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedType = type;
              _quantityController.clear();
            });
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primaryTeal.withOpacity(0.08)
                  : AppTheme.surfaceCard,
              borderRadius: AppTheme.radiusMedium,
              border: Border.all(
                color: isSelected
                    ? AppTheme.primaryTeal
                    : AppTheme.textHint.withOpacity(0.15),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Text(type.icon, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        type.label,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark,
                        ),
                      ),
                      Text(
                        'Measured in ${type.unit}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_circle,
                    color: AppTheme.primaryTeal,
                    size: 22,
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
