import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/feedback.dart';
import '../../../models/owner.dart';
import '../../../services/data_service.dart';
import '../../../state/session_controller.dart';
import '../add_owner_screen.dart';

/// إدارة حسابات المسؤولين (Owners).
class OwnersTab extends StatelessWidget {
  const OwnersTab({super.key});

  Future<void> _remove(BuildContext context, Owner owner) async {
    final data = context.read<DataService>();
    final ok = await confirmDialog(
      context,
      title: 'سحب صلاحية المسؤول',
      message:
          'سيفقد "${owner.fullName}" صلاحية الدخول إلى لوحة التحكم. هل تريد المتابعة؟',
      confirmLabel: 'سحب الصلاحية',
      destructive: true,
    );
    if (!ok) return;
    try {
      await data.removeOwner(owner.uid);
      if (context.mounted) showAppSnack(context, 'تم سحب الصلاحية');
    } catch (e) {
      if (context.mounted) {
        showAppSnack(context, AppException.from(e).message, error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final owners = context.watch<List<Owner>?>();
    final me = context.watch<SessionController>().owner;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.navyDeep,
        onPressed: () => Navigator.of(context)
            .push(smoothRoute(const AddOwnerScreen())),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('مسؤول جديد',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: 900,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Text(
                  'المسؤولون',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text(
                  'أصحاب صلاحية الدخول إلى لوحة التحكم',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
              Expanded(
                child: owners == null
                    ? const CenteredLoader()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                        itemCount: owners.length,
                        separatorBuilder: (_, i) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final o = owners[i];
                          final isMe = o.uid == me?.uid;
                          return SoftCard(
                            padding:
                                const EdgeInsets.fromLTRB(14, 12, 6, 12),
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  radius: 22,
                                  backgroundColor: AppColors.navy,
                                  child: Icon(Icons.shield_rounded,
                                      color: AppColors.gold),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              o.fullName,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontWeight:
                                                      FontWeight.w800),
                                            ),
                                          ),
                                          if (isMe) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 1),
                                              decoration: BoxDecoration(
                                                color: AppColors.gold
                                                    .withValues(alpha: 0.25),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: const Text('أنت',
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w800)),
                                            ),
                                          ],
                                        ],
                                      ),
                                      Text(
                                        '@${o.username}',
                                        textDirection: TextDirection.ltr,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                                color:
                                                    theme.colorScheme.primary),
                                      ),
                                      Text(
                                        'أُضيف في ${Formatters.date(o.createdAt)}',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                if (!isMe)
                                  IconButton(
                                    tooltip: 'سحب الصلاحية',
                                    color: AppColors.danger,
                                    icon: const Icon(
                                        Icons.person_remove_alt_1_rounded),
                                    onPressed: () => _remove(context, o),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
