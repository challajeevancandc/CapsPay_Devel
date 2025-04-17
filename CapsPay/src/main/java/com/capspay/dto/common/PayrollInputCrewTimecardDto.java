package com.capspay.dto.common;

import java.math.BigDecimal;
import java.util.List;

import com.fasterxml.jackson.databind.PropertyNamingStrategy;
import com.fasterxml.jackson.databind.annotation.JsonNaming;


public class PayrollInputCrewTimecardDto {

    private Long timecardHeaderId;
    private String headerItemId;
    private String tcDocumentPageNumbers;
    private String startOfWeek;
    private Integer clientId;
    private Integer projectId;
    private String notes;
    private int isCfwtExempt = 0;
    private int isPayPremiumOt = 0;
    private Integer projectLocationId;
    private String projectLocationName;
    private Integer hireLocationId;
    private String hireLocationName;
    private String hireLocationCode;
    private String rateUnit;
    private int guaranteeDays = 0;
    private Integer contractUnionId;
    private Integer contractId;

    private EmployeeDto employee;
    private OccupationDto occupation;
    private UnionDto union;
    private DealMemoDto dealMemo;
    private List<TimecardDetailsDto> timecardDetails;
    private List<ReimbursementDto> reimbursements;

    public PayrollInputCrewTimecardDto() {
    }


    public static class EmployeeDto {
        private Integer eorId;
        private Integer employeeTypeId;
        private String empType;
        private Integer eorEmployeeId;
        private String ssn;
        private String firstName;
        private String lastName;
        private String middleName;
        private String loanOutName;
        private Integer loanOutId;

        public EmployeeDto() {
        }

        public Integer getEorId() {
            return eorId;
        }

        public void setEorId(Integer eorId) {
            this.eorId = eorId;
        }

        public Integer getEmployeeTypeId() {
            return employeeTypeId;
        }

        public void setEmployeeTypeId(Integer employeeTypeId) {
            this.employeeTypeId = employeeTypeId;
        }

        public String getEmpType() {
            return empType;
        }

        public void setEmpType(String empType) {
            this.empType = empType;
        }

        public Integer getEorEmployeeId() {
            return eorEmployeeId;
        }

        public void setEorEmployeeId(Integer eorEmployeeId) {
            this.eorEmployeeId = eorEmployeeId;
        }

        public String getSsn() {
            return ssn;
        }

        public void setSsn(String ssn) {
            this.ssn = ssn;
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

        public String getLoanOutName() {
            return loanOutName;
        }

        public void setLoanOutName(String loanOutName) {
            this.loanOutName = loanOutName;
        }

        public Integer getLoanOutId() {
            return loanOutId;
        }

        public void setLoanOutId(Integer loanOutId) {
            this.loanOutId = loanOutId;
        }

    }


    public static class OccupationDto {
        String occCode;
        String occDesc;

        String dayOccDesc;
        String dayOccCode;

        private int contractUnionScheduleOccupationId;

        public OccupationDto() {
        }

        public String getOccCode() {
            return occCode;
        }

        public void setOccCode(String occCode) {
            this.occCode = occCode;
        }

        public String getOccDesc() {
            return occDesc;
        }

        public void setOccDesc(String occDesc) {
            this.occDesc = occDesc;
        }

        public String getDayOccDesc() {
            return dayOccDesc;
        }

        public void setDayOccDesc(String dayOccDesc) {
            this.dayOccDesc = dayOccDesc;
        }

        public String getDayOccCode() {
            return dayOccCode;
        }

        public void setDayOccCode(String dayOccCode) {
            this.dayOccCode = dayOccCode;
        }

        public int getContractUnionScheduleOccupationId() {
            return contractUnionScheduleOccupationId;
        }

        public void setContractUnionScheduleOccupationId(int contractUnionScheduleOccupationId) {
            this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
        }
    }


    public static class UnionDto {
        private Integer unionLocalId;
        private String unionId;
        private String unionDescription;

        public UnionDto() {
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

        public String getUnionDescription() {
            return unionDescription;
        }

        public void setUnionDescription(String unionDescription) {
            this.unionDescription = unionDescription;
        }
    }


    public static class DealMemoDto {

        private BigDecimal negotiationRate = BigDecimal.ZERO;
        private BigDecimal guaranteeHours = BigDecimal.ZERO;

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

    }


    public static class TimecardDetailsDto {
        private Long timecardDayId;
        private Long timecardHeaderId;
		private String lineItemId;
        private String gridDate;
        private Integer isHalfDay = 0;
        private BigDecimal timeIn = BigDecimal.ZERO;
        private Integer isNdb = 0;
        private BigDecimal ndbOut = BigDecimal.ZERO;
        private BigDecimal ndbIn = BigDecimal.ZERO;
        private BigDecimal meal1TimeOut = BigDecimal.ZERO;
        private BigDecimal meal1TimeIn = BigDecimal.ZERO;
        private BigDecimal meal2TimeOut = BigDecimal.ZERO;
        private BigDecimal meal2TimeIn = BigDecimal.ZERO;
        private BigDecimal timeOut = BigDecimal.ZERO;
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
        private Integer projectLocationId;
        private String projectLocationName;
        private String workStatus;
        private Integer workStatusId;
        private String workZone;
        private Integer workZoneId;
        private BigDecimal unPaidTravelHoursTo = BigDecimal.ZERO; // Hotel to Set
        private BigDecimal unPaidTravelHoursFrom = BigDecimal.ZERO; // Set to Hotel
        private BigDecimal travelHours = BigDecimal.ZERO; // Drive Time
        private OccupationDto occupation;
        private DealMemoDto dealMemo;
        private Integer standardTime;
        private int isApplyGracePeriod1 = 0; //Meal 1 Grace
        private int isApplyGracePeriod2 = 0; //Meal 2 Grace
        private int isApplyWrapPeriod = 0; //Wrap Grace
        private int isWalkingMeal1 = 0; // Walking
        private int isWalkingMeal2 = 0;

        private Integer isHoliday=0;
        private Integer onProd = 0;

        public TimecardDetailsDto() {
        }


        public Long getTimecardDayId() {
            return timecardDayId;
        }

        public void setTimecardDayId(Long timecardDayId) {
            this.timecardDayId = timecardDayId;
        }

        public Long getTimecardHeaderId() {
            return timecardHeaderId;
        }

        public void setTimecardHeaderId(Long timecardHeaderId) {
            this.timecardHeaderId = timecardHeaderId;
        }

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

        public BigDecimal getNdbOut() {
            return ndbOut;
        }

        public void setNdbOut(BigDecimal ndbOut) {
            this.ndbOut = ndbOut;
        }

        public BigDecimal getNdbIn() {
            return ndbIn;
        }

        public void setNdbIn(BigDecimal ndbIn) {
            this.ndbIn = ndbIn;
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

        public String getProjectLocationName() {
            return projectLocationName;
        }

        public void setProjectLocationName(String projectLocationName) {
            this.projectLocationName = projectLocationName;
        }

        public String getWorkStatus() {
            return workStatus;
        }

        public void setWorkStatus(String workStatus) {
            this.workStatus = workStatus;
        }

        public Integer getWorkStatusId() {
            return workStatusId;
        }

        public void setWorkStatusId(Integer workStatusId) {
            this.workStatusId = workStatusId;
        }

        public String getWorkZone() {
            return workZone;
        }

        public void setWorkZone(String workZone) {
            this.workZone = workZone;
        }

        public Integer getWorkZoneId() {
            return workZoneId;
        }

        public void setWorkZoneId(Integer workZoneId) {
            this.workZoneId = workZoneId;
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

        public OccupationDto getOccupation() {
            return occupation;
        }

        public void setOccupation(OccupationDto occupation) {
            this.occupation = occupation;
        }

        public DealMemoDto getDealMemo() {
            return dealMemo;
        }

        public void setDealMemo(DealMemoDto dealMemo) {
            this.dealMemo = dealMemo;
        }

        public Integer getStandardTime() {
            return standardTime;
        }

        public void setStandardTime(Integer standardTime) {
            this.standardTime = standardTime;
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

		public String getLineItemId() {
			return lineItemId;
		}

		public void setLineItemId(String lineItemId) {
			this.lineItemId = lineItemId;
		}

        public int getIsWalkingMeal2() {
            return isWalkingMeal2;
        }

        public void setIsWalkingMeal2(int isWalkingMeal2) {
            this.isWalkingMeal2 = isWalkingMeal2;
        }

        public Integer getIsHoliday() {
            return isHoliday;
        }

        public void setIsHoliday(Integer isHoliday) {
            this.isHoliday = isHoliday;
        }

        public Integer getOnProd() {
            return onProd;
        }

        public void setOnProd(Integer onProd) {
            this.onProd = onProd;
        }
    }


    public static class ReimbursementDto {
		private Long timecardExpenseId;
		private String expenseItemId;
        private String expenseName;
        private Integer expenseDefId;
        private BigDecimal expenseRate;
        private String expenseDate;
        private String expenseTK1;
        private BigDecimal expenseQuantity;
        private Integer projectLocationId;
        private String projectLocationName;
        private BigDecimal expenseTotal;
        private List<String> rentalDays;

        public ReimbursementDto() {
        }

        public Long getTimecardExpenseId() {
            return timecardExpenseId;
        }

        public void setTimecardExpenseId(Long timecardExpenseId) {
            this.timecardExpenseId = timecardExpenseId;
        }

        public String getExpenseItemId() {
            return expenseItemId;
        }

        public void setExpenseItemId(String expenseItemId) {
            this.expenseItemId = expenseItemId;
        }

        public String getExpenseName() {
            return expenseName;
        }

        public void setExpenseName(String expenseName) {
            this.expenseName = expenseName;
        }

        public Integer getExpenseDefId() {
            return expenseDefId;
        }

        public void setExpenseDefId(Integer expenseDefId) {
            this.expenseDefId = expenseDefId;
        }

        public BigDecimal getExpenseRate() {
            return expenseRate;
        }

        public void setExpenseRate(BigDecimal expenseRate) {
            this.expenseRate = expenseRate;
        }

        public String getExpenseDate() {
            return expenseDate;
        }

        public void setExpenseDate(String expenseDate) {
            this.expenseDate = expenseDate;
        }

        public String getExpenseTK1() {
            return expenseTK1;
        }

        public void setExpenseTK1(String expenseTK1) {
            this.expenseTK1 = expenseTK1;
        }

        public BigDecimal getExpenseQuantity() {
            return expenseQuantity;
        }

        public void setExpenseQuantity(BigDecimal expenseQuantity) {
            this.expenseQuantity = expenseQuantity;
        }

        public Integer getProjectLocationId() {
            return projectLocationId;
        }

        public void setProjectLocationId(Integer projectLocationId) {
            this.projectLocationId = projectLocationId;
        }

        public String getProjectLocationName() {
            return projectLocationName;
        }

        public void setProjectLocationName(String projectLocationName) {
            this.projectLocationName = projectLocationName;
        }

        public BigDecimal getExpenseTotal() {
            return expenseTotal;
        }

        public void setExpenseTotal(BigDecimal expenseTotal) {
            this.expenseTotal = expenseTotal;
        }

        public List<String> getRentalDays() {
            return rentalDays;
        }

        public void setRentalDays(List<String> rentalDays) {
            this.rentalDays = rentalDays;
        }
    }


    public Long getTimecardHeaderId() {
        return timecardHeaderId;
    }

    public void setTimecardHeaderId(Long timecardHeaderId) {
        this.timecardHeaderId = timecardHeaderId;
    }

    public String getHeaderItemId() {
        return headerItemId;
    }

    public void setHeaderItemId(String headerItemId) {
        this.headerItemId = headerItemId;
    }

    public String getTcDocumentPageNumbers() {
        return tcDocumentPageNumbers;
    }

    public void setTcDocumentPageNumbers(String tcDocumentPageNumbers) {
        this.tcDocumentPageNumbers = tcDocumentPageNumbers;
    }

    public String getStartOfWeek() {
        return startOfWeek;
    }

    public void setStartOfWeek(String startOfWeek) {
        this.startOfWeek = startOfWeek;
    }

    public Integer getClientId() {
        return clientId;
    }

    public void setClientId(Integer clientId) {
        this.clientId = clientId;
    }

    public Integer getProjectId() {
        return projectId;
    }

    public void setProjectId(Integer projectId) {
        this.projectId = projectId;
    }

    public String getNotes() {
        return notes;
    }

    public void setNotes(String notes) {
        this.notes = notes;
    }

    public int getIsCfwtExempt() {
        return isCfwtExempt;
    }

    public void setIsCfwtExempt(int isCfwtExempt) {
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

    public Integer getHireLocationId() {
        return hireLocationId;
    }

    public void setHireLocationId(Integer hireLocationId) {
        this.hireLocationId = hireLocationId;
    }

    public String getRateUnit() {
        return rateUnit;
    }

    public void setRateUnit(String rateUnit) {
        this.rateUnit = rateUnit;
    }

    public int getGuaranteeDays() {
        return guaranteeDays;
    }

    public void setGuaranteeDays(int guaranteeDays) {
        this.guaranteeDays = guaranteeDays;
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

    public UnionDto getUnion() {
        return union;
    }

    public void setUnion(UnionDto union) {
        this.union = union;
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

    public List<ReimbursementDto> getReimbursements() {
        return reimbursements;
    }

    public void setReimbursements(List<ReimbursementDto> reimbursements) {
        this.reimbursements = reimbursements;
    }

    public String getProjectLocationName() {
        return projectLocationName;
    }

    public void setProjectLocationName(String projectLocationName) {
        this.projectLocationName = projectLocationName;
    }

    public String getHireLocationName() {
        return hireLocationName;
    }

    public void setHireLocationName(String hireLocationName) {
        this.hireLocationName = hireLocationName;
    }

    public String getHireLocationCode() {
        return hireLocationCode;
    }

    public void setHireLocationCode(String hireLocationCode) {
        this.hireLocationCode = hireLocationCode;
    }

    public Integer getContractUnionId() {
        return contractUnionId;
    }

    public void setContractUnionId(Integer contractUnionId) {
        this.contractUnionId = contractUnionId;
    }

    public Integer getContractId() {
        return contractId;
    }

    public void setContractId(Integer contractId) {
        this.contractId = contractId;
    }
}
