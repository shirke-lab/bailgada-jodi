package com.bailgada.doctor;

import jakarta.persistence.*;

import java.time.Instant;

/**
 * डॉक्टर (पशुवैद्य) यांनी दिलेला सल्ला / आरोग्य टीप — मालकांसाठी.
 */
@Entity
@Table(name = "doctor_advice")
public class DoctorAdvice {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "doctor_user_id", nullable = false)
    private Long doctorUserId;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(nullable = false, columnDefinition = "text")
    private String body;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    public Long getId() { return id; }
    public Long getDoctorUserId() { return doctorUserId; }
    public void setDoctorUserId(Long doctorUserId) { this.doctorUserId = doctorUserId; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getBody() { return body; }
    public void setBody(String body) { this.body = body; }
    public Instant getCreatedAt() { return createdAt; }
}
