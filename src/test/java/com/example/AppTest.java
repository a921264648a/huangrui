package com.example;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class AppTest {

    @Test
    void buildMessageUsesProvidedName() {
        assertEquals("Hello, Docker from Java running in Docker!", App.messageFor("Docker"));
    }
}
