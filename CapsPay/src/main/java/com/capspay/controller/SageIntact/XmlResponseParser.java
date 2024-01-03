package com.capspay.controller.SageIntact;

import lombok.Data;
import org.springframework.oxm.jaxb.Jaxb2Marshaller;
import org.springframework.stereotype.Service;

import javax.xml.bind.annotation.XmlElement;
import javax.xml.bind.annotation.XmlRootElement;
import javax.xml.transform.stream.StreamSource;
import java.io.StringReader;

@Data
@Service
public class XmlResponseParser {

    private final Jaxb2Marshaller jaxb2Marshaller;

    public XmlResponseParser(Jaxb2Marshaller jaxb2Marshaller) {
        this.jaxb2Marshaller = jaxb2Marshaller;
    }

    public ApiResponse parseXmlResponse(String xmlResponse) {
        try {
            StringReader reader = new StringReader(xmlResponse);
            return (ApiResponse) jaxb2Marshaller.unmarshal(new StreamSource(reader));
        } catch (Exception e) {
            throw new RuntimeException("Error parsing XML response", e);
        }
    }
}
