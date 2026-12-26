package com.bailgada;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

/**
 * बैलगाडा जोडी — मॉड्युलर मोनोलिथ बॅकएंडचा प्रवेश बिंदू.
 */
@SpringBootApplication
@EnableScheduling
public class BailgadaApplication {

    public static void main(String[] args) {
        SpringApplication.run(BailgadaApplication.class, args);
    }
}
