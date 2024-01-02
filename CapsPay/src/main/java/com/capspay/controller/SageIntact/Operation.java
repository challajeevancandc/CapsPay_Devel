package com.capspay.controller.SageIntact;
import javax.xml.bind.annotation.XmlElement;

public class Operation {

    private Result result;

    @XmlElement(name = "result")
    public Result getResult() {
        return result;
    }

    public void setResult(Result result) {
        this.result = result;
    }
}
