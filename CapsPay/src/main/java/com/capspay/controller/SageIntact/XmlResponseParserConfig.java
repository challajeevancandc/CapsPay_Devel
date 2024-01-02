package com.capspay.controller.SageIntact;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.oxm.jaxb.Jaxb2Marshaller;

import javax.xml.ws.Response;

@Configuration
public class XmlResponseParserConfig {

    @Value("${xml.response}")
    private String xmlResponse;

    @Bean
    public Jaxb2Marshaller jaxb2Marshaller() {
        Jaxb2Marshaller marshaller = new Jaxb2Marshaller();
        marshaller.setClassesToBeBound(Response.class);
        return marshaller;
    }

    @Bean
    public XmlResponseParser xmlResponseParser(Jaxb2Marshaller jaxb2Marshaller) {
        XmlResponseParser parser = new XmlResponseParser();
        parser.setJaxb2Marshaller(jaxb2Marshaller);
        parser.setXmlResponse(xmlResponse);
        return parser;
    }
}
