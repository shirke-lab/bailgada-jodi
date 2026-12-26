package com.bailgada.doctor;

import com.bailgada.user.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/**
 * डॉक्टर सल्ले तयार करणे व यादी. मालक सल्ले वाचू शकतात.
 */
@Service
public class DoctorService {

    private final DoctorAdviceRepository adviceRepository;
    private final UserRepository userRepository;

    public DoctorService(DoctorAdviceRepository adviceRepository, UserRepository userRepository) {
        this.adviceRepository = adviceRepository;
        this.userRepository = userRepository;
    }

    /** डॉक्टर नवीन सल्ला प्रकाशित करतो. */
    @Transactional
    public DoctorDtos.AdviceView create(Long doctorUserId, DoctorDtos.AdviceRequest req) {
        DoctorAdvice advice = new DoctorAdvice();
        advice.setDoctorUserId(doctorUserId);
        advice.setTitle(req.title());
        advice.setBody(req.body());
        adviceRepository.save(advice);
        return toView(advice);
    }

    @Transactional(readOnly = true)
    public List<DoctorDtos.AdviceView> list() {
        return adviceRepository.findAllByOrderByCreatedAtDesc().stream().map(this::toView).toList();
    }

    private DoctorDtos.AdviceView toView(DoctorAdvice a) {
        String doctorName = userRepository.findById(a.getDoctorUserId())
                .map(u -> u.getFullName() == null ? "डॉक्टर" : u.getFullName())
                .orElse("डॉक्टर");
        return new DoctorDtos.AdviceView(
                a.getId(), a.getTitle(), a.getBody(), doctorName,
                a.getCreatedAt() == null ? null : a.getCreatedAt().toString());
    }
}
