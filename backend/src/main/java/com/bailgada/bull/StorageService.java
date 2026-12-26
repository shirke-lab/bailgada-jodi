package com.bailgada.bull;

import com.bailgada.common.BusinessException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Set;
import java.util.UUID;

/**
 * फोटो फाइल-स्टोरेज. DB मध्ये फक्त सापेक्ष लिंक साठवली जाते.
 */
@Service
public class StorageService {

    private static final Set<String> ALLOWED = Set.of("image/jpeg", "image/png", "image/webp");

    @Value("${app.storage.root-dir}")
    private String rootDir;

    @Value("${app.storage.public-base-url}")
    private String publicBaseUrl;

    /** इमेज साठवून सापेक्ष पाथ परत करते (उदा. bulls/uuid.jpg). */
    public String saveImage(MultipartFile file, String subDir) {
        if (file == null || file.isEmpty()) {
            throw new BusinessException("फोटो रिकामा आहे");
        }
        String contentType = file.getContentType();
        if (contentType == null || !ALLOWED.contains(contentType)) {
            throw new BusinessException("फक्त JPG, PNG किंवा WEBP फोटो चालतात");
        }
        String ext = switch (contentType) {
            case "image/png" -> ".png";
            case "image/webp" -> ".webp";
            default -> ".jpg";
        };
        try {
            Path dir = Paths.get(rootDir, subDir);
            Files.createDirectories(dir);
            String filename = UUID.randomUUID().toString().replace("-", "") + ext;
            Path target = dir.resolve(filename);
            file.transferTo(target.toAbsolutePath());
            return subDir + "/" + filename;
        } catch (IOException e) {
            throw new BusinessException("फोटो साठवता आला नाही");
        }
    }

    public void delete(String relativePath) {
        try {
            Files.deleteIfExists(Paths.get(rootDir, relativePath));
        } catch (IOException ignored) {
            // फाइल आधीच नाही — दुर्लक्ष
        }
    }

    /** सार्वजनिक URL तयार करणे. */
    public String publicUrl(String relativePath) {
        if (relativePath == null) {
            return null;
        }
        return publicBaseUrl + "/uploads/" + relativePath;
    }
}
