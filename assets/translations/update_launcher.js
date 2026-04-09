const fs = require('fs');

const path = 'c:/SP/sp 2b/MAD/code/quick_access/assets/translations';

const updates = {
  en: {
    maxPinnedInfo: "Maximum 12 apps can be pinned",
    errorOpenApp: "Could not open this app",
    searchAppsHint: "Search apps...",
    loadingApps: "Loading your apps...",
    commonApps: "Common Apps",
    popularAppsDesc: "Popular apps on your phone",
    allAppsTitle: "All Apps",
    appsLongPressToPin: "apps • Long-press to pin",
    noAppsFoundFor: "No apps found for \"{}\"",
    pinnedApps: "Pinned Apps",
    edit: "Edit",
    pinnedStatus: "{} / {} pinned • Long-press to remove",
    tapEditToPin: "Tap 'Edit' to pin your favourite apps here",
    tapToOpen: "Tap to open",
    selectPinnedApps: "Select Pinned Apps",
    done: "Done",
    searchHint: "Search..."
  },
  zh: {
    maxPinnedInfo: "最多只能固定 12 个应用",
    errorOpenApp: "无法打开此应用",
    searchAppsHint: "搜索应用...",
    loadingApps: "正在加载您的应用...",
    commonApps: "常用应用",
    popularAppsDesc: "手机上的热门应用",
    allAppsTitle: "所有应用",
    appsLongPressToPin: "个应用 • 长按以固定",
    noAppsFoundFor: "找不到与“{}”相关的应用",
    pinnedApps: "已固定的应用",
    edit: "编辑",
    pinnedStatus: "已固定 {}/{} 个应用 • 长按以移除",
    tapEditToPin: "轻点“编辑”在此固定您喜爱的应用",
    tapToOpen: "点击打开",
    selectPinnedApps: "选择固定的应用",
    done: "完成",
    searchHint: "搜索..."
  },
  ms: {
    maxPinnedInfo: "Maksimum 12 aplikasi boleh dipinkan",
    errorOpenApp: "Tidak dapat membuka aplikasi ini",
    searchAppsHint: "Cari aplikasi...",
    loadingApps: "Sedang memuatkan aplikasi anda...",
    commonApps: "Aplikasi Biasa",
    popularAppsDesc: "Aplikasi popular di telefon anda",
    allAppsTitle: "Semua Aplikasi",
    appsLongPressToPin: "aplikasi • Tekan lama untuk pin",
    noAppsFoundFor: "Tiada aplikasi dijumpai untuk \"{}\"",
    pinnedApps: "Aplikasi Dipinkan",
    edit: "Edit",
    pinnedStatus: "{} / {} dipin • Tekan lama untuk buang",
    tapEditToPin: "Ketik 'Edit' untuk pin aplikasi kegemaran anda di sini",
    tapToOpen: "Ketik untuk buka",
    selectPinnedApps: "Pilih Aplikasi untuk Dipinkan",
    done: "Selesai",
    searchHint: "Cari..."
  },
  ta: {
    maxPinnedInfo: "அதிகபட்சம் 12 செயலிகளை மட்டுமே பொருத்த முடியும்",
    errorOpenApp: "இந்த செயலியை திறக்க முடியவில்லை",
    searchAppsHint: "செயலிகளை தேடுக...",
    loadingApps: "உங்கள் செயலிகள் ஏற்றப்படுகின்றன...",
    commonApps: "பொதுவான செயலிகள்",
    popularAppsDesc: "உங்கள் போனில் உள்ள பிரபலமான செயலிகள்",
    allAppsTitle: "அனைத்து செயலிகள்",
    appsLongPressToPin: "செயலிகள் • பொருத்த நீண்ட நேரம் அழுத்தவும்",
    noAppsFoundFor: "\"{}\" க்கான செயலிகள் எதுவும் கிடைக்கவில்லை",
    pinnedApps: "பொருத்தப்பட்ட செயலிகள்",
    edit: "திருத்து",
    pinnedStatus: "{} / {} பொருத்தப்பட்டுள்ளது • அகற்ற நீண்ட நேரம் அழுத்தவும்",
    tapEditToPin: "உங்களுக்கு பிடித்த செயலிகளை பொருத்த 'திருத்து' என்பதை தட்டவும்",
    tapToOpen: "திறக்க தட்டவும்",
    selectPinnedApps: "பொருத்தப்பட்ட செயலிகளை தேர்ந்தெடுக்கவும்",
    done: "முடிந்தது",
    searchHint: "தேடுக..."
  }
};

['en', 'zh', 'ms', 'ta'].forEach(lang => {
  const filePath = `${path}/${lang}.json`;
  let data = {};
  if (fs.existsSync(filePath)) {
    data = JSON.parse(fs.readFileSync(filePath, 'utf8'));
  }
  
  data = { ...data, ...updates[lang] };
  
  fs.writeFileSync(filePath, JSON.stringify(data, null, 2));
  console.log(`Updated ${lang}.json`);
});
