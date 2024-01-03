package com.capspay.controller.SageIntact;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

@Service
public class GenerateAPISessionResponse {

    @Autowired
    private XmlResponseParser xmlResponseParser;

    public void processXmlResponse(String xmlResponse) {
        /*ApiResponse apiResponse = xmlResponseParser.parseXmlResponse(xmlResponse);
        Api api = apiResponse.getOperation().getResult().getData().getApi();
        String sessionId = api.getSessionid();
        String endpoint = api.getEndpoint();
        System.out.println("Session ID: " + sessionId);
        System.out.println("Endpoint: " + endpoint);*/
    }
}
