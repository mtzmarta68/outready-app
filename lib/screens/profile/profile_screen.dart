import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/models/user_profile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sensor_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _ipCtrl    = TextEditingController();
  bool  _editingIp = false;

  @override
  void dispose() {
    _ipCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth    = context.watch<AuthProvider>();
    final sensor  = context.watch<SensorProvider>();
    final profile = auth.profile;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.profileTitle),
        actions: [
          TextButton(
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: AppColors.backgroundCard,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: const Text(
                    'Log out',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                  content: const Text(
                    'Are you sure you want to log out?',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text(
                        'Log out',
                        style: TextStyle(color: AppColors.aqUnhealthy),
                      ),
                    ),
                  ],
                ),
              );
              if (confirm == true) await auth.logout();
            },
            child: const Text(
              AppStrings.logout,
              style: TextStyle(color: AppColors.aqUnhealthy),
            ),
          ),
        ],
      ),
      body: profile == null
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProfileHeader(profile: profile),
                  const SizedBox(height: 32),

                  _SectionLabel(label: 'Account'),
                  const SizedBox(height: 12),
                  _InfoCard(
                    rows: [
                      _InfoRow(
                        icon:  Icons.person_outline,
                        label: 'Name',
                        value: profile.name,
                      ),
                      _InfoRow(
                        icon:  Icons.email_outlined,
                        label: 'Email',
                        value: profile.email,
                      ),
                      _InfoRow(
                        icon:  Icons.cake_outlined,
                        label: 'Age',
                        value: '${profile.age} years old',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  _SectionLabel(label: AppStrings.fitnessLevel),
                  const SizedBox(height: 12),
                  _FitnessLevelCard(
                    current: profile.fitnessLevel,
                    onChanged: (level) async {
                      final updated = UserProfile(
                        uid:                  profile.uid,
                        name:                 profile.name,
                        email:                profile.email,
                        age:                  profile.age,
                        fitnessLevel:         level,
                        healthNotes:          profile.healthNotes,
                        notificationsEnabled: profile.notificationsEnabled,
                      );
                      await auth.updateProfile(updated);
                    },
                  ),
                  const SizedBox(height: 24),

                  _SectionLabel(label: AppStrings.healthNotes),
                  const SizedBox(height: 12),
                  _HealthNotesCard(
                    notes:     profile.healthNotes,
                    onChanged: (notes) async {
                      final updated = UserProfile(
                        uid:                  profile.uid,
                        name:                 profile.name,
                        email:                profile.email,
                        age:                  profile.age,
                        fitnessLevel:         profile.fitnessLevel,
                        healthNotes:          notes,
                        notificationsEnabled: profile.notificationsEnabled,
                      );
                      await auth.updateProfile(updated);
                    },
                  ),
                  const SizedBox(height: 24),

                  _SectionLabel(label: 'OutReady Device'),
                  const SizedBox(height: 12),
                  _DeviceCard(
                    sensor:   sensor,
                    ipCtrl:   _ipCtrl,
                    editing:  _editingIp,
                    onEdit:   () => setState(() => _editingIp = true),
                    onSave:   () {
                      final ip = _ipCtrl.text.trim();
                      if (ip.isNotEmpty) sensor.init(ip);
                      setState(() => _editingIp = false);
                    },
                    onCancel: () => setState(() => _editingIp = false),
                  ),
                  const SizedBox(height: 24),

                  _SectionLabel(label: AppStrings.notifications),
                  const SizedBox(height: 12),
                  _NotificationsCard(
                    enabled:   profile.notificationsEnabled,
                    onChanged: (val) async {
                      final updated = UserProfile(
                        uid:                  profile.uid,
                        name:                 profile.name,
                        email:                profile.email,
                        age:                  profile.age,
                        fitnessLevel:         profile.fitnessLevel,
                        healthNotes:          profile.healthNotes,
                        notificationsEnabled: val,
                      );
                      await auth.updateProfile(updated);
                    },
                  ),
                  const SizedBox(height: 32),

                  Center(
                    child: Text(
                      'OutReady v1.0.0',
                      style: const TextStyle(
                        color:    AppColors.textHint,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}

// --- Profile header cu buton edit ---
class _ProfileHeader extends StatelessWidget {
  final UserProfile profile;
  const _ProfileHeader({required this.profile});

  @override
  Widget build(BuildContext context) {
    final initials = profile.name.isNotEmpty
        ? profile.name
            .split(' ')
            .map((w) => w.isNotEmpty ? w[0] : '')
            .take(2)
            .join()
            .toUpperCase()
        : '?';

    return Row(
      children: [
        Container(
          width:  72,
          height: 72,
          decoration: BoxDecoration(
            color:        AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              initials,
              style: const TextStyle(
                color:      Colors.white,
                fontSize:   26,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.name,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                profile.email,
                style: const TextStyle(
                  color:    AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color:        AppColors.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  profile.fitnessLevel[0].toUpperCase() +
                      profile.fitnessLevel.substring(1),
                  style: const TextStyle(
                    color:      AppColors.accent,
                    fontSize:   12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => _showEditDialog(context, profile),
          icon: const Icon(
            Icons.edit_outlined,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  void _showEditDialog(BuildContext context, UserProfile profile) {
    final nameCtrl = TextEditingController(text: profile.name);
    final ageCtrl  = TextEditingController(
        text: profile.age.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Edit profile',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText:   'Full name',
                prefixIcon: Icon(Icons.person_outline,
                    color: AppColors.textHint),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller:   ageCtrl,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText:   'Age',
                prefixIcon: Icon(Icons.cake_outlined,
                    color: AppColors.textHint),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () async {
              final auth    = context.read<AuthProvider>();
              final updated = UserProfile(
                uid:                  profile.uid,
                name:                 nameCtrl.text.trim(),
                email:                profile.email,
                age:                  int.tryParse(
                    ageCtrl.text.trim()) ?? profile.age,
                fitnessLevel:         profile.fitnessLevel,
                healthNotes:          profile.healthNotes,
                notificationsEnabled: profile.notificationsEnabled,
              );
              await auth.updateProfile(updated);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text(
              'Save',
              style: TextStyle(color: AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Section label ---
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleLarge,
    );
  }
}

// --- Info card ---
class _InfoCard extends StatelessWidget {
  final List<_InfoRow> rows;
  const _InfoCard({required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: rows.asMap().entries.map((entry) {
          final isLast = entry.key == rows.length - 1;
          return Column(
            children: [
              entry.value,
              if (!isLast) const Divider(height: 1, indent: 48),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textHint, size: 20),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              color:    AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color:    AppColors.textPrimary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Fitness level card ---
class _FitnessLevelCard extends StatelessWidget {
  final String                current;
  final void Function(String) onChanged;

  const _FitnessLevelCard({
    required this.current,
    required this.onChanged,
  });

  static const _levels = [
    ('beginner',     'Beginner',     'New to running or outdoor activities'),
    ('intermediate', 'Intermediate', 'Regular runner, moderate fitness'),
    ('advanced',     'Advanced',     'Experienced athlete, high intensity'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: _levels.map((level) {
          final isSelected = current == level.$1;
          return GestureDetector(
            onTap: () => onChanged(level.$1),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withOpacity(0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width:  20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                        width: 2,
                      ),
                      color: isSelected
                          ? AppColors.primary
                          : Colors.transparent,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check,
                            color: Colors.white, size: 12)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level.$2,
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontSize:   14,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                      Text(
                        level.$3,
                        style: const TextStyle(
                          color:    AppColors.textHint,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// --- Health notes card ---
class _HealthNotesCard extends StatefulWidget {
  final List<String>                notes;
  final void Function(List<String>) onChanged;

  const _HealthNotesCard({
    required this.notes,
    required this.onChanged,
  });

  @override
  State<_HealthNotesCard> createState() => _HealthNotesCardState();
}

class _HealthNotesCardState extends State<_HealthNotesCard> {
  static const _options = [
    'Asthma',
    'Allergies',
    'Heart condition',
    'High blood pressure',
    'Diabetes',
    'Respiratory issues',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select any conditions that apply:',
            style: TextStyle(
              color:    AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing:    8,
            runSpacing: 8,
            children: _options.map((option) {
              final selected = widget.notes.contains(option);
              return GestureDetector(
                onTap: () {
                  final updated = List<String>.from(widget.notes);
                  if (selected) {
                    updated.remove(option);
                  } else {
                    updated.add(option);
                  }
                  widget.onChanged(updated);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary.withOpacity(0.15)
                        : AppColors.backgroundInput,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected
                          ? AppColors.primary
                          : AppColors.border,
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    option,
                    style: TextStyle(
                      color: selected
                          ? AppColors.accent
                          : AppColors.textSecondary,
                      fontSize:   13,
                      fontWeight: selected
                          ? FontWeight.w500
                          : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// --- Device card ---
class _DeviceCard extends StatelessWidget {
  final SensorProvider        sensor;
  final TextEditingController ipCtrl;
  final bool                  editing;
  final VoidCallback          onEdit;
  final VoidCallback          onSave;
  final VoidCallback          onCancel;

  const _DeviceCard({
    required this.sensor,
    required this.ipCtrl,
    required this.editing,
    required this.onEdit,
    required this.onSave,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width:  8,
                height: 8,
                decoration: BoxDecoration(
                  color: sensor.isConnected
                      ? AppColors.aqGood
                      : AppColors.aqUnhealthy,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                sensor.statusLabel,
                style: TextStyle(
                  color: sensor.isConnected
                      ? AppColors.aqGood
                      : AppColors.textSecondary,
                  fontSize:   14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: onEdit,
                child: const Text('Change IP'),
              ),
            ],
          ),
          if (editing) ...[
            const SizedBox(height: 12),
            TextField(
              controller:   ipCtrl,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText:   'e.g. 192.168.1.100',
                prefixIcon: Icon(Icons.router_outlined,
                    color: AppColors.textHint),
              ),
              keyboardType:
                  TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onSave,
                    child: const Text('Connect'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// --- Notifications card ---
class _NotificationsCard extends StatelessWidget {
  final bool                enabled;
  final void Function(bool) onChanged;

  const _NotificationsCard({
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text(
          'Enable notifications',
          style: TextStyle(
            color:    AppColors.textPrimary,
            fontSize: 14,
          ),
        ),
        subtitle: const Text(
          'Alerts for poor air quality and daily reminders',
          style: TextStyle(
            color:    AppColors.textHint,
            fontSize: 12,
          ),
        ),
        value:              enabled,
        onChanged:          onChanged,
        activeThumbColor:   AppColors.primary,
        inactiveThumbColor: AppColors.textHint,
      ),
    );
  }
}