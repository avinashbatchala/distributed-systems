package ex5;

import com.google.gson.*;

import java.io.*;
import java.net.Socket;
import java.nio.charset.StandardCharsets;

public class Client {

    private static BufferedReader in;
    private static PrintWriter out;
    private static int id = 1;

    static void main() throws IOException {

        try (Socket socket = new Socket("localhost", 8080)) {

            in = new BufferedReader(new InputStreamReader(
                    socket.getInputStream(), StandardCharsets.UTF_8));

            out = new PrintWriter(new OutputStreamWriter(
                    socket.getOutputStream(), StandardCharsets.UTF_8), true);

            call("addRecord", 4101, "Appen");
            call("addRecord", 4102, "Ahrensburg");
            call("addRecord", 4103, "Wedel");
            call("addRecord", 4104, "Aumühle");
            call("addRecord", 4105, "Seevetal");
            call("addRecord", 4106, "Quickborn");

            System.out.println("4103: " + call("getRecord", 4103));
            System.out.println("4107: " + call("getRecord", 4107));
            System.out.println("Size: " + call("getSize"));
        }
    }

    private static JsonElement call(String method, Object... params)
            throws IOException {

        int requestId = id++;

        JsonObject request = new JsonObject();
        request.addProperty("jsonrpc", "2.0");
        request.addProperty("method", method);
        request.add("params", new Gson().toJsonTree(params));
        request.addProperty("id", requestId);

        out.println(request);

        String line = in.readLine();

        if (line == null) {
            throw new IOException("Server disconnected");
        }

        JsonObject response =
                JsonParser.parseString(line).getAsJsonObject();

        if (!new JsonPrimitive(requestId).equals(response.get("id"))) {
            throw new IOException("Incorrect response ID");
        }

        if (response.has("error")) {
            throw new IOException(response.get("error").toString());
        }

        return response.get("result");
    }
}

