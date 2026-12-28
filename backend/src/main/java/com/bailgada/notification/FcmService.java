package com.bailgada.notification;

import com.google.firebase.FirebaseApp;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.Message;
import com.google.firebase.messaging.Notification;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.lang.Nullable;
import org.springframework.stereotype.Service;

import java.util.Collection;

/**
 * Firebase Cloud Messaging द्वारे पुश नोटिफिकेशन.
 */
@Service
public class FcmService {

    private static final Logger log = LoggerFactory.getLogger(FcmService.class);

    private final FirebaseApp firebaseApp;

    public FcmService(@Nullable FirebaseApp firebaseApp) {
        this.firebaseApp = firebaseApp;
    }

    public void sendToToken(String token, String title, String body) {
        if (firebaseApp == null || token == null || token.isBlank()) {
            log.debug("FCM बंद/टोकन नाही — नोटिफिकेशन वगळले: {}", title);
            return;
        }
        try {
            Message message = Message.builder()
                    .setToken(token)
                    .setNotification(Notification.builder().setTitle(title).setBody(body).build())
                    .build();
            FirebaseMessaging.getInstance(firebaseApp).send(message);
        } catch (Exception e) {
            log.warn("FCM पाठवता आले नाही: {}", e.getMessage());
        }
    }

    /** सर्वांना घोषणा — टोकन यादीवर ब्रॉडकास्ट. */
    public void broadcast(Collection<String> tokens, String title, String body) {
        tokens.stream().filter(t -> t != null && !t.isBlank())
                .forEach(t -> sendToToken(t, title, body));
    }
}
