package com.capspay.dto.timecard;

import java.math.BigDecimal;
import java.util.List;

import com.fasterxml.jackson.databind.PropertyNamingStrategy;
import com.fasterxml.jackson.databind.annotation.JsonNaming;

public class AutomationInputDto {
	
	private CapspayTimecardHeader capspayTimecardHeader;
	private List<TimecardDetailsDto> capspayTimecardDetails;
	private Long batchId;
	private int isReworkRequired;
	private Long projectId;
	private Long clientId;
	
	public AutomationInputDto() {}

	
	
	private static class CapspayTimecardHeader {
		
		private Long timecardHeaderId;
		private String tcDocumentPageNumbers;
		private String payrollCompany;
		private String weekEndingDate;
		private String weekStartDate;
		private String productionCompany;
		private String project;
		private String union;
		private String schedule;
		private BigDecimal payRate;
		private BigDecimal expectedTotal;
		private BigDecimal actualTotal;
		private String account;
		private String fringeAccount;
		private String location;
		private String onProd;
		private String offProd;
		private String contractType;
		
		private List<String> comment;
		private EmployeeDto employee;
		private OccupationDto occupation;
		private ContractDto contract;
		private DealMemoDto dealMemo;
		private VacationDetailsDto vacationDetails;
		private WorkZoneDto workZone;
		private List<TimecardGrossDetails> grossDetails;
		private List<ReimbursementDetailsDto> expenseDetails;
		
		public CapspayTimecardHeader() {}


		public Long getTimecardHeaderId() {
			return timecardHeaderId;
		}

		public void setTimecardHeaderId(Long timecardHeaderId) {
			this.timecardHeaderId = timecardHeaderId;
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

		public String getWeekStartDate() {
			return weekStartDate;
		}

		public void setWeekStartDate(String weekStartDate) {
			this.weekStartDate = weekStartDate;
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

		public String getUnion() {
			return union;
		}

		public void setUnion(String union) {
			this.union = union;
		}

		public String getSchedule() {
			return schedule;
		}

		public void setSchedule(String schedule) {
			this.schedule = schedule;
		}

		public BigDecimal getPayRate() {
			return payRate;
		}

		public void setPayRate(BigDecimal payRate) {
			this.payRate = payRate;
		}

		public BigDecimal getExpectedTotal() {
			return expectedTotal;
		}

		public void setExpectedTotal(BigDecimal expectedTotal) {
			this.expectedTotal = expectedTotal;
		}

		public String getAccount() {
			return account;
		}

		public void setAccount(String account) {
			this.account = account;
		}

		public String getFringeAccount() {
			return fringeAccount;
		}

		public void setFringeAccount(String fringeAccount) {
			this.fringeAccount = fringeAccount;
		}

		public String getLocation() {
			return location;
		}

		public void setLocation(String location) {
			this.location = location;
		}

		public String getOnProd() {
			return onProd;
		}

		public void setOnProd(String onProd) {
			this.onProd = onProd;
		}

		public String getOffProd() {
			return offProd;
		}

		public void setOffProd(String offProd) {
			this.offProd = offProd;
		}

		public List<String> getComment() {
			return comment;
		}

		public void setComment(List<String> comment) {
			this.comment = comment;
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

		public VacationDetailsDto getVacationDetails() {
			return vacationDetails;
		}

		public void setVacationDetails(VacationDetailsDto vacationDetails) {
			this.vacationDetails = vacationDetails;
		}

		public WorkZoneDto getWorkZone() {
			return workZone;
		}

		public void setWorkZone(WorkZoneDto workZone) {
			this.workZone = workZone;
		}

		public String getContractType() {
			return contractType;
		}

		public void setContractType(String contractType) {
			this.contractType = contractType;
		}


		public List<TimecardGrossDetails> getGrossDetails() {
			return grossDetails;
		}


		public void setGrossDetails(List<TimecardGrossDetails> grossDetails) {
			this.grossDetails = grossDetails;
		}


		public BigDecimal getActualTotal() {
			return actualTotal;
		}


		public void setActualTotal(BigDecimal actualTotal) {
			this.actualTotal = actualTotal;
		}


		public List<ReimbursementDetailsDto> getExpenseDetails() {
			return expenseDetails;
		}


		public void setExpenseDetails(List<ReimbursementDetailsDto> expenseDetails) {
			this.expenseDetails = expenseDetails;
		}		
	}
	
	
	
	private static class EmployeeDto {
		private String code;
		private String name;
		private Long taxId;
		private String loanOut;
		private String gender;
		private String email;
		
		public EmployeeDto() {}

		public String getCode() {
			return code;
		}
		public void setCode(String code) {
			this.code = code;
		}
		public String getName() {
			return name;
		}
		public void setName(String name) {
			this.name = name;
		}
		
		public Long getTaxId() {
			return taxId;
		}

		public void setTaxId(Long taxId) {
			this.taxId = taxId;
		}

		public String getLoanOut() {
			return loanOut;
		}
		public void setLoanOut(String loanOut) {
			this.loanOut = loanOut;
		}
		public String getGender() {
			return gender;
		}
		public void setGender(String gender) {
			this.gender = gender;
		}
		public String getEmail() {
			return email;
		}
		public void setEmail(String email) {
			this.email = email;
		}
	}
	
	
	private static class OccupationDto {
		String code;
		String name;
		
		public OccupationDto() {}
		
		public String getCode() {
			return code;
		}
		public void setCode(String code) {
			this.code = code;
		}
		public String getName() {
			return name;
		}
		public void setName(String name) {
			this.name = name;
		}
	}
	
	
	private static class ContractDto {
		String code;
		String name;
		
		public ContractDto() {}

		public String getCode() {
			return code;
		}
		public void setCode(String code) {
			this.code = code;
		}
		public String getName() {
			return name;
		}
		public void setName(String name) {
			this.name = name;
		}
	}
	
	
	private static class DealMemoDto{
		private BigDecimal rate;
		private BigDecimal guaranteedHours;
		private Integer guaranteedDays;
		private BigDecimal guaranteedGross;
		private String frequency;
		
		public DealMemoDto() {}

		public BigDecimal getRate() {
			return rate;
		}

		public void setRate(BigDecimal rate) {
			this.rate = rate;
		}

		public BigDecimal getGuaranteedHours() {
			return guaranteedHours;
		}

		public void setGuaranteedHours(BigDecimal guaranteedHours) {
			this.guaranteedHours = guaranteedHours;
		}

		public Integer getGuaranteedDays() {
			return guaranteedDays;
		}

		public void setGuaranteedDays(Integer guaranteedDays) {
			this.guaranteedDays = guaranteedDays;
		}

		public BigDecimal getGuaranteedGross() {
			return guaranteedGross;
		}

		public void setGuaranteedGross(BigDecimal guaranteedGross) {
			this.guaranteedGross = guaranteedGross;
		}

		public String getFrequency() {
			return frequency;
		}

		public void setFrequency(String frequency) {
			this.frequency = frequency;
		}
		
	}	
	
	private static class CovidStipendDto {
		private Long timecardExpenseCovidStipendId;
		private String year;
        private String covidTestDate;
        private String aicp;
        private BigDecimal covidStipend;
        
        public CovidStipendDto() {}

		public Long getTimecardExpenseCovidStipendId() {
			return timecardExpenseCovidStipendId;
		}
		public void setTimecardExpenseCovidStipendId(Long timecardExpenseCovidStipendId) {
			this.timecardExpenseCovidStipendId = timecardExpenseCovidStipendId;
		}
		public String getYear() {
			return year;
		}
		public void setYear(String year) {
			this.year = year;
		}
		public String getCovidTestDate() {
			return covidTestDate;
		}
		public void setCovidTestDate(String covidTestDate) {
			this.covidTestDate = covidTestDate;
		}
		public String getAicp() {
			return aicp;
		}
		public void setAicp(String aicp) {
			this.aicp = aicp;
		}
		public BigDecimal getCovidStipend() {
			return covidStipend;
		}
		public void setCovidStipend(BigDecimal covidStipend) {
			this.covidStipend = covidStipend;
		}
        
	}
	
	
	private static class WorkZoneDto {
        private String studio;
        private String driveTo;
        private String busTo;
        private String distant;
        
        public WorkZoneDto() {}
        
		public String getStudio() {
			return studio;
		}
		public void setStudio(String studio) {
			this.studio = studio;
		}
		public String getDriveTo() {
			return driveTo;
		}
		public void setDriveTo(String driveTo) {
			this.driveTo = driveTo;
		}
		public String getBusTo() {
			return busTo;
		}
		public void setBusTo(String busTo) {
			this.busTo = busTo;
		}
		public String getDistant() {
			return distant;
		}
		public void setDistant(String distant) {
			this.distant = distant;
		}
    }
	
	
	private static class VacationDetailsDto {
    private BigDecimal paidVacation;
    private BigDecimal paidHoliday;
    private BigDecimal otherFringeDetails;
    private BigDecimal productionFee;
    private BigDecimal accruedFringes;
    
    public VacationDetailsDto() {}

	public BigDecimal getPaidVacation() {
		return paidVacation;
	}
	public void setPaidVacation(BigDecimal paidVacation) {
		this.paidVacation = paidVacation;
	}
	public BigDecimal getPaidHoliday() {
		return paidHoliday;
	}
	public void setPaidHoliday(BigDecimal paidHoliday) {
		this.paidHoliday = paidHoliday;
	}
	public BigDecimal getOtherFringeDetails() {
		return otherFringeDetails;
	}
	public void setOtherFringeDetails(BigDecimal otherFringesDetails) {
		this.otherFringeDetails = otherFringesDetails;
	}
	public BigDecimal getProductionFee() {
		return productionFee;
	}
	public void setProductionFee(BigDecimal productionFee) {
		this.productionFee = productionFee;
	}
	public BigDecimal getAccruedFringes() {
		return accruedFringes;
	}
	public void setAccruedFringes(BigDecimal accruedFringes) {
		this.accruedFringes = accruedFringes;
	}
}
	
	
	private static class TimecardDetailsDto {
		private Long timecardDayId;
		private Long timecardGrossId;
		private String earnedDate;
		private String weekDay;
		private OccupationDto occupation;
		private String travel;
		private String locationType;
		private String dayType;
		private BigDecimal callTime;
		private BigDecimal meal1Out;
		private BigDecimal meal1In;
		private BigDecimal meal2Out;
		private BigDecimal meal2In;
		private BigDecimal wrapTime;
		private Double rate;
		private String accountCode;
		private String location;
		private String set;
		private String workState;
		private String workCity;
		private String ndb;
		private GrossByPayTypeDto grossByPayType;
		private SummerizedTotalDto summerizedTotal;
		private Integer standardTime;
		
		public TimecardDetailsDto() {}

		public Long getTimecardDayId() {
			return timecardDayId;
		}

		public void setTimecardDayId(Long timecardDayId) {
			this.timecardDayId = timecardDayId;
		}

		public Long getTimecardGrossId() {
			return timecardGrossId;
		}

		public void setTimecardGrossId(Long timecardGrossId) {
			this.timecardGrossId = timecardGrossId;
		}

		public String getEarnedDate() {
			return earnedDate;
		}

		public void setEarnedDate(String earnedDate) {
			this.earnedDate = earnedDate;
		}

		public String getWeekDay() {
			return weekDay;
		}

		public void setWeekDay(String weekDay) {
			this.weekDay = weekDay;
		}

		public OccupationDto getOccupation() {
			return occupation;
		}

		public void setOccupation(OccupationDto occupation) {
			this.occupation = occupation;
		}

		public String getTravel() {
			return travel;
		}

		public void setTravel(String travel) {
			this.travel = travel;
		}

		public String getLocationType() {
			return locationType;
		}

		public void setLocationType(String locationType) {
			this.locationType = locationType;
		}

		public String getDayType() {
			return dayType;
		}

		public void setDayType(String dayType) {
			this.dayType = dayType;
		}

		public BigDecimal getCallTime() {
			return callTime;
		}

		public void setCallTime(BigDecimal callTime) {
			this.callTime = callTime;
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

		public BigDecimal getWrapTime() {
			return wrapTime;
		}

		public void setWrapTime(BigDecimal wrapTime) {
			this.wrapTime = wrapTime;
		}

		public Double getRate() {
			return rate;
		}

		public void setRate(Double rate) {
			this.rate = rate;
		}

		public String getAccountCode() {
			return accountCode;
		}

		public void setAccountCode(String accountCode) {
			this.accountCode = accountCode;
		}

		public String getLocation() {
			return location;
		}

		public void setLocation(String location) {
			this.location = location;
		}

		public String getSet() {
			return set;
		}

		public void setSet(String set) {
			this.set = set;
		}

		public String getWorkState() {
			return workState;
		}

		public void setWorkState(String workState) {
			this.workState = workState;
		}

		public String getWorkCity() {
			return workCity;
		}

		public void setWorkCity(String workCity) {
			this.workCity = workCity;
		}

		public String getNdb() {
			return ndb;
		}

		public void setNdb(String ndb) {
			this.ndb = ndb;
		}

		public GrossByPayTypeDto getGrossByPayType() {
			return grossByPayType;
		}

		public void setGrossByPayType(GrossByPayTypeDto grossByPayType) {
			this.grossByPayType = grossByPayType;
		}

		public Integer getStandardTime() {
			return standardTime;
		}

		public void setStandardTime(Integer standardTime) {
			this.standardTime = standardTime;
		}

		public SummerizedTotalDto getSummerizedTotal() {
			return summerizedTotal;
		}

		public void setSummerizedTotal(SummerizedTotalDto summerizedTotal) {
			this.summerizedTotal = summerizedTotal;
		}
		
	}
	
	
	
	private static class GrossByPayTypeDto {
		private BigDecimal gp_st;
		private BigDecimal gp_mps;
		private BigDecimal gp_1_5G;
		private BigDecimal gp_1_5X;
		private BigDecimal gp_2X;
		private BigDecimal gp_2_5X;
		private BigDecimal gp_3X;
		private BigDecimal gp_4X;
		private BigDecimal gp_5X;
		private BigDecimal gp_6X;
        private String gp_turnAround;
        private String gp_travel;
        private String gp_other;
        
        public GrossByPayTypeDto() {}

		

		public BigDecimal getGp_st() {
			return gp_st;
		}

		public void setGp_st(BigDecimal gp_st) {
			this.gp_st = gp_st;
		}

		public BigDecimal getGp_mps() {
			return gp_mps;
		}

		public void setGp_mps(BigDecimal gp_mps) {
			this.gp_mps = gp_mps;
		}

		public String getGp_turnAround() {
			return gp_turnAround;
		}

		public void setGp_turnAround(String gp_turnAround) {
			this.gp_turnAround = gp_turnAround;
		}

		public String getGp_travel() {
			return gp_travel;
		}

		public void setGp_travel(String gp_travel) {
			this.gp_travel = gp_travel;
		}

		public String getGp_other() {
			return gp_other;
		}

		public void setGp_other(String gp_other) {
			this.gp_other = gp_other;
		}

		public BigDecimal getGp_1_5G() {
			return gp_1_5G;
		}

		public void setGp_1_5G(BigDecimal gp_1_5g) {
			gp_1_5G = gp_1_5g;
		}

		public BigDecimal getGp_1_5X() {
			return gp_1_5X;
		}

		public void setGp_1_5X(BigDecimal gp_1_5x) {
			gp_1_5X = gp_1_5x;
		}

		public BigDecimal getGp_2X() {
			return gp_2X;
		}

		public void setGp_2X(BigDecimal gp_2x) {
			gp_2X = gp_2x;
		}

		public BigDecimal getGp_2_5X() {
			return gp_2_5X;
		}

		public void setGp_2_5X(BigDecimal gp_2_5x) {
			gp_2_5X = gp_2_5x;
		}

		public BigDecimal getGp_3X() {
			return gp_3X;
		}

		public void setGp_3X(BigDecimal gp_3x) {
			gp_3X = gp_3x;
		}

		public BigDecimal getGp_4X() {
			return gp_4X;
		}

		public void setGp_4X(BigDecimal gp_4x) {
			gp_4X = gp_4x;
		}

		public BigDecimal getGp_5X() {
			return gp_5X;
		}

		public void setGp_5X(BigDecimal gp_5x) {
			gp_5X = gp_5x;
		}

		public BigDecimal getGp_6X() {
			return gp_6X;
		}

		public void setGp_6X(BigDecimal gp_6x) {
			gp_6X = gp_6x;
		}
		
	}
	
	
	private static class SummerizedTotalDto {
		private String account;
        private BigDecimal rate;
        private String type;
        private BigDecimal hours;
        private BigDecimal total;
        
        public SummerizedTotalDto() {}

		public String getAccount() {
			return account;
		}
		public void setAccount(String account) {
			this.account = account;
		}
		public BigDecimal getRate() {
			return rate;
		}
		public void setRate(BigDecimal rate) {
			this.rate = rate;
		}
		public String getType() {
			return type;
		}
		public void setType(String type) {
			this.type = type;
		}
		public BigDecimal getHours() {
			return hours;
		}
		public void setHours(BigDecimal hours) {
			this.hours = hours;
		}
		public BigDecimal getTotal() {
			return total;
		}
		public void setTotal(BigDecimal total) {
			this.total = total;
		}    
	}
	
	private static class TimecardGrossDetails {
		private Long timecardDayId;
		private String date;
		private String hoursWorked;
		private String multiplier;
		private BigDecimal hourlyPayRate;
		private String payTypeCode;
		private String costCode;
		private BigDecimal gross;
		private String workState;
		private String jobTitle;
		private String sortOrder;	
		
		public TimecardGrossDetails() {}

		public Long getTimecardDayId() {
			return timecardDayId;
		}

		public void setTimecardDayId(Long timecardDayId) {
			this.timecardDayId = timecardDayId;
		}

		public String getDate() {
			return date;
		}

		public void setDate(String date) {
			this.date = date;
		}

		public String getHoursWorked() {
			return hoursWorked;
		}

		public void setHoursWorked(String hoursWorked) {
			this.hoursWorked = hoursWorked;
		}

		public String getMultiplier() {
			return multiplier;
		}

		public void setMultiplier(String multiplier) {
			this.multiplier = multiplier;
		}

		public BigDecimal getHourlyPayRate() {
			return hourlyPayRate;
		}

		public void setHourlyPayRate(BigDecimal hourlyPayRate) {
			this.hourlyPayRate = hourlyPayRate;
		}

		public String getPayTypeCode() {
			return payTypeCode;
		}

		public void setPayTypeCode(String payTypeCode) {
			this.payTypeCode = payTypeCode;
		}

		public String getCostCode() {
			return costCode;
		}

		public void setCostCode(String costCode) {
			this.costCode = costCode;
		}

		public BigDecimal getGross() {
			return gross;
		}

		public void setGross(BigDecimal gross) {
			this.gross = gross;
		}

		public String getWorkState() {
			return workState;
		}

		public void setWorkState(String workState) {
			this.workState = workState;
		}

		public String getJobTitle() {
			return jobTitle;
		}

		public void setJobTitle(String jobTitle) {
			this.jobTitle = jobTitle;
		}

		public String getSortOrder() {
			return sortOrder;
		}

		public void setSortOrder(String sortOrder) {
			this.sortOrder = sortOrder;
		}

	}
	
	private static class ReimbursementDetailsDto {
		private String expenseName;
		private Integer expenseId;
		private BigDecimal expenseRate;
		private String expenseDate;
		private String expenseAcct;
		
		public String getExpenseName() {
			return expenseName;
		}
		public void setExpenseName(String expenseName) {
			this.expenseName = expenseName;
		}
		public Integer getExpenseId() {
			return expenseId;
		}
		public void setExpenseId(Integer expenseId) {
			this.expenseId = expenseId;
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
		public String getExpenseAcct() {
			return expenseAcct;
		}
		public void setExpenseAcct(String expenseAcct) {
			this.expenseAcct = expenseAcct;
		}
	}
	
	
	public CapspayTimecardHeader getCapspayTimecardHeader() {
		return capspayTimecardHeader;
	}
	public void setCapspayTimecardHeader(CapspayTimecardHeader capspayTimecardHeader) {
		this.capspayTimecardHeader = capspayTimecardHeader;
	}
	public List<TimecardDetailsDto> getCapspayTimecardDetails() {
		return capspayTimecardDetails;
	}
	public void setCapspayTimecardDetails(List<TimecardDetailsDto> capspayTimecardDetails) {
		this.capspayTimecardDetails = capspayTimecardDetails;
	}
	public Long getBatchId() {
		return batchId;
	}
	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}
	public Long getProjectId() {
		return projectId;
	}
	public void setProjectId(Long projectId) {
		this.projectId = projectId;
	}
	public Long getClientId() {
		return clientId;
	}
	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}
	public int getIsReworkRequired() {
		return isReworkRequired;
	}
	public void setIsReworkRequired(int isReworkRequired) {
		this.isReworkRequired = isReworkRequired;
	}
}
