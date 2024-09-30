package com.capspay.dto.venueInterface;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import com.capspay.dto.timecard.PayTypeDto;

public class VenueInterfaceTimecardDto implements Serializable {

	private static final long serialVersionUID = -1299802727605366748L;

	private Long interfaceTimecardId;

	private Long interfaceBatchId;
	
	private String workAddress1;
	
	private String workCity;
	
	private String workState;
	
	private String workZip;
	
	private String workCountry;
	
	private String workStartDate;
	
	private String workEndDate;
	
	private String weekStartDate;
	
	private String ssn;
	
	private String workDepartment;
	
	private String workDivision;
	
	private String projectGl;

	private String jobGl;
	
	private Integer clientProdJobNumberId;
	
	private String unionCode;
	
	private String earningsCode;
	
	private String performanceType;
	
	private String contractName;
	
	private Integer contractId;
	
	private String workerCompType;
	
	private BigDecimal paidRate;
	
	private BigDecimal scaleRate;
	
	private String costCode;
	
	private String payPeriod;
	
	private BigDecimal workUnits;
	
	private BigDecimal timeIn;
	
	private BigDecimal meal1Out;
	
	private BigDecimal meal1In;
	
	private BigDecimal meal2Out;
	
	private BigDecimal meal2In;
	
	private BigDecimal timeOut;
	
	private BigDecimal num100Hrs;
	
	private BigDecimal num150Hrs;
	
	private BigDecimal num200Hrs;
	
	private BigDecimal numberOtherHours;
	
	private BigDecimal otherMultiplier;
	
	private BigDecimal perDiemAmount;
	
	private BigDecimal miscAmount;
	
	private String status;
	
	private String message;
	
	private Integer isDeduction;
	
	private Long timecardHeaderId;
	
	private Integer deleted;
	
	private Integer updateCount;
	
	private Date createdDatetime;
	
	private Date updateDatetime;
	
	private Integer updateUser;
	
	
	//Added fields for processing
	
	private Integer employeeId;
	private Integer eorEmployeeId;
	private Integer isCorpInd;
	private PayTypeDto payType;
	
	private Integer contractUnionScheduleOccupationId;
	private String unionId;
	private Integer unionLocalId;
	private Integer contractUnionId;
	private Integer contractUnionScheduleId;
	private String occupationDescription;
	
	private Integer locationId;
	private Integer projectLocationId;
	private String geoCode;
	private String firstName;
	private String lastName;
	private String locationCode;

	private String occupationCode;

	private Integer timecardTypeId;
	private BigDecimal basicWageRate;
	private String voucherNumber;
	private BigDecimal guaranteeHours = BigDecimal.ZERO;
	private String taxFrequency;
	private BigDecimal meal1Start = BigDecimal.ZERO;

	private BigDecimal meal1Finish = BigDecimal.ZERO;

	private Integer meal1Grace;

	private BigDecimal meal2Start = BigDecimal.ZERO;

	private BigDecimal meal2Finish = BigDecimal.ZERO;

	private Integer meal2Wrap;

	private BigDecimal travelStartBeforeWork = BigDecimal.ZERO;

	private BigDecimal travelFinishBeforeWork = BigDecimal.ZERO;

	private BigDecimal travelStartAfterWork = BigDecimal.ZERO;

	private BigDecimal travelFinishAfterWork = BigDecimal.ZERO;

	private Integer isNdb = 0;

	private BigDecimal ndbStart = BigDecimal.ZERO;

	private BigDecimal ndbEnd = BigDecimal.ZERO;

	private BigDecimal workStartingTime = BigDecimal.ZERO;

	private BigDecimal workEndTime = BigDecimal.ZERO;

	private BigDecimal wardrobe = BigDecimal.ZERO;

	private Integer isWet = 0;

	private Integer isDust = 0;

	private Integer isSmoke = 0;

	private Integer isSnow = 0;

	private Integer isWig = 0;

	private Integer isMakeUp = 0;

	private Integer isPhotoDouble = 0;

	private BigDecimal bump = BigDecimal.ZERO;

	private BigDecimal totalBump = BigDecimal.ZERO;
	private BigDecimal allowance = BigDecimal.ZERO;

	private BigDecimal props = BigDecimal.ZERO;
	private BigDecimal adjustment = BigDecimal.ZERO;
	private BigDecimal foreignUse = BigDecimal.ZERO;
	private BigDecimal additionalSpot = BigDecimal.ZERO;

	private BigDecimal integrationFee = BigDecimal.ZERO;
	private Integer isFlagged;

	private Integer projectEmployeeId;

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public Long getInterfaceTimecardId() {
		return interfaceTimecardId;
	}

	public void setInterfaceTimecardId(Long interfaceTimecardId) {
		this.interfaceTimecardId = interfaceTimecardId;
	}

	public Long getInterfaceBatchId() {
		return interfaceBatchId;
	}

	public void setInterfaceBatchId(Long interfaceBatchId) {
		this.interfaceBatchId = interfaceBatchId;
	}

	public String getWorkAddress1() {
		return workAddress1;
	}

	public void setWorkAddress1(String workAddress1) {
		this.workAddress1 = workAddress1;
	}

	public String getWorkCity() {
		return workCity;
	}

	public void setWorkCity(String workCity) {
		this.workCity = workCity;
	}

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public String getWorkZip() {
		return workZip;
	}

	public void setWorkZip(String workZip) {
		this.workZip = workZip;
	}

	public String getWorkCountry() {
		return workCountry;
	}

	public void setWorkCountry(String workCountry) {
		this.workCountry = workCountry;
	}

	public String getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}

	public String getWorkEndDate() {
		return workEndDate;
	}

	public void setWorkEndDate(String workEndDate) {
		this.workEndDate = workEndDate;
	}

	public String getWeekStartDate() {
		return weekStartDate;
	}

	public void setWeekStartDate(String weekStartDate) {
		this.weekStartDate = weekStartDate;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public String getWorkDepartment() {
		return workDepartment;
	}

	public void setWorkDepartment(String workDepartment) {
		this.workDepartment = workDepartment;
	}

	public String getWorkDivision() {
		return workDivision;
	}

	public void setWorkDivision(String workDivision) {
		this.workDivision = workDivision;
	}

	public String getProjectGl() {
		return projectGl;
	}

	public void setProjectGl(String projectGl) {
		this.projectGl = projectGl;
	}

	public String getJobGl() {
		return jobGl;
	}

	public void setJobGl(String jobGl) {
		this.jobGl = jobGl;
	}

	public Integer getClientProdJobNumberId() {
		return clientProdJobNumberId;
	}

	public void setClientProdJobNumberId(Integer clientProdJobNumberId) {
		this.clientProdJobNumberId = clientProdJobNumberId;
	}

	public String getUnionCode() {
		return unionCode;
	}

	public void setUnionCode(String unionCode) {
		this.unionCode = unionCode;
	}

	public String getEarningsCode() {
		return earningsCode;
	}

	public void setEarningsCode(String earningsCode) {
		this.earningsCode = earningsCode;
	}

	public String getPerformanceType() {
		return performanceType;
	}

	public void setPerformanceType(String performanceType) {
		this.performanceType = performanceType;
	}

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public String getWorkerCompType() {
		return workerCompType;
	}

	public void setWorkerCompType(String workerCompType) {
		this.workerCompType = workerCompType;
	}

	public BigDecimal getPaidRate() {
		return paidRate;
	}

	public void setPaidRate(BigDecimal paidRate) {
		this.paidRate = paidRate;
	}

	public BigDecimal getScaleRate() {
		return scaleRate;
	}

	public void setScaleRate(BigDecimal scaleRate) {
		this.scaleRate = scaleRate;
	}

	public String getCostCode() {
		return costCode;
	}

	public void setCostCode(String costCode) {
		this.costCode = costCode;
	}

	public String getPayPeriod() {
		return payPeriod;
	}

	public void setPayPeriod(String payPeriod) {
		this.payPeriod = payPeriod;
	}

	public BigDecimal getWorkUnits() {
		return workUnits;
	}

	public void setWorkUnits(BigDecimal workUnits) {
		this.workUnits = workUnits;
	}

	public BigDecimal getTimeIn() {
		return timeIn;
	}

	public void setTimeIn(BigDecimal timeIn) {
		this.timeIn = timeIn;
	}

	public BigDecimal getMeal1Out() {
		return meal1Out;
	}

	public void setMeal1Out(BigDecimal meal1Out) {
		this.meal1Out = meal1Out;
	}

	public BigDecimal getMeal1In() {
		return meal1In;
	}

	public void setMeal1In(BigDecimal meal1In) {
		this.meal1In = meal1In;
	}

	public BigDecimal getMeal2Out() {
		return meal2Out;
	}

	public void setMeal2Out(BigDecimal meal2Out) {
		this.meal2Out = meal2Out;
	}

	public BigDecimal getMeal2In() {
		return meal2In;
	}

	public void setMeal2In(BigDecimal meal2In) {
		this.meal2In = meal2In;
	}

	public BigDecimal getTimeOut() {
		return timeOut;
	}

	public void setTimeOut(BigDecimal timeOut) {
		this.timeOut = timeOut;
	}

	public BigDecimal getNum100Hrs() {
		return num100Hrs;
	}

	public void setNum100Hrs(BigDecimal num100Hrs) {
		this.num100Hrs = num100Hrs;
	}

	public BigDecimal getNum150Hrs() {
		return num150Hrs;
	}

	public void setNum150Hrs(BigDecimal num150Hrs) {
		this.num150Hrs = num150Hrs;
	}

	public BigDecimal getNum200Hrs() {
		return num200Hrs;
	}

	public void setNum200Hrs(BigDecimal num200Hrs) {
		this.num200Hrs = num200Hrs;
	}

	public BigDecimal getNumberOtherHours() {
		return numberOtherHours;
	}

	public void setNumberOtherHours(BigDecimal numberOtherHours) {
		this.numberOtherHours = numberOtherHours;
	}

	public BigDecimal getOtherMultiplier() {
		return otherMultiplier;
	}

	public void setOtherMultiplier(BigDecimal otherMultiplier) {
		this.otherMultiplier = otherMultiplier;
	}

	public BigDecimal getPerDiemAmount() {
		return perDiemAmount;
	}

	public void setPerDiemAmount(BigDecimal perDiemAmount) {
		this.perDiemAmount = perDiemAmount;
	}

	public BigDecimal getMiscAmount() {
		return miscAmount;
	}

	public void setMiscAmount(BigDecimal miscAmount) {
		this.miscAmount = miscAmount;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public Integer getIsDeduction() {
		return isDeduction;
	}

	public void setIsDeduction(Integer isDeduction) {
		this.isDeduction = isDeduction;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getCreatedDatetime() {
		return createdDatetime;
	}

	public void setCreatedDatetime(Date createdDatetime) {
		this.createdDatetime = createdDatetime;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getEmployeeId() {
		return employeeId;
	}

	public void setEmployeeId(Integer employeeId) {
		this.employeeId = employeeId;
	}

	public Integer getIsCorpInd() {
		return isCorpInd;
	}

	public void setIsCorpInd(Integer isCorpInd) {
		this.isCorpInd = isCorpInd;
	}

	public PayTypeDto getPayType() {
		return payType;
	}

	public void setPayType(PayTypeDto payType) {
		this.payType = payType;
	}

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(
			Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Integer getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Integer contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public String getOccupationDescription() {
		return occupationDescription;
	}

	public void setOccupationDescription(String occupationDescription) {
		this.occupationDescription = occupationDescription;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public String getGeoCode() {
		return geoCode;
	}

	public void setGeoCode(String geoCode) {
		this.geoCode = geoCode;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public String getLocationCode() {
		return locationCode;
	}

	public void setLocationCode(String locationCode) {
		this.locationCode = locationCode;
	}

	public Integer getTimecardTypeId() {
		return timecardTypeId;
	}

	public void setTimecardTypeId(Integer timecardTypeId) {
		this.timecardTypeId = timecardTypeId;
	}

	public BigDecimal getBasicWageRate() {
		return basicWageRate;
	}

	public void setBasicWageRate(BigDecimal basicWageRate) {
		this.basicWageRate = basicWageRate;
	}

	public String getVoucherNumber() {
		return voucherNumber;
	}

	public void setVoucherNumber(String voucherNumber) {
		this.voucherNumber = voucherNumber;
	}

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}

	public String getTaxFrequency() {
		return taxFrequency;
	}

	public void setTaxFrequency(String taxFrequency) {
		this.taxFrequency = taxFrequency;
	}

	public BigDecimal getMeal1Start() {
		return meal1Start;
	}

	public void setMeal1Start(BigDecimal meal1Start) {
		this.meal1Start = meal1Start;
	}

	public BigDecimal getMeal1Finish() {
		return meal1Finish;
	}

	public void setMeal1Finish(BigDecimal meal1Finish) {
		this.meal1Finish = meal1Finish;
	}

	public Integer getMeal1Grace() {
		return meal1Grace;
	}

	public void setMeal1Grace(Integer meal1Grace) {
		this.meal1Grace = meal1Grace;
	}

	public BigDecimal getMeal2Start() {
		return meal2Start;
	}

	public void setMeal2Start(BigDecimal meal2Start) {
		this.meal2Start = meal2Start;
	}

	public BigDecimal getMeal2Finish() {
		return meal2Finish;
	}

	public void setMeal2Finish(BigDecimal meal2Finish) {
		this.meal2Finish = meal2Finish;
	}

	public Integer getMeal2Wrap() {
		return meal2Wrap;
	}

	public void setMeal2Wrap(Integer meal2Wrap) {
		this.meal2Wrap = meal2Wrap;
	}

	public BigDecimal getTravelStartBeforeWork() {
		return travelStartBeforeWork;
	}

	public void setTravelStartBeforeWork(BigDecimal travelStartBeforeWork) {
		this.travelStartBeforeWork = travelStartBeforeWork;
	}

	public BigDecimal getTravelFinishBeforeWork() {
		return travelFinishBeforeWork;
	}

	public void setTravelFinishBeforeWork(BigDecimal travelFinishBeforeWork) {
		this.travelFinishBeforeWork = travelFinishBeforeWork;
	}

	public BigDecimal getTravelStartAfterWork() {
		return travelStartAfterWork;
	}

	public void setTravelStartAfterWork(BigDecimal travelStartAfterWork) {
		this.travelStartAfterWork = travelStartAfterWork;
	}

	public BigDecimal getTravelFinishAfterWork() {
		return travelFinishAfterWork;
	}

	public void setTravelFinishAfterWork(BigDecimal travelFinishAfterWork) {
		this.travelFinishAfterWork = travelFinishAfterWork;
	}

	public Integer getIsNdb() {
		return isNdb;
	}

	public void setIsNdb(Integer isNdb) {
		this.isNdb = isNdb;
	}

	public BigDecimal getNdbStart() {
		return ndbStart;
	}

	public void setNdbStart(BigDecimal ndbStart) {
		this.ndbStart = ndbStart;
	}

	public BigDecimal getNdbEnd() {
		return ndbEnd;
	}

	public void setNdbEnd(BigDecimal ndbEnd) {
		this.ndbEnd = ndbEnd;
	}

	public BigDecimal getWorkStartingTime() {
		return workStartingTime;
	}

	public void setWorkStartingTime(BigDecimal workStartingTime) {
		this.workStartingTime = workStartingTime;
	}

	public BigDecimal getWorkEndTime() {
		return workEndTime;
	}

	public void setWorkEndTime(BigDecimal workEndTime) {
		this.workEndTime = workEndTime;
	}

	public BigDecimal getWardrobe() {
		return wardrobe;
	}

	public void setWardrobe(BigDecimal wardrobe) {
		this.wardrobe = wardrobe;
	}

	public Integer getIsWet() {
		return isWet;
	}

	public void setIsWet(Integer isWet) {
		this.isWet = isWet;
	}

	public Integer getIsDust() {
		return isDust;
	}

	public void setIsDust(Integer isDust) {
		this.isDust = isDust;
	}

	public Integer getIsSmoke() {
		return isSmoke;
	}

	public void setIsSmoke(Integer isSmoke) {
		this.isSmoke = isSmoke;
	}

	public Integer getIsSnow() {
		return isSnow;
	}

	public void setIsSnow(Integer isSnow) {
		this.isSnow = isSnow;
	}

	public Integer getIsWig() {
		return isWig;
	}

	public void setIsWig(Integer isWig) {
		this.isWig = isWig;
	}

	public Integer getIsMakeUp() {
		return isMakeUp;
	}

	public void setIsMakeUp(Integer isMakeUp) {
		this.isMakeUp = isMakeUp;
	}

	public Integer getIsPhotoDouble() {
		return isPhotoDouble;
	}

	public void setIsPhotoDouble(Integer isPhotoDouble) {
		this.isPhotoDouble = isPhotoDouble;
	}

	public BigDecimal getBump() {
		return bump;
	}

	public void setBump(BigDecimal bump) {
		this.bump = bump;
	}

	public BigDecimal getTotalBump() {
		return totalBump;
	}

	public void setTotalBump(BigDecimal totalBump) {
		this.totalBump = totalBump;
	}

	public BigDecimal getAllowance() {
		return allowance;
	}

	public void setAllowance(BigDecimal allowance) {
		this.allowance = allowance;
	}

	public BigDecimal getProps() {
		return props;
	}

	public void setProps(BigDecimal props) {
		this.props = props;
	}

	public BigDecimal getAdjustment() {
		return adjustment;
	}

	public void setAdjustment(BigDecimal adjustment) {
		this.adjustment = adjustment;
	}

	public BigDecimal getForeignUse() {
		return foreignUse;
	}

	public void setForeignUse(BigDecimal foreignUse) {
		this.foreignUse = foreignUse;
	}

	public BigDecimal getAdditionalSpot() {
		return additionalSpot;
	}

	public void setAdditionalSpot(BigDecimal additionalSpot) {
		this.additionalSpot = additionalSpot;
	}

	public BigDecimal getIntegrationFee() {
		return integrationFee;
	}

	public void setIntegrationFee(BigDecimal integrationFee) {
		this.integrationFee = integrationFee;
	}

	public Integer getIsFlagged() {
		return isFlagged;
	}

	public void setIsFlagged(Integer isFlagged) {
		this.isFlagged = isFlagged;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}
}
