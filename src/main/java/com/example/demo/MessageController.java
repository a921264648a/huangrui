package com.example.demo;

import java.util.List;

import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/messages")
public class MessageController {

    private final MessageRepository messageRepository;

    public MessageController(MessageRepository messageRepository) {
        this.messageRepository = messageRepository;
    }

    @GetMapping
    public List<Message> list() {
        return messageRepository.findAll();
    }

    @Bean
    CommandLineRunner initMessages(MessageRepository repository) {
        return args -> {
            if (repository.count() == 0) {
                repository.save(new Message("Hello from PostgreSQL in Docker"));
                repository.save(new Message("Run Spring Boot from IntelliJ IDEA"));
            }
        };
    }
}
