package com.capspay.dto.reports;

import com.fasterxml.jackson.annotation.JsonProperty;
import lombok.Data;
import lombok.Getter;
import lombok.Setter;
import lombok.ToString;

@Data
public class ReportParamSubmitReport {
    @JsonProperty("pOffice")
    private String pOffice;

    @JsonProperty("pClient_from")
    private String pClient_from;

    @JsonProperty("pProject_from")
    private String pProject_from;

    @JsonProperty("pInvoiceGroup_from")
    private String pInvoiceGroup_from;

    @JsonProperty("pInvoiceGroup_to")
    private String pInvoiceGroup_to;

    @JsonProperty("pInvoice_from")
    private String pInvoice_from;

    @JsonProperty("pInvoice_to")
    private String pInvoice_to;

    @JsonProperty("pCPJob_from")
    private String pCPJob_from;

    @JsonProperty("pBatch_from")
    private String pBatch_from;

    @JsonProperty("pBatch_to")
    private String pBatch_to;

    @JsonProperty("pWorkState_from")
    private String pWorkState_from;

    @JsonProperty("pResState")
    private String pResState;

    @JsonProperty("pInvoiceDate_from")
    private String pInvoiceDate_from;

    @JsonProperty("pInvoiceDate_to")
    private String pInvoiceDate_to;

    @JsonProperty("pWorkDate_from")
    private String pWorkDate_from;

    @JsonProperty("pWorkDate_to")
    private String pWorkDate_to;

    @JsonProperty("pAggregateBy")
    private String pAggregateBy;

    @JsonProperty("pPrintParams")
    private String pPrintParams;

    @JsonProperty("pRptFmt")
    private String pRptFmt;

    @JsonProperty("reportId")
    private int reportId;

    @JsonProperty("isCrystal")
    private int isCrystal;

    @JsonProperty("pdfOnly")
    private int pdfOnly;

    @JsonProperty("userViewable")
    private int userViewable;

    @JsonProperty("pUserId")
    private int pUserId;

    private String userName;
    private int peor;
    private String reportSubmitType;

    @JsonProperty("pSSN_from")
    private String pSSN_from;

    @JsonProperty("pSSN_to")
    private String pSSN_to;

    @JsonProperty("pCheckDate_from")
    private String pCheckDate_from;

    @JsonProperty("pCheckDate_to")
    private String pCheckDate_to;

    @JsonProperty("pSortBy")
    private String pSortBy;

    @JsonProperty("pCreatedDate_from")
    private String pCreatedDate_from;

    @JsonProperty("pCreatedDate_to")
    private String pCreatedDate_to;

    private String pShowSSN;
    private String isAutomated;
    private String exportDirectory;
}
