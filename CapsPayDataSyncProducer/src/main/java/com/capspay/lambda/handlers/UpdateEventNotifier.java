package com.capspay.lambda.handlers;

import com.amazonaws.services.lambda.runtime.Context;
import com.amazonaws.services.lambda.runtime.RequestHandler;

import java.util.Map;

public class UpdateEventNotifier implements RequestHandler<Map<String, String>, String> {

    @Override
    public String handleRequest(Map<String, String> event, Context context) {
        context.getLogger().log("Asynchronous Lambda triggered with event: " + event);
        return "Processed event asynchronously!";
    }
}