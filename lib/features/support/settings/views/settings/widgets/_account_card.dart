part of '../settings.dart';

class _AccountCard extends StatelessWidget {
  final String? userEmail;
  final String? displayName;
  final String? photoUrl;
  final SyncState syncState;
  final VoidCallback onSignOut;

  const _AccountCard({
    required this.userEmail,
    required this.displayName,
    required this.photoUrl,
    required this.syncState,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return Container(
      padding: Space.a.t16,
      decoration: BoxDecoration(
        color: AppTheme.c.specBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.c.border, width: 1),
      ),
      child: Row(
        children: [
          SafeCachedAvatar(
            imageUrl: photoUrl ?? '',
            radius: 20,
            backgroundColor: AppTheme.c.accent.withValues(alpha: 0.15),
            fallbackChild: Icon(
              Icons.person,
              color: AppTheme.c.accent,
              size: 20,
            ),
          ),
          Space.x.t12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userEmail ?? displayName ?? 'Google Account',
                  style: AppText.b1b.cl(AppTheme.c.text),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Space.y.t04,
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: syncState == SyncState.synced
                            ? AppTheme.c.success
                            : (syncState == SyncState.connecting
                                ? AppTheme.c.warning
                                : AppTheme.c.hint),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Space.x.t04,
                    Text(
                      syncState.label,
                      style: AppText.b2.cl(AppTheme.c.subText),
                    ),
                  ],
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onSignOut,
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.c.error,
              padding: Space.sym(12, 6),
            ),
            child: Text('Sign out', style: AppText.b2b.cl(AppTheme.c.error)),
          ),
        ],
      ),
    );
  }
}
