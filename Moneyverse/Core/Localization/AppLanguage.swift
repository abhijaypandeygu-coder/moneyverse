import Foundation
import Observation
import SwiftUI

/// English plus all 22 official languages of the Eighth Schedule of the Indian Constitution.
public enum AppLanguage: String, CaseIterable, Identifiable, Codable, Sendable {
    case english = "en"
    case assamese = "as"
    case bengali = "bn"
    case bodo = "brx"
    case dogri = "doi"
    case gujarati = "gu"
    case hindi = "hi"
    case kannada = "kn"
    case kashmiri = "ks"
    case konkani = "kok"
    case maithili = "mai"
    case malayalam = "ml"
    case manipuri = "mni"
    case marathi = "mr"
    case nepali = "ne"
    case odia = "or"
    case punjabi = "pa"
    case sanskrit = "sa"
    case santali = "sat"
    case sindhi = "sd"
    case tamil = "ta"
    case telugu = "te"
    case urdu = "ur"

    public var id: String { rawValue }

    public var englishName: String {
        switch self {
        case .english: return "English"
        case .assamese: return "Assamese"
        case .bengali: return "Bengali"
        case .bodo: return "Bodo"
        case .dogri: return "Dogri"
        case .gujarati: return "Gujarati"
        case .hindi: return "Hindi"
        case .kannada: return "Kannada"
        case .kashmiri: return "Kashmiri"
        case .konkani: return "Konkani"
        case .maithili: return "Maithili"
        case .malayalam: return "Malayalam"
        case .manipuri: return "Manipuri (Meitei)"
        case .marathi: return "Marathi"
        case .nepali: return "Nepali"
        case .odia: return "Odia"
        case .punjabi: return "Punjabi"
        case .sanskrit: return "Sanskrit"
        case .santali: return "Santali"
        case .sindhi: return "Sindhi"
        case .tamil: return "Tamil"
        case .telugu: return "Telugu"
        case .urdu: return "Urdu"
        }
    }

    public var nativeName: String {
        switch self {
        case .english: return "English"
        case .assamese: return "অসমীয়া"
        case .bengali: return "বাংলা"
        case .bodo: return "बर'"
        case .dogri: return "डोगरी"
        case .gujarati: return "ગુજરાતી"
        case .hindi: return "हिन्दी"
        case .kannada: return "ಕನ್ನಡ"
        case .kashmiri: return "कॉशुर"
        case .konkani: return "कोंकणी"
        case .maithili: return "मैथिली"
        case .malayalam: return "മലയാളം"
        case .manipuri: return "ꯃꯤꯇꯩꯂꯣꯟ"
        case .marathi: return "मराठी"
        case .nepali: return "नेपाली"
        case .odia: return "ଓଡ଼ିଆ"
        case .punjabi: return "ਪੰਜਾਬੀ"
        case .sanskrit: return "संस्कृतम्"
        case .santali: return "ᱥᱟᱱᱛᱟᱲᱤ"
        case .sindhi: return "سنڌي"
        case .tamil: return "தமிழ்"
        case .telugu: return "తెలుగు"
        case .urdu: return "اردو"
        }
    }

    /// Best-match BCP-47 locale for `AVSpeechSynthesizer` offline narration.
    public var speechLocale: String {
        switch self {
        case .english: return "en-IN"
        case .assamese: return "as-IN"
        case .bengali: return "bn-IN"
        case .bodo, .dogri, .konkani, .maithili, .sanskrit, .santali, .hindi: return "hi-IN"
        case .gujarati: return "gu-IN"
        case .kannada: return "kn-IN"
        case .kashmiri, .sindhi, .urdu: return "ur-IN"
        case .malayalam: return "ml-IN"
        case .manipuri: return "bn-IN"
        case .marathi: return "mr-IN"
        case .nepali: return "ne-NP"
        case .odia: return "or-IN"
        case .punjabi: return "pa-IN"
        case .tamil: return "ta-IN"
        case .telugu: return "te-IN"
        }
    }

    public var isRTL: Bool {
        self == .urdu || self == .sindhi
    }

    public var layoutDirection: LayoutDirection {
        isRTL ? .rightToLeft : .leftToRight
    }

    /// True for the 22 official languages listed in the Eighth Schedule of the Constitution of India.
    public var isEighthSchedule: Bool {
        self != .english
    }
}

/// Core UI localization table across Indian languages with safe English fallback.
public struct LocalizedCopy: Sendable {
    public let language: AppLanguage

    public init(_ language: AppLanguage) {
        self.language = language
    }

    public var welcomeTitle: String {
        switch language {
        case .hindi: return "आपकी सीखने की यात्रा\nमें स्वागत है!"
        case .bengali: return "আপনার শেখার যাত্রায়\nস্বাগতম!"
        case .tamil: return "உங்கள் கற்றல்\nபயணத்திற்கு வரவேற்பு!"
        case .telugu: return "మీ అభ్యాస ప్రయాణంలో\nస్వాగతం!"
        case .marathi: return "तुमच्या शिकण्याच्या\nप्रवासात स्वागत आहे!"
        case .gujarati: return "તમારી શીખવાની\nયાત્રામાં સ્વાગત છે!"
        case .kannada: return "ನಿಮ್ಮ ಕಲಿಕೆಯ\nಪಯಣಕ್ಕೆ ಸ್ವಾಗತ!"
        case .malayalam: return "നിങ്ങളുടെ പഠന\nയാത്രയിലേക്ക് സ്വാഗതം!"
        case .punjabi: return "ਤੁਹਾਡੀ ਸਿੱਖਣ ਦੀ\nਯਾਤਰਾ ਵਿੱਚ ਸਵਾਗਤ ਹੈ!"
        case .odia: return "ଆପଣଙ୍କ ଶିକ୍ଷା\nଯାତ୍ରାରେ ସ୍ୱାଗତ!"
        case .urdu: return "آپ کے سیکھنے کے\nسفر میں خوش آمدید!"
        case .assamese: return "আপোনাৰ শিকাৰ\nযাত্ৰাত স্বাগতম!"
        case .nepali: return "तपाईंको सिकाइ\nयात्रामा स्वागत छ!"
        case .sanskrit: return "भवतः अध्ययनयात्रायां\nस्वागतम्!"
        default: return "Thrilled to Join\nYour Learning\nJourney!"
        }
    }

    public var continueButton: String {
        switch language {
        case .hindi: return "आगे बढ़ें"
        case .bengali: return "এগিয়ে যান"
        case .tamil: return "தொடரவும்"
        case .telugu: return "కొనసాగించు"
        case .marathi: return "पुढे जा"
        case .gujarati: return "આગળ વધો"
        case .kannada: return "ಮುಂದುವರಿಸಿ"
        case .malayalam: return "തുടരുക"
        case .punjabi: return "ਅੱਗੇ ਵਧੋ"
        case .odia: return "ଆଗକୁ ବଢ଼ନ୍ତୁ"
        case .urdu: return "آگے بڑھیں"
        case .assamese: return "আগবাঢ়ক"
        default: return "Continue"
        }
    }

    public var listen: String {
        switch language {
        case .hindi: return "सुनें"
        case .bengali: return "শুনুন"
        case .tamil: return "கேளுங்கள்"
        case .telugu: return "వినండి"
        case .marathi: return "ऐका"
        case .gujarati: return "સાંભળો"
        case .kannada: return "ಆಲಿಸಿ"
        case .malayalam: return "കേൾക്കുക"
        case .punjabi: return "ਸੁਣੋ"
        case .odia: return "ଶୁଣନ୍ତୁ"
        case .urdu: return "سنیں"
        case .assamese: return "শুনক"
        default: return "Listen"
        }
    }

    public var stop: String {
        switch language {
        case .hindi: return "रोकें"
        case .bengali: return "থামুন"
        case .tamil: return "நிறுத்து"
        case .telugu: return "ఆపండి"
        case .marathi: return "थांबवा"
        case .gujarati: return "રોકો"
        case .kannada: return "ನಿಲ್ಲಿಸಿ"
        case .malayalam: return "നിർത്തുക"
        case .punjabi: return "ਰੋਕੋ"
        case .odia: return "ବନ୍ଦ କରନ୍ତୁ"
        case .urdu: return "روکیں"
        case .assamese: return "ৰখক"
        default: return "Stop"
        }
    }

    public var swipeNext: String {
        switch language {
        case .hindi: return "अगले रील के लिए ऊपर स्वाइप करें"
        case .bengali: return "পরবর্তী রিলের জন্য উপরে সোয়াইপ করুন"
        case .tamil: return "அடுத்த ரீலுக்கு மேலே ஸ்வைப் செய்யவும்"
        case .telugu: return "తదుపరి రీల్ కోసం పైకి స్వైప్ చేయండి"
        case .marathi: return "पुढील रीलसाठी वर स्वाइप करा"
        case .gujarati: return "આગળના રીલ માટે ઉપર સ્વાઇપ કરો"
        case .kannada: return "ಮುಂದಿನ ರೀಲ್‌ಗಾಗಿ ಮೇಲಕ್ಕೆ ಸ್ವೈಪ್ ಮಾಡಿ"
        case .malayalam: return "അടുത്ത റീലിനായി മുകളിലേക്ക് സ്വൈപ്പ് ചെയ്യുക"
        case .punjabi: return "ਅਗਲੀ ਰੀਲ ਲਈ ਉੱਪਰ ਸਵਾਈਪ ਕਰੋ"
        case .odia: return "ପରବର୍ତ୍ତୀ ରିଲ୍ ପାଇଁ ଉପରକୁ ସ୍ୱାଇପ୍ କରନ୍ତୁ"
        case .urdu: return "اگلی ریل کے لیے اوپر سوائپ کریں"
        default: return "Swipe up for next"
        }
    }

    public var privateBadge: String {
        switch language {
        case .hindi: return "सिर्फ़ इस डिवाइस पर सुरक्षित"
        case .bengali: return "শুধুমাত্র এই ডিভাইসে সংরক্ষিত"
        case .tamil: return "இந்த சாதனத்தில் மட்டும் சேமிக்கப்படும்"
        case .telugu: return "ఈ పరికరంలో మాత్రమే భద్రపరచబడింది"
        case .marathi: return "फक्त या डिव्हाइसवर सुरक्षित"
        case .gujarati: return "માત્ર આ ડિવાઇસ પર સુરক্ষિત"
        case .urdu: return "صرف اس ڈیوائس پر محفوظ"
        default: return "Private to this device · Saved locally"
        }
    }

    public func greeting(name: String) -> String {
        switch language {
        case .hindi: return "नमस्ते, \(name) 👋"
        case .bengali: return "নমস্কার, \(name) 👋"
        case .tamil: return "வணக்கம், \(name) 👋"
        case .telugu: return "నమస్కారం, \(name) 👋"
        case .marathi: return "नमस्कार, \(name) 👋"
        case .gujarati: return "નમસ્તે, \(name) 👋"
        case .kannada: return "ನಮಸ್ಕಾರ, \(name) 👋"
        case .malayalam: return "നമസ്കാരം, \(name) 👋"
        case .punjabi: return "ਸਤ ਸ੍ਰੀ ਅਕਾਲ, \(name) 👋"
        case .odia: return "ନମସ୍କାର, \(name) 👋"
        case .urdu: return "السلام علیکم, \(name) 👋"
        default: return "Hi, \(name) 👋"
        }
    }

    public var settingsTitle: String {
        switch language {
        case .hindi: return "सेटिंग्स"
        case .bengali: return "সেটিংস"
        case .tamil: return "அமைப்புகள்"
        case .telugu: return "సెట్టింగ్‌లు"
        case .marathi: return "सेटिंग्ज"
        case .gujarati: return "સેટિંગ્સ"
        case .kannada: return "ಸೆಟ್ಟಿಂಗ್‌ಗಳು"
        case .malayalam: return "ക്രമീകരണങ്ങൾ"
        case .punjabi: return "ਸੈਟਿੰਗਾਂ"
        case .odia: return "ସେଟିଂସ୍"
        case .urdu: return "ترتیبات"
        default: return "Settings"
        }
    }

    public var changeButton: String {
        switch language {
        case .hindi: return "बदलें"
        case .bengali: return "পরিবর্তন করুন"
        case .tamil: return "மாற்று"
        case .telugu: return "మార్చు"
        case .marathi: return "बदला"
        case .gujarati: return "બદલો"
        case .kannada: return "ಬದಲಾಯಿಸಿ"
        case .malayalam: return "മാറ്റുക"
        case .punjabi: return "ਬਦਲੋ"
        case .odia: return "ବଦଳାନ୍ତୁ"
        case .urdu: return "تبدیل کریں"
        default: return "Change"
        }
    }

    public var myLocalProfile: String {
        switch language {
        case .hindi: return "मेरी स्थानीय प्रोफ़ाइल"
        case .bengali: return "আমার লোকাল প্রোফাইল"
        case .tamil: return "எனது உள்ளூர் சுயவிவரம்"
        case .telugu: return "నా లోకల్ ప్రొఫైల్"
        case .marathi: return "माझे स्थानिक प्रोफाइल"
        case .gujarati: return "મારી સ્થાનિક પ્રોફાઇલ"
        case .kannada: return "ನನ್ನ ಸ್ಥಳೀಯ ಪ್ರೊಫೈಲ್"
        case .malayalam: return "എന്റെ പ്രാദേശിക പ്രൊഫൈൽ"
        case .punjabi: return "ਮੇਰਾ ਲੋਕਲ ਪ੍ਰੋਫਾਈਲ"
        case .odia: return "ମୋର ସ୍ଥାନୀୟ ପ୍ରୋଫାଇଲ୍"
        case .urdu: return "میرا مقامی پروفائل"
        default: return "My Local Profile"
        }
    }

    public var appearanceTitle: String {
        switch language {
        case .hindi: return "थीम / दिखावट"
        case .bengali: return "থিম / চেহারা"
        case .tamil: return "தோற்றம்"
        case .telugu: return "రూపం"
        case .marathi: return "दिसणे / थीम"
        case .gujarati: return "દેખાવ / થીમ"
        case .kannada: return "ನೋಟ"
        case .malayalam: return "രൂപം"
        case .punjabi: return "ਦਿੱਖ"
        case .odia: return "ଥିମ୍"
        case .urdu: return "ظاہری شکل"
        default: return "Appearance"
        }
    }

    public var soundAndHapticsTitle: String {
        switch language {
        case .hindi: return "ध्वनि और हैप्टिक्स"
        case .bengali: return "শব্দ ও হ্যাপটিক্স"
        case .tamil: return "ஒலி & அதிர்வு"
        case .telugu: return "ధ్వని & హాప్టిక్స్"
        case .marathi: return "आवाज आणि हॅप्टिक्स"
        case .gujarati: return "અવાજ અને હેપ્ટિક્સ"
        case .urdu: return "آواز اور ہیپٹکس"
        default: return "Sound & Haptics"
        }
    }

    public var learnTitle: String {
        switch language {
        case .hindi: return "सीखें (LEARN)"
        case .bengali: return "শিখুন (LEARN)"
        case .tamil: return "கற்க (LEARN)"
        case .telugu: return "నేర్చుకోండి (LEARN)"
        case .marathi: return "शिका (LEARN)"
        case .gujarati: return "શીખો (LEARN)"
        case .kannada: return "ಕಲಿಯಿರಿ (LEARN)"
        case .malayalam: return "പഠിക്കുക (LEARN)"
        case .punjabi: return "ਸਿੱਖੋ (LEARN)"
        case .odia: return "ଶିଖନ୍ତୁ (LEARN)"
        case .urdu: return "سیکھیں (LEARN)"
        default: return "LEARN"
        }
    }

    public var storiesTitle: String {
        switch language {
        case .hindi: return "कहानियाँ (STORIES)"
        case .bengali: return "গল্প (STORIES)"
        case .tamil: return "கதைகள் (STORIES)"
        case .telugu: return "కథలు (STORIES)"
        case .marathi: return "गोष्टी (STORIES)"
        case .gujarati: return "વાર્તાઓ (STORIES)"
        case .kannada: return "ಕಥೆಗಳು (STORIES)"
        case .malayalam: return "കഥകൾ (STORIES)"
        case .punjabi: return "ਕਹਾਣੀਆਂ (STORIES)"
        case .odia: return "ଗଳ୍ପ (STORIES)"
        case .urdu: return "کہانیاں (STORIES)"
        default: return "STORIES"
        }
    }

    public var myBudgetTitle: String {
        switch language {
        case .hindi: return "मेरा बजट"
        case .bengali: return "আমার বাজেট"
        case .tamil: return "எனது பட்ஜெட்"
        case .telugu: return "నా బడ్జెట్"
        case .marathi: return "माझे बजेट"
        case .gujarati: return "મારું બજેટ"
        case .kannada: return "ನನ್ನ ಬಜೆಟ್"
        case .malayalam: return "എന്റെ ബജറ്റ്"
        case .punjabi: return "ਮੇਰਾ ਬਜਟ"
        case .odia: return "ମୋର ବଜେଟ୍"
        case .urdu: return "میرا بجٹ"
        default: return "MY BUDGET"
        }
    }

    public var moneyLeftThisMonth: String {
        switch language {
        case .hindi: return "इस महीने बचा हुआ पैसा"
        case .bengali: return "এই মাসে বাকি টাকা"
        case .tamil: return "இந்த மாதம் மீதமுள்ள பணம்"
        case .telugu: return "ఈ నెల మిగిలిన డబ్బు"
        case .marathi: return "या महिन्यात उरलेले पैसे"
        case .gujarati: return "આ મહિને બાકી રહેલા પૈસા"
        case .kannada: return "ಈ ತಿಂಗಳು ಉಳಿದ ಹಣ"
        case .malayalam: return "ഈ മാസം ബാക്കിയുള്ള തുക"
        case .punjabi: return "ਇਸ ਮਹੀਨੇ ਬਚੇ ਪੈਸੇ"
        case .odia: return "ଏହି ମାସରେ ବାକି ଟଙ୍କା"
        case .urdu: return "اس مہینے باقی رقم"
        default: return "Money left this month"
        }
    }

    public var addExpense: String {
        switch language {
        case .hindi: return "खर्च जोड़ें"
        case .bengali: return "খরচ যোগ করুন"
        case .tamil: return "செலவு சேர்"
        case .telugu: return "ఖర్చు జోడించండి"
        case .marathi: return "खर्च जोडा"
        case .gujarati: return "ખર્ચ ઉમેરો"
        case .kannada: return "ಖರ್ಚು ಸೇರಿಸಿ"
        case .malayalam: return "ചെലവ് ചേർക്കുക"
        case .punjabi: return "ਖਰਚਾ ਜੋੜੋ"
        case .odia: return "ଖର୍ଚ୍ଚ ଯୋଡ଼ନ୍ତୁ"
        case .urdu: return "خرچ شامل کریں"
        default: return "Add Expense"
        }
    }

    public var canIAffordIt: String {
        switch language {
        case .hindi: return "क्या मैं खरीद सकता हूँ?"
        case .bengali: return "আমি কি এটি কিনতে পারি?"
        case .tamil: return "இதை வாங்க முடியுமா?"
        case .telugu: return "నేను దీన్ని కొనగలనా?"
        case .marathi: return "मी हे घेऊ शकतो का?"
        case .gujarati: return "શું હું ખરીદી શકું?"
        case .urdu: return "کیا میں خرید سکتا ہوں؟"
        default: return "Can I afford it?"
        }
    }

    public var spendingOverview: String {
        switch language {
        case .hindi: return "खर्च का विवरण"
        case .bengali: return "ব্যয়ের বিবরণ"
        case .tamil: return "செலவு சுருக்கம்"
        case .telugu: return "ఖర్చుల వివరాలు"
        case .marathi: return "खर्चाचा आढावा"
        case .gujarati: return "ખર્ચની વિગત"
        case .urdu: return "اخراجات کا جائزہ"
        default: return "Spending Overview"
        }
    }

    public var recentExpenses: String {
        switch language {
        case .hindi: return "हाल के खर्च"
        case .bengali: return "সাম্প্রতিক খরচ"
        case .tamil: return "சமீபத்திய செலவுகள்"
        case .telugu: return "ఇటీవలి ఖర్చులు"
        case .marathi: return "अलीकडील खर्च"
        case .gujarati: return "તાજેતરના ખર્ચ"
        case .urdu: return "حالیہ اخراجات"
        default: return "Recent Expenses"
        }
    }

    public var quickAccess: String {
        switch language {
        case .hindi: return "त्वरित पहुँच"
        case .bengali: return "দ্রুত প্রবেশ"
        case .tamil: return "விரைவு அணுகல்"
        case .telugu: return "త్వరిత యాక్సెస్"
        case .marathi: return "त्वरित प्रवेश"
        case .gujarati: return "ઝડપી ઍક્સેસ"
        case .urdu: return "فوری رسائی"
        default: return "Quick Access"
        }
    }

    public var toolkitEyebrow: String {
        switch language {
        case .hindi: return "आपके वित्तीय उपकरण"
        case .bengali: return "আপনার আর্থিক টুলকিট"
        case .tamil: return "உங்கள் நிதி கருவிகள்"
        case .telugu: return "మీ ఆర్థిక సాధనాలు"
        case .marathi: return "तुमचे आर्थिक साधने"
        case .gujarati: return "તમારા નાણાકીય સાધનો"
        case .urdu: return "آپ کے مالی اوزار"
        default: return "Your Financial Toolkit"
        }
    }

    public var budgetSubtitle: String {
        switch language {
        case .hindi: return "बजट और खर्च"
        case .bengali: return "বাজেট ও খরচ"
        case .tamil: return "பட்ஜெட் & செலவுகள்"
        case .telugu: return "బడ్జెట్ & ఖర్చులు"
        case .marathi: return "बजेट आणि खर्च"
        case .gujarati: return "બજેટ અને ખર્ચ"
        case .urdu: return "بجٹ اور اخراجات"
        default: return "Budget & Expenses"
        }
    }

    public var reelsSubtitle: String {
        switch language {
        case .hindi: return "रील्स और ऑडियो"
        case .bengali: return "রিলস ও অডিও"
        case .tamil: return "ரீல்ஸ் & ஆடியோ"
        case .telugu: return "రీల్స్ & ఆడియో"
        case .marathi: return "रील्स आणि ऑडिओ"
        case .gujarati: return "રીલ્સ અને ઓડિયો"
        case .urdu: return "ریلز اور آڈیو"
        default: return "Reels & Audio"
        }
    }

    public var storiesSubtitle: String {
        switch language {
        case .hindi: return "इंटरैक्टिव कहानियाँ"
        case .bengali: return "ইন্টারেক্টিভ গল্প"
        case .tamil: return "கதைகள்"
        case .telugu: return "కథలు"
        case .marathi: return "इंटरअ‍ॅक्टिव्ह गोष्टी"
        case .gujarati: return "વાર્તાઓ"
        case .urdu: return "کہانیاں"
        default: return "Branching Narratives"
        }
    }

    public var finalReportTitle: String {
        switch language {
        case .hindi: return "अंतिम रिपोर्ट"
        case .bengali: return "চূড়ান্ত রিপোর্ট"
        case .tamil: return "இறுதி அறிக்கை"
        case .telugu: return "తుది నివేదిక"
        case .marathi: return "अंतिम अहवाल"
        case .gujarati: return "અંતિમ અહેવાલ"
        case .urdu: return "حتمی رپورٹ"
        default: return "FINAL REPORT"
        }
    }

    public var reportSubtitle: String {
        switch language {
        case .hindi: return "चार्ट और समीक्षा"
        case .bengali: return "চার্ট ও পর্যালোচনা"
        case .tamil: return "வரைபடங்கள்"
        case .telugu: return "చార్ట్‌లు"
        case .marathi: return "तक्ते आणि आढावा"
        case .gujarati: return "ચાર્ટ અને સમીક્ષા"
        case .urdu: return "چارٹ اور جائزہ"
        default: return "Charts & Reflection"
        }
    }

    public var performanceTitle: String {
        switch language {
        case .hindi: return "प्रदर्शन"
        case .bengali: return "পারফরম্যান্স"
        case .tamil: return "செயல்திறன்"
        case .telugu: return "పనితీరు"
        case .marathi: return "कामगिरी"
        case .gujarati: return "પ્રદર્શન"
        case .urdu: return "کارکردگی"
        default: return "PERFORMANCE"
        }
    }

    public var performanceSubtitle: String {
        switch language {
        case .hindi: return "स्कोर और बैज"
        case .bengali: return "স্কোর ও ব্যাজ"
        case .tamil: return "மதிப்பெண் & பேட்ஜ்கள்"
        case .telugu: return "స్కోర్లు & బ్యాడ్జ్‌లు"
        case .marathi: return "गुण आणि बॅजेस"
        case .gujarati: return "સ્કોર અને બેજ"
        case .urdu: return "اسکور اور بیجز"
        default: return "Scores, Badges & Evaluation"
        }
    }

    public var moreSectionTitle: String {
        switch language {
        case .hindi: return "दैनिक प्रश्न, लक्ष्य और सुझाव"
        case .bengali: return "দৈনিক প্রশ্ন, লক্ষ্য ও পরামর্শ"
        case .tamil: return "இலக்குகள் & ஆலோசனைகள்"
        case .telugu: return "లక్ష్యాలు & సూచనలు"
        case .marathi: return "दैनंदिन प्रश्न आणि उद्दिष्टे"
        case .gujarati: return "લક્ષ્યો અને સૂચનો"
        case .urdu: return "روزانہ سوالات اور اہداف"
        default: return "Daily Prompt, Goals & Insights"
        }
    }
}

/// Manages the user's preferred Indian language privately on the local device.
@MainActor
@Observable
public final class LanguageManager {
    public enum Keys {
        public static let selectedLanguage = "moneyverse.appLanguage.v1"
    }

    public var selectedLanguage: AppLanguage {
        didSet {
            userDefaults.set(selectedLanguage.rawValue, forKey: Keys.selectedLanguage)
        }
    }

    public var copy: LocalizedCopy {
        LocalizedCopy(selectedLanguage)
    }

    private let userDefaults: UserDefaults

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        if let raw = userDefaults.string(forKey: Keys.selectedLanguage),
           let saved = AppLanguage(rawValue: raw) {
            self.selectedLanguage = saved
        } else {
            self.selectedLanguage = .english
        }
    }
}

/// Searchable modal picker displaying English + all 22 Eighth Schedule Indian languages.
public struct LanguagePickerSheet: View {
    @Bindable var languageManager: LanguageManager
    @State private var searchText = ""
    @Environment(\.dismiss) private var dismiss

    public init(languageManager: LanguageManager) {
        self.languageManager = languageManager
    }

    private var filteredLanguages: [AppLanguage] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return AppLanguage.allCases }
        return AppLanguage.allCases.filter {
            $0.englishName.lowercased().contains(query) || $0.nativeName.lowercased().contains(query)
        }
    }

    public var body: some View {
        NavigationStack {
            List(filteredLanguages) { lang in
                Button {
                    languageManager.selectedLanguage = lang
                    dismiss()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(lang.nativeName)
                                .font(.body.weight(.semibold))
                                .foregroundStyle(SemanticColors.textPrimary)
                            Text(lang.englishName)
                                .font(.caption)
                                .foregroundStyle(SemanticColors.textSecondary)
                        }
                        Spacer()
                        if languageManager.selectedLanguage == lang {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(SemanticColors.accent)
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search 22 Indian languages")
            .navigationTitle("Language / भाषा")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
