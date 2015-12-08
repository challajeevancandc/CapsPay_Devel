package com.capspay.model.projects;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ProjectEmployeeOccupation implements Serializable {

	private static final long serialVersionUID = -9188204149814174784L;

	private Long projectEmployeeOccupationId;
	private Long projectEmployeeId;
	private Long contractUnionScheduleOccupationId;
	private String effectiveDate;
	private BigDecimal payRate;
	private BigDecimal distantPayRate;
	private String rateUnits;
	private BigDecimal hourlyPayRate;
	private BigDecimal distantHourlyPayRate;
	private Integer isPayPremiumOT;
	private BigDecimal payPremiumOTBasedOn;
	private BigDecimal distantPayPremiumOTBasedOn;
	private BigDecimal hourlyOTRate;
	private BigDecimal distantHourlyOTRate;
	private BigDecimal minimumCallHours;
	private BigDecimal guaranteeHours;
	private BigDecimal distantGuaranteeHours;
	private Integer guaranteeDays;
	private Integer distantGuaranteeDays;
	private BigDecimal productionFee;
	private BigDecimal distantProductionFee;
	private BigDecimal productionFeeCap;
	private BigDecimal distantProductionFeeCap;
	private String productionFeeUnits;
	private String tk1Default;
	private String tk2Default;
	private String tk3Default;
	private String tk4Default;
	private String tk5Default;
	private String tk6Default;
	private String tk7Default;
	private String tk8Default;
	private String tk9Default;
	private String tk10Default;
	private String distantTk1Default;
	private String distantTk2Default;
	private String distantTk3Default;
	private String distantTk4Default;
	private String distantTk5Default;
	private String distantTk6Default;
	private String distantTk7Default;
	private String distantTk8Default;
	private String distantTk9Default;
	private String distantTk10Default;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Long updateUser;
}
