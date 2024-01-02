package com.capspay.controller.SageIntact;
import javax.xml.bind.annotation.XmlElement;
public class Data {
    private Api api;

    @XmlElement(name = "api")
    public Api getApi() {
        return api;
    }

    public void setApi(Api api) {
        this.api = api;
    }
}
