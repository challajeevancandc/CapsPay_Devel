package com.capspay.dto.common;

import java.math.BigDecimal;
import java.util.List;

import com.fasterxml.jackson.databind.PropertyNamingStrategy;
import com.fasterxml.jackson.databind.annotation.JsonNaming;

@JsonNaming(PropertyNamingStrategy.PascalCaseStrategy.class)
public class PayrollInputCrewTimecardDto {

	private String timecardTrackingId;
	private String timecardVendorTrackingId;
	private String tcDocumentPageNumbers;
	private String payrollCompany;
	private String weekEndingDate;
	private String productionCompany;
	private String project;
	private String schedule;
	private String payRate;
	private String notes;
	private Integer isCfwtExempt = 0;
	private int isPayPremiumOt = 0;
	private Integer projectLocationId;

	private EmployeeDto employee;
	private OccupationDto occupation;
	private ContractDto contract;
	private DealMemoDto dealMemo;
	private List<TimecardDetailsDto> timecardDetails;
	private ReimbursementDto reimbursement;

	public PayrollInputCrewTimecardDto() {}

	@JsonNaming(PropertyNamingStrategy.PascalCaseStrategy.class)
	private static class EmployeeDto {
		private String ssn;
		private String name;
		private String firstName;
		private String lastName;
		private String middleName;
		private Integer taxId;
		private Integer loanOutId;

		public EmployeeDto() {
		}

		public String getSsn() {
			return ssn;
		}

		public void setSsn(String ssn) {
			this.ssn = ssn;
		}

		public String getName() {
			return name;
		}

		public void setName(String name) {
			this.name = name;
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

		public String getMiddleName() {
			return middleName;
		}

		public void setMiddleName(String middleName) {
			this.middleName = middleName;
		}

		public Integer getTaxId() {
			return taxId;
		}

		public void setTaxId(Integer taxId) {
			this.taxId = taxId;
		}

		public Integer getLoanOutId() {
			return loanOutId;
		}

		public void setLoanOutId(Integer loanOutId) {
			this.loanOutId = loanOutId;
		}
	}

	@JsonNaming(PropertyNamingStrategy.PascalCaseStrategy.class)
	private static class OccupationDto {
		String occupationCode;
		String occupationDescription;

		public OccupationDto() {
		}

		public String getOccupationCode() {
			return occupationCode;
		}

		public void setOccupationCode(String occupationCode) {
			this.occupationCode = occupationCode;
		}

		public String getOccupationDescription() {
			return occupationDescription;
		}

		public void setOccupationDescription(String occupationDescription) {
			this.occupationDescription = occupationDescription;
		}
	}

	@JsonNaming(PropertyNamingStrategy.PascalCaseStrategy.class)
	private static class ContractDto {
		private Integer unionLocalId;
		private String unionId;

		public ContractDto() {
		}

		public Integer getUnionLocalId() {
			return unionLocalId;
		}

		public void setUnionLocalId(Integer unionLocalId) {
			this.unionLocalId = unionLocalId;
		}

		public String getUnionId() {
			return unionId;
		}

		public void setUnionId(String unionId) {
			this.unionId = unionId;
		}
	}

	@JsonNaming(PropertyNamingStrategy.PascalCaseStrategy.class)
	private static class DealMemoDto {
		private BigDecimal negotiationRate = BigDecimal.ZERO;
		private BigDecimal guaranteeHours = BigDecimal.ZERO;
		private Integer guaranteeDays = 0;
		private String taxFrequency;

		public DealMemoDto() {
		}

		public BigDecimal getNegotiationRate() {
			return negotiationRate;
		}

		public void setNegotiationRate(BigDecimal negotiationRate) {
			this.negotiationRate = negotiationRate;
		}

		public BigDecimal getGuaranteeHours() {
			return guaranteeHours;
		}

		public void setGuaranteeHours(BigDecimal guaranteeHours) {
			this.guaranteeHours = guaranteeHours;
		}

		public Integer getGuaranteeDays() {
			return guaranteeDays;
		}

		public void setGuaranteeDays(Integer guaranteeDays) {
			this.guaranteeDays = guaranteeDays;
		}

		public String getTaxFrequency() {
			return taxFrequency;
		}

		public void setTaxFrequency(String taxFrequency) {
			this.taxFrequency = taxFrequency;
		}
	}

	@JsonNaming(PropertyNamingStrategy.PascalCaseStrategy.class)
	private static class TimecardDetailsDto {
		private String gridDate;
		private Integer isHalfDay = 0;
		private BigDecimal timeIn = BigDecimal.ZERO;
		private Integer isNdb = 0;
		private BigDecimal meal1TimeOut = BigDecimal.ZERO;
		private BigDecimal meal1TimeIn = BigDecimal.ZERO;
		private BigDecimal meal2TimeOut = BigDecimal.ZERO;
		private BigDecimal meal2TimeIn = BigDecimal.ZERO;
		private BigDecimal timeOut = BigDecimal.ZERO;
		private BigDecimal payRate = BigDecimal.ZERO;
		private String tk1Value;
		private String tk2Value;
		private String tk3Value;
		private String tk4Value;
		private String tk5Value;
		private String tk6Value;
		private String tk7Value;
		private String tk8Value;
		private String tk9Value;
		private String tk10Value;
		private Integer projectLocationId = 0;
		private String workStatusDescription;
		private String workZone;
		private String geocode;
		private BigDecimal unPaidTravelHoursTo = BigDecimal.ZERO; // Hotel to Set
		private BigDecimal unPaidTravelHoursFrom = BigDecimal.ZERO; // Set to Hotel
		private BigDecimal travelHours = BigDecimal.ZERO; // Drive Time
		String occupationCode;
		String occupationDescription;
		private BigDecimal guaranteeHours = BigDecimal.ZERO;
		private Integer StandardTime;
		private int isApplyGracePeriod1 = 0; //Meal 1 Grace
		private int isApplyGracePeriod2 = 0; //Meal 2 Grace
		private int isApplyWrapPeriod = 0; //Wrap Grace
		private int isWalkingMeal1 = 0; // Walking

		public TimecardDetailsDto() {}

		public String getGridDate() {
			return gridDate;
		}

		public void setGridDate(String gridDate) {
			this.gridDate = gridDate;
		}

		public Integer getIsHalfDay() {
			return isHalfDay;
		}

		public void setIsHalfDay(Integer isHalfDay) {
			this.isHalfDay = isHalfDay;
		}

		public BigDecimal getTimeIn() {
			return timeIn;
		}

		public void setTimeIn(BigDecimal timeIn) {
			this.timeIn = timeIn;
		}

		public Integer getIsNdb() {
			return isNdb;
		}

		public void setIsNdb(Integer isNdb) {
			this.isNdb = isNdb;
		}

		public BigDecimal getMeal1TimeOut() {
			return meal1TimeOut;
		}

		public void setMeal1TimeOut(BigDecimal meal1TimeOut) {
			this.meal1TimeOut = meal1TimeOut;
		}

		public BigDecimal getMeal1TimeIn() {
			return meal1TimeIn;
		}

		public void setMeal1TimeIn(BigDecimal meal1TimeIn) {
			this.meal1TimeIn = meal1TimeIn;
		}

		public BigDecimal getMeal2TimeOut() {
			return meal2TimeOut;
		}

		public void setMeal2TimeOut(BigDecimal meal2TimeOut) {
			this.meal2TimeOut = meal2TimeOut;
		}

		public BigDecimal getMeal2TimeIn() {
			return meal2TimeIn;
		}

		public void setMeal2TimeIn(BigDecimal meal2TimeIn) {
			this.meal2TimeIn = meal2TimeIn;
		}

		public BigDecimal getTimeOut() {
			return timeOut;
		}

		public void setTimeOut(BigDecimal timeOut) {
			this.timeOut = timeOut;
		}

		public BigDecimal getPayRate() {
			return payRate;
		}

		public void setPayRate(BigDecimal payRate) {
			this.payRate = payRate;
		}

		public String getTk1Value() {
			return tk1Value;
		}

		public void setTk1Value(String tk1Value) {
			this.tk1Value = tk1Value;
		}

		public String getTk2Value() {
			return tk2Value;
		}

		public void setTk2Value(String tk2Value) {
			this.tk2Value = tk2Value;
		}

		public String getTk3Value() {
			return tk3Value;
		}

		public void setTk3Value(String tk3Value) {
			this.tk3Value = tk3Value;
		}

		public String getTk4Value() {
			return tk4Value;
		}

		public void setTk4Value(String tk4Value) {
			this.tk4Value = tk4Value;
		}

		public String getTk5Value() {
			return tk5Value;
		}

		public void setTk5Value(String tk5Value) {
			this.tk5Value = tk5Value;
		}

		public String getTk6Value() {
			return tk6Value;
		}

		public void setTk6Value(String tk6Value) {
			this.tk6Value = tk6Value;
		}

		public String getTk7Value() {
			return tk7Value;
		}

		public void setTk7Value(String tk7Value) {
			this.tk7Value = tk7Value;
		}

		public String getTk8Value() {
			return tk8Value;
		}

		public void setTk8Value(String tk8Value) {
			this.tk8Value = tk8Value;
		}

		public String getTk9Value() {
			return tk9Value;
		}

		public void setTk9Value(String tk9Value) {
			this.tk9Value = tk9Value;
		}

		public String getTk10Value() {
			return tk10Value;
		}

		public void setTk10Value(String tk10Value) {
			this.tk10Value = tk10Value;
		}

		public Integer getProjectLocationId() {
			return projectLocationId;
		}

		public void setProjectLocationId(Integer projectLocationId) {
			this.projectLocationId = projectLocationId;
		}

		public String getWorkStatusDescription() {
			return workStatusDescription;
		}

		public void setWorkStatusDescription(String workStatusDescription) {
			this.workStatusDescription = workStatusDescription;
		}

		public String getWorkZone() {
			return workZone;
		}

		public void setWorkZone(String workZone) {
			this.workZone = workZone;
		}

		public String getGeocode() {
			return geocode;
		}

		public void setGeocode(String geocode) {
			this.geocode = geocode;
		}

		public BigDecimal getUnPaidTravelHoursTo() {
			return unPaidTravelHoursTo;
		}

		public void setUnPaidTravelHoursTo(BigDecimal unPaidTravelHoursTo) {
			this.unPaidTravelHoursTo = unPaidTravelHoursTo;
		}

		public BigDecimal getUnPaidTravelHoursFrom() {
			return unPaidTravelHoursFrom;
		}

		public void setUnPaidTravelHoursFrom(BigDecimal unPaidTravelHoursFrom) {
			this.unPaidTravelHoursFrom = unPaidTravelHoursFrom;
		}

		public BigDecimal getTravelHours() {
			return travelHours;
		}

		public void setTravelHours(BigDecimal travelHours) {
			this.travelHours = travelHours;
		}

		public String getOccupationCode() {
			return occupationCode;
		}

		public void setOccupationCode(String occupationCode) {
			this.occupationCode = occupationCode;
		}

		public String getOccupationDescription() {
			return occupationDescription;
		}

		public void setOccupationDescription(String occupationDescription) {
			this.occupationDescription = occupationDescription;
		}

		public BigDecimal getGuaranteeHours() {
			return guaranteeHours;
		}

		public void setGuaranteeHours(BigDecimal guaranteeHours) {
			this.guaranteeHours = guaranteeHours;
		}

		public Integer getStandardTime() {
			return StandardTime;
		}

		public void setStandardTime(Integer standardTime) {
			StandardTime = standardTime;
		}

		public int getIsApplyGracePeriod1() {
			return isApplyGracePeriod1;
		}

		public void setIsApplyGracePeriod1(int isApplyGracePeriod1) {
			this.isApplyGracePeriod1 = isApplyGracePeriod1;
		}

		public int getIsApplyGracePeriod2() {
			return isApplyGracePeriod2;
		}

		public void setIsApplyGracePeriod2(int isApplyGracePeriod2) {
			this.isApplyGracePeriod2 = isApplyGracePeriod2;
		}

		public int getIsApplyWrapPeriod() {
			return isApplyWrapPeriod;
		}

		public void setIsApplyWrapPeriod(int isApplyWrapPeriod) {
			this.isApplyWrapPeriod = isApplyWrapPeriod;
		}

		public int getIsWalkingMeal1() {
			return isWalkingMeal1;
		}

		public void setIsWalkingMeal1(int isWalkingMeal1) {
			this.isWalkingMeal1 = isWalkingMeal1;
		}
		
	}

	@JsonNaming(PropertyNamingStrategy.PascalCaseStrategy.class)
	private static class ReimbursementDto {
		private String acctPerdiemNonTax;
		private String payRatePerdiemNonTax;
		private String acctPerdiemTax;
		private String payRatePerdiemTax;
		private String acctMileageNonTax;
		private String payRateMileageNonTax;
		private String acctMileageTax;
		private String payRateMileageTax;
		private String acctKitRental;
		private String payRateKitRental;
		private String acctHazard;
		private String payRateHazard;
		private String acctCarAllowance;
		private String payRateCarAllowance;
		private String acctMultiCam;
		private String payRateMultiCam;
		private String acctPerdiemAdv;
		private String payRatePerdiemAdv;
		private String acctMileageAdv;
		private String payRateMileageAdv;
		private String acctMealAllowance;
		private String payRateMealAllowance;
		private String acctSalAdv;
		private String payRateSalAdv;
		private String acctLodgingNonTax;
		private String payRateLodgingNonTax;
		private String acctLodgingTax;
		private String payRateLodgingTax;
		private String acctOther;
		private String payRateOther;

		public ReimbursementDto() {
		}

		public String getAcctPerdiemNonTax() {
			return acctPerdiemNonTax;
		}

		public void setAcctPerdiemNonTax(String acctPerdiemNonTax) {
			this.acctPerdiemNonTax = acctPerdiemNonTax;
		}

		public String getPayRatePerdiemNonTax() {
			return payRatePerdiemNonTax;
		}

		public void setPayRatePerdiemNonTax(String payRatePerdiemNonTax) {
			this.payRatePerdiemNonTax = payRatePerdiemNonTax;
		}

		public String getAcctPerdiemTax() {
			return acctPerdiemTax;
		}

		public void setAcctPerdiemTax(String acctPerdiemTax) {
			this.acctPerdiemTax = acctPerdiemTax;
		}

		public String getPayRatePerdiemTax() {
			return payRatePerdiemTax;
		}

		public void setPayRatePerdiemTax(String payRatePerdiemTax) {
			this.payRatePerdiemTax = payRatePerdiemTax;
		}

		public String getAcctMileageNonTax() {
			return acctMileageNonTax;
		}

		public void setAcctMileageNonTax(String acctMileageNonTax) {
			this.acctMileageNonTax = acctMileageNonTax;
		}

		public String getPayRateMileageNonTax() {
			return payRateMileageNonTax;
		}

		public void setPayRateMileageNonTax(String payRateMileageNonTax) {
			this.payRateMileageNonTax = payRateMileageNonTax;
		}

		public String getAcctMileageTax() {
			return acctMileageTax;
		}

		public void setAcctMileageTax(String acctMileageTax) {
			this.acctMileageTax = acctMileageTax;
		}

		public String getPayRateMileageTax() {
			return payRateMileageTax;
		}

		public void setPayRateMileageTax(String payRateMileageTax) {
			this.payRateMileageTax = payRateMileageTax;
		}

		public String getAcctKitRental() {
			return acctKitRental;
		}

		public void setAcctKitRental(String acctKitRental) {
			this.acctKitRental = acctKitRental;
		}

		public String getPayRateKitRental() {
			return payRateKitRental;
		}

		public void setPayRateKitRental(String payRateKitRental) {
			this.payRateKitRental = payRateKitRental;
		}

		public String getAcctHazard() {
			return acctHazard;
		}

		public void setAcctHazard(String acctHazard) {
			this.acctHazard = acctHazard;
		}

		public String getPayRateHazard() {
			return payRateHazard;
		}

		public void setPayRateHazard(String payRateHazard) {
			this.payRateHazard = payRateHazard;
		}

		public String getAcctCarAllowance() {
			return acctCarAllowance;
		}

		public void setAcctCarAllowance(String acctCarAllowance) {
			this.acctCarAllowance = acctCarAllowance;
		}

		public String getPayRateCarAllowance() {
			return payRateCarAllowance;
		}

		public void setPayRateCarAllowance(String payRateCarAllowance) {
			this.payRateCarAllowance = payRateCarAllowance;
		}

		public String getAcctMultiCam() {
			return acctMultiCam;
		}

		public void setAcctMultiCam(String acctMultiCam) {
			this.acctMultiCam = acctMultiCam;
		}

		public String getPayRateMultiCam() {
			return payRateMultiCam;
		}

		public void setPayRateMultiCam(String payRateMultiCam) {
			this.payRateMultiCam = payRateMultiCam;
		}

		public String getAcctPerdiemAdv() {
			return acctPerdiemAdv;
		}

		public void setAcctPerdiemAdv(String acctPerdiemAdv) {
			this.acctPerdiemAdv = acctPerdiemAdv;
		}

		public String getPayRatePerdiemAdv() {
			return payRatePerdiemAdv;
		}

		public void setPayRatePerdiemAdv(String payRatePerdiemAdv) {
			this.payRatePerdiemAdv = payRatePerdiemAdv;
		}

		public String getAcctMileageAdv() {
			return acctMileageAdv;
		}

		public void setAcctMileageAdv(String acctMileageAdv) {
			this.acctMileageAdv = acctMileageAdv;
		}

		public String getPayRateMileageAdv() {
			return payRateMileageAdv;
		}

		public void setPayRateMileageAdv(String payRateMileageAdv) {
			this.payRateMileageAdv = payRateMileageAdv;
		}

		public String getAcctMealAllowance() {
			return acctMealAllowance;
		}

		public void setAcctMealAllowance(String acctMealAllowance) {
			this.acctMealAllowance = acctMealAllowance;
		}

		public String getPayRateMealAllowance() {
			return payRateMealAllowance;
		}

		public void setPayRateMealAllowance(String payRateMealAllowance) {
			this.payRateMealAllowance = payRateMealAllowance;
		}

		public String getAcctSalAdv() {
			return acctSalAdv;
		}

		public void setAcctSalAdv(String acctSalAdv) {
			this.acctSalAdv = acctSalAdv;
		}

		public String getPayRateSalAdv() {
			return payRateSalAdv;
		}

		public void setPayRateSalAdv(String payRateSalAdv) {
			this.payRateSalAdv = payRateSalAdv;
		}

		public String getAcctLodgingNonTax() {
			return acctLodgingNonTax;
		}

		public void setAcctLodgingNonTax(String acctLodgingNonTax) {
			this.acctLodgingNonTax = acctLodgingNonTax;
		}

		public String getPayRateLodgingNonTax() {
			return payRateLodgingNonTax;
		}

		public void setPayRateLodgingNonTax(String payRateLodgingNonTax) {
			this.payRateLodgingNonTax = payRateLodgingNonTax;
		}

		public String getAcctLodgingTax() {
			return acctLodgingTax;
		}

		public void setAcctLodgingTax(String acctLodgingTax) {
			this.acctLodgingTax = acctLodgingTax;
		}

		public String getPayRateLodgingTax() {
			return payRateLodgingTax;
		}

		public void setPayRateLodgingTax(String payRateLodgingTax) {
			this.payRateLodgingTax = payRateLodgingTax;
		}

		public String getAcctOther() {
			return acctOther;
		}

		public void setAcctOther(String acctOther) {
			this.acctOther = acctOther;
		}

		public String getPayRateOther() {
			return payRateOther;
		}

		public void setPayRateOther(String payRateOther) {
			this.payRateOther = payRateOther;
		}

	}

	public String getTimecardTrackingId() {
		return timecardTrackingId;
	}

	public void setTimecardTrackingId(String timecardTrackingId) {
		this.timecardTrackingId = timecardTrackingId;
	}

	public String getTimecardVendorTrackingId() {
		return timecardVendorTrackingId;
	}

	public void setTimecardVendorTrackingId(String timecardVendorTrackingId) {
		this.timecardVendorTrackingId = timecardVendorTrackingId;
	}

	public String getTcDocumentPageNumbers() {
		return tcDocumentPageNumbers;
	}

	public void setTcDocumentPageNumbers(String tcDocumentPageNumbers) {
		this.tcDocumentPageNumbers = tcDocumentPageNumbers;
	}

	public String getPayrollCompany() {
		return payrollCompany;
	}

	public void setPayrollCompany(String payrollCompany) {
		this.payrollCompany = payrollCompany;
	}

	public String getWeekEndingDate() {
		return weekEndingDate;
	}

	public void setWeekEndingDate(String weekEndingDate) {
		this.weekEndingDate = weekEndingDate;
	}

	public String getProductionCompany() {
		return productionCompany;
	}

	public void setProductionCompany(String productionCompany) {
		this.productionCompany = productionCompany;
	}

	public String getProject() {
		return project;
	}

	public void setProject(String project) {
		this.project = project;
	}

	public String getSchedule() {
		return schedule;
	}

	public void setSchedule(String schedule) {
		this.schedule = schedule;
	}

	public String getPayRate() {
		return payRate;
	}

	public void setPayRate(String payRate) {
		this.payRate = payRate;
	}

	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
	}

	public Integer getIsCfwtExempt() {
		return isCfwtExempt;
	}

	public void setIsCfwtExempt(Integer isCfwtExempt) {
		this.isCfwtExempt = isCfwtExempt;
	}

	public int getIsPayPremiumOt() {
		return isPayPremiumOt;
	}

	public void setIsPayPremiumOt(int isPayPremiumOt) {
		this.isPayPremiumOt = isPayPremiumOt;
	}

	public Integer getProjectLocationId() {
		return projectLocationId;
	}

	public void setProjectLocationId(Integer projectLocationId) {
		this.projectLocationId = projectLocationId;
	}

	public EmployeeDto getEmployee() {
		return employee;
	}

	public void setEmployee(EmployeeDto employee) {
		this.employee = employee;
	}

	public OccupationDto getOccupation() {
		return occupation;
	}

	public void setOccupation(OccupationDto occupation) {
		this.occupation = occupation;
	}

	public ContractDto getContract() {
		return contract;
	}

	public void setContract(ContractDto contract) {
		this.contract = contract;
	}

	public DealMemoDto getDealMemo() {
		return dealMemo;
	}

	public void setDealMemo(DealMemoDto dealMemo) {
		this.dealMemo = dealMemo;
	}

	public List<TimecardDetailsDto> getTimecardDetails() {
		return timecardDetails;
	}

	public void setTimecardDetails(List<TimecardDetailsDto> timecardDetails) {
		this.timecardDetails = timecardDetails;
	}

	public ReimbursementDto getReimbursement() {
		return reimbursement;
	}

	public void setReimbursement(ReimbursementDto reimbursement) {
		this.reimbursement = reimbursement;
	}

}
