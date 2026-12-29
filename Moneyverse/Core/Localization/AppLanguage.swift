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
