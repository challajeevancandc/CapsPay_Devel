package com.capspay.model.batch;

import java.io.Serializable;
import java.math.BigDecimal;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;
@Entity
@Table(name = "Tc_Timecard_Gross")
public class HourTimecard implements Serializable {
	
	@Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Timecard_Gross_Id")
	private Long timecardGrossId;
	
	private String workStartDate;
	
	private String workEndDate;

	private String workLocation;

	private Integer locationId;

	private Integer isSickTimeAccrual;

	private Integer timecardHeaderId;

	private Integer contractId;

	private Integer contractUnionId;

	private Integer contractUnionScheduleId;

	private Integer contractUnionScheduleOccupationId;

	private Integer isHideRate;

	private Integer isOverrideSickTimeHours;

	private BigDecimal calculateRate;

	private BigDecimal payUnits;

	private String payType;

	private String payTypeDescription;

	private BigDecimal scale;

	private BigDecimal payAmount;

	private Integer isOverrideAmount;

	private BigDecimal pensionHours;

	private BigDecimal sickTimeHours;

	private String tk1;

	private String tk2;

	private String tk3;

	private String tk4;

	private String tk5;

	private String tk6;

	private String tk7;

	private String tk8;

	private String tk9;

	private String tk10;

	private Integer clientProductionJobNumberId;

	private String productionJobNumber;

	private Integer workZoneId;

	private Integer isProduction;

	private String voucherNumber;

	private Integer workStatusId;

	private Integer day;

	private Integer updateCount;

	private String updateUser;

	private String expenseLocation;
}
