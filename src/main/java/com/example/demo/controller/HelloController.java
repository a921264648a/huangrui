package com.example.demo.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDateTime;
import java.util.Map;

@RestController
public class HelloController {

    @GetMapping("/")
    public Map<String, Object> index() {
        return Map.of(
                "message", "Hello from Docker!",
                "timestamp", LocalDateTime.now().toString(),
                "environment", "Docker Container"
        );
    }

    @GetMapping("/hello")
    public Map<String, String> hello(
            @RequestParam(value = "name", defaultValue = "World") String name) {
        return Map.of(
                "greeting", "Hello, " + name + "!",
                "timestamp", LocalDateTime.now().toString()
        );
    }

    @GetMapping("/health")
    public Map<String, String> health() {
        return Map.of("status", "UP");
    }
}
