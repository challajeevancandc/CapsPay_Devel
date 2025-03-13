package com.capspay.lamdba.handlers;

import com.amazonaws.services.lambda.runtime.Context;
import com.amazonaws.services.lambda.runtime.RequestHandler;

import java.util.Map;

public class UpdateEventNotifier implements RequestHandler<Map<String, String>, Context> {

    @Override
    public String handleRequest(Map<String, String> event, Context context) {
        context.getLogger().log("Asynchronous Lambda triggered with event: " + event);
        return "Processed event asynchronously!";
    }
}