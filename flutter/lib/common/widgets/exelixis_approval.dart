// Exelixisnet IT Support (QuickSupport): the customer approves each technician
// connection, and may choose to let technicians connect without being asked.
//
//   - exelixisAlwaysAllowCheckbox(): the tick box shown next to "Accept".
//   - exelixisApplyAlwaysAllow():    saves the choice when Accept is pressed.
//   - ExelixisAutoAllowSwitch:       home-screen switch to see / undo the choice.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hbb/models/platform_model.dart';

const _kRed = Color(0xFFC21F3A);

/// Whether the tick box in the Accept window is ticked. Reset after every use,
/// so a tick never carries over to the next connection by accident.
final ValueNotifier<bool> exelixisAlwaysAllowTicked = ValueNotifier(false);

/// The "do not ask again" tick box for the Accept window (customer build only).
Widget exelixisAlwaysAllowCheckbox({double fontSize = 12}) {
  if (!bind.isIncomingOnly()) return const SizedBox.shrink();
  return ValueListenableBuilder<bool>(
    valueListenable: exelixisAlwaysAllowTicked,
    builder: (context, ticked, _) => InkWell(
      onTap: () => exelixisAlwaysAllowTicked.value = !ticked,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: Checkbox(
              value: ticked,
              activeColor: _kRed,
              onChanged: (v) => exelixisAlwaysAllowTicked.value = v ?? false,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                'Να μην ερωτηθώ ξανά: ο τεχνικός συνδέεται πάντα αυτόματα\n'
                'Do not ask again: the technician always connects',
                style: TextStyle(fontSize: fontSize, height: 1.25),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Call when the customer presses Accept: saves "connect without asking" if the
/// box was ticked. Always clears the tick.
void exelixisApplyAlwaysAllow() {
  final ticked = exelixisAlwaysAllowTicked.value;
  exelixisAlwaysAllowTicked.value = false;
  if (!ticked || !bind.isIncomingOnly()) return;
  bind.exelixisSetAutoAllow(on: true).catchError((_) {});
}

/// Call when the customer dismisses the request: a tick without Accept means nothing.
void exelixisClearAlwaysAllow() {
  exelixisAlwaysAllowTicked.value = false;
}

/// Home-screen switch: shows whether technicians connect without asking and lets
/// the customer change it at any time.
class ExelixisAutoAllowSwitch extends StatefulWidget {
  const ExelixisAutoAllowSwitch({Key? key}) : super(key: key);
  @override
  State<ExelixisAutoAllowSwitch> createState() => _ExelixisAutoAllowSwitchState();
}

class _ExelixisAutoAllowSwitchState extends State<ExelixisAutoAllowSwitch>
    with WidgetsBindingObserver {
  bool? _on;
  bool _busy = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
    // The Accept window is a separate window on Windows: keep this in step with it.
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_busy) _load();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // The choice can change in the Accept window, so re-read when the app returns.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    try {
      final v = await bind.exelixisAutoAllow();
      if (mounted && !_busy && v != _on) setState(() => _on = v);
    } catch (_) {}
  }

  Future<void> _set(bool want) async {
    if (_busy) return;
    if (want) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Σύνδεση χωρίς ερώτηση · Connect without asking'),
          content: const Text(
            'Ο τεχνικός της υποστήριξης θα μπορεί να συνδέεται σε αυτή τη συσκευή '
            'χωρίς να σας ρωτά κάθε φορά. Μπορείτε να το κλείσετε όποτε θέλετε από εδώ.\n\n'
            'The support technician will be able to connect to this device without '
            'asking each time. You can turn this off here at any time.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Άκυρο · Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _kRed),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Επιτρέπω · Allow',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    setState(() => _busy = true);
    try {
      await bind.exelixisSetAutoAllow(on: want);
      if (mounted) setState(() => _on = want);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!bind.isIncomingOnly()) return const SizedBox.shrink();
    final on = _on;
    return Row(
      children: [
        Expanded(
          child: Text(
            on == true
                ? 'Ο τεχνικός συνδέεται χωρίς ερώτηση\nTechnician connects without asking'
                : 'Ζητείται η έγκρισή σας σε κάθε σύνδεση\nYou approve every connection',
            style: const TextStyle(fontSize: 12, height: 1.25),
          ),
        ),
        Switch(
          value: on ?? false,
          activeColor: _kRed,
          onChanged: (on == null || _busy) ? null : _set,
        ),
      ],
    );
  }
}
