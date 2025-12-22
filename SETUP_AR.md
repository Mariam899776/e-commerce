# دليل تشغيل منصة التجارة الإلكترونية - النسخة العربية

## 📋 المتطلبات الأساسية

قبل البدء، تأكد من تثبيت الأدوات التالية على جهازك:

### 1. Docker
Docker هو برنامج لتشغيل التطبيقات داخل حاويات معزولة.

**للتثبيت:**
```bash
# على Windows و Mac
# حمل Docker Desktop من: https://www.docker.com/products/docker-desktop

# على Linux
sudo apt-get install docker.io
sudo usermod -aG docker $USER
```

**للتحقق من التثبيت:**
```bash
docker --version
# يجب أن تظهر نسخة Docker
```

### 2. kubectl
kubectl هو أداة التحكم في Kubernetes.

**للتثبيت:**
```bash
# على Windows (باستخدام Chocolatey)
choco install kubernetes-cli

# على Mac (باستخدام Homebrew)
brew install kubectl

# على Linux
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl
sudo mv kubectl /usr/local/bin/
```

**للتحقق من التثبيت:**
```bash
kubectl version --client
```

### 3. KinD (Kubernetes in Docker)
KinD يسمح بتشغيل Kubernetes محليًا داخل Docker.

**للتثبيت:**
```bash
# على Windows (باستخدام Chocolatey)
choco install kind

# على Mac (باستخدام Homebrew)
brew install kind

# على Linux
curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64
chmod +x ./kind
sudo mv ./kind /usr/local/bin/kind
```

**للتحقق من التثبيت:**
```bash
kind version
```

### 4. curl (اختياري لكن مفيد)
curl لاختبار الـ API.

```bash
# على Windows
choco install curl

# على Mac
brew install curl

# على Linux
sudo apt-get install curl
```

---

## 🚀 خطوات التشغيل

### الخطوة 1: فك ضغط المشروع

```bash
# فك ضغط الملف
unzip ecommerce-microservices.zip

# الدخول للمجلد
cd ecommerce-microservices
```

### الخطوة 2: إنشاء مجموعة Kubernetes

هذه الخطوة تنشئ مجموعة Kubernetes محلية وتثبت ArgoCD.

```bash
./scripts/setup-cluster.sh
```

**ماذا يحدث:**
- ✓ يتحقق من وجود الأدوات المطلوبة
- ✓ ينشئ مجموعة Kubernetes محلية باسم `ecommerce-cluster`
- ✓ يثبت ArgoCD (أداة النشر التلقائي)
- ✓ ينشئ مساحة عمل تسمى `ecommerce`

**الوقت المتوقع:** 2-3 دقائق

### الخطوة 3: بناء صور Docker

هذه الخطوة تبني صور Docker لكل خدمة.

```bash
./scripts/build-images.sh
```

**ماذا يحدث:**
- ✓ يبني صورة Catalog Service
- ✓ يبني صورة Cart Service
- ✓ يبني صورة Order Service
- ✓ يبني صورة Payment Service
- ✓ يبني صورة Dashboard

**الوقت المتوقع:** 3-5 دقائق

### الخطوة 4: تحميل الصور في المجموعة

هذه الخطوة تجعل الصور متاحة للمجموعة.

```bash
./scripts/load-images.sh
```

**الوقت المتوقع:** 1-2 دقيقة

### الخطوة 5: نشر جميع الخدمات

هذه الخطوة الأخيرة تنشر جميع الخدمات والـ Dashboard.

```bash
./scripts/deploy.sh
```

**ماذا يحدث:**
- ✓ ينشر Catalog Service
- ✓ ينشر Cart Service
- ✓ ينشر Order Service
- ✓ ينشر Payment Service
- ✓ ينشر Dashboard
- ✓ ينتظر حتى تكون جميع الخدمات جاهزة

**الوقت المتوقع:** 2-3 دقائق

---

## ✅ التحقق من النجاح

بعد انتهاء جميع الخطوات، يمكنك التحقق من أن كل شيء يعمل:

### 1. فتح Dashboard

افتح متصفحك وانتقل إلى:
```
http://localhost:30005
```

يجب أن ترى لوحة تحكم جميلة تعرض:
- ✓ حالة جميع الخدمات (أخضر = يعمل)
- ✓ إحصائيات الطلبات
- ✓ قائمة الطلبات

### 2. اختبار الخدمات

افتح Terminal/Command Prompt جديد واختبر الخدمات:

```bash
# اختبار Catalog Service (خدمة المنتجات)
curl http://localhost:30001/health

# اختبار Cart Service (خدمة السلة)
curl http://localhost:30002/health

# اختبار Order Service (خدمة الطلبات)
curl http://localhost:30003/health

# اختبار Payment Service (خدمة الدفع)
curl http://localhost:30004/health
```

إذا رأيت رسالة تقول `"status": "healthy"` فكل شيء يعمل بشكل صحيح! ✓

---

## 🧪 اختبار النظام كاملاً

### سيناريو كامل: من المنتج إلى الطلب

**الخطوة 1: إنشاء منتج**

```bash
curl -X POST http://localhost:30001/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "لابتوب قوي",
    "description": "لابتوب عالي الأداء",
    "price": 999.99,
    "stock": 10,
    "category": "إلكترونيات"
  }'
```

**الخطوة 2: إضافة المنتج للسلة**

```bash
curl -X POST http://localhost:30002/carts/user123/items \
  -H "Content-Type: application/json" \
  -d '{
    "product_id": 1,
    "quantity": 2,
    "price": 999.99
  }'
```

**الخطوة 3: إنشاء طلب**

```bash
curl -X POST http://localhost:30003/orders \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": "user123",
    "items": [{"product_id": 1, "quantity": 2, "price": 999.99}],
    "total_price": 1999.98,
    "shipping_address": "الرياض، المملكة العربية السعودية"
  }'
```

**الخطوة 4: معالجة الدفع**

```bash
curl -X POST http://localhost:30004/payments \
  -H "Content-Type: application/json" \
  -d '{
    "order_id": 1,
    "user_id": "user123",
    "amount": 1999.98,
    "method": "credit_card",
    "card_last_four": "4242"
  }'
```

**الخطوة 5: عرض الطلب في Dashboard**

افتح http://localhost:30005 وستجد الطلب الذي أنشأته! 🎉

---

## 📚 الملفات المهمة

| الملف | الوصف |
|------|-------|
| `README.md` | شرح شامل للمشروع بالإنجليزية |
| `docs/DEPLOYMENT_GUIDE.md` | دليل النشر المفصل |
| `docs/API_DOCUMENTATION.md` | توثيق جميع الـ API |
| `QUICK_REFERENCE.md` | أوامر سريعة ومفيدة |
| `scripts/deploy.sh` | سكريبت النشر الكامل |

---

## 🔧 حل المشاكل الشائعة

### المشكلة 1: "Docker is not running"

**الحل:**
```bash
# على Windows و Mac: افتح Docker Desktop
# على Linux:
sudo systemctl start docker
```

### المشكلة 2: "kubectl: command not found"

**الحل:** أعد تثبيت kubectl

```bash
# على Linux
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl
sudo mv kubectl /usr/local/bin/
```

### المشكلة 3: الخدمات لا تبدأ

```bash
# تحقق من حالة الـ Pods
kubectl get pods -n ecommerce

# اعرض السجلات
kubectl logs -f deployment/catalog-service -n ecommerce

# أعد تشغيل الخدمة
kubectl rollout restart deployment/catalog-service -n ecommerce
```

### المشكلة 4: لا يمكن الوصول إلى Dashboard

```bash
# تحقق من أن الخدمة تعمل
kubectl get svc -n ecommerce

# جرب port forwarding يدويًا
kubectl port-forward svc/dashboard -n ecommerce 3000:3000

# ثم افتح http://localhost:3000
```

---

## 🛑 إيقاف المشروع

عندما تنتهي من الاختبار، يمكنك إيقاف كل شيء:

```bash
# حذف جميع الخدمات
kubectl delete namespace ecommerce

# حذف المجموعة
kind delete cluster --name ecommerce-cluster

# حذف الصور (اختياري)
docker rmi localhost:5000/catalog-service:latest
docker rmi localhost:5000/cart-service:latest
docker rmi localhost:5000/order-service:latest
docker rmi localhost:5000/payment-service:latest
docker rmi localhost:5000/dashboard:latest
```

---

## 📞 معلومات إضافية

### الخدمات والمنافذ

| الخدمة | المنفذ الداخلي | المنفذ الخارجي |
|-------|-------------|------------|
| Catalog (المنتجات) | 8001 | 30001 |
| Cart (السلة) | 8002 | 30002 |
| Order (الطلبات) | 8003 | 30003 |
| Payment (الدفع) | 8004 | 30004 |
| Dashboard | 3000 | 30005 |

### حالات الطلب

- **pending** = قيد الانتظار
- **confirmed** = مؤكد
- **processing** = قيد المعالجة
- **shipped** = تم الشحن
- **delivered** = تم التسليم
- **cancelled** = ملغى

### حالات الدفع

- **pending** = قيد الانتظار
- **processing** = قيد المعالجة
- **completed** = مكتمل
- **failed** = فشل
- **refunded** = تم استرجاع المبلغ

---

## 🎓 نصائح مفيدة

1. **استخدم jq لتنسيق JSON:**
   ```bash
   curl http://localhost:30001/products | jq .
   ```

2. **اعرض السجلات في الوقت الفعلي:**
   ```bash
   kubectl logs -f deployment/catalog-service -n ecommerce
   ```

3. **تحقق من استخدام الموارد:**
   ```bash
   kubectl top pods -n ecommerce
   ```

4. **أعد تشغيل خدمة معينة:**
   ```bash
   kubectl rollout restart deployment/catalog-service -n ecommerce
   ```

---

## ✨ مميزات المشروع

✅ **4 خدمات مستقلة** - كل خدمة تعمل بشكل مستقل  
✅ **قاعدة بيانات** - SQLite للبيانات الدائمة  
✅ **API كاملة** - أكثر من 50 نقطة نهاية  
✅ **لوحة تحكم** - عرض الطلبات والإحصائيات في الوقت الفعلي  
✅ **Kubernetes** - نشر احترافي وقابل للتوسع  
✅ **ArgoCD** - نشر تلقائي من Git  
✅ **Docker** - حاويات معزولة وآمنة  

---

## 📖 للمزيد من المعلومات

اقرأ الملفات التالية:
- `README.md` - شرح شامل
- `docs/ARCHITECTURE.md` - معمارية النظام
- `docs/API_DOCUMENTATION.md` - توثيق الـ API
- `QUICK_REFERENCE.md` - أوامر سريعة

---

**تم الإنشاء بواسطة:** Manus AI  
**التاريخ:** ديسمبر 2024  
**النسخة:** 1.0.0

**استمتع بالمشروع! 🚀**
