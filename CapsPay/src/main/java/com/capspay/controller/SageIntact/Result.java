package com.capspay.controller.SageIntact;
import javax.xml.bind.annotation.XmlElement;
public class Result {
    private Data data;

    @XmlElement(name = "data")
    public Data getData() {
        return data;
    }

    public void setData(Data data) {
        this.data = data;
    }
}
