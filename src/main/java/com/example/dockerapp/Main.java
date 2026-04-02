package com.example.dockerapp;

import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;

import java.io.IOException;
import java.io.OutputStream;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.net.UnknownHostException;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.concurrent.Executors;

public class Main {
    public static void main(String[] args) throws IOException {
        int port = Integer.parseInt(System.getenv().getOrDefault("APP_PORT", "8080"));
        String appMessage = System.getenv().getOrDefault("APP_MESSAGE", "Hello from Java inside Docker.");

        HttpServer server = HttpServer.create(new InetSocketAddress(port), 0);
        server.createContext("/", exchange -> writeResponse(exchange, appMessage));
        server.setExecutor(Executors.newFixedThreadPool(4));
        server.start();

        System.out.println("HTTP server started on port " + port);
        System.out.println("APP_MESSAGE=" + appMessage);
        System.out.println("HOSTNAME=" + resolveHostName());
        System.out.println("STARTED_AT=" + Instant.now());
    }

    private static void writeResponse(HttpExchange exchange, String appMessage) throws IOException {
        String response = """
                {
                  "message": "%s",
                  "time": "%s",
                  "host": "%s"
                }
                """.formatted(appMessage, Instant.now(), resolveHostName());
        byte[] body = response.getBytes(StandardCharsets.UTF_8);
        exchange.getResponseHeaders().set("Content-Type", "application/json; charset=UTF-8");
        exchange.sendResponseHeaders(200, body.length);
        try (OutputStream outputStream = exchange.getResponseBody()) {
            outputStream.write(body);
        }
    }

    private static String resolveHostName() {
        try {
            return InetAddress.getLocalHost().getHostName();
        } catch (UnknownHostException e) {
            return "unknown-host";
        }
    }
}
