package com.capspay.dto.reports;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;
import lombok.ToString;

@Data
public class ReportParamSubmitReport {
    private String pOffice;
    private String pClient_from;
    private String pProject_from;
    private String pInvoiceGroup_from;
    private String pInvoiceGroup_to;
    private String pInvoice_from;
    private String pInvoice_to;
    private String pCPJob_from;
    private String pBatch_from;
    private String pBatch_to;
    private String pWorkState_from;
    private String pResState;
    private String pInvoiceDate_from;
    private String pInvoiceDate_to;
    private String pWorkDate_from;
    private String pWorkDate_to;
    private String pAggregateBy;
    private String pPrintParams;
    private String pRptFmt;
    private int reportId;
    private int isCrystal;
    private int pdfOnly;
    private int userViewable;
    private int pUserId;
    private String userName;
    private int peor;
    private String reportSubmitType;
}
