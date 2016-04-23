package com.capspay.model.eor;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Eo_Eor_Employee_I9")
public class EorEmployeeI9 implements Serializable {

	private static final long serialVersionUID = 5246086013335312135L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_I9_Id")
	private Long eorEmployeeI9Id;
	
	@Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;
	
	@Column(name = "A_Document")
	private String documentA;
	
	@Column(name = "A_Issuing_Authority")
	private String issuingAuthorityA;
	
	@Column(name = "A_Document_Num")
	private String documentNumberA;
	
	@Column(name = "A_Expiry_Date")
	private String expiryDateA;
	
	@Column(name = "B_Document")
	private String documentB;
	
	@Column(name = "B_Issuing_Authority")
	private String issuingAuthorityB;
	
	@Column(name = "B_Document_Num")
	private String documentNumberB;
	
	@Column(name = "B_Expiry_Date")
	private String expiryDateB;
	
	@Column(name = "C_Document")
	private String documentC;
	
	@Column(name = "C_Issuing_Authority")
	private String issuingAuthorityC;
	
	@Column(name = "C_Document_Num")
	private String documentNumberC;
	
	@Column(name = "C_Expiry_Date")
	private String expiryDateC;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;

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
	

}
