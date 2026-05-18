# Fashion App — Responsive Design Prompt for Figma Make

---

## 🎯 الهدف

تحويل جميع صفحات تطبيق الأزياء لتكون **Fully Responsive** وتعمل بشكل مثالي على:

| الجهاز | عرض الشاشة |
|--------|------------|
| Mobile (الأساسي) | 375px – 430px |
| Tablet | 768px – 1024px |
| Laptop / Desktop | 1280px – 1440px |
| Large Desktop | 1440px+ |

---

## 📐 Breakpoints المطلوبة

أضف للمشروع 4 نقاط كسر أساسية:

```
xs  → 375px   (Mobile)
sm  → 768px   (Tablet)
md  → 1280px  (Laptop)
lg  → 1440px  (Desktop)
```

---

## 🏗️ Layout System

### Grid System
- **Mobile**: 4 columns | Margin: 16px | Gutter: 12px
- **Tablet**: 8 columns | Margin: 32px | Gutter: 16px
- **Laptop**: 12 columns | Margin: 64px | Gutter: 24px
- **Desktop**: 12 columns | Margin: 120px | Gutter: 24px | Max-width container: 1440px

### Container Width
```
Mobile:  100% width
Tablet:  100% width
Laptop:  max-width: 1280px, centered
Desktop: max-width: 1440px, centered
```

---

## 🔄 تعليمات التحويل لكل قسم

---

### 1. Navigation / Header

**Mobile** (الحالي):
- Bottom Navigation Bar
- Hamburger Menu أو Tab Bar في الأسفل

**Tablet → Desktop** (مطلوب إضافته):
- تحويل الـ Bottom Nav إلى **Top Navigation Bar أفقية**
- الشعار (Logo) على اليسار
- روابط التنقل الرئيسية في المنتصف: `Home | Shop | Categories | Wishlist | Profile`
- أيقونات البحث والسلة وحساب المستخدم على اليمين
- إضافة **Mega Menu Dropdown** عند hover على "Categories"
- على الـ Tablet يمكن إبقاء أيقونات مع نص مختصر

---

### 2. Home Page / Hero Section

**Mobile** (الحالي):
- صورة كاملة العرض
- نص متراكب عمودياً
- زر CTA واحد

**Tablet → Desktop** (مطلوب إضافته):
- تحويل الـ Hero إلى **Split Layout أفقي**: نص على اليسار (50%) + صورة على اليمين (50%)
- على Laptop/Desktop: النص يكون أكبر `H1: 48px–64px`
- إضافة عنصر ثانوي (صورة مصغرة أو badge) لملء المساحة البيضاء
- الـ Hero height تصبح `min-height: 600px` بدلاً من `100vh` على الموبايل
- إضافة **Slider Arrows** يميناً ويساراً إذا كان هناك Carousel

---

### 3. Product Grid / Cards

**Mobile** (الحالي):
- عمودان (2 columns)

**Tablet → Desktop** (مطلوب إضافته):
- Tablet: **3 columns**
- Laptop: **4 columns**
- Desktop: **4–5 columns** حسب حجم الكارت

**تعديلات على الكارت نفسه:**
- على Laptop/Desktop: إضافة **Quick View Button** يظهر عند الـ hover
- إضافة **Add to Wishlist** icon في أعلى يمين الكارت عند hover
- زيادة حجم الصورة نسبياً على الشاشات الكبيرة
- الـ Product Name يصبح `font-size: 16px` بدلاً من 14px
- إضافة **Color Swatches** أسفل الكارت تظهر على Laptop/Desktop

---

### 4. Product Detail Page

**Mobile** (الحالي):
- صور في الأعلى
- معلومات المنتج تحتها عمودياً

**Tablet → Desktop** (مطلوب إضافته):
- **Two-Column Layout**:
  - يسار (55%): معرض الصور الرئيسي + Thumbnail Gallery أسفله
  - يمين (45%): اسم المنتج، السعر، الـ Rating، الألوان، المقاسات، زر Add to Cart
- إضافة **Sticky Right Column**: معلومات الشراء تبقى ثابتة أثناء السكرول على صور المنتج
- تحت الـ Two-Column: قسم "Product Details" مع Tabs (Description | Reviews | Size Guide)
- قسم "You May Also Like" بـ 4 columns على الـ Desktop

---

### 5. Category / Filter Page

**Mobile** (الحالي):
- Filter في Bottom Sheet أو Modal
- Grid 2 عمود

**Tablet → Desktop** (مطلوب إضافته):
- **Sidebar Filter** ثابت على اليسار (عرض: 260px)
- المنتجات على اليمين بـ 3–4 columns
- الـ Filter يكون expanded by default على Desktop (ليس collapse)
- إضافة **Filter Tags/Pills** أعلى المنتجات تُظهر الفلاتر المختارة مع X لإزالتها
- إضافة **Sort Dropdown** في أعلى يمين المنتجات
- إضافة **View Toggle**: Grid View / List View

---

### 6. Shopping Cart Page

**Mobile** (الحالي):
- قائمة عمودية
- Order Summary في الأسفل

**Tablet → Desktop** (مطلوب إضافته):
- **Two-Column Layout**:
  - يسار (65%): قائمة المنتجات في السلة
  - يمين (35%): Order Summary card ثابت (Sticky)
- حجم صور المنتجات في السلة يكبر: `120x120px` بدلاً من `80x80px`
- إظهار Quantity Stepper (+/-) بشكل أوضح
- إضافة Coupon Code Field بجانب Order Summary

---

### 7. Checkout Page

**Mobile** (الحالي):
- Steps متتالية عمودياً

**Tablet → Desktop** (مطلوب إضافته):
- **Two-Column Layout**:
  - يسار (60%): Checkout Form (Shipping + Payment)
  - يمين (40%): Order Summary مع صور المنتجات
- الـ Form Fields تصبح في صفوف أفقية:
  - First Name | Last Name → في صف واحد
  - City | State | ZIP → في صف واحد
- إضافة **Progress Steps Bar** أعلى الصفحة: `Shipping → Payment → Review → Confirmation`

---

### 8. Profile / Account Page

**Mobile** (الحالي):
- قوائم عمودية

**Tablet → Desktop** (مطلوب إضافته):
- **Sidebar + Content Layout**:
  - يسار (260px): Navigation Menu للحساب (Orders, Wishlist, Settings, etc.)
  - يمين: المحتوى الديناميكي حسب القسم المختار
- صورة البروفايل تكبر وتصبح `80x80px`
- إضافة **Dashboard Overview** كأول صفحة تعرض: إجمالي الطلبات، العناصر المحفوظة، النقاط

---

### 9. Wishlist Page

**Mobile** (الحالي):
- عمودان

**Tablet → Desktop** (مطلوب إضافته):
- Tablet: 3 columns
- Desktop: 4 columns
- إضافة "Add All to Cart" Button أعلى القائمة
- Hover state على كل كارت يُظهر "Add to Cart" Button

---

### 10. Search Page / Results

**Mobile** (الحالي):
- Search Bar في الأعلى
- نتائج عمودياً

**Tablet → Desktop** (مطلوب إضافته):
- **Search Bar** يتوسع في الـ Header مباشرة
- **Search Results Layout**: Sidebar filters + Grid results (مثل Category Page)
- إضافة **Search Suggestions Dropdown** عند الكتابة
- إظهار "Recent Searches" و "Trending Searches" قبل بدء الكتابة

---

## 🔠 Typography Scale (Responsive)

| Element | Mobile | Tablet | Laptop/Desktop |
|---------|--------|--------|----------------|
| H1 | 28px | 36px | 48px |
| H2 | 22px | 28px | 36px |
| H3 | 18px | 22px | 26px |
| Body | 14px | 15px | 16px |
| Caption | 12px | 12px | 13px |
| Button | 14px | 15px | 16px |

---

## 📦 Spacing Scale (Responsive)

```
Mobile:  Base spacing = 8px → scale: 4, 8, 12, 16, 24, 32, 48, 64
Tablet:  Base spacing = 12px
Desktop: Base spacing = 16px
```

الـ Padding الداخلية للـ Sections:
- Mobile: `padding: 40px 16px`
- Tablet: `padding: 60px 32px`
- Desktop: `padding: 80px 120px`

---

## 🎨 Component Updates

### Buttons
- Mobile: Full-width في بعض الحالات
- Desktop: Auto-width مع `min-width: 160px`
- إضافة Hover States وضيحة على Desktop

### Modals / Dialogs
- Mobile: Bottom Sheet
- Tablet/Desktop: Centered Modal بـ `max-width: 560px`

### Images
- استخدام `aspect-ratio` بدلاً من fixed height
- Product Images: `aspect-ratio: 3/4`
- Hero Images: `aspect-ratio: 16/9` على Desktop

### Forms / Inputs
- Mobile: Full-width
- Desktop: `max-width: 480px` أو ضمن Grid

---

## ⚙️ Auto Layout Rules in Figma

لكل Frame رئيسي:
1. **استخدم Auto Layout** مع `Wrap` للـ Product Grids
2. اضبط الـ **Min/Max Width** على جميع العناصر
3. استخدم **Fill Container** بدلاً من قيم ثابتة
4. فعّل **Constraints**: Left+Right للعناصر الأفقية، Top+Bottom للعمودية
5. استخدم **Components** مع **Variants** لكل Breakpoint

---

## 📋 قائمة الصفحات المطلوب تحديثها

- [ ] Splash / Onboarding Screen
- [ ] Home Page
- [ ] Category Page
- [ ] Product Detail Page
- [ ] Search Page
- [ ] Shopping Cart
- [ ] Checkout (Shipping)
- [ ] Checkout (Payment)
- [ ] Order Confirmation
- [ ] Profile / Account
- [ ] Wishlist
- [ ] Login / Register
- [ ] Settings

---

## 🚀 ترتيب التنفيذ المقترح

1. ابدأ بـ **Navigation** أولاً (يؤثر على جميع الصفحات)
2. ثم **Home Page** (الأهم بصرياً)
3. **Product Grid + Card** (يُستخدم في أكثر من صفحة)
4. **Product Detail Page**
5. **Cart + Checkout**
6. باقي الصفحات

---

> **ملاحظة:** عند التطبيق في Figma Make، استخدم الأمر:
> *"Make