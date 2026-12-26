package com.bailgada.user;

/**
 * वापरकर्त्याचे अधिकार-स्तर. Admin नोंदणीतून निवडता येत नाही.
 */
public enum Role {
    ADMIN,
    OWNER,   // बैल / गाडा मालक
    DOCTOR
}
