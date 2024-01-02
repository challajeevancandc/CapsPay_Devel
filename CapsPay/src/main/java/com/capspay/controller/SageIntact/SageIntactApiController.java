package com.capspay.controller.SageIntact;

import org.springframework.http.*;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.client.RestTemplate;

@RestController
@RequestMapping("/sage-intact-api")
public class SageIntactApiController {

    private static final String apiUrl = "https://api.intacct.com/ia/xml/xmlgw.phtml";  // Sage Intact API URL

    @PostMapping("/generate-api-session")
    public ResponseEntity<String> generateAPISession(@RequestBody String requestBody) {
        // Set up headers
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_XML);

        // Set up the request entity with headers and body
        HttpEntity<String> requestEntity = new HttpEntity<>(requestBody, headers);

        // Create RestTemplate
        RestTemplate restTemplate = new RestTemplate();

        // Make the API call
        ResponseEntity<String> responseEntity = restTemplate.exchange(
                apiUrl,
                HttpMethod.POST,
                requestEntity,
                String.class
        );

        // Return the response from Sage Intact API
        return ResponseEntity.status(responseEntity.getStatusCode()).body(responseEntity.getBody());
    }
}