import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/widget.dart';
import '../../widgets/widget.dart';
import '../routes/widget.dart';

enum _GuardianStatus { none, pending, accepted }

class WhoSeesMyProgressScreen extends StatefulWidget {
  const WhoSeesMyProgressScreen({super.key});

  @override
  State<WhoSeesMyProgressScreen> createState() =>
      _WhoSeesMyProgressScreenState();
}

class _WhoSeesMyProgressScreenState extends State<WhoSeesMyProgressScreen> {
  _GuardianStatus _status = _GuardianStatus.none;
  bool _showInviteForm = false;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  String _guardianName = '';
  String _guardianEmail = '';
  DateTime? _acceptedAt;

  bool get _hasGuardian => _status != _GuardianStatus.none;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  String get _firstName {
    final parts = _guardianName.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? _guardianName : parts.first;
  }

  void _sendInvite() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();

    setState(() {
      _guardianName = name;
      _guardianEmail = email;
      _status = _GuardianStatus.pending;
      _showInviteForm = false;
    });

    FocusScope.of(context).unfocus();
    _showMessage(context, 'Invite sent to $name');
  }

  void _cancelInvite() {
    setState(() {
      _status = _GuardianStatus.none;
      _showInviteForm = false;
      _guardianName = '';
      _guardianEmail = '';
      _acceptedAt = null;
      _nameController.clear();
      _emailController.clear();
    });
  }

  Future<void> _removeGuardian() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Remove $_guardianName?'),
        content: const Text(
          'They will stop seeing your progress straight away. '
          'You can invite someone else later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep guardian'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
              _showMessage(context, '$_guardianName removed as your Guardian');
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) _cancelInvite();
  }

  Future<void> _changeGuardian() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change Guardian?'),
        content: Text(
          '$_guardianName will stop seeing your progress. '
          'You can then invite a new Guardian.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) _cancelInvite();
  }

  void _previewGuardian(String guardianName) {
    GoRouter.of(context).push(
      '${AppRoutes.mainMe}/${AppRoutes.mainMeWhoSeesProgress}/'
      '${AppRoutes.mainMeWhatGuardianSees}', extra: guardianName,
    );
  }

  void _showMessage(BuildContext context, String message) {
    showCustomToast(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(isDark),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAccessCard(Theme.of(context).cardColor, isDark),
                    const SizedBox(height: 20),
                    if (_status == _GuardianStatus.none)
                      _buildPrivateProgressCard(
                        Theme.of(context).cardColor,
                        isDark,
                      )
                    else if (_status == _GuardianStatus.pending)
                      _buildPendingCard(Theme.of(context).cardColor, isDark)
                    else
                      _buildAcceptedCard(Theme.of(context).cardColor, isDark),
                    const SizedBox(height: 20),
                    _buildGuardianBreakdown(
                      Theme.of(context).cardColor,
                      isDark,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 8),
          Text(
            'Who sees my progress',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccessCard(Color cardColor, bool isDark) {
    return Container(
      decoration: _cardDecoration(cardColor),
      child: Column(
        children: [
          _buildAccessTile(
            icon: Icons.person_outline,
            title: 'You',
            subtitle: 'You see everything OpexA knows about you.',
            isDark: isDark,
          ),
          if (_hasGuardian)
            _buildAccessTile(
              icon: _status == _GuardianStatus.pending
                  ? Icons.hourglass_empty
                  : Icons.people_outline,
              title: _status == _GuardianStatus.pending
                  ? 'Invite sent · waiting for $_guardianName'
                  : _guardianName,
              subtitle: _status == _GuardianStatus.pending
                  ? 'We sent an email to $_guardianEmail.'
                  : 'Your Guardian · $_guardianEmail',
              isDark: isDark,
            ),
          _buildAccessTile(
            icon: Icons.visibility_off_outlined,
            title: 'Other learners',
            subtitle: 'Never see your answers or your blocks.',
            isDark: isDark,
            showDivider: false,
          ),
        ],
      ),
    );
  }

  Widget _buildPrivateProgressCard(Color cardColor, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(cardColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Image.asset('assets/images/Illustration.png')),
          const SizedBox(height: 12),
          Text('Only you see your progress', style: _headingStyle(isDark)),
          const SizedBox(height: 8),
          Text(
            'You can use OpexA completely on your own. If a parent, '
            'guardian or tutor helps you learn, you can invite them. '
            'Nothing is shared until they accept, and you can remove '
            'them at any time.',
            style: _bodyStyle(isDark),
          ),
          if (_showInviteForm) ...[
            const SizedBox(height: 18),
            _buildInviteForm(isDark),
          ] else ...[
            const SizedBox(height: 16),
            _primaryButton(
              'Invite a Guardian',
              Icons.person_add_alt_1,
              inviteGuardian: true,
              () => setState(() => _showInviteForm = true),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInviteForm(bool isDark) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel('Their name', isDark),
          const SizedBox(height: 6),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: _inputDecoration('e.g. Mrs Adeyemi', isDark),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter their name'
                : null,
          ),
          const SizedBox(height: 14),
          _fieldLabel('Their Email Address', isDark),
          const SizedBox(height: 6),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _inputDecoration('example@email.com', isDark),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Enter their email address';
              }
              if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value)) {
                return 'Enter a valid email address';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          _primaryButton('Send invite', null, _sendInvite),
          const SizedBox(height: 7),
          _primaryButton('Cancel', null, _cancelInvite, isCancel: true),
        ],
      ),
    );
  }

  Widget _buildPendingCard(Color cardColor, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(cardColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.hourglass_empty, color: Color(0xFF83B5FF)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Invite sent · waiting for $_guardianName',
                  style: _headingStyle(isDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'We sent an email to $_guardianEmail. Nothing is shared until they accept.',
            style: _bodyStyle(isDark),
          ),
          const SizedBox(height: 16),
          _secondaryButton(
            'Preview what they’ll see',
            Icons.visibility_outlined,
            () => _previewGuardian(_guardianName),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => _showMessage(context, 'Invite sent again.'),
                child: const Text('Send again'),
              ),
              TextButton(
                onPressed: _cancelInvite,
                child: const Text(
                  'Cancel invite',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAcceptedCard(Color cardColor, bool isDark) {
    final acceptedAt = _acceptedAt ?? DateTime.now();
    final date = '${acceptedAt.day} ${_monthName(acceptedAt.month)}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(cardColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Color(0xFF1B4988),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$_guardianName can see your progress',
                  style: _headingStyle(isDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Since $date. You can remove them at any time, and they stop '
            'seeing it straight away.',
            style: _bodyStyle(isDark),
          ),
          const SizedBox(height: 16),
          _secondaryButton(
            'See what $_firstName sees',
            Icons.visibility_outlined,
            () => _previewGuardian(_guardianName),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: _changeGuardian,
                child: const Text('Change Guardian'),
              ),
              TextButton(
                onPressed: _removeGuardian,
                child: const Text(
                  'Remove',
                  style: TextStyle(color: Colors.redAccent),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGuardianBreakdown(Color cardColor, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(cardColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'WHAT A GUARDIAN SEES',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          _buildCheckItem('What OpexA noticed in your answers', isDark),
          _buildCheckItem(
            'The block that’s most likely holding you back',
            isDark,
          ),
          _buildCheckItem('The next step you’re working on', isDark),
          _buildCheckItem('Whether it worked', isDark),
          const SizedBox(height: 8),
          Text(
            'They can’t change your answers, your plan or your settings.',
            style: _bodyStyle(isDark).copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildAccessTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                icon,
                color: isDark ? Colors.white70 : Colors.black54,
                size: 22,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: _headingStyle(isDark).copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: _bodyStyle(isDark).copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            indent: 52,
            color: isDark ? Colors.white12 : Colors.black12,
          ),
      ],
    );
  }

  Widget _buildCheckItem(String label, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: _bodyStyle(isDark))),
        ],
      ),
    );
  }

  Widget _fieldLabel(String label, bool isDark) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.white70 : Colors.black87,
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, bool isDark) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.black38),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: isDark ? Colors.white24 : const Color(0xFFB8AAA0),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF83B5FF), width: 1.5),
      ),
    );
  }

  BoxDecoration _cardDecoration(Color color) {
    return BoxDecoration(color: color, borderRadius: BorderRadius.circular(16));
  }

  TextStyle _headingStyle(bool isDark) {
    return TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.bold,
      color: isDark ? Colors.white : Colors.black87,
    );
  }

  TextStyle _bodyStyle(bool isDark) {
    return TextStyle(
      fontSize: 13,
      height: 1.4,
      color: isDark ? Colors.white60 : Colors.black54,
    );
  }

  Widget _primaryButton(
    String label,
    IconData? icon,
    VoidCallback onPressed, {
    bool isCancel = false,
    bool inviteGuardian = false,
    bool isDark = false,
  }) {
    final c = context.colors;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 19, color: inviteGuardian ? c.accent : null),
        label: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: isDark
                ? Colors.black87
                : inviteGuardian
                ? c.accent
                : isCancel
                ? c.accent
                : Colors.white,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: isCancel
              ? Colors.transparent
              : inviteGuardian
              ? c.accentContainer
              : c.accent,
          foregroundColor: isCancel
              ? c.accent
              : inviteGuardian
              ? c.onAccent
              : const Color(0xFF102A4C),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _secondaryButton(String label, IconData icon, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE8F1FF),
          foregroundColor: const Color(0xFF1B4988),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}
