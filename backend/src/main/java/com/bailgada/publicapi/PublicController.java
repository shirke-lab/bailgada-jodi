package com.bailgada.publicapi;

import com.bailgada.admin.Competition;
import com.bailgada.admin.CompetitionRepository;
import com.bailgada.common.ApiResponse;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * सार्वजनिक एंडपॉइंट — प्रायव्हसी पॉलिसी, स्पर्धा यादी, भाषा.
 */
@RestController
@RequestMapping("/api/public")
public class PublicController {

    private final CompetitionRepository competitionRepository;

    public PublicController(CompetitionRepository competitionRepository) {
        this.competitionRepository = competitionRepository;
    }

    public record LanguageDto(String code, String label) {
    }

    /** समर्थित भाषा (सुरुवातीला निवड + सेटिंग्जमधून बदल). */
    @GetMapping("/languages")
    public ApiResponse<List<LanguageDto>> languages() {
        return ApiResponse.ok(List.of(
                new LanguageDto("mr", "मराठी"),
                new LanguageDto("hi", "हिंदी"),
                new LanguageDto("en", "English"),
                new LanguageDto("bn", "বাংলা"),
                new LanguageDto("ta", "தமிழ்"),
                new LanguageDto("te", "తెలుగు"),
                new LanguageDto("kn", "ಕನ್ನಡ"),
                new LanguageDto("gu", "ગુજરાતી"),
                new LanguageDto("ml", "മലയാളം"),
                new LanguageDto("pa", "ਪੰਜਾਬੀ"),
                new LanguageDto("or", "ଓଡ଼ିଆ")));
    }

    @GetMapping("/competitions")
    public ApiResponse<List<Competition>> competitions() {
        return ApiResponse.ok(competitionRepository.findAllByOrderByEventDateDesc());
    }

    /** प्रायव्हसी पॉलिसी मजकूर (ॲपमध्ये दाखवण्यासाठी). */
    @GetMapping("/privacy-policy")
    public ApiResponse<PrivacyPolicy> privacyPolicy() {
        return ApiResponse.ok(new PrivacyPolicy(
                "प्रायव्हसी पॉलिसी",
                "आम्ही तुमचा मोबाईल नंबर, नाव व पत्ता फक्त जोडीदार शोधण्यासाठी वापरतो. "
                        + "सदस्यता घेण्यापूर्वी इतरांना फक्त फोटो, वय, रंग, बाजू, प्रकार व अंदाजे अंतर दिसते; "
                        + "नाव, नंबर व नेमके ठिकाण दिसत नाही. सदस्यता-नंतर व मालकाच्या संमतीनंतरच क्रमांक दाखवला जातो. "
                        + "तुम्ही कधीही तुमचे खाते व सर्व डेटा हटवू शकता.",
                "https://www.trae.cn/"));
    }

    public record PrivacyPolicy(String title, String body, String contactUrl) {
    }
}
