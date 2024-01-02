package com.capspay.controller.SageIntact;
import javax.xml.bind.annotation.XmlElement;
public class Api {
    private String sessionid;
    private String endpoint;

    @XmlElement(name = "sessionid")
    public String getSessionid() {
        return sessionid;
    }

    public void setSessionid(String sessionid) {
        this.sessionid = sessionid;
    }

    @XmlElement(name = "endpoint")
    public String getEndpoint() {
        return endpoint;
    }

    public void setEndpoint(String endpoint) {
        this.endpoint = endpoint;
    }
}
