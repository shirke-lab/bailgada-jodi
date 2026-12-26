package com.bailgada.bull;

import jakarta.persistence.*;

import java.time.Instant;

/**
 * बैलाचा फोटो — फाइल स्टोरेजमध्ये, DB मध्ये फक्त लिंक.
 */
@Entity
@Table(name = "bull_photos")
public class BullPhoto {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "bull_id", nullable = false)
    private Long bullId;

    @Column(name = "file_path", nullable = false, length = 400)
    private String filePath;

    @Column(name = "sort_order", nullable = false)
    private int sortOrder = 0;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    public Long getId() { return id; }
    public Long getBullId() { return bullId; }
    public void setBullId(Long bullId) { this.bullId = bullId; }
    public String getFilePath() { return filePath; }
    public void setFilePath(String filePath) { this.filePath = filePath; }
    public int getSortOrder() { return sortOrder; }
    public void setSortOrder(int sortOrder) { this.sortOrder = sortOrder; }
    public Instant getCreatedAt() { return createdAt; }
}
