package com.capspay.dto.symmetry;

import com.fasterxml.jackson.annotation.JsonProperty;

public class PayCalcRequestWrapper {
    @JsonProperty("PayCalcRequest")
    private PayCalcRequestDto payCalcRequest;

    public PayCalcRequestWrapper() {}

    public PayCalcRequestWrapper(PayCalcRequestDto payCalcRequest) {
        this.payCalcRequest = payCalcRequest;
    }

    public PayCalcRequestDto getPayCalcRequest() {
        return payCalcRequest;
    }

    public void setPayCalcRequest(PayCalcRequestDto payCalcRequest) {
        this.payCalcRequest = payCalcRequest;
    }
}
