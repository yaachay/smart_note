import 'dart:async';

import 'package:flextras/flextras.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/core.dart';

class OverlayLayer extends HookConsumerWidget {
  const OverlayLayer(this.context, this.child, {super.key});
  final BuildContext context;
  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncNetworkStatus = ref.watch(networkStatusProvider);
    final networkStatus = asyncNetworkStatus.asData?.value;
    final previousStatus = useRef<NetworkStatus?>(networkStatus);
    final displayStatus = useState<NetworkStatus?>(null);
    final showNetworkOverlay = useState(false);
    final networkOverlayTimer = useRef<Timer?>(null);

    final syncStatus = ref.watch(syncStatusProvider);
    final previousSyncStatus = useRef<SyncStatus?>(null);
    final showSyncOverlay = useState(false);
    final syncOverlayTimer = useRef<Timer?>(null);
    final displayedNetworkStatus = displayStatus.value;

    useEffect(() {
      return () {
        networkOverlayTimer.value?.cancel();
        syncOverlayTimer.value?.cancel();
      };
    }, const []);

    useEffect(() {
      if (networkStatus == null) return null;

      final previous = previousStatus.value;
      previousStatus.value = networkStatus;
      if (previous == null || previous == networkStatus) return null;

      displayStatus.value = networkStatus;
      showNetworkOverlay.value = true;
      networkOverlayTimer.value?.cancel();
      networkOverlayTimer.value = Timer(const Duration(seconds: 5), () {
        showNetworkOverlay.value = false;
        networkOverlayTimer.value = null;
      });
      return null;
    }, [networkStatus]);

    useEffect(() {
      if (previousSyncStatus.value == syncStatus) return null;
      previousSyncStatus.value = syncStatus;
      syncOverlayTimer.value?.cancel();
      if (syncStatus == SyncStatus.idle) {
        if (showSyncOverlay.value) showSyncOverlay.value = false;
        return null;
      }

      if (!showSyncOverlay.value) showSyncOverlay.value = true;
      if (syncStatus != SyncStatus.syncing) {
        syncOverlayTimer.value = Timer(const Duration(seconds: 4), () {
          showSyncOverlay.value = false;
          syncOverlayTimer.value = null;
        });
      }
      return null;
    }, [syncStatus]);

    return Scaffold(
      body: Column(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) =>
                SizeTransition(sizeFactor: animation, child: child),
            child: showNetworkOverlay.value && displayedNetworkStatus != null
                ? _NetworkStatusBanner(
                    key: ValueKey(displayedNetworkStatus),
                    status: displayedNetworkStatus,
                  )
                : null,
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) =>
                SizeTransition(sizeFactor: animation, child: child),
            child: showSyncOverlay.value
                ? _SyncStatusBanner(
                    key: ValueKey(syncStatus),
                    status: syncStatus,
                  )
                : null,
          ),
          Expanded(child: child!),
        ],
      ),
    );
  }
}

class _NetworkStatusBanner extends StatelessWidget {
  const _NetworkStatusBanner({required this.status, super.key});

  final NetworkStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      color: status.color,
      child: SeparatedRow(
        separatorBuilder: () => 8.hGap,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(status.icon, color: Colors.white, size: 16),
          Text(
            status.message,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppStyles.bodyMedium.textColor(Colors.white),
          ),
        ],
      ),
    );
  }
}

class _SyncStatusBanner extends StatelessWidget {
  const _SyncStatusBanner({required this.status, super.key});

  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      color: status.color,
      child: SeparatedRow(
        separatorBuilder: () => 8.hGap,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(status.icon, color: Colors.white, size: 16),
          Text(
            status.message,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppStyles.bodyMedium.textColor(Colors.white),
          ),
        ],
      ),
    );
  }
}
