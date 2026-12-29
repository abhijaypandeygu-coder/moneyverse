import Foundation

public struct LocalizedReelText: Sendable {
    public let title: String
    public let explanation: String
    public let example: String
    public let takeaway: String
}

/// 100% offline, zero-API localized content dictionary for LEARN Reels.
/// Falls back gracefully to the original English `Lesson` for languages without full prose copy yet.
public enum ReelContentLocalizer {
    public static func realExampleLabel(for language: AppLanguage) -> String {
        switch language {
        case .hindi: return "असली उदाहरण"
        case .bengali: return "বাস্তব উদাহরণ"
        case .tamil: return "நிஜ உதாரணம்"
        case .telugu: return "నిజ ఉదాహరణ"
        case .marathi: return "खरे उदाहरण"
        case .gujarati: return "સાચું ઉદાહરણ"
        case .kannada: return "ನಿಜ ಉದಾಹರಣೆ"
        case .malayalam: return "യഥാർത്ഥ ഉദാഹരണം"
        case .punjabi: return "ਅਸਲੀ ਉਦਾਹਰਣ"
        case .odia: return "ବାସ୍ତବ ଉଦାହରଣ"
        case .urdu: return "حقیقی مثال"
        default: return "REAL EXAMPLE"
        }
    }

    public static func actionLabel(_ key: String, for language: AppLanguage) -> String {
        switch (language, key) {
        case (.hindi, "save"): return "सेव"
        case (.hindi, "saved"): return "सेव्ड"
        case (.hindi, "mark"): return "पूरा"
        case (.hindi, "done"): return "हो गया"
        case (.hindi, "read"): return "पढ़ें"
        case (.hindi, "end"): return "सभी रील्स पूरी हुईं"
        case (.bengali, "save"): return "সেভ"
        case (.bengali, "saved"): return "সেভড"
        case (.bengali, "mark"): return "সম্পন্ন"
        case (.bengali, "done"): return "হয়েছে"
        case (.bengali, "read"): return "পড়ুন"
        case (.bengali, "end"): return "সব রিল শেষ"
        case (.tamil, "save"): return "சேமி"
        case (.tamil, "saved"): return "சேமித்தது"
        case (.tamil, "mark"): return "முடி"
        case (.tamil, "done"): return "முடிந்தது"
        case (.tamil, "read"): return "படி"
        case (.tamil, "end"): return "அனைத்து ரீல்களும் முடிந்தன"
        case (.telugu, "save"): return "సేవ్"
        case (.telugu, "saved"): return "సేవ్ అయింది"
        case (.telugu, "mark"): return "పూర్తి"
        case (.telugu, "done"): return "అయింది"
        case (.telugu, "read"): return "చదవండి"
        case (.marathi, "save"): return "सेव्ह"
        case (.marathi, "saved"): return "सेव्ह केले"
        case (.marathi, "mark"): return "पूर्ण"
        case (.marathi, "done"): return "झाले"
        case (.marathi, "read"): return "वाचा"
        case (.gujarati, "save"): return "સેવ"
        case (.gujarati, "saved"): return "સેવ થયું"
        case (.gujarati, "mark"): return "પૂર્ણ"
        case (.gujarati, "done"): return "થઈ ગયું"
        case (.gujarati, "read"): return "વાંચો"
        case (.urdu, "save"): return "محفوظ"
        case (.urdu, "saved"): return "محفوظ شدہ"
        case (.urdu, "mark"): return "مکمل"
        case (.urdu, "done"): return "ہو گیا"
        case (.urdu, "read"): return "پڑھیں"
        default:
            switch key {
            case "save": return "Save"
            case "saved": return "Saved"
            case "mark": return "Mark"
            case "done": return "Done"
            case "read": return "Read"
            default: return "End of Learn Reels"
            }
        }
    }

    public static func localize(lesson: Lesson, for language: AppLanguage) -> LocalizedReelText {
        if let translated = table[language]?[lesson.id] {
            return translated
        }
        return LocalizedReelText(
            title: lesson.title,
            explanation: lesson.shortExplanation,
            example: lesson.example,
            takeaway: lesson.keyTakeaway
        )
    }

    private static let table: [AppLanguage: [String: LocalizedReelText]] = [
        .hindi: [
            "lesson.phishing_indicators": .init(
                title: "फ़िशिंग और फर्जी चेतावनियों को पहचानें",
                explanation: "स्कैमर्स फर्जी अलर्ट, मिलते-जुलते नाम और जल्दबाज़ी वाले लिंक भेजकर OTP, PIN या पासवर्ड चुराने की कोशिश करते हैं।",
                example: "'2 घंटे में खाता बंद हो जाएगा — अभी लिंक पर क्लिक करें' जैसे मैसेज डर का इस्तेमाल करते हैं।",
                takeaway: "जब भी कोई मैसेज लिंक पर तुरंत क्लिक करने का दबाव बनाए, रुकें और जाँच करें।"
            ),
            "lesson.upi_safety": .init(
                title: "UPI कलेक्ट रिक्वेस्ट और PIN सुरक्षा",
                explanation: "UPI PIN सिर्फ़ पैसे भेजने के लिए होता है। पैसे या रिफंड पाने के लिए कभी PIN डालने की ज़रूरत नहीं होती।",
                example: "DETECT में '₹2,400 कैशबैक' रिक्वेस्ट मंज़ूर करने से आपके खाते से ₹2,400 कट जाते।",
                takeaway: "पैसे प्राप्त करने के लिए कभी भी PIN आवश्यक नहीं होता। धोखाधड़ी पर 1930 पर कॉल करें।"
            ),
            "lesson.independent_verification": .init(
                title: "खुद से सत्यापन करने की आदत",
                explanation: "जब कोई मैसेज संदिग्ध लगे, तो मैसेज में दिए नंबर के बजाय अपने पहले से सेव किए भरोसेमंद नंबर पर कॉल करें।",
                example: "नए नंबर से पैसे माँगने वाले दोस्त के पुराने नंबर पर कॉल करके असली बात जांचें।",
                takeaway: "दावा करने वाले के दिए संपर्क विवरण से कभी भी सत्यापन न करें।"
            ),
            "lesson.compound_interest": .init(
                title: "चक्रवृद्धि ब्याज (Compound Interest) की ताकत",
                explanation: "चक्रवृद्धि ब्याज में आपके मूलधन और पहले मिल चुके ब्याज — दोनों पर ब्याज मिलता है।",
                example: "₹10,000 पर 10% वार्षिक चक्रवृद्धि ब्याज से 2 साल में ₹12,100 बनते हैं (साधारण ब्याज में ₹12,000)।",
                takeaway: "समय और नियमित बचत चक्रवृद्धि के सबसे बड़े साथी हैं।"
            ),
            "lesson.inflation_purchasing_power": .init(
                title: "महंगाई और वास्तविक क्रय शक्ति",
                explanation: "महंगाई समय के साथ सामान की कीमत बढ़ाती है, जिससे उतने ही पैसों से कम सामान खरीदा जा सकता है।",
                example: "6% महंगाई में 4% ब्याज मिलने पर भी आपकी असली क्रय शक्ति 5 साल में घट जाती है।",
                takeaway: "हमेशा कुल राशि नहीं, बल्कि महंगाई के बाद की असली कीमत देखें।"
            ),
            "lesson.opportunity_cost": .init(
                title: "अवसर लागत (Opportunity Cost)",
                explanation: "हर फ़ैसला सीमित पैसे या समय लेता है, यानी आप उसका दूसरा सबसे अच्छा उपयोग छोड़ देते हैं।",
                example: "आज ₹1,500 खर्च करने से तुरंत खुशी मिलती है, लेकिन बचत और भविष्य की ग्रोथ कम होती है।",
                takeaway: "हर चुनाव की एक कीमत होती है — जानें कि आप क्या पा रहे हैं और क्या छोड़ रहे हैं।"
            ),
            "lesson.delayed_consequences": .init(
                title: "तुरंत बनाम बाद के परिणाम",
                explanation: "कुछ वित्तीय फ़ैसले अभी छोटे लगते हैं, पर हफ़्तों या सालों बाद बड़ा दबाव बन जाते हैं।",
                example: "कम बचत या छोटा कर्ज़ आगे के हर आपातकाल को और कठिन बना देता है।",
                takeaway: "आज के फ़ैसले से एक कदम आगे सोचें।"
            )
        ],
        .marathi: [
            "lesson.phishing_indicators": .init(
                title: "फिशिंग आणि बनावट संदेश ओळखा",
                explanation: "स्कॅमर्स खोटे अलर्ट व तातडीच्या लिंक पाठवून OTP, PIN किंवा पासवर्ड चोरण्याचा प्रयत्न करतात.",
                example: "'२ तासांत खाते बंद होईल — येथे क्लिक करा' असे संदेश भीती निर्माण करतात.",
                takeaway: "तातडीने लिंकवर क्लिक करण्यास सांगणारा कोणताही संदेश थांबून तपासा."
            ),
            "lesson.upi_safety": .init(
                title: "UPI पिन सुरक्षा",
                explanation: "UPI PIN फक्त पैसे पाठवण्यासाठी वापरला जातो. पैसे किंवा रिफंड मिळवण्यासाठी पिन लागत नाही.",
                example: "बनावट कॅशबॅक रिक्वेस्ट मंजूर केल्यास पैसे खात्यातून वजा होतात.",
                takeaway: "पैसे मिळवण्यासाठी कधीही पिन टाकू नका."
            ),
            "lesson.compound_interest": .init(
                title: "चक्रवाढ व्याजाची ताकद",
                explanation: "चक्रवाढ व्याजामध्ये मूळ रक्कम आणि आधीचे व्याज या दोन्हीवर व्याज मिळते.",
                example: "₹10,000 वर 10% दराने 2 वर्षांत ₹12,100 होतात.",
                takeaway: "वेळ आणि सातत्य हे संपत्ती वाढीचे मोठे घटक आहेत."
            )
        ],
        .gujarati: [
            "lesson.phishing_indicators": .init(
                title: "ફિશિંગ અને નકલી મેસેજ ઓળખો",
                explanation: "સ્કેમર્સ નકલી અલર્ટ અને તાત્કાલિક લિંક મોકલીને OTP અથવા PIN ચોરી લેવાનો પ્રયાસ કરે છે.",
                example: "'2 કલાકમાં ખાતું બંધ થઈ જશે — લિંક પર ક્લિક કરો' જેવા મેસેજ ડર ઊભો કરે છે.",
                takeaway: "કોઈપણ તાત્કાલિક લિંક પર ક્લિક કરતા પહેલા અટકો અને ચકાસો."
            ),
            "lesson.upi_safety": .init(
                title: "UPI PIN સુરક્ષા",
                explanation: "UPI PIN ફક્ત પૈસા મોકલવા માટે હોય છે. પૈસા મેળવવા માટે ક્યારેય PIN ની જરૂર નથી.",
                example: "નકલી કેશબેક વિનંતી સ્વીકારવાથી તમારા ખાતામાંથી પૈસા કપાઈ જાય છે.",
                takeaway: "પૈસા મેળવવા માટે ક્યારેય PIN નાખશો નહીં."
            )
        ],
        .bengali: [
            "lesson.phishing_indicators": .init(
                title: "ফিশিং ও ভুয়া বার্তা চিনুন",
                explanation: "প্রতারকরা ভুয়া অ্যালার্ট ও জরুরি লিংক পাঠিয়ে OTP, PIN বা পাসওয়ার্ড চুরির চেষ্টা করে।",
                example: "'২ ঘণ্টায় অ্যাকাউন্ট বন্ধ হয়ে যাবে — লিংকে ক্লিক করুন' ধরনের মেসেজ ভয় দেখায়।",
                takeaway: "জরুরি লিংকে ক্লিক করার আগে থামুন এবং যাচাই করুন।"
            ),
            "lesson.upi_safety": .init(
                title: "UPI PIN নিরাপত্তা",
                explanation: "UPI PIN কেবল টাকা পাঠানোর জন্য। টাকা বা রিফান্ড পেতে কখনো PIN লাগে না।",
                example: "ভুয়া ক্যাশব্যাক রিকোয়েস্ট অনুমোদন করলে আপনার অ্যাকাউন্ট থেকে টাকা কেটে যাবে।",
                takeaway: "টাকা গ্রহণ করতে কখনো PIN দেবেন না।"
            )
        ],
        .tamil: [
            "lesson.phishing_indicators": .init(
                title: "மோசடி செய்திகளை கண்டறிதல்",
                explanation: "மோசடிக்காரர்கள் அவசர எச்சரிக்கைகள் மற்றும் போலியான இணைப்புகள் மூலம் OTP அல்லது PIN திருட முயல்வார்கள்.",
                example: "'2 மணி நேரத்தில் கணக்கு முடக்கப்படும்' என்ற செய்திகள் பயத்தை உருவாக்குகின்றன.",
                takeaway: "அவசர இணைப்பை கிளிக் செய்யும் முன் நிறுத்தி சரிபார்க்கவும்."
            ),
            "lesson.upi_safety": .init(
                title: "UPI PIN பாதுகாப்பு",
                explanation: "UPI PIN பணம் அனுப்ப மட்டுமே. பணம் பெற ஒருபோதும் PIN தேவையில்லை.",
                example: "போலி கேஷ்பேக் கோரிக்கையை ஏற்றால் உங்கள் கணக்கிலிருந்து பணம் கழிக்கப்படும்.",
                takeaway: "பணம் பெற எப்போதும் PIN உள்ளிட வேண்டாம்."
            )
        ],
        .telugu: [
            "lesson.phishing_indicators": .init(
                title: "ఫిషింగ్ & నకిలీ సందేశాలను గుర్తించండి",
                explanation: "మోసగాళ్ళు నకిలీ అలర్ట్‌లు మరియు లింక్‌ల ద్వారా OTP లేదా PIN దొంగిలించడానికి ప్రయత్నిస్తారు.",
                example: "'2 గంటల్లో ఖాతా బ్లాక్ అవుతుంది' వంటి సందేశాలు భయాన్ని సృష్టిస్తాయి.",
                takeaway: "అత్యవసర లింక్‌ను క్లిక్ చేసే ముందు ఆగి తనిఖీ చేయండి."
            ),
            "lesson.upi_safety": .init(
                title: "UPI PIN భద్రత",
                explanation: "UPI PIN డబ్బు పంపడానికి మాత్రమే. డబ్బు స్వీకరించడానికి PIN అవసరం లేదు.",
                example: "నకిలీ క్యాష్‌బ్యాక్ రిక్వెస్ట్‌ను ఆమోదిస్తే మీ ఖాతా నుండి డబ్బు పోతుంది.",
                takeaway: "డబ్బు అందుకోవడానికి ఎప్పుడూ PIN నమోదు చేయకండి."
            )
        ],
        .urdu: [
            "lesson.phishing_indicators": .init(
                title: "فشنگ اور جعلی پیغامات پہچانیں",
                explanation: "دھوکے باز جعلی الرٹس اور فوری لنکس بھیج کر OTP، PIN یا پاس ورڈ چرانے کی کوشش کرتے ہیں۔",
                example: "'2 گھنٹے میں اکاؤنٹ بند ہو جائے گا' جیسے پیغامات خوف پیدا کرتے ہیں۔",
                takeaway: "فوری لنک پر کلک کرنے سے پہلے رکیں اور تصدیق کریں۔"
            ),
            "lesson.upi_safety": .init(
                title: "UPI پن حفاظت",
                explanation: "UPI پن صرف رقم بھیجنے کے لیے ہے۔ رقم وصول کرنے کے لیے پن کبھی درکار نہیں ہوتا۔",
                example: "جعلی کیش بیک درخواست منظور کرنے سے رقم آپ کے اکاؤنٹ سے کٹ جائے گی۔",
                takeaway: "رقم حاصل کرنے کے لیے کبھی پن درج نہ کریں۔"
            )
        ]
    ]
}
