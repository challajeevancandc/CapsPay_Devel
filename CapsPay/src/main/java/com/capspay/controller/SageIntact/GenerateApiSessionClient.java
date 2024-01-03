package com.capspay.controller.SageIntact;

import org.springframework.http.*;
import org.springframework.web.client.RestTemplate;
public class GenerateApiSessionClient {
    public static void main(String[] args) {

        //String apiUrl = "http://localhost:8080/sage-intact-api/generate-api-session"; //Local Sage Controller

        String senderId = "prettybird";
        String senderPassword = "GpPLc6*8f3Qdd4v";
        String userId = "API_CAPS";
        String companyId = "prettybird-imp";
        String userPassword = "1L2g=gt6HAT";

        String requestBody = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>" +
                "<request>" +
                "  <control>" +
                "    <senderid>" + senderId + "</senderid>" +
                "    <password>" + senderPassword + "</password>" +
                "    <controlid>" + System.currentTimeMillis() + "</controlid>" +
                "    <uniqueid>false</uniqueid>" +
                "    <dtdversion>3.0</dtdversion>" +
                "    <includewhitespace>false</includewhitespace>" +
                "  </control>" +
                "  <operation>" +
                "    <authentication>" +
                "      <login>" +
                "        <userid>" + userId + "</userid>" +
                "        <companyid>" + companyId + "</companyid>" +
                "        <password>" + userPassword + "</password>" +
                "      </login>" +
                "    </authentication>" +
                "    <content>" +
                "      <function controlid=\"{{$guid}}\">" +
                "        <getAPISession />" +
                "      </function>" +
                "    </content>" +
                "  </operation>" +
                "</request>";

        // Set up headers
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_XML);

        // Set up the request entity with headers and body
        HttpEntity<String> requestEntity = new HttpEntity<>(requestBody, headers);

        // Create RestTemplate
        RestTemplate restTemplate = new RestTemplate();

        SageIntactApiController sageIntactApiController = new SageIntactApiController();
        // Make the API call
        ResponseEntity<String> responseEntity =  sageIntactApiController.generateAPISession(requestBody);

        // Print the response from Sage Intact API
       // System.out.println("Response: " + responseEntity.getBody());
        GenerateAPISessionResponse generateAPISessionResponse = new GenerateAPISessionResponse();
        //generateAPISessionResponse.setXmlResponseParser(sageIntactApiController.xmlResponseParser);
        generateAPISessionResponse.processXmlResponse(responseEntity.getBody());
    }
}
