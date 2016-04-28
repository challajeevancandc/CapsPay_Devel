package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class EorEmployeeI9Dto implements Serializable {

	private static final long serialVersionUID = -4502680701138537124L;
	
	private Long eorEmployeeI9Id;
	private Integer eorEmployeeId;
	private String documentA;	
	private String issuingAuthorityA;
	private String documentNumberA;	
	private String expiryDateA;	
	private String documentB;
	private String issuingAuthorityB;
	private String documentNumberB;	
	private String expiryDateB;	
	private String documentC;	
	private String issuingAuthorityC;	
	private String documentNumberC;	
	private String expiryDateC;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;	
	private Date createDatetime;	
	private Integer updateUser;
	private String userId;
	
	public Long getEorEmployeeI9Id() {
		return eorEmployeeI9Id;
	}
	public void setEorEmployeeI9Id(Long eorEmployeeI9Id) {
		this.eorEmployeeI9Id = eorEmployeeI9Id;
	}
	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}
	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}
	public String getDocumentA() {
		return documentA;
	}
	public void setDocumentA(String documentA) {
		this.documentA = documentA;
	}
	public String getIssuingAuthorityA() {
		return issuingAuthorityA;
	}
	public void setIssuingAuthorityA(String issuingAuthorityA) {
		this.issuingAuthorityA = issuingAuthorityA;
	}
	public String getDocumentNumberA() {
		return documentNumberA;
	}
	public void setDocumentNumberA(String documentNumberA) {
		this.documentNumberA = documentNumberA;
	}
	public String getExpiryDateA() {
		return expiryDateA;
	}
	public void setExpiryDateA(String expiryDateA) {
		this.expiryDateA = expiryDateA;
	}
	public String getDocumentB() {
		return documentB;
	}
	public void setDocumentB(String documentB) {
		this.documentB = documentB;
	}
	public String getIssuingAuthorityB() {
		return issuingAuthorityB;
	}
	public void setIssuingAuthorityB(String issuingAuthorityB) {
		this.issuingAuthorityB = issuingAuthorityB;
	}
	public String getDocumentNumberB() {
		return documentNumberB;
	}
	public void setDocumentNumberB(String documentNumberB) {
		this.documentNumberB = documentNumberB;
	}
	public String getExpiryDateB() {
		return expiryDateB;
	}
	public void setExpiryDateB(String expiryDateB) {
		this.expiryDateB = expiryDateB;
	}
	public String getDocumentC() {
		return documentC;
	}
	public void setDocumentC(String documentC) {
		this.documentC = documentC;
	}
	public String getIssuingAuthorityC() {
		return issuingAuthorityC;
	}
	public void setIssuingAuthorityC(String issuingAuthorityC) {
		this.issuingAuthorityC = issuingAuthorityC;
	}
	public String getDocumentNumberC() {
		return documentNumberC;
	}
	public void setDocumentNumberC(String documentNumberC) {
		this.documentNumberC = documentNumberC;
	}
	public String getExpiryDateC() {
		return expiryDateC;
	}
	public void setExpiryDateC(String expiryDateC) {
		this.expiryDateC = expiryDateC;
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
	public Date getUpdateDatetime() {
		return updateDatetime;
	}
	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}
	public Date getCreateDatetime() {
		return createDatetime;
	}
	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	public String getUserId() {
		return userId;
	}
	public void setUserId(String userId) {
		this.userId = userId;
	}	

}
