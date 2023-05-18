package com.capspay.dto.timecard;

import java.math.BigDecimal;
import java.util.List;

import com.fasterxml.jackson.databind.PropertyNamingStrategy;
import com.fasterxml.jackson.databind.annotation.JsonNaming;

@JsonNaming(PropertyNamingStrategy.PascalCaseStrategy.class)
public class PayrollInputTimecardDto {
	
	private String TimecardTrackingId;
	private String TimecardVendorTrackingId;
	private String TcDocumentPageNumbers;
	private String PayrollCompany;
	private String WeekEndingDate;
	private String ProductionCompany;
	private String Project;
	private String Union;
	private String Schedule;
	private String PayRate;
	private String Comment;
	private Double ExpectedTotal;
	
	private EmployeeDto Employee;
	private OccupationDto Occupation;
	private ContractDto Contract;
	private DealMemoDto DealMemo;
	private List<TimecardDetailsDto> TimecardDetails;
	private ReimbursementDto Reimbursement;
	
	
	public PayrollInputTimecardDto() {}

	
	@JsonNaming(PropertyNamingStrategy.PascalCaseStrategy.class)
	private static class EmployeeDto {
		String Code;
		String Name;
		String TaxId;
		String LoanOut;
		
		public EmployeeDto() {}
		
		public String getCode() {
			return Code;
		}
		public void setCode(String code) {
			this.Code = code;
		}
		public String getName() {
			return Name;
		}
		public void setName(String name) {
			Name = name;
		}
		public String getTaxId() {
			return TaxId;
		}
		public void setTaxId(String taxId) {
			TaxId = taxId;
		}
		public String getLoanOut() {
			return LoanOut;
		}
		public void setLoanOut(String loanOut) {
			LoanOut = loanOut;
		}
	}
	
	@JsonNaming(PropertyNamingStrategy.PascalCaseStrategy.class)
	private static class OccupationDto {
		String Code;
		String Name;
		
		public OccupationDto() {}
		
		public String getCode() {
			return Code;
		}
		public void setCode(String code) {
			this.Code = code;
		}
		public String getName() {
			return Name;
		}
		public void setName(String name) {
			Name = name;
		}
	}
	
	@JsonNaming(PropertyNamingStrategy.PascalCaseStrategy.class)
	private static class ContractDto {
		String Code;
		String Name;
		
		public ContractDto() {}
		
		public String getCode() {
			return Code;
		}
		public void setCode(String code) {
			this.Code = code;
		}
		public String getName() {
			return Name;
		}
		public void setName(String name) {
			Name = name;
		}	
	}
	
	@JsonNaming(PropertyNamingStrategy.PascalCaseStrategy.class)
	private static class DealMemoDto{
		private String Rate;
		private String GuaranteedHours;
		private String GuaranteedDays;
		private String GuaranteedGross;
		private String Frequency;
		
		public DealMemoDto() {}
		
		public String getRate() {
			return Rate;
		}
		public void setRate(String rate) {
			Rate = rate;
		}
		public String getGuaranteedHours() {
			return GuaranteedHours;
		}
		public void setGuaranteedHours(String guaranteedHours) {
			GuaranteedHours = guaranteedHours;
		}
		public String getGuaranteedDays() {
			return GuaranteedDays;
		}
		public void setGuaranteedDays(String guaranteedDays) {
			GuaranteedDays = guaranteedDays;
		}
		public String getGuaranteedGross() {
			return GuaranteedGross;
		}
		public void setGuaranteedGross(String guaranteedGross) {
			GuaranteedGross = guaranteedGross;
		}
		public String getFrequency() {
			return Frequency;
		}
		public void setFrequency(String frequency) {
			Frequency = frequency;
		}
	}
	
	@JsonNaming(PropertyNamingStrategy.PascalCaseStrategy.class)
	private static class TimecardDetailsDto {
		 String EarnedDate;
		 String WeekDay;
		 OccupationDto Occupation;
		 String LocationType;
		 String DayType;
		 BigDecimal CallTime;
		 BigDecimal Meal1Out;
		 BigDecimal Meal1In;
		 BigDecimal Meal2Out;
		 BigDecimal Meal2In;
		 BigDecimal WrapTime;
		 Double Rate;
		 String AccountCode;
		 String Location;
		 String Set;
		 String WorkState;
		 String WorkCity;
		 int StandardTime;
		 
		 
		public TimecardDetailsDto() {}
		
		
		public String getEarnedDate() {
			return EarnedDate;
		}
		public void setEarnedDate(String earnedDate) {
			EarnedDate = earnedDate;
		}
		public String getWeekDay() {
			return WeekDay;
		}
		public void setWeekDay(String weekDay) {
			WeekDay = weekDay;
		}
		public OccupationDto getOccupation() {
			return Occupation;
		}
		public void setOccupation(OccupationDto occupation) {
			Occupation = occupation;
		}
		public String getLocationType() {
			return LocationType;
		}
		public void setLocationType(String locationType) {
			LocationType = locationType;
		}
		public String getDayType() {
			return DayType;
		}
		public void setDayType(String dayType) {
			DayType = dayType;
		}
		public BigDecimal getCallTime() {
			return CallTime;
		}
		public void setCallTime(BigDecimal callTime) {
			CallTime = callTime;
		}
		public BigDecimal getMeal1Out() {
			return Meal1Out;
		}
		public void setMeal1Out(BigDecimal meal1Out) {
			Meal1Out = meal1Out;
		}
		public BigDecimal getMeal1In() {
			return Meal1In;
		}
		public void setMeal1In(BigDecimal meal1In) {
			Meal1In = meal1In;
		}
		public BigDecimal getMeal2Out() {
			return Meal2Out;
		}
		public void setMeal2Out(BigDecimal meal2Out) {
			Meal2Out = meal2Out;
		}
		public BigDecimal getMeal2In() {
			return Meal2In;
		}
		public void setMeal2In(BigDecimal meal2In) {
			Meal2In = meal2In;
		}
		public BigDecimal getWrapTime() {
			return WrapTime;
		}
		public void setWrapTime(BigDecimal wrapTime) {
			WrapTime = wrapTime;
		}
		public double getRate() {
			return Rate;
		}
		public void setRate(double rate) {
			Rate = rate;
		}
		public String getAccountCode() {
			return AccountCode;
		}
		public void setAccountCode(String accountCode) {
			AccountCode = accountCode;
		}
		public String getLocation() {
			return Location;
		}
		public void setLocation(String location) {
			Location = location;
		}
		public String getSet() {
			return Set;
		}
		public void setSet(String set) {
			Set = set;
		}
		public String getWorkState() {
			return WorkState;
		}
		public void setWorkState(String workState) {
			WorkState = workState;
		}
		public String getWorkCity() {
			return WorkCity;
		}
		public void setWorkCity(String workCity) {
			WorkCity = workCity;
		}
		public int getStandardTime() {
			return StandardTime;
		}
		public void setStandardTime(int standardTime) {
			StandardTime = standardTime;
		}
	}
	
	@JsonNaming(PropertyNamingStrategy.PascalCaseStrategy.class)
	private static class ReimbursementDto {
		private String AcctPerdiemNonTax;
		private String PayRatePerdiemNonTax;
		private String AcctPerdiemTax;
		private String PayRatePerdiemTax;
		private String AcctMileageNonTax;
		private String PayRateMileageNonTax;
		private String AcctMileageTax;
		private String PayRateMileageTax;
		private String AcctKitRental;
		private String PayRateKitRental;
		private String AcctHazard;
		private String PayRateHazard;
		private String AcctCarAllowance;
		private String PayRateCarAllowance;
		private String AcctMultiCam;
		private String PayRateMultiCam;
		private String AcctPerdiemAdv;
		private String PayRatePerdiemAdv;
		private String AcctMileageAdv;
		private String PayRateMileageAdv;
		private String AcctMealAllowance;
		private String PayRateMealAllowance;
		private String AcctSalAdv;
		private String PayRateSalAdv;
		private String AcctLodgingNonTax;
		private String PayRateLodgingNonTax;
		private String AcctLodgingTax;
		private String PayRateLodgingTax;
		private String AcctOther;
		private String PayRateOther;
		
		public ReimbursementDto() {}
		
		
		public String getAcctPerdiemNonTax() {
			return AcctPerdiemNonTax;
		}
		public void setAcctPerdiemNonTax(String acctPerdiemNonTax) {
			AcctPerdiemNonTax = acctPerdiemNonTax;
		}
		public String getPayRatePerdiemNonTax() {
			return PayRatePerdiemNonTax;
		}
		public void setPayRatePerdiemNonTax(String payRatePerdiemNonTax) {
			PayRatePerdiemNonTax = payRatePerdiemNonTax;
		}
		public String getAcctPerdiemTax() {
			return AcctPerdiemTax;
		}
		public void setAcctPerdiemTax(String acctPerdiemTax) {
			AcctPerdiemTax = acctPerdiemTax;
		}
		public String getPayRatePerdiemTax() {
			return PayRatePerdiemTax;
		}
		public void setPayRatePerdiemTax(String payRatePerdiemTax) {
			PayRatePerdiemTax = payRatePerdiemTax;
		}
		public String getAcctMileageNonTax() {
			return AcctMileageNonTax;
		}
		public void setAcctMileageNonTax(String acctMileageNonTax) {
			AcctMileageNonTax = acctMileageNonTax;
		}
		public String getPayRateMileageNonTax() {
			return PayRateMileageNonTax;
		}
		public void setPayRateMileageNonTax(String payRateMileageNonTax) {
			PayRateMileageNonTax = payRateMileageNonTax;
		}
		public String getAcctMileageTax() {
			return AcctMileageTax;
		}
		public void setAcctMileageTax(String acctMileageTax) {
			AcctMileageTax = acctMileageTax;
		}
		public String getPayRateMileageTax() {
			return PayRateMileageTax;
		}
		public void setPayRateMileageTax(String payRateMileageTax) {
			PayRateMileageTax = payRateMileageTax;
		}
		public String getAcctKitRental() {
			return AcctKitRental;
		}
		public void setAcctKitRental(String acctKitRental) {
			AcctKitRental = acctKitRental;
		}
		public String getPayRateKitRental() {
			return PayRateKitRental;
		}
		public void setPayRateKitRental(String payRateKitRental) {
			PayRateKitRental = payRateKitRental;
		}
		public String getAcctHazard() {
			return AcctHazard;
		}
		public void setAcctHazard(String acctHazard) {
			AcctHazard = acctHazard;
		}
		public String getPayRateHazard() {
			return PayRateHazard;
		}
		public void setPayRateHazard(String payRateHazard) {
			PayRateHazard = payRateHazard;
		}
		public String getAcctCarAllowance() {
			return AcctCarAllowance;
		}
		public void setAcctCarAllowance(String acctCarAllowance) {
			AcctCarAllowance = acctCarAllowance;
		}
		public String getPayRateCarAllowance() {
			return PayRateCarAllowance;
		}
		public void setPayRateCarAllowance(String payRateCarAllowance) {
			PayRateCarAllowance = payRateCarAllowance;
		}
		public String getAcctMultiCam() {
			return AcctMultiCam;
		}
		public void setAcctMultiCam(String acctMultiCam) {
			AcctMultiCam = acctMultiCam;
		}
		public String getPayRateMultiCam() {
			return PayRateMultiCam;
		}
		public void setPayRateMultiCam(String payRateMultiCam) {
			PayRateMultiCam = payRateMultiCam;
		}
		public String getAcctPerdiemAdv() {
			return AcctPerdiemAdv;
		}
		public void setAcctPerdiemAdv(String acctPerdiemAdv) {
			AcctPerdiemAdv = acctPerdiemAdv;
		}
		public String getPayRatePerdiemAdv() {
			return PayRatePerdiemAdv;
		}
		public void setPayRatePerdiemAdv(String payRatePerdiemAdv) {
			PayRatePerdiemAdv = payRatePerdiemAdv;
		}
		public String getAcctMileageAdv() {
			return AcctMileageAdv;
		}
		public void setAcctMileageAdv(String acctMileageAdv) {
			AcctMileageAdv = acctMileageAdv;
		}
		public String getPayRateMileageAdv() {
			return PayRateMileageAdv;
		}
		public void setPayRateMileageAdv(String payRateMileageAdv) {
			PayRateMileageAdv = payRateMileageAdv;
		}
		public String getAcctMealAllowance() {
			return AcctMealAllowance;
		}
		public void setAcctMealAllowance(String acctMealAllowance) {
			AcctMealAllowance = acctMealAllowance;
		}
		public String getPayRateMealAllowance() {
			return PayRateMealAllowance;
		}
		public void setPayRateMealAllowance(String payRateMealAllowance) {
			PayRateMealAllowance = payRateMealAllowance;
		}
		public String getAcctSalAdv() {
			return AcctSalAdv;
		}
		public void setAcctSalAdv(String acctSalAdv) {
			AcctSalAdv = acctSalAdv;
		}
		public String getPayRateSalAdv() {
			return PayRateSalAdv;
		}
		public void setPayRateSalAdv(String payRateSalAdv) {
			PayRateSalAdv = payRateSalAdv;
		}
		public String getAcctLodgingNonTax() {
			return AcctLodgingNonTax;
		}
		public void setAcctLodgingNonTax(String acctLodgingNonTax) {
			AcctLodgingNonTax = acctLodgingNonTax;
		}
		public String getPayRateLodgingNonTax() {
			return PayRateLodgingNonTax;
		}
		public void setPayRateLodgingNonTax(String payRateLodgingNonTax) {
			PayRateLodgingNonTax = payRateLodgingNonTax;
		}
		public String getAcctLodgingTax() {
			return AcctLodgingTax;
		}
		public void setAcctLodgingTax(String acctLodgingTax) {
			AcctLodgingTax = acctLodgingTax;
		}
		public String getPayRateLodgingTax() {
			return PayRateLodgingTax;
		}
		public void setPayRateLodgingTax(String payRateLodgingTax) {
			PayRateLodgingTax = payRateLodgingTax;
		}
		public String getAcctOther() {
			return AcctOther;
		}
		public void setAcctOther(String acctOther) {
			AcctOther = acctOther;
		}
		public String getPayRateOther() {
			return PayRateOther;
		}
		public void setPayRateOther(String payRateOther) {
			PayRateOther = payRateOther;
		}
	}

	public String getTimecardTrackingId() {
		return TimecardTrackingId;
	}

	public void setTimecardTrackingId(String timecardTrackingId) {
		TimecardTrackingId = timecardTrackingId;
	}

	public String getTimecardVendorTrackingId() {
		return TimecardVendorTrackingId;
	}

	public void setTimecardVendorTrackingId(String timecardVendorTrackingId) {
		TimecardVendorTrackingId = timecardVendorTrackingId;
	}

	public String getTcDocumentPageNumbers() {
		return TcDocumentPageNumbers;
	}

	public void setTcDocumentPageNumbers(String tcDocumentPageNumbers) {
		TcDocumentPageNumbers = tcDocumentPageNumbers;
	}

	public String getPayrollCompany() {
		return PayrollCompany;
	}

	public void setPayrollCompany(String payrollCompany) {
		PayrollCompany = payrollCompany;
	}

	public String getWeekEndingDate() {
		return WeekEndingDate;
	}

	public void setWeekEndingDate(String weekEndingDate) {
		WeekEndingDate = weekEndingDate;
	}

	public String getProductionCompany() {
		return ProductionCompany;
	}

	public void setProductionCompany(String productionCompany) {
		ProductionCompany = productionCompany;
	}

	public String getProject() {
		return Project;
	}

	public void setProject(String project) {
		Project = project;
	}

	public String getUnion() {
		return Union;
	}

	public void setUnion(String union) {
		Union = union;
	}

	public String getSchedule() {
		return Schedule;
	}

	public void setSchedule(String schedule) {
		Schedule = schedule;
	}

	public String getPayRate() {
		return PayRate;
	}

	public void setPayRate(String payRate) {
		PayRate = payRate;
	}

	public String getComment() {
		return Comment;
	}

	public void setComment(String comment) {
		Comment = comment;
	}

	public Double getExpectedTotal() {
		return ExpectedTotal;
	}

	public void setExpectedTotal(Double expectedTotal) {
		ExpectedTotal = expectedTotal;
	}

	public EmployeeDto getEmployee() {
		return Employee;
	}

	public void setEmployee(EmployeeDto employee) {
		Employee = employee;
	}

	public OccupationDto getOccupation() {
		return Occupation;
	}

	public void setOccupation(OccupationDto occupation) {
		Occupation = occupation;
	}

	public ContractDto getContract() {
		return Contract;
	}

	public void setContract(ContractDto contract) {
		Contract = contract;
	}

	public DealMemoDto getDealMemo() {
		return DealMemo;
	}

	public void setDealMemo(DealMemoDto dealMemo) {
		DealMemo = dealMemo;
	}

	public List<TimecardDetailsDto> getTimecardDetails() {
		return TimecardDetails;
	}

	public void setTimecardDetails(List<TimecardDetailsDto> timecardDetails) {
		TimecardDetails = timecardDetails;
	}

	public ReimbursementDto getReimbursement() {
		return Reimbursement;
	}

	public void setReimbursement(ReimbursementDto reimbursement) {
		Reimbursement = reimbursement;
	}
}
