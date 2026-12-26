package com.bailgada.notification;

/**
 * SMS पाठवण्याची सेवा. उत्पादनात खऱ्या गेटवेची अंमलबजावणी वापरा.
 */
public interface SmsService {

    void sendOtp(String mobile, String otp);
}
