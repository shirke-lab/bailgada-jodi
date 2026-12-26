package com.bailgada.publicapi;

import com.bailgada.admin.Announcement;
import com.bailgada.admin.AnnouncementRepository;
import com.bailgada.admin.Competition;
import com.bailgada.admin.CompetitionRepository;
import com.bailgada.common.ApiResponse;
import com.bailgada.doctor.DoctorDtos;
import com.bailgada.doctor.DoctorService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * सार्वजनिक एंडपॉइंट — प्रायव्हसी पॉलिसी, स्पर्धा, घोषणा, डॉक्टर सल्ले, भाषा, अपडेट.
 */
@RestController
@RequestMapping("/api/public")
public class PublicController {

    private final CompetitionRepository competitionRepository;
    private final AnnouncementRepository announcementRepository;
    private final DoctorService doctorService;

    public PublicController(CompetitionRepository competitionRepository,
                            AnnouncementRepository announcementRepository,
                            DoctorService doctorService) {
        this.competitionRepository = competitionRepository;
        this.announcementRepository = announcementRepository;
        this.doctorService = doctorService;
    }

    @Value("${app.update.android.latest-version:1.0.0}")
    private String latestVersion;

    @Value("${app.update.android.min-version:1.0.0}")
    private String minVersion;

    @Value("${app.update.android.url:}")
    private String updateUrl;

    @Value("${app.update.android.notes:}")
    private String updateNotes;

    public record LanguageDto(String code, String label) {
    }

    /** समर्थित भाषा (सुरुवातीला निवड + सेटिंग्जमधून बदल). */
    @GetMapping("/languages")
    public ApiResponse<List<LanguageDto>> languages() {
        return ApiResponse.ok(List.of(
                new LanguageDto("mr", "मराठी"),
                new LanguageDto("hi", "हिंदी"),
                new LanguageDto("en", "English"),
                new LanguageDto("ta", "தமிழ்"),
                new LanguageDto("te", "తెలుగు"),
                new LanguageDto("kn", "ಕನ್ನಡ"),
                new LanguageDto("gu", "ગુજરાતી"),
                new LanguageDto("bn", "বাংলা"),
                new LanguageDto("pa", "ਪੰਜਾਬੀ"),
                new LanguageDto("ml", "മലയാളം")));
    }

    @GetMapping("/competitions")
    public ApiResponse<List<Competition>> competitions() {
        return ApiResponse.ok(competitionRepository.findAllByOrderByEventDateDesc());
    }

    /** घोषणा यादी (मालक ॲपमध्ये पाहू शकतात). */
    @GetMapping("/announcements")
    public ApiResponse<List<Announcement>> announcements() {
        return ApiResponse.ok(announcementRepository.findAllByOrderByCreatedAtDesc());
    }

    /** डॉक्टर सल्ले / आरोग्य टिप्स. */
    @GetMapping("/advice")
    public ApiResponse<List<DoctorDtos.AdviceView>> advice() {
        return ApiResponse.ok(doctorService.list());
    }

    /** ॲप अपडेट तपासणी — जुनी आवृत्ती असल्यास सूचना दाखवण्यासाठी. */
    @GetMapping("/app-update")
    public ApiResponse<AppUpdateInfo> appUpdate() {
        return ApiResponse.ok(new AppUpdateInfo("android", latestVersion, minVersion,
                updateUrl, updateNotes));
    }

    public record AppUpdateInfo(String platform, String latestVersion, String minVersion,
                                String url, String notes) {
    }

    /** प्रायव्हसी पॉलिसी मजकूर (ॲपमध्ये दाखवण्यासाठी). */
    @GetMapping("/privacy-policy")
    public ApiResponse<PrivacyPolicy> privacyPolicy() {
        return ApiResponse.ok(new PrivacyPolicy(
                "प्रायव्हसी पॉलिसी",
                "आम्ही तुमचा मोबाईल नंबर, नाव व पत्ता फक्त जोडीदार शोधण्यासाठी वापरतो. "
                        + "सदस्यता घेण्यापूर्वी इतरांना फक्त फोटो, वय, रंग, बाजू, प्रकार व अंदाजे अंतर दिसते; "
                        + "नाव, नंबर व नेमके ठिकाण दिसत नाही. सदस्यता-नंतर व मालकाच्या संमतीनंतरच क्रमांक दाखवला जातो. "
                        + "तुमचा डेटा तिसऱ्या पक्षाला विकला जात नाही. तुमचे फोटो व माहिती सुरक्षित सर्व्हरवर ठेवली जाते. "
                        + "तुम्ही कधीही तुमचे खाते व सर्व डेटा हटवू शकता (सेटिंग्ज → खाते हटवा). "
                        + "OTP साठी नोंदवलेला क्रमांक फक्त पडताळणीसाठी वापरला जातो.",
                "https://www.trae.cn/"));
    }

    /** नियम व अटी (ॲपमध्ये दाखवण्यासाठी). */
    @GetMapping("/terms")
    public ApiResponse<PrivacyPolicy> terms() {
        return ApiResponse.ok(new PrivacyPolicy(
                "नियम व अटी",
                "१. हे ॲप फक्त बैलांची जोडीदार-शोधासाठी आहे; सट्टा, पैज किंवा प्राण्यांवरील क्रूरता अजिबात निषिद्ध. "
                        + "२. नोंदणी करताना दिलेली माहिती खरी असावी; खोटी माहिती आढळल्यास खाते ब्लॉक केले जाईल. "
                        + "३. अनुचित फोटो, गैरवर्तन किंवा फसवणूक आढळल्यास ॲपमधून तक्रार नोंदवा; "
                        + "असे खाते कायमचे बंद केले जाईल. "
                        + "४. संपर्क क्रमांक फक्त सदस्यता-नंतर व मालकाच्या संमतीनंतरच दिसतो. "
                        + "५. खरेदी-विक्री फक्त माहिती-देवाणघेवाण आहे; ॲपमधून बैलाचे पैसे घेतले जात नाहीत व ॲप कोणत्याही व्यवहाराची हमी देत नाही. "
                        + "६. सदस्यता शुल्क Google Play मार्फत घेतले जाते व ते परतावण्यायोग्य नाही (कायद्यानुसार अपवाद वगळून). "
                        + "७. ॲपचा वापर करणे म्हणजे हे नियम व प्रायव्हसी पॉलिसी मान्य करणे होय.",
                "https://www.trae.cn/"));
    }

    public record PrivacyPolicy(String title, String body, String contactUrl) {
    }
}
