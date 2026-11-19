package ex5;

import com.google.gson.JsonElement;

import java.io.*;
import java.net.ServerSocket;
import java.net.Socket;
import java.nio.charset.StandardCharsets;

public class Server {

    private static final JsonRpcHandler handler = new JsonRpcHandler();

    static void main() throws IOException {

        ServerSocket server = new ServerSocket(8080);

        System.out.println("Server started on port 8080");

        while (true) {
            Socket socket = server.accept();
            new Thread(() -> handleClient(socket)).start();
        }
    }

    private static void handleClient(Socket socket) {

        try (
                Socket connection = socket;

                BufferedReader in = new BufferedReader(
                        new InputStreamReader(
                                connection.getInputStream(),
                                StandardCharsets.UTF_8));

                PrintWriter out = new PrintWriter(
                        new OutputStreamWriter(
                                connection.getOutputStream(),
                                StandardCharsets.UTF_8),
                        true)) {

            String line;

            while ((line = in.readLine()) != null) {

                System.out.println("Request: " + line);

                JsonElement response = handler.processRequest(line);

                if (response != null) {
                    out.println(response);
                    System.out.println("Response: " + response);
                }
            }

        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
