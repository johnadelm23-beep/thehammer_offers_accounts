# تجربة التطبيق على iPhone من لاب Windows (من غير Mac)

الفكرة: GitHub Actions بيبني نسخة iOS على جهاز macOS عندهم، وبعدين
Sideloadly على Windows بيوقّعها بـ Apple ID عادي (مجاني) ويثبّتها على
الآيفون بكابل USB.

## الخطوات

1. على GitHub افتح تبويب **Actions**، اختار
   **Build iOS (unsigned IPA for Sideloadly)**، ودوس **Run workflow**
   واختار البرانش اللي عايز تبني منه.
2. لما الـ workflow يخلص (علامة خضراء)، افتح الـ run ونزّل الـ artifact
   اللي اسمه **ios-unsigned-ipa**، وفك ضغطه هتلاقي
   `thehammer_docs-unsigned.ipa`.
3. على لاب Windows ثبّت **Sideloadly** من موقعه الرسمي، وثبّت iTunes
   وiCloud من موقع Apple نفسه (مش من Microsoft Store) عشان تعريفات
   الآيفون تشتغل صح.
4. وصّل الآيفون بالكابل، وافتح Sideloadly، واسحب ملف الـ IPA فيه،
   واكتب الـ Apple ID بتاعك، ودوس **Start**. هيطلب باسورد الـ Apple ID
   وكود التحقق بخطوتين لو مفعّله.
5. على الآيفون: فعّل **Developer Mode** من
   Settings > Privacy & Security > Developer Mode (iOS 16 أو أحدث)،
   وبعد التثبيت وثّق الشهادة من
   Settings > General > VPN & Device Management.

## ملحوظات مهمة

- التوقيع المجاني بيخلي التطبيق يشتغل **7 أيام بس**، وبعدها لازم تعيد
  التثبيت من Sideloadly (بيانات التطبيق بتفضل موجودة لو ثبّت فوقه).
- الحساب المجاني آخره 3 تطبيقات sideloaded في نفس الوقت.
- دي طريقة للتجربة على جهازك، مش للنشر. النشر على App Store أو
  TestFlight محتاج حساب Apple Developer مدفوع (99 دولار/سنة).
- ما تستخدمش Apple ID الرئيسي لو قلقان؛ ممكن تعمل Apple ID منفصل
  للتجربة.
