package com.bailgada.matching;

import jakarta.persistence.*;

import java.time.Instant;

/**
 * एका बैलाकडून दुसऱ्याकडे केलेला पसंत/नापसंत स्वाइप.
 */
@Entity
@Table(name = "swipes")
public class Swipe {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "from_bull_id", nullable = false)
    private Long fromBullId;

    @Column(name = "to_bull_id", nullable = false)
    private Long toBullId;

    @Column(nullable = false)
    private boolean liked;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    public Long getId() { return id; }
    public Long getFromBullId() { return fromBullId; }
    public void setFromBullId(Long fromBullId) { this.fromBullId = fromBullId; }
    public Long getToBullId() { return toBullId; }
    public void setToBullId(Long toBullId) { this.toBullId = toBullId; }
    public boolean isLiked() { return liked; }
    public void setLiked(boolean liked) { this.liked = liked; }
    public Instant getCreatedAt() { return createdAt; }
}
