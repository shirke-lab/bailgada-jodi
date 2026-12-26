package com.bailgada.bull;

import jakarta.persistence.*;

import java.time.Instant;

/**
 * बैल. वजन व जात ठेवली जात नाही. ठिकाण अंदाजे (approx) स्वरूपात.
 */
@Entity
@Table(name = "bulls")
public class Bull {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "owner_user_id", nullable = false)
    private Long ownerUserId;

    @Column(nullable = false, length = 120)
    private String name;

    @Column(nullable = false)
    private int age;

    @Column(length = 60)
    private String color;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 10)
    private Side side;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private BullType type;

    @Column(length = 120)
    private String district;

    @Column(length = 120)
    private String taluka;

    @Column(length = 120)
    private String village;

    @Column(name = "approx_lat")
    private Double approxLat;

    @Column(name = "approx_lng")
    private Double approxLng;

    @Column(name = "show_number", nullable = false)
    private boolean showNumber = false;

    @Column(nullable = false)
    private boolean active = true;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    @PreUpdate
    void onUpdate() {
        this.updatedAt = Instant.now();
    }

    public Long getId() { return id; }
    public Long getOwnerUserId() { return ownerUserId; }
    public void setOwnerUserId(Long ownerUserId) { this.ownerUserId = ownerUserId; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public int getAge() { return age; }
    public void setAge(int age) { this.age = age; }
    public String getColor() { return color; }
    public void setColor(String color) { this.color = color; }
    public Side getSide() { return side; }
    public void setSide(Side side) { this.side = side; }
    public BullType getType() { return type; }
    public void setType(BullType type) { this.type = type; }
    public String getDistrict() { return district; }
    public void setDistrict(String district) { this.district = district; }
    public String getTaluka() { return taluka; }
    public void setTaluka(String taluka) { this.taluka = taluka; }
    public String getVillage() { return village; }
    public void setVillage(String village) { this.village = village; }
    public Double getApproxLat() { return approxLat; }
    public void setApproxLat(Double approxLat) { this.approxLat = approxLat; }
    public Double getApproxLng() { return approxLng; }
    public void setApproxLng(Double approxLng) { this.approxLng = approxLng; }
    public boolean isShowNumber() { return showNumber; }
    public void setShowNumber(boolean showNumber) { this.showNumber = showNumber; }
    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
}
