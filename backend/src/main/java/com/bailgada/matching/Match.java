package com.bailgada.matching;

import jakarta.persistence.*;

import java.time.Instant;

/**
 * जोडी जमली — दोघांनी एकमेकांना पसंत केले.
 */
@Entity
@Table(name = "matches")
public class Match {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "bull_a_id", nullable = false)
    private Long bullAId;

    @Column(name = "bull_b_id", nullable = false)
    private Long bullBId;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    public Long getId() { return id; }
    public Long getBullAId() { return bullAId; }
    public void setBullAId(Long bullAId) { this.bullAId = bullAId; }
    public Long getBullBId() { return bullBId; }
    public void setBullBId(Long bullBId) { this.bullBId = bullBId; }
    public Instant getCreatedAt() { return createdAt; }
}
