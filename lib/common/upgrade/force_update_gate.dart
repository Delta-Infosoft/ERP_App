// force_update_gate.dart
// "Update required" popup shown whenever the Play Store / App Store has a newer build than the
// one installed. It sits ABOVE the navigator (MaterialApp.builder), so no route change can remove
// it, and it cannot be closed: the only button opens the store listing. Checked at launch and
// every time the app returns to the foreground. A failed store lookup (offline, timeout) means
// "no update known": the app is never locked out by it.
//
// Dev check: lower `version:` in pubspec.yaml below the live store version, run the app, and the
// popup shows once the store answers. Put the version back before building a release.

import 'package:erp_app/common/upgrade/server_update.dart';
import 'package:erp_app/CONSTANT/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:upgrader/upgrader.dart';

class ForceUpdateGate extends StatefulWidget {
  const ForceUpdateGate({
    super.key,
    required this.upgrader,
    required this.child,
  });

  final Upgrader upgrader;
  final Widget child;

  @override
  State<ForceUpdateGate> createState() => _ForceUpdateGateState();
}

class _ForceUpdateGateState extends State<ForceUpdateGate> {
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    // Reads package info, asks the store, and asks again on every resume.
    widget.upgrader.initialize();
  }

  Future<void> _openStore() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      await widget.upgrader.sendUserToAppStore();
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // The server may also say this app is too old (start/bootstrap → api).
      final serverSaysUpdate = ServerUpdate.required.value;
      return StreamBuilder<UpgraderState>(
        initialData: widget.upgrader.state,
        stream: widget.upgrader.stateStream,
        builder: (context, snapshot) {
          final state = snapshot.data;
          final mustUpdate =
              serverSaysUpdate ||
              (state?.versionInfo != null &&
                  widget.upgrader.shouldDisplayUpgrade());
          return Stack(
            children: [
              ExcludeSemantics(excluding: mustUpdate, child: widget.child),
              if (mustUpdate)
                Positioned.fill(
                  child: _UpdateRequiredPopup(
                    releaseNotes: widget.upgrader.releaseNotes,
                    opening: _opening,
                    onUpdate: _openStore,
                  ),
                ),
            ],
          );
        },
      );
    });
  }
}

class _UpdateRequiredPopup extends StatelessWidget {
  const _UpdateRequiredPopup({
    required this.releaseNotes,
    required this.opening,
    required this.onUpdate,
  });

  final String? releaseNotes;
  final bool opening;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final b = AppBrand.of(context);
    final store = defaultTargetPlatform == TargetPlatform.iOS
        ? 'App Store'
        : 'Play Store';
    final notes = releaseNotes?.trim();
    TextStyle t(double size, FontWeight w, Color c) =>
        b.font(size: size, weight: w, color: c, height: 1.4);

    return Stack(
      children: [
        const ModalBarrier(dismissible: false, color: Color(0x8A0F172A)),
        Center(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Material(
                  color: Colors.white,
                  elevation: 12,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: b.tint(0.12),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              Icons.system_update_rounded,
                              color: b.brand,
                              size: 30,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Update required',
                          textAlign: TextAlign.center,
                          style: t(
                            20,
                            FontWeight.w700,
                            const Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'A new version of this app is available on the $store. '
                          'Please update to keep using it.',
                          textAlign: TextAlign.center,
                          style: t(
                            14,
                            FontWeight.w400,
                            const Color(0xFF6B7280),
                          ),
                        ),
                        if (notes != null && notes.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 140),
                            child: SingleChildScrollView(
                              child: Text(
                                notes,
                                style: t(
                                  12,
                                  FontWeight.w400,
                                  const Color(0xFF4B5563),
                                ),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 48,
                          child: FilledButton.icon(
                            onPressed: opening ? null : onUpdate,
                            style: FilledButton.styleFrom(
                              backgroundColor: b.brand,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: opening
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.open_in_new_rounded,
                                    size: 18,
                                  ),
                            label: Text('Update now'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
