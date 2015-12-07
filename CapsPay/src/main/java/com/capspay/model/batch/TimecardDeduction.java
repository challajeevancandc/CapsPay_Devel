package com.capspay.model.batch;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class TimecardDeduction implements Serializable {

	private static final long serialVersionUID = -1102685658447610281L;
	
	private Long timecardDeductionId;
	private Long timecardHeaderId;
	private Long deductionTypeId;
	private Long eorEmployeeDeductionId;
	private Long contractUnionDeductionId;
	private Long batchDeductionId;
	private Long eorEmployeeGarnishmentId;
	private Long eorEmployeeMinorTrustFundId;
	private Long clientProductionJobNumberId;
	private Date deductionDate;
	private BigDecimal amount;
	private BigDecimal calculatedOn;
	private Integer isNotTaken;
	private Integer isOneTimeDeduction;
	
}
