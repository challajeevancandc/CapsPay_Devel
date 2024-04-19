package com.capspay.dto.common;

import lombok.Data;
import lombok.Getter;
import lombok.Setter;

import java.util.Date;

@Data
@Getter
@Setter
public class ClientCOIDetailsDto {
    private String clientName;
    private String projectName;
    private String productLine;
    private String clientOrgId;
    private Date createdOn;
    private Date lastCrewInvoiceDate;
    private Integer batchId;
    private String batchType;
    private String batchDescription;
    private Date workStartDate;
    private String glExpirationDates;
    private String autoExpirationDates;
    private String umbrellaExpirationDates;
    private String wCompExpirationDates;
    private String policyHolderBroker;
    private String clientBillingContact;
    private String clientBillingContactEmail;
    private String clientProtocols;
    private String officeName;
}
