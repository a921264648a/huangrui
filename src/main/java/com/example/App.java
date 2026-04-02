package com.example;

public class App {
    public static void main(String[] args) {
        String name = args.length > 0 ? args[0] : System.getenv().getOrDefault("APP_NAME", "Docker");
        System.out.println(messageFor(name));
    }

    static String messageFor(String name) {
        return "Hello, " + name + " from Java running in Docker!";
    }
}
