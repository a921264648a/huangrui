package com.huangrui;

public class Main {

    public static void main(String[] args) {
        System.out.println("==============================================");
        System.out.println("  huangrui-app  is running inside Docker!");
        System.out.println("==============================================");

        String hostname = System.getenv("HOSTNAME");
        String env      = System.getenv().getOrDefault("APP_ENV", "development");

        System.out.printf("  Container hostname : %s%n", hostname != null ? hostname : "unknown");
        System.out.printf("  Application env    : %s%n", env);
        System.out.println("==============================================");
    }
}
