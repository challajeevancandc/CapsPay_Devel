package com.capspay.dto.client;

import java.io.Serializable;
import java.util.Date;

public class ClientBillingSuiDto implements Serializable{

	/**
	 * @author apuppala
	 */
	private static final long serialVersionUID = -5631007741856328307L;
	
		private Long clientId;
		private Long clientBillingSuiId;
		private Long eorId;
		private String state;
		private Double rate;
		private Integer year;
		private Date effectiveDate;
		private Date updateDatetime;
		private Integer isIncludeOtherStateSuiWagesInYtd;
		private Date importDateTime;
		private String importFileName;
		private Integer deleted;
		private Integer updateCount = 0;
		private Long updateUser;
		private Date createDatetime;
		
		
		public Long getClientId() {
			return clientId;
		}
		public void setClientId(Long clientId) {
			this.clientId = clientId;
		}
		public Long getClientBillingSuiId() {
			return clientBillingSuiId;
		}
		public void setClientBillingSuiId(Long clientBillingSuiId) {
			this.clientBillingSuiId = clientBillingSuiId;
		}
		public Long getEorId() {
			return eorId;
		}
		public void setEorId(Long eorId) {
			this.eorId = eorId;
		}
		public String getState() {
			return state;
		}
		public void setState(String state) {
			this.state = state;
		}
		public Double getRate() {
			return rate;
		}
		public void setRate(Double rate) {
			this.rate = rate;
		}
		public Integer getYear() {
			return year;
		}
		public void setYear(Integer year) {
			this.year = year;
		}
		public Date getEffectiveDate() {
			return effectiveDate;
		}
		public void setEffectiveDate(Date effectiveDate) {
			this.effectiveDate = effectiveDate;
		}
		public Date getUpdateDatetime() {
			return updateDatetime;
		}
		public void setUpdateDatetime(Date updateDatetime) {
			this.updateDatetime = updateDatetime;
		}
		public Integer getIsIncludeOtherStateSuiWagesInYtd() {
			return isIncludeOtherStateSuiWagesInYtd;
		}
		public void setIsIncludeOtherStateSuiWagesInYtd(
				Integer isIncludeOtherStateSuiWagesInYtd) {
			this.isIncludeOtherStateSuiWagesInYtd = isIncludeOtherStateSuiWagesInYtd;
		}
		public Date getImportDateTime() {
			return importDateTime;
		}
		public void setImportDateTime(Date importDateTime) {
			this.importDateTime = importDateTime;
		}
		public String getImportFileName() {
			return importFileName;
		}
		public void setImportFileName(String importFileName) {
			this.importFileName = importFileName;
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
		public Date getCreateDatetime() {
			return createDatetime;
		}
		public void setCreateDatetime(Date createDatetime) {
			this.createDatetime = createDatetime;
		}
		public Long getUpdateUser() {
			return updateUser;
		}
		public void setUpdateUser(Long updateUser) {
			this.updateUser = updateUser;
		}
	
	

}
