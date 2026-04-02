package com.example;

import java.time.Instant;

public final class App {

    public static void main(String[] args) throws InterruptedException {
        System.out.println("docker-java-demo started at " + Instant.now());
        for (int i = 1; i <= 5; i++) {
            System.out.println("tick " + i);
            Thread.sleep(2000L);
        }
        System.out.println("done");
    }

    private App() {
    }
}
