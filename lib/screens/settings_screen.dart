import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'login_screen.dart';
import '../utils/responsive_helper.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final supabase = Supabase.instance.client;
  bool _syncEnabled = true;
  String _selectedTheme = 'Light';
  PackageInfo? _packageInfo;

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _packageInfo = info;
    });
  }

  bool get _isLoggedIn => supabase.auth.currentUser != null;
  User? get _currentUser => supabase.auth.currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF8F0),
              Color(0xFFFFFFFFF),
            ],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  _buildAccountSection(),
                  _buildAppearanceSection(),
                  _buildPrivacySection(),
                  _buildAboutSection(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 140,
      floating: false,
      pinned: true,
      backgroundColor: const Color(0xFFA4083C),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFA4083C),
                Color(0xFFC57B30),
              ],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -50,
                top: -50,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
            ],
          ),
        ),
        title: const Text(
          'Cài đặt',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // Nhóm 1: Tài khoản & Quyền truy cập
  Widget _buildAccountSection() {
    return _buildSection(
      title: 'Tài khoản & Quyền truy cập',
      icon: Icons.account_circle_rounded,
      children: [
        if (!_isLoggedIn)
          _buildSettingTile(
            icon: Icons.login_rounded,
            title: 'Đăng nhập / Đăng ký',
            subtitle: 'Đăng nhập để đồng bộ dữ liệu',
            color: const Color(0xFFA4083C),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          )
        else ...[
          _buildUserInfoTile(),
          _buildSettingTile(
            icon: Icons.cloud_sync_rounded,
            title: 'Đồng bộ dữ liệu',
            subtitle: _syncEnabled ? 'Đang bật' : 'Đang tắt',
            color: const Color(0xFF2196F3),
            trailing: Switch(
              value: _syncEnabled,
              activeColor: const Color(0xFFA4083C),
              onChanged: (value) {
                setState(() {
                  _syncEnabled = value;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      value ? 'Đã bật đồng bộ dữ liệu' : 'Đã tắt đồng bộ dữ liệu',
                    ),
                  ),
                );
              },
            ),
          ),
          _buildSettingTile(
            icon: Icons.logout_rounded,
            title: 'Đăng xuất',
            subtitle: 'Thoát khỏi tài khoản',
            color: const Color(0xFFFF9800),
            onTap: () => _showLogoutDialog(),
          ),
          _buildSettingTile(
            icon: Icons.delete_forever_rounded,
            title: 'Xóa tài khoản',
            subtitle: 'Xóa vĩnh viễn tài khoản và dữ liệu',
            color: Colors.red,
            onTap: () => _showDeleteAccountDialog(),
          ),
        ],
      ],
    );
  }

  Widget _buildUserInfoTile() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFA4083C), Color(0xFFC57B30)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.person_rounded,
              size: 32,
              color: Color(0xFFA4083C),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentUser?.email?.split('@')[0] ?? 'Người dùng',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _currentUser?.email ?? '',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Premium',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Nhóm 2: Giao diện
  Widget _buildAppearanceSection() {
    return _buildSection(
      title: 'Giao diện',
      icon: Icons.palette_rounded,
      children: [
        _buildSettingTile(
          icon: Icons.brightness_6_rounded,
          title: 'Chế độ giao diện',
          subtitle: _selectedTheme,
          color: const Color(0xFFC57B30),
          onTap: () => _showThemeDialog(),
        ),
      ],
    );
  }

  // Nhóm 4: Quyền riêng tư & Bảo mật
  Widget _buildPrivacySection() {
    return _buildSection(
      title: 'Quyền riêng tư & Bảo mật',
      icon: Icons.security_rounded,
      children: [
        _buildSettingTile(
          icon: Icons.key_rounded,
          title: 'Quản lý quyền',
          subtitle: 'Camera, Thư viện ảnh',
          color: const Color(0xFF9C27B0),
          onTap: () => _showPermissionsInfo(),
        ),
        _buildSettingTile(
          icon: Icons.description_rounded,
          title: 'Điều khoản sử dụng',
          subtitle: 'Xem điều khoản dịch vụ',
          color: const Color(0xFF607D8B),
          onTap: () => _openUrl('https://champa-translator.com/terms'),
        ),
        _buildSettingTile(
          icon: Icons.shield_rounded,
          title: 'Chính sách bảo mật',
          subtitle: 'Cách chúng tôi bảo vệ dữ liệu',
          color: const Color(0xFF4CAF50),
          onTap: () => _openUrl('https://champa-translator.com/privacy'),
        ),
        _buildSettingTile(
          icon: Icons.copyright_rounded,
          title: 'Giấy phép & License',
          subtitle: 'Thông tin bản quyền',
          color: const Color(0xFF795548),
          onTap: () => _showLicenseDialog(),
        ),
      ],
    );
  }

  // Nhóm 5: Giới thiệu & Hỗ trợ
  Widget _buildAboutSection() {
    return _buildSection(
      title: 'Giới thiệu & Hỗ trợ',
      icon: Icons.info_rounded,
      children: [
        _buildSettingTile(
          icon: Icons.article_rounded,
          title: 'Giới thiệu dự án',
          subtitle: 'Mục tiêu bảo tồn văn hóa Champa',
          color: const Color(0xFFA4083C),
          onTap: () => _showAboutDialog(),
        ),
        _buildSettingTile(
          icon: Icons.school_rounded,
          title: 'Nhóm nghiên cứu',
          subtitle: 'Thông tin tổ chức và nhà nghiên cứu',
          color: const Color(0xFF3F51B5),
          onTap: () => _showResearchTeamDialog(),
        ),
        _buildSettingTile(
          icon: Icons.feedback_rounded,
          title: 'Góp ý / Báo lỗi',
          subtitle: 'Gửi phản hồi cho chúng tôi',
          color: const Color(0xFFFF5722),
          onTap: () => _showFeedbackDialog(),
        ),
        _buildSettingTile(
          icon: Icons.star_rounded,
          title: 'Đánh giá ứng dụng',
          subtitle: 'Để lại đánh giá trên Store',
          color: const Color(0xFFFFD700),
          onTap: () => _rateApp(),
        ),
        _buildSettingTile(
          icon: Icons.info_outline_rounded,
          title: 'Phiên bản ứng dụng',
          subtitle: _packageInfo != null 
              ? 'v${_packageInfo!.version} (${_packageInfo!.buildNumber})'
              : 'Đang tải...',
          color: const Color(0xFF9E9E9E),
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFA4083C), Color(0xFFC57B30)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFA4083C),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.grey[400],
                ),
          ],
        ),
      ),
    );
  }

  // Dialog functions
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              await supabase.auth.signOut();
              if (mounted) {
                Navigator.pop(context);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã đăng xuất')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFA4083C),
              foregroundColor: Colors.white,
            ),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Xóa tài khoản'),
          ],
        ),
        content: const Text(
          'Thao tác này sẽ xóa vĩnh viễn tài khoản và toàn bộ dữ liệu của bạn. '
          'Bạn không thể hoàn tác sau khi xác nhận.\n\n'
          'Bạn có chắc chắn muốn tiếp tục?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Yêu cầu xóa tài khoản đã được gửi'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xóa tài khoản'),
          ),
        ],
      ),
    );
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chọn giao diện'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Sáng'),
              value: 'Light',
              groupValue: _selectedTheme,
              onChanged: (value) {
                setState(() {
                  _selectedTheme = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Tối'),
              value: 'Dark',
              groupValue: _selectedTheme,
              onChanged: (value) {
                setState(() {
                  _selectedTheme = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Heritage Theme'),
              value: 'Heritage',
              groupValue: _selectedTheme,
              onChanged: (value) {
                setState(() {
                  _selectedTheme = value!;
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showPermissionsInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.key_rounded, color: Color(0xFF9C27B0)),
            SizedBox(width: 8),
            Text('Quản lý quyền'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '📷 Camera',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 4),
            Text('Chụp ảnh bia đá để dịch'),
            SizedBox(height: 16),
            Text(
              '🖼️ Thư viện ảnh',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 4),
            Text('Chọn ảnh từ thiết bị để dịch'),
            SizedBox(height: 16),
            Text(
              'Bạn có thể thay đổi quyền trong Cài đặt hệ thống.',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFA4083C),
              foregroundColor: Colors.white,
            ),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.article_rounded, color: Color(0xFFA4083C)),
            SizedBox(width: 8),
            Text('Giới thiệu dự án'),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Champa Heritage Translator',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFA4083C),
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Dự án nghiên cứu và bảo tồn văn hóa Champa thông qua công nghệ AI và số hóa di sản.',
                style: TextStyle(height: 1.5),
              ),
              SizedBox(height: 16),
              Text(
                '🎯 Mục tiêu:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Bảo tồn và lưu trữ bia đá Champa'),
              Text('• Dịch và giải mã chữ Champa cổ'),
              Text('• Phổ biến kiến thức văn hóa Champa'),
              Text('• Hỗ trợ nghiên cứu khoa học'),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFA4083C),
              foregroundColor: Colors.white,
            ),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showResearchTeamDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.school_rounded, color: Color(0xFF3F51B5)),
            SizedBox(width: 8),
            Text('Nhóm nghiên cứu'),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '👨‍🏫 Đơn vị chủ trì:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 8),
              Text('Viện Nghiên cứu Văn hóa Champa'),
              Text('Đại học Khoa học Xã hội và Nhân văn'),
              SizedBox(height: 16),
              Text(
                '🔬 Nhóm phát triển:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 8),
              Text('• PGS.TS. Nguyễn Văn A - Trưởng nhóm'),
              Text('• TS. Trần Thị B - Chuyên gia ngôn ngữ'),
              Text('• ThS. Lê Văn C - Kỹ sư AI'),
              Text('• CN. Phạm Thị D - Thiết kế UX/UI'),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFA4083C),
              foregroundColor: Colors.white,
            ),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showFeedbackDialog() {
    final feedbackController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.feedback_rounded, color: Color(0xFFFF5722)),
            SizedBox(width: 8),
            Text('Góp ý / Báo lỗi'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Chia sẻ ý kiến của bạn để chúng tôi cải thiện ứng dụng:'),
            const SizedBox(height: 16),
            TextField(
              controller: feedbackController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Nhập góp ý hoặc mô tả lỗi...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              if (feedbackController.text.isNotEmpty) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cảm ơn bạn đã góp ý!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFA4083C),
              foregroundColor: Colors.white,
            ),
            child: const Text('Gửi'),
          ),
        ],
      ),
    );
  }

  void _showLicenseDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.copyright_rounded, color: Color(0xFF795548)),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'Giấy phép & License',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '📜 Bản quyền ứng dụng:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('© 2025 Champa Heritage Project'),
              Text('MIT License'),
              SizedBox(height: 16),
              Text(
                '🤖 AI Model:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('• Computer Vision: Apache 2.0'),
              Text('• NLP Model: CC BY-NC 4.0'),
              SizedBox(height: 16),
              Text(
                '📚 Dữ liệu nghiên cứu:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('Chỉ phục vụ mục đích nghiên cứu'),
              Text('Không được sử dụng thương mại'),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFA4083C),
              foregroundColor: Colors.white,
            ),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể mở liên kết')),
        );
      }
    }
  }

  void _rateApp() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Cảm ơn bạn! Tính năng sẽ mở Store để đánh giá'),
        backgroundColor: Colors.orange,
      ),
    );
  }
}
