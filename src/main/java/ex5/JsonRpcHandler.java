package ex5;

import com.google.gson.*;

import java.util.Collections;
import java.util.HashMap;
import java.util.Map;

public class JsonRpcHandler {

    private final Map<Integer, String> database = Collections.synchronizedMap(new HashMap<>());

    public JsonElement processRequest(String line) {

        JsonElement request;

        try {
            request = JsonParser.parseString(line);
        } catch (JsonParseException e) {
            return error(JsonNull.INSTANCE, -32700, "Parse error");
        }

        if (request.isJsonArray()) {

            JsonArray batch = request.getAsJsonArray();

            if (batch.isEmpty()) {
                return error(JsonNull.INSTANCE, -32600,
                        "Invalid Request");
            }

            JsonArray responses = new JsonArray();

            for (JsonElement item : batch) {
                JsonObject response = execute(item);

                if (response != null) {
                    responses.add(response);
                }
            }

            return responses.isEmpty() ? null : responses;
        }

        return execute(request);
    }

    private JsonObject execute(JsonElement element) {

        if (!element.isJsonObject()) {
            return error(JsonNull.INSTANCE, -32600,
                    "Invalid Request");
        }

        JsonObject request = element.getAsJsonObject();

        JsonElement id = request.has("id")
                ? request.get("id")
                : JsonNull.INSTANCE;

        if (!new JsonPrimitive("2.0").equals(request.get("jsonrpc"))
                || !isString(request.get("method"))
                || !(id.isJsonNull() || isString(id)
                || (id.isJsonPrimitive()
                && id.getAsJsonPrimitive().isNumber()))) {

            return error(JsonNull.INSTANCE, -32600,
                    "Invalid Request");
        }

        boolean notification = !request.has("id");

        String method = request.get("method").getAsString();

        JsonElement params = request.has("params")
                ? request.get("params")
                : new JsonArray();

        JsonObject response = new JsonObject();
        response.addProperty("jsonrpc", "2.0");
        response.add("id", id);

        try {

            switch (method) {

                case "addRecord":
                    JsonElement key = parameter(params, 0, "key", 2);
                    JsonElement record = parameter(params, 1, "record", 2);

                    if (!isString(record)) {
                        throw new IllegalArgumentException();
                    }

                    database.put(integer(key), record.getAsString());

                    response.add("result", JsonNull.INSTANCE);
                    break;

                case "getRecord":
                    int index = integer(
                            parameter(params, 0, "key", 1));

                    response.addProperty("result", database.get(index));
                    break;

                case "getSize":
                    if (!(params.isJsonArray()
                            && params.getAsJsonArray().isEmpty())
                            && !(params.isJsonObject()
                            && params.getAsJsonObject().isEmpty())) {

                        throw new IllegalArgumentException();
                    }

                    response.addProperty("result", database.size());
                    break;

                default:
                    response = error(id, -32601, "Method not found");
            }

        } catch (RuntimeException e) {
            response = error(id, -32602, "Invalid params");
        }

        return notification ? null : response;
    }

    private JsonElement parameter(
            JsonElement params, int position, String name, int count) {

        if (params.isJsonArray()
                && params.getAsJsonArray().size() == count) {

            return params.getAsJsonArray().get(position);
        }

        if (params.isJsonObject()
                && params.getAsJsonObject().size() == count
                && params.getAsJsonObject().has(name)) {

            return params.getAsJsonObject().get(name);
        }

        throw new IllegalArgumentException();
    }

    private boolean isString(JsonElement element) {

        return element != null
                && element.isJsonPrimitive()
                && element.getAsJsonPrimitive().isString();
    }

    private int integer(JsonElement element) {

        if (!element.isJsonPrimitive()
                || !element.getAsJsonPrimitive().isNumber()) {

            throw new IllegalArgumentException();
        }

        return element.getAsBigDecimal().intValueExact();
    }

    private JsonObject error(
            JsonElement id, int code, String message) {

        JsonObject error = new JsonObject();
        error.addProperty("code", code);
        error.addProperty("message", message);

        JsonObject response = new JsonObject();
        response.addProperty("jsonrpc", "2.0");
        response.add("error", error);
        response.add("id", id);

        return response;
    }
}
