// ══════════════════════════════════════════════════════════════
// app_strings.dart — Multilingual String Constants
// ══════════════════════════════════════════════════════════════
//
// WHY this approach over Flutter's intl package?
//   Flutter's intl package requires ARB files, code generation, and is
//   complex to set up. For 3 languages in a community app, a simple
//   Map<String, Map<String, String>> is faster to build, easy to update,
//   and any developer can add translations without special tools.
//
// WHY Odia in this app?
//   Odisha has ~45 million people. Odia is their mother tongue.
//   "Never build a product for users you wouldn't listen to."
//   Displaying disease names in Odia script (like "ଧାନ ଝଳସ") makes
//   the app feel THEIRS — not a city-developer's imposed tool.
//
// HOW STRINGS WORK:
//   AppStrings.get('detect_disease', 'or') → "ରୋଗ ଚିହ୍ନ କରନ୍ତୁ"
//   AppStrings.get('detect_disease', 'hi') → "रोग की पहचान करें"
//   AppStrings.get('detect_disease', 'en') → "Detect Disease"

class AppStrings {
  static const Map<String, Map<String, String>> _strings = {
    // ── App Name
    'app_name': {
      'en': 'KisanDoc',
      'hi': 'किसानडॉक',
      'or': 'କିସାନ ଡକ୍ଟର',
    },

    // ── App Tagline
    'app_tagline': {
      'en': 'Your Crop\'s Doctor',
      'hi': 'आपकी फसल का डॉक्टर',
      'or': 'ଆପଣଙ୍କ ଫସଲର ଡାକ୍ତର',
    },

    // ── Home Screen
    'detect_disease': {
      'en': 'Detect Disease',
      'hi': 'रोग की पहचान करें',
      'or': 'ରୋଗ ଚିହ୍ନ କରନ୍ତୁ',
    },
    'take_photo': {
      'en': 'Take Photo',
      'hi': 'फोटो खींचें',
      'or': 'ଫଟୋ ଉଠାନ୍ତୁ',
    },
    'upload_from_gallery': {
      'en': 'Upload from Gallery',
      'hi': 'गैलरी से अपलोड करें',
      'or': 'ଗ୍ୟାଲେରୀରୁ ଅପଲୋଡ',
    },
    'recent_diagnoses': {
      'en': 'Recent Diagnoses',
      'hi': 'हाल के निदान',
      'or': 'ସଦ୍ୟ ରୋଗ ନିର୍ଣ୍ଣୟ',
    },
    'view_all': {
      'en': 'View All',
      'hi': 'सभी देखें',
      'or': 'ସବୁ ଦେଖନ୍ତୁ',
    },

    // ── Diagnosis Screen
    'analyzing': {
      'en': 'Analyzing your crop...',
      'hi': 'आपकी फसल की जांच हो रही है...',
      'or': 'ଆପଣଙ୍କ ଫସଲ ପରୀକ୍ଷା ହେଉଛି...',
    },
    'diagnosis_result': {
      'en': 'Diagnosis Result',
      'hi': 'निदान परिणाम',
      'or': 'ରୋଗ ନିର୍ଣ୍ଣୟ ଫଳ',
    },
    'disease_detected': {
      'en': 'Disease Detected',
      'hi': 'रोग पहचाना गया',
      'or': 'ରୋଗ ଚିହ୍ନଟ ହେଲା',
    },
    'healthy_plant': {
      'en': 'Healthy Plant',
      'hi': 'स्वस्थ पौधा',
      'or': 'ସୁସ୍ଥ ଫସଲ',
    },
    'confidence': {
      'en': 'Confidence',
      'hi': 'विश्वसनीयता',
      'or': 'ବିଶ୍ୱାସ ସ୍ତର',
    },
    'severity': {
      'en': 'Severity',
      'hi': 'गंभीरता',
      'or': 'ଗୁରୁତ୍ୱ',
    },
    'treatment': {
      'en': 'Treatment',
      'hi': 'इलाज',
      'or': 'ଚିକିତ୍ସା',
    },
    'pesticide': {
      'en': 'Pesticide',
      'hi': 'कीटनाशक',
      'or': 'ଔଷଧ',
    },
    'dosage': {
      'en': 'Dosage',
      'hi': 'मात्रा',
      'or': 'ମାତ୍ରା',
    },
    'cost_per_acre': {
      'en': 'Cost per Acre',
      'hi': 'प्रति एकड़ खर्च',
      'or': 'ଏକର ପ୍ରତି ଖର୍ଚ',
    },
    'organic_option': {
      'en': 'Organic Option',
      'hi': 'जैविक विकल्प',
      'or': 'ଜୈବ ବିକଳ୍ପ',
    },
    'prevention': {
      'en': 'Prevention Tips',
      'hi': 'बचाव के तरीके',
      'or': 'ରୋଗ ପ୍ରତିଷେଧ ଟିପ୍ସ',
    },
    'listen': {
      'en': 'Listen',
      'hi': 'सुनें',
      'or': 'ଶୁଣନ୍ତୁ',
    },
    'multiple_possibilities': {
      'en': 'Multiple Possibilities (Low Confidence)',
      'hi': 'कई संभावनाएं (कम विश्वसनीयता)',
      'or': 'ଅନେକ ସଂଭାବନା (କମ ବିଶ୍ୱାସ)',
    },
    'please_take_closer_photo': {
      'en': 'Confidence is low. Please take a clearer, closer photo of the affected leaf.',
      'hi': 'विश्वसनीयता कम है। कृपया प्रभावित पत्ती की स्पष्ट, नज़दीक फोटो लें।',
      'or': 'ବିଶ୍ୱାସ ସ୍ତର କମ। ଅଧିକ ସ୍ପଷ୍ଟ ଫଟୋ ନିଅନ୍ତୁ।',
    },

    // ── Severity Labels
    'severity_mild': {
      'en': 'Mild',
      'hi': 'हल्का',
      'or': 'ହାଲ୍କା',
    },
    'severity_moderate': {
      'en': 'Moderate',
      'hi': 'मध्यम',
      'or': 'ମଧ୍ୟମ',
    },
    'severity_severe': {
      'en': 'Severe',
      'hi': 'गंभीर',
      'or': 'ଗୁରୁତର',
    },

    // ── Causes and Symptoms
    'what_caused_it': {
      'en': 'What caused it?',
      'hi': 'यह क्यों हुआ?',
      'or': 'ଏହା କାହିଁ ହେଲା?',
    },
    'symptoms': {
      'en': 'Symptoms',
      'hi': 'लक्षण',
      'or': 'ଲକ୍ଷଣ',
    },
    'affected_crop': {
      'en': 'Affected Crop',
      'hi': 'प्रभावित फसल',
      'or': 'ପ୍ରଭାବିତ ଫସଲ',
    },

    // ── History Screen
    'history': {
      'en': 'History',
      'hi': 'इतिहास',
      'or': 'ଇତିହାସ',
    },
    'no_history': {
      'en': 'No diagnoses yet.\nTake a photo to get started!',
      'hi': 'अभी तक कोई निदान नहीं।\nशुरू करने के लिए फोटो लें!',
      'or': 'ଏଯାଏ କୌଣସି ନିର୍ଣ୍ଣୟ ନାହିଁ।\nଆରମ୍ଭ କରିବାକୁ ଫଟୋ ନିଅନ୍ତୁ!',
    },
    'swipe_to_delete': {
      'en': 'Swipe left to delete',
      'hi': 'हटाने के लिए बाईं ओर स्वाइप करें',
      'or': 'ଡିଲ୍ଟ କରିବାକୁ ବାମ ଆଡ ସ୍ୱାଇପ କରନ୍ତୁ',
    },

    // ── Shop Locator
    'find_agri_shop': {
      'en': 'Find Agri Shop Near Me',
      'hi': 'मेरे पास कृषि दुकान खोजें',
      'or': 'ମୋ ପାଖ କୃଷି ଦୋକାନ ଖୋଜ',
    },
    'kvk_offices': {
      'en': 'KVK Offices in Odisha',
      'hi': 'ओडिशा में KVK कार्यालय',
      'or': 'ଓଡ଼ିଶା KVK କାର୍ଯ୍ୟାଳୟ',
    },
    'call': {
      'en': 'Call',
      'hi': 'कॉल करें',
      'or': 'ଫୋନ',
    },
    'getting_location': {
      'en': 'Getting your location...',
      'hi': 'आपका स्थान मिल रहा है...',
      'or': 'ଆପଣଙ୍କ ଅବସ୍ଥାନ ଖୋଜୁଛୁ...',
    },
    'location_error': {
      'en': 'Could not get location. Please enable GPS.',
      'hi': 'स्थान नहीं मिला। कृपया GPS चालू करें।',
      'or': 'ଅବସ୍ଥାନ ମିଳିଲା ନାହିଁ। GPS ଚାଲୁ କରନ୍ତୁ।',
    },

    // ── Settings Screen
    'settings': {
      'en': 'Settings',
      'hi': 'सेटिंग्स',
      'or': 'ସେଟିଂ',
    },
    'language': {
      'en': 'Language',
      'hi': 'भाषा',
      'or': 'ଭାଷା',
    },
    'select_language': {
      'en': 'Select Language',
      'hi': 'भाषा चुनें',
      'or': 'ଭାଷା ବାଛନ୍ତୁ',
    },
    'english': {
      'en': 'English',
      'hi': 'अंग्रेज़ी',
      'or': 'ଇଂରାଜୀ',
    },
    'hindi': {
      'en': 'Hindi',
      'hi': 'हिन्दी',
      'or': 'ହିନ୍ଦୀ',
    },
    'odia': {
      'en': 'Odia',
      'hi': 'ओड़िया',
      'or': 'ଓଡ଼ିଆ',
    },
    'about': {
      'en': 'About KisanDoc',
      'hi': 'KisanDoc के बारे में',
      'or': 'KisanDoc ବିଷୟରେ',
    },
    'about_text': {
      'en': 'KisanDoc helps farmers diagnose crop diseases using AI. Works fully offline. Data based on ICAR and NIPHM guidelines.',
      'hi': 'KisanDoc किसानों को AI के ज़रिए फसल के रोग पहचानने में मदद करता है। पूरी तरह ऑफलाइन काम करता है। डेटा ICAR और NIPHM दिशानिर्देशों पर आधारित है।',
      'or': 'KisanDoc AI ସାହାଯ୍ୟରେ ଫସଲ ରୋଗ ଚିହ୍ନ କରିବାରେ ସାହାଯ୍ୟ କରେ। ସଂପୂର୍ଣ ଅଫଲାଇନ୍। ICAR ଓ NIPHM ଦ୍ୱାରା ଅନୁମୋଦିତ।',
    },

    // ── Onboarding
    'onboard_1_title': {
      'en': 'Take a Photo',
      'hi': 'फोटो खींचें',
      'or': 'ଫଟୋ ନିଅନ୍ତୁ',
    },
    'onboard_1_desc': {
      'en': 'Point camera at a sick leaf or crop',
      'hi': 'बीमार पत्ती या फसल पर कैमरा लगाएं',
      'or': 'ରୋଗ ଗ୍ରସ୍ତ ଗଛ ଉପରେ କ୍ୟାମେରା ଧରନ୍ତୁ',
    },
    'onboard_2_title': {
      'en': 'Get Diagnosis',
      'hi': 'निदान पाएं',
      'or': 'ରୋଗ ଜାଣନ୍ତୁ',
    },
    'onboard_2_desc': {
      'en': 'AI detects disease instantly, no internet needed',
      'hi': 'AI तुरंत रोग पहचानता है, इंटरनेट की जरूरत नहीं',
      'or': 'AI ତୁରନ୍ତ ରୋଗ ଚିହ୍ନ କରେ, ଇଣ୍ଟର୍ନେଟ ଦରକାର ନାହିଁ',
    },
    'onboard_3_title': {
      'en': 'Get Treatment',
      'hi': 'इलाज पाएं',
      'or': 'ଚିକିତ୍ସା ଜାଣନ୍ତୁ',
    },
    'onboard_3_desc': {
      'en': 'Exact medicine, dosage, and cost for your crop',
      'hi': 'आपकी फसल के लिए सटीक दवा, मात्रा और खर्च',
      'or': 'ଆପଣଙ୍କ ଫସଲ ପାଇଁ ଔଷଧ, ମାତ୍ରା ଓ ଖର୍ଚ',
    },
    'get_started': {
      'en': 'Get Started',
      'hi': 'शुरू करें',
      'or': 'ଆରମ୍ଭ କରନ୍ତୁ',
    },
    'next': {
      'en': 'Next',
      'hi': 'आगे',
      'or': 'ଆଗକୁ',
    },
    'skip': {
      'en': 'Skip',
      'hi': 'छोड़ें',
      'or': 'ଛାଡ଼ନ୍ତୁ',
    },

    // ── Common Actions
    'retry': {
      'en': 'Try Again',
      'hi': 'फिर कोशिश करें',
      'or': 'ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ',
    },
    'save': {
      'en': 'Save',
      'hi': 'सहेजें',
      'or': 'ସଞ୍ଚୟ',
    },
    'cancel': {
      'en': 'Cancel',
      'hi': 'रद्द करें',
      'or': 'ବାତିଲ',
    },
    'delete': {
      'en': 'Delete',
      'hi': 'हटाएं',
      'or': 'ଡିଲ୍ଟ',
    },
    'yes': {
      'en': 'Yes',
      'hi': 'हाँ',
      'or': 'ହଁ',
    },
    'no': {
      'en': 'No',
      'hi': 'नहीं',
      'or': 'ନା',
    },
    'loading': {
      'en': 'Loading...',
      'hi': 'लोड हो रहा है...',
      'or': 'ଲୋଡ ହେଉଛି...',
    },
    'error': {
      'en': 'Something went wrong. Please try again.',
      'hi': 'कुछ गलत हुआ। कृपया फिर कोशिश करें।',
      'or': 'ଭୁଲ ହୋଇଛି। ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।',
    },
    'date': {
      'en': 'Date',
      'hi': 'तारीख',
      'or': 'ତାରିଖ',
    },
  };

  /// Get a localized string.
  /// [key] — the string identifier
  /// [languageCode] — 'en', 'hi', or 'or' (Odia ISO 639-3)
  static String get(String key, String languageCode) {
    return _strings[key]?[languageCode] ??
        _strings[key]?['en'] ?? // fallback to English
        key; // last resort: return the key itself
  }
}
