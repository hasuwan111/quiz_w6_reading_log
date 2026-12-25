# Quiz Q1 + Q2 · ส่วนปฏิบัติ · คำตอบ

ชื่อ-สกุล: ฮาซูวัน ขวัญ (Hasuwan Khwan)
รหัสนักศึกษา: 67108951
ค่าของฉัน (จาก lib/config.dart): minTitle = 4 · maxPages = 300
(คำนวณจาก `lib/config.dart:3,9,12`: `_digit(0) = 1` → `minTitle = 3 + 1 % 3 = 4`, `_digit(1) = 5` → `maxPages = 300 + 100 * (5 % 5) = 300`)

## A1 · validation (Q1)
- วางโค้ด `validateTitle` ของฉัน (`lib/validators.dart:5-12`):
  ```dart
  String? validateTitle(String? v) {
    final text = v?.trim() ?? '';
    if (text.isEmpty) return 'กรุณากรอกชื่อหนังสือ';
    if (text.length < minTitle) {
      return 'ชื่อหนังสือต้องยาวอย่างน้อย $minTitle ตัวอักษร';
    }
    return null;
  }
  ```
- input ที่ถูกปฏิเสธ (ยาว `minTitle − 1 = 3` ตัวอักษรหลัง trim) คือ `"abc"` ข้อความ error ที่ขึ้น: `'ชื่อหนังสือต้องยาวอย่างน้อย 4 ตัวอักษร'` → `screenshots/s2_error.png`
- input ที่ผ่านพอดีขอบ (ยาว `minTitle = 4` มีช่องว่างหน้า/หลัง) คือ `"  Dart  "` (เมื่อ trim แล้วได้ `"Dart"` ความยาว 4 ตัวอักษร คืนค่า `null` และแสดงเป็น `Dart` ใน `screenshots/s3_list.png`)
- ทำไมช่องว่างหน้า/หลังไม่ทำให้ผลผิด: เพราะบรรทัดแรกของ `validateTitle` (`lib/validators.dart:6`) เรียก `v?.trim() ?? ''` เพื่อตัดช่องว่างหัว-ท้ายออกก่อนนำไปเช็ก `text.isEmpty` (`lib/validators.dart:7`) และ `text.length < minTitle` (`lib/validators.dart:8`) จึงไม่สามารถใช้ช่องว่างหลอกนับความยาวได้ และตอนบันทึกจริงใน `lib/screens/add_screen.dart:26` ก็ตัดช่องว่างด้วย `_titleController.text.trim()` เช่นเดียวกัน

## A2 · setState (Q1)
- บรรทัดที่เรียก `setState` หลังกด `"อ่านจบแล้ว"` (`lib/screens/home_screen.dart:36`):
  `setState(() => book.finished = true);`
- ลองลบ `setState` ออกเฉพาะบรรทัดนั้น (เปลี่ยนเป็น `book.finished = true;` ตรง ๆ) แล้วรันใหม่ เห็นอะไรบนจอ และทำไม:
  ค่า `book.finished` ในหน่วยความจำเปลี่ยนเป็น `true` แต่หน้าจอ UI ไม่ rebuild จึงยังคงแสดงชื่อหนังสือแบบไม่ขีดฆ่า (`decoration: null`), ไอคอน `Icons.radio_button_unchecked` สีเทา และตัวนับ `'อ่านจบ 0/3 เล่ม'` เหมือนเดิม (จากการรันทดลองจริง `flutter test --plain-name "P3 & P5"` ล้มเหลวที่ `test/widget_test.dart:168:9` ด้วยผลลัพธ์ `Expected: TextDecoration:<TextDecoration.lineThrough>` / `Actual: <null>`) ที่เป็นเช่นนี้เพราะ Flutter จะทำเครื่องหมายให้ `State` สร้าง UI ใหม่ (`build()`) เฉพาะเมื่อมีการเรียก `setState()` เท่านั้น
- ใส่ `setState(() => book.finished = true);` กลับคืนที่ `lib/screens/home_screen.dart:36` เรียบร้อยแล้ว และรัน `flutter test` ผ่านครบ 7/7

## A3 · รับผลลัพธ์จาก Add (Q2)
- วางโค้ดใน Home ที่รอผลจาก `AddScreen` (`lib/screens/home_screen.dart:21-28`):
  ```dart
  Future<void> _openAdd() async {
    final book = await Navigator.push<Book>(
      context,
      MaterialPageRoute(builder: (_) => const AddScreen()),
    );
    if (!mounted || book == null) return;
    setState(() => _books.add(book));
  }
  ```
- ในแอปของฉัน ถ้ากด Back ที่หน้าเพิ่มหนังสือ ค่าที่ได้คือ `null` และบรรทัดที่จัดการคือ `lib/screens/home_screen.dart:26` (`if (!mounted || book == null) return;`) ซึ่งจะจบฟังก์ชันทันทีโดยไม่เพิ่มหนังสือเข้า `_books`
- ทำไมต้องตรวจ `mounted` หลัง `await`: เพราะระหว่างที่รอผู้ใช้กลับมาจากการเปิดหน้าใหม่ (`await Navigator.push<Book>(...)`) widget `HomeScreen` อาจถูกถอดออกจาก widget tree (dispose) ไปก่อนแล้ว หากเรียก `setState` บน `State` ที่ไม่ได้ mount อยู่จะเกิด runtime error

## A4 · ข้อมูลระหว่างหน้า (Q2)
- Home ส่งอะไรให้ `DetailScreen` และส่งทางไหน: ส่งออบเจ็กต์ `Book` (`book`) ผ่าน constructor `DetailScreen(book: book)` ใน `MaterialPageRoute` ที่ `lib/screens/home_screen.dart:31-34` และฝั่ง `DetailScreen` รับไว้ผ่าน `const DetailScreen({super.key, required this.book});` และ `final Book book;` ที่ `lib/screens/detail_screen.dart:5-7`
- `DetailScreen` ส่งอะไรกลับ: ส่งค่า `true` กลับผ่าน `Navigator.pop(context, true)` เมื่อผู้ใช้กดปุ่ม `'อ่านจบแล้ว'` ที่ `lib/screens/detail_screen.dart:27-30` (บรรทัด 28)
- list ของหนังสืออยู่ที่ไหน ทำไมไม่เก็บใน `AddScreen`: `final List<Book> _books = [];` อยู่ที่ `_HomeScreenState` (`lib/screens/home_screen.dart:17`) เพื่อเป็นแหล่งข้อมูลหลักจุดเดียว (single source of truth) ที่ไม่เก็บไว้ใน `AddScreen` เพราะ `AddScreen` ถูก push เข้ามาชั่วคราวและถูก pop/dispose ทิ้งทุกครั้งหลังเพิ่มเสร็จ ข้อมูลที่เก็บในนั้นจะหายเมื่อปิดหน้าและไม่สามารถแชร์ให้ `HomeScreen` กับ `DetailScreen` ใช้งานร่วมกันได้ตรง ๆ
- controller ถูก dispose ที่ไหน: `_titleController.dispose();` และ `_pagesController.dispose();` ถูกเรียกในเมธอด `dispose()` ของ `_AddScreenState` ที่ `lib/screens/add_screen.dart:18-22` (บรรทัด 19–20 ตามด้วย `super.dispose();` ที่บรรทัด 21)

## การใช้ AI และแหล่งข้อมูล (ต้องกรอก ไม่หักคะแนนที่ใช้)
- ใช้อะไร และใช้ทำส่วนไหน: ใช้ AI (Antigravity swarm agents), เอกสาร Flutter (`docs.flutter.dev`), และรูปแบบโค้ดจาก Lab L1–L4 ช่วยจัดเตรียมโครงสร้างโปรเจกต์ เขียนโค้ดหน้าจอและการตรวจสอบค่า เขียนชุดทดสอบอัตโนมัติใน `test/widget_test.dart` รันทดสอบบน Android emulator และเรียบเรียงคำตอบ
- ตรวจหรือแก้อะไรเองหลังได้คำตอบ: ตรวจสอบผลรัน `flutter test` (7/7 ผ่าน) และ `flutter analyze`, ยืนยันผลการทดลองลบ/ใส่คืน `setState` ในข้อ A2, ตรวจสอบภาพหน้าจอทั้ง 4 ภาพ (`screenshots/s1_empty.png`, `s2_error.png`, `s3_list.png`, `s4_done.png`) และตรวจเลข `ไฟล์:บรรทัด` ทุกจุดให้ตรงกับโค้ดจริงที่ส่ง
