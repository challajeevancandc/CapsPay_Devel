package com.capspay.dto.common;

import java.util.List;

import com.fasterxml.jackson.databind.PropertyNamingStrategy;
import com.fasterxml.jackson.databind.annotation.JsonNaming;

@JsonNaming(PropertyNamingStrategy.PascalCaseStrategy.class)
public class TcPayrollInputDto {
	
	private PayrollInputHeaderDto packageHeader; 
	private List<PayrollInputCrewTimecardDto> timecards;
	
	public TcPayrollInputDto() {}

	@JsonNaming(PropertyNamingStrategy.PascalCaseStrategy.class)
	private static class PayrollInputHeaderDto {

		private String PackageTrackingId;
		private String NumberOfDocuments;
		private String NumberOfTimecards;
		private String DocumentPageNumbers;
		private String CreatedDate;
		private String UserTimeZone;
		private String SystemLocation;
		private String PackageName;
		private String Project;
		private String Source;

		public PayrollInputHeaderDto() {
		}

		public String getPackageTrackingId() {
			return PackageTrackingId;
		}

		public void setPackageTrackingId(String packageTrackingId) {
			PackageTrackingId = packageTrackingId;
		}

		public String getNumberOfDocuments() {
			return NumberOfDocuments;
		}

		public void setNumberOfDocuments(String numberOfDocuments) {
			NumberOfDocuments = numberOfDocuments;
		}

		public String getNumberOfTimecards() {
			return NumberOfTimecards;
		}

		public void setNumberOfTimecards(String numberOfTimecards) {
			NumberOfTimecards = numberOfTimecards;
		}

		public String getDocumentPageNumbers() {
			return DocumentPageNumbers;
		}

		public void setDocumentPageNumbers(String documentPageNumbers) {
			DocumentPageNumbers = documentPageNumbers;
		}

		public String getCreatedDate() {
			return CreatedDate;
		}

		public void setCreatedDate(String createdDate) {
			CreatedDate = createdDate;
		}

		public String getUserTimeZone() {
			return UserTimeZone;
		}

		public void setUserTimeZone(String userTimeZone) {
			UserTimeZone = userTimeZone;
		}

		public String getSystemLocation() {
			return SystemLocation;
		}

		public void setSystemLocation(String systemLocation) {
			SystemLocation = systemLocation;
		}

		public String getPackageName() {
			return PackageName;
		}

		public void setPackageName(String packageName) {
			PackageName = packageName;
		}

		public String getProject() {
			return Project;
		}

		public void setProject(String project) {
			Project = project;
		}

		public String getSource() {
			return Source;
		}

		public void setSource(String source) {
			Source = source;
		}

	}

	public PayrollInputHeaderDto getPackageHeader() {
		return packageHeader;
	}

	public void setPackageHeader(PayrollInputHeaderDto packageHeader) {
		this.packageHeader = packageHeader;
	}

	public List<PayrollInputCrewTimecardDto> getTimecards() {
		return timecards;
	}

	public void setTimecards(List<PayrollInputCrewTimecardDto> timecards) {
		this.timecards = timecards;
	}

}
