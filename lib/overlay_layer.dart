import 'dart:async';

import 'package:flextras/flextras.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:smart_note/app/app.dart';
import 'package:smart_note/core/core.dart';

class OverlayLayer extends HookConsumerWidget {
  const OverlayLayer({
    required this.networkStatus,
    required this.child,
    super.key,
  });

  final AsyncValue<NetworkStatus> networkStatus;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = networkStatus.asData?.value;
    final previousStatus = useRef<NetworkStatus?>(status);
    final displayStatus = useState<NetworkStatus?>(null);
    final showOverlay = useState(false);
    final overlayTimer = useRef<Timer?>(null);

    useEffect(() {
      return () => overlayTimer.value?.cancel();
    }, const []);

    useEffect(() {
      if (status == null) return null;

      final previous = previousStatus.value;
      previousStatus.value = status;
      if (previous == null || previous == status) return null;

      displayStatus.value = status;
      showOverlay.value = true;
      overlayTimer.value?.cancel();
      overlayTimer.value = Timer(const Duration(seconds: 5), () {
        showOverlay.value = false;
        overlayTimer.value = null;
      });
      return null;
    }, [status]);

    return Scaffold(
      body: Column(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) =>
                SizeTransition(sizeFactor: animation, child: child),
            child: showOverlay.value
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color:
                          displayStatus.value?.backgroundColor ??
                          AppColors.primary,
                    ),
                    alignment: Alignment.center,
                    child: SeparatedRow(
                      separatorBuilder: () => 8.hGap,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          displayStatus.value?.icon,
                          color: displayStatus.value?.foregroundColor,
                          size: 16,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 2.0),
                          child: Text(
                            displayStatus.value?.toString() ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppStyles.bodyMedium.textColor(
                              displayStatus.value?.foregroundColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}
