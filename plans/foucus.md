📋 Plan: Zone List + Camera Focus
🎯 الهدف
إضافة list فيها كل الـ zones، لما المستخدم يضغط على zone — الكاميرا تتحرك ليه بـ smooth animation وتفتح الـ info panel.

1️⃣ الملفات اللي هتتعدّل (3 ملفات)
📄 assets/viewer.html
أضف function جديدة: window.focusOnMesh(meshName)
اللي بتعمله:

تدور على الـ mesh بالاسم
تحسب bounding box وحجمه
تحسب موقع الكاميرا المناسب (بُعد = أكبر dimension × 3)
تعمل smooth animation للكاميرا (1 ثانية)
استخدم lerpVectors للحركة الناعمة + ease-in-out
بعد الانتهاء: تعمل highlight + تبعت MeshTapped لـ Flutter

مكانها: بعد window.loadGLBFromBase64، قبل الـ render loop.

📄 lib/features/stadium/presentation/widgets/stadium_viewer_widget.dart
التغييرات:
أ) خلي الـ State public (شيل الـ underscore)
_StadiumViewerWidgetState  →  StadiumViewerWidgetState
ب) أضف method جديدة في الـ State
dartFuture<void> focusOnZone(String meshName) async {
  await_ctrl?.runJavaScript('window.focusOnMesh("$meshName");');
}
ده يخلي الـ Page تقدر تستدعي الـ focus من برّا.

📄 lib/features/stadium/presentation/pages/stadium_page.dart
التغييرات الرئيسية:
أ) حوّل من StatelessWidget لـ StatefulWidget
ب) أضف GlobalKey للـ viewer
dartfinal_viewerKey = GlobalKey<StadiumViewerWidgetState>();
ج) أضف state للـ list visibility
dartbool _showList = false;
د) جهّز قائمة الـ zones (ممكن تيجي من JSON أو hardcoded للبداية)
dartfinal_zones = [
  { 'key': 'stand_north', 'name': 'المدرج الشمالي', 'icon': '🏟️' },
  // ... إلخ
];
هـ) في الـ build، استخدم Stack:

الـ viewer في الخلف (مع key)
زرار FAB في الـ top-right للـ toggle
AnimatedPositioned للـ list (slide من اليمين)

و) عند الضغط على item:
dartonTap: () {
  _viewerKey.currentState?.focusOnZone(zone['key']!);
  setState(() =>_showList = false);
}

2️⃣ ترتيب التنفيذ المقترح
الخطوة 1:  أضف focusOnMesh في viewer.html
           اختبر إنه شغال (افتح في browser ونادي على الfunction من console)

الخطوة 2:  عدّل stadium_viewer_widget.dart
           - شيل underscore من _StadiumViewerWidgetState
           - أضف method focusOnZone

الخطوة 3:  حوّل stadium_page.dart لـ StatefulWidget
           - أضف GlobalKey
           - أضف Stack مع الـ viewer

الخطوة 4:  أضف الـ list الأساسية (بدون animation)
           - ListView بسيطة
           - ListTile لكل zone
           - تأكد إن الـ focus بيشتغل

الخطوة 5:  أضف الـ animation والـ FAB
           - AnimatedPositioned
           - زرار toggle
           - تنسيق الألوان والـ borders

الخطوة 6:  (اختياري) تحسينات
           - search box
           - grouping by type
           - reset camera button

3️⃣ تفاصيل تقنية مهمة
في الـ JS — الـ animation
javascript// المتغيرات اللي محتاجها:
var startPos      = camera.position.clone();      // موقع البداية
var startTarget   = controls.target.clone();      // نقطة التركيز الحالية
var targetPos     = new THREE.Vector3(...);        // الموقع النهائي
var center        = new THREE.Vector3(...);        // مركز الـ mesh
var duration      = 1000;                          // ms
var startTime     = Date.now();
الـ easing function
javascript// Ease-in-out (smooth start and end)
t = t < 0.5 ? 2*t*t : -1 + (4-2*t)*t;
حساب موقع الكاميرا
javascriptvar distance = maxDim *3;   // 3x أكبر بُعد
var targetPos = new THREE.Vector3(
  center.x + distance* 0.7,  // زاوية مائلة
  center.y + distance *0.7,  // مرتفعة شوية
  center.z + distance* 0.7
);

4️⃣ الـ UI Design المقترح
الـ Floating Action Button (top-right)
┌─────────────┐
│         [📋]│ ← لما الـ list مغلقة
│         [✕]│ ← لما الـ list مفتوحة
└─────────────┘
الـ List Panel (right side)
┌──────────────────┐
│ 🏟️ مناطق الاستاد │  ← header
├──────────────────┤
│ 🏟️ شمالي       │
│ 🏟️ جنوبي       │
│ 🏟️ شرقي        │
│ 🏟️ غربي        │
│ ⭐ VIP الشرق   │
│ ⭐ VIP الغرب   │
│ 💼 كوربورت ش.  │
│ 💼 كوربورت ج.  │
│ 🅿️ موقف شرقي  │
│ 🅿️ موقف غربي  │
│ 🚪 مدخل شمالي  │
│ 🚪 مدخل جنوبي  │
└──────────────────┘
   width: 260
   slide from right

5️⃣ نقاط مهمة لازم تنتبه ليها
⚠️ مشكلة محتملة 1: الـ GlobalKey
لو الـ widget rebuilds كتير، الـ key ممكن يضيع. الحل:
dart// خليها final خارج الـ build
final _viewerKey = GlobalKey<StadiumViewerWidgetState>();
⚠️ مشكلة محتملة 2: الكاميرا متروحش بعيد جداً
لو الـ mesh صغير، الـ distance = maxDim *3 ممكن يبقى قريب أوي. ضيف حد أدنى:
javascriptvar distance = Math.max(maxDim* 3, 2);  // مش أقل من 2
⚠️ مشكلة محتملة 3: OrbitControls تتداخل مع الـ animation
لما الـ animation شغالة، المستخدم لو حرّك الكاميرا — هيحصل تضارب. الحل:
javascript// قبل الـ animation
controls.enabled = false;

// بعد ما تخلص
controls.enabled = true;
⚠️ مشكلة محتملة 4: الـ List مش بتاخد الداتا من الـ JSON
لو الـ JSON بيحتوي على الـ zones، خليك تحملها مرة واحدة في initState():
dartList<Map<String, dynamic>> _zones = [];

@override
void initState() {
  super.initState();
  _loadZones();
}

Future<void> _loadZones() async {
  final str  = await rootBundle.loadString('assets/stadium_zones.json');
  final json = jsonDecode(str) as Map<String, dynamic>;
  setState(() {
    _zones = json.entries.map((e) => {
      'key':  e.key,
      'name': e.value['name_ar'],
      'icon': _getIcon(e.value['type']),
    }).toList();
  });
}

6️⃣ الـ Bonus Features (اختياري)
الفيتشرالتعقيدالفايدةSearch في الـ listمنخفضمفيد لو الـ zones كتيرGroup by type (مدرجات / VIP / إلخ)متوسطتنظيم أفضلزرار "إعادة الكاميرا للوضع الأصلي"منخفضUX أفضلHighlight الـ zone في الـ list لما يكون مختارمتوسطتأكيد بصريMini-map توضح موقع الـ zone في الاستادعالياحترافية

🎯 الخلاصة
عدد الملفات: 3 ملفات تتعدّل
الوقت المتوقع: 30-45 دقيقة
الصعوبة: متوسطة
الجزء الأصعب: الـ JS animation في viewer.html (لكن الكود موجود فوق).
الجزء الأسهل: الـ list في Flutter.
