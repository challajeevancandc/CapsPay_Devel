package com.capspay.controller.SageIntact;

import lombok.Data;
import org.springframework.oxm.jaxb.Jaxb2Marshaller;

import javax.xml.bind.annotation.XmlElement;
import javax.xml.bind.annotation.XmlRootElement;
import javax.xml.transform.stream.StreamSource;
import java.io.StringReader;

@Data
public class XmlResponseParser {

    private Jaxb2Marshaller jaxb2Marshaller;
    private String xmlResponse;

    public ApiResponse parseXmlResponse(String xmlResponse) {
        try {
            StringReader reader = new StringReader(xmlResponse);
            return (ApiResponse) jaxb2Marshaller.unmarshal(new StreamSource(reader));
        } catch (Exception e) {
            throw new RuntimeException("Error parsing XML response", e);
        }
    }
}
