import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const AlMuhandisApp());
}

class AlMuhandisApp extends StatelessWidget {
  const AlMuhandisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'المهندس - تشخيص وبرمجة السيارات',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        primaryColor: const Color(0xFFF59E0B),
        cardColor: const Color(0xFF1E293B),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFF59E0B),
          secondary: Color(0xFF38BDF8),
          surface: Color(0xFF1E293B),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: MainNavigationScreen(),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  Map<String, dynamic>? _appData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLocalData();
  }

  Future<void> _loadLocalData() async {
    final String response = await rootBundle.loadString('assets/data.json');
    final data = json.decode(response);
    setState(() {
      _appData = data;
      _isLoading = false;
    });
  }

  Future<void> _openWhatsApp(String message) async {
    final phone = _appData?['engineer_info']?['whatsapp'] ?? '967737081265';
    final url = Uri.parse(
        'https://wa.me/$phone?text=${Uri.encodeComponent(message)}');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _appData == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFFF59E0B))),
      );
    }

    final screens = [
      WorkshopToolsTab(data: _appData!, onWhatsApp: _openWhatsApp),
      ServicesTab(onWhatsApp: _openWhatsApp),
      AboutTab(info: _appData!['engineer_info'], onWhatsApp: _openWhatsApp),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.build_circle, color: Color(0xFFF59E0B), size: 28),
            const SizedBox(width: 8),
            const Text(
              'المهندس',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () {
                _openWhatsApp(
                    'أنصحك بتجربة تطبيق «المهندس» لتفسير أكواد الأعطال وترجمة قوائم أجهزة الفحص بدون إنترنت!');
              },
              icon: const Icon(Icons.share, size: 18, color: Color(0xFF38BDF8)),
              label: const Text('مشاركة',
                  style: TextStyle(color: Color(0xFF38BDF8), fontSize: 13)),
            ),
          ],
        ),
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        backgroundColor: const Color(0xFF1E293B),
        selectedItemColor: const Color(0xFFF59E0B),
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'أدوات الورشة',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_remote),
            label: 'خدمات عن بُعد',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.engineering),
            label: 'عن المهندس',
          ),
        ],
      ),
    );
  }
}

// ==========================================
// التبويب الأول: أدوات الورشة والبحث الفوري
// ==========================================
class WorkshopToolsTab extends StatefulWidget {
  final Map<String, dynamic> data;
  final Function(String) onWhatsApp;

  const WorkshopToolsTab(
      {super.key, required this.data, required this.onWhatsApp});

  @override
  State<WorkshopToolsTab> createState() => _WorkshopToolsTabState();
}

class _WorkshopToolsTabState extends State<WorkshopToolsTab> {
  String _searchQuery = '';
  int _activeCategory = 0; // 0: الأكواد, 1: مصطلحات الأجهزة, 2: أدلة التهيئة

  @override
  Widget build(BuildContext context) {
    final dtcList = (widget.data['dtc_codes'] as List).where((item) {
      final q = _searchQuery.toLowerCase();
      return item['code'].toString().toLowerCase().contains(q) ||
          item['title_ar'].toString().contains(q) ||
          item['title_en'].toString().toLowerCase().contains(q);
    }).toList();

    final termsList = (widget.data['scanner_terms'] as List).where((item) {
      final q = _searchQuery.toLowerCase();
      return item['term'].toString().toLowerCase().contains(q) ||
          item['ar'].toString().contains(q);
    }).toList();

    final guidesList = (widget.data['quick_guides'] as List).where((item) {
      final q = _searchQuery.toLowerCase();
      return item['title'].toString().contains(q) ||
          item['car'].toString().contains(q);
    }).toList();

    return Column(
      children: [
        // شريط البحث الذكي
        Container(
          padding: const EdgeInsets.all(14),
          color: const Color(0xFF1E293B),
          child: Column(
            children: [
              TextField(
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                decoration: InputDecoration(
                  hintText: 'ابحث بكود العطل (P0171) أو مصطلح الجهاز...',
                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                  prefixIcon:
                      const Icon(Icons.search, color: Color(0xFFF59E0B)),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () => setState(() => _searchQuery = ''),
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFF0F172A),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // أزرار التبديل السريع
              Row(
                children: [
                  _buildFilterChip('مفسّر الأكواد', 0),
                  const SizedBox(width: 8),
                  _buildFilterChip('قوائم الأجهزة', 1),
                  const SizedBox(width: 8),
                  _buildFilterChip('أدلة التهيئة', 2),
                ],
              ),
            ],
          ),
        ),

        // عرض النتائج
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              if (_activeCategory == 0) ...[
                if (dtcList.isEmpty)
                  _buildEmptyPrompt()
                else
                  ...dtcList.map((dtc) => _buildDtcCard(dtc)),
              ] else if (_activeCategory == 1) ...[
                ...termsList.map((term) => _buildTermCard(term)),
              ] else ...[
                ...guidesList.map((guide) => _buildGuideCard(guide)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, int index) {
    final isSelected = _activeCategory == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeCategory = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFFF59E0B)
                : const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.black : Colors.white70,
              fontWeight: FontWeight.bold,
              fontSize: 12.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDtcCard(Map<String, dynamic> dtc) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    dtc['code'],
                    style: const TextStyle(
                      color: Color(0xFFF59E0B),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    dtc['title_en'],
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              dtc['title_ar'],
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const Divider(height: 20, color: Colors.white12),
            const Text('الأسباب المحتملة:',
                style: TextStyle(
                    color: Color(0xFF38BDF8),
                    fontWeight: FontWeight.bold,
                    fontSize: 13)),
            const SizedBox(height: 4),
            ...(dtc['causes'] as List).map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text('• $c', style: const TextStyle(fontSize: 13)),
                )),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb,
                      color: Color(0xFFF59E0B), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      dtc['tip'],
                      style:
                          const TextStyle(fontSize: 12.5, color: Colors.amber),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0EA5E9),
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  widget.onWhatsApp(
                      'السلام عليكم مهندس، لدي كود عطل (${dtc['code']}) وأحتاج مساعدة في التشخيص العميق.');
                },
                icon: const Icon(Icons.support_agent, size: 18),
                label: const Text('اطلب تحليل هذا العطل عن بُعد'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTermCard(Map<String, dynamic> term) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(term['term'],
                style: const TextStyle(
                    color: Color(0xFF38BDF8),
                    fontWeight: FontWeight.bold,
                    fontSize: 14)),
            const SizedBox(height: 4),
            Text(term['ar'],
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 6),
            Text(term['desc'],
                style: const TextStyle(fontSize: 13, color: Colors.white70)),
            const SizedBox(height: 8),
            Text('⚠️ تنبيه: ${term['warning']}',
                style: const TextStyle(fontSize: 12, color: Colors.orangeAccent)),
          ],
        ),
      ),
    );
  }

  Widget _buildGuideCard(Map<String, dynamic> guide) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(guide['title'],
                style: const TextStyle(
                    color: Color(0xFFF59E0B),
                    fontWeight: FontWeight.bold,
                    fontSize: 15)),
            Text('الفئة: ${guide['car']}',
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const Divider(height: 16, color: Colors.white12),
            ...(guide['steps'] as List).asMap().entries.map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text('${entry.key + 1}. ${entry.value}',
                      style: const TextStyle(fontSize: 13)),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyPrompt() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off, size: 40, color: Colors.grey),
          const SizedBox(height: 10),
          Text(
            'الكود "$_searchQuery" غير مضاف في القائمة المختصرة حالياً.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF59E0B),
                foregroundColor: Colors.black),
            onPressed: () {
              widget.onWhatsApp(
                  'السلام عليكم مهندس، أبحث عن تفسير وتشخيص لكود العطل: $_searchQuery');
            },
            icon: const Icon(Icons.send),
            label: const Text('اسأل المهندس مباشرة عن هذا الكود'),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// التبويب الثاني: خدمات المهندس للورش
// ==========================================
class ServicesTab extends StatelessWidget {
  final Function(String) onWhatsApp;
  const ServicesTab({super.key, required this.onWhatsApp});

  @override
  Widget build(BuildContext context) {
    final services = [
      {
        'title': 'دعم وتحديث أجهزة الفحص والبرمجة',
        'desc':
            'تحديث برامج الفحص، حل مشاكل التعريفات والاتصال بالـ VCI، وتجهيز لابتوب الورشة عن بُعد عبر AnyDesk.',
        'icon': Icons.laptop_chromebook,
      },
      {
        'title': 'البرمجة والتهيئة المتقدمة عن بُعد',
        'desc':
            'مرافقتك خطوة بخطوة أثناء اتصالك بالسيارة لإتمام عمليات التهيئة، التكويد، وبرمجة الوحدات بأمان.',
        'icon': Icons.memory,
      },
      {
        'title': 'تحليل البيانات الحية (Live Data) والمخططات',
        'desc':
            'تشخيص الأعطال المستعصية والمتقطعة التي لا تظهر فيها أكواد واضحة عبر قراءة القيم والدارات.',
        'icon': Icons.analytics,
      },
      {
        'title': 'التوجيه والإحالة الميدانية (شبكة المهندسين)',
        'desc':
            'ربط الحالات الميكانيكية أو الأعطال الطارئة بأفضل المهندسين المعتمدين في تعز.',
        'icon': Icons.location_on,
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: services.length,
      itemBuilder: (context, index) {
        final s = services[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(s['icon'] as IconData,
                        color: const Color(0xFFF59E0B), size: 28),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s['title'] as String,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(s['desc'] as String,
                    style:
                        const TextStyle(fontSize: 13.5, color: Colors.white70)),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFF59E0B),
                      side: const BorderSide(color: Color(0xFFF59E0B)),
                    ),
                    onPressed: () => onWhatsApp(
                        'السلام عليكم مهندس، أرغب بطلب خدمة: ${s['title']}'),
                    icon: const Icon(Icons.chat, size: 18),
                    label: const Text('اطلب الخدمة عبر واتساب'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ==========================================
// التبويب الثالث: بطاقة التعريف والتواصل
// ==========================================
class AboutTab extends StatelessWidget {
  final Map<String, dynamic> info;
  final Function(String) onWhatsApp;

  const AboutTab({super.key, required this.info, required this.onWhatsApp});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 45,
            backgroundColor: Color(0xFFF59E0B),
            child: Icon(Icons.engineering, size: 50, color: Colors.black),
          ),
          const SizedBox(height: 12),
          const Text(
            'م. عبدالباسط صلوي',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Text(
            'تشخيص وبرمجة أنظمة السيارات وصيانة الحواسيب والأنظمة',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF38BDF8), fontSize: 14),
          ),
          const SizedBox(height: 20),
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('الخبرة والتخصص:',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFF59E0B))),
                  const SizedBox(height: 8),
                  const Text(
                    '• تشخيص الأعطال الإلكترونية والكهربائية وتحليل البيانات الحية (Live Data).'
                    '• دعم فني وبرمجة وتهيئة وحدات التحكم (ECU) وأجهزة الفحص.'
                    '• صيانة أنظمة التشغيل والحواسيب وبناء حلول البرمجيات والأتمتة.',
                    style: TextStyle(fontSize: 13.5, height: 1.6),
                  ),
                  const Divider(height: 24, color: Colors.white12),
                  Text('أوقات التواصل: ${info['working_hours']}',
                      style:
                          const TextStyle(fontSize: 13, color: Colors.white70)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25D366),
                foregroundColor: Colors.white,
              ),
              onPressed: () =>
                  onWhatsApp('السلام عليكم مهندس، تواصلت معك عبر تطبيق المهندس.'),
              icon: const Icon(Icons.chat),
              label: const Text('تواصل مباشر عبر واتساب',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}
