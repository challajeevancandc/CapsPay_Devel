package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

/**
 * setup - office Dto
 * 
 * @author kshahu
 * 
 */
public class OfficeDto implements Serializable {

	private static final long serialVersionUID = 4008043195507950356L;

	private Long id;
	private String officeName;
	private String line1;
	private String line2;
	private String city;
	private String state;
	private String zip;
	private String country;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime = new Date();
	private String officeAbrev;
	private String phone;
	private String fax;
	private String email;
	private Integer virtualOffice = 0;
	private String checkMemo;
	private String processCenterName;
	private Long updateUser;
	private Boolean success = false;

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getOfficeName() {
		return officeName;
	}

	public void setOfficeName(String officeName) {
		this.officeName = officeName;
	}

	public String getLine1() {
		return line1;
	}

	public void setLine1(String line1) {
		this.line1 = line1;
	}

	public String getLine2() {
		return line2;
	}

	public void setLine2(String line2) {
		this.line2 = line2;
	}

	public String getCity() {
		return city;
	}

	public void setCity(String city) {
		this.city = city;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getZip() {
		return zip;
	}

	public void setZip(String zip) {
		this.zip = zip;
	}

	public String getCountry() {
		return country;
	}

	public void setCountry(String country) {
		this.country = country;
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

	public String getOfficeAbrev() {
		return officeAbrev;
	}

	public void setOfficeAbrev(String officeAbrev) {
		this.officeAbrev = officeAbrev;
	}

	public String getPhone() {
		return phone;
	}

	public void setPhone(String phone) {
		this.phone = phone;
	}

	public String getFax() {
		return fax;
	}

	public void setFax(String fax) {
		this.fax = fax;
	}

	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public Integer getVirtualOffice() {
		return virtualOffice;
	}

	public void setVirtualOffice(Integer virtualOffice) {
		this.virtualOffice = virtualOffice;
	}

	public String getCheckMemo() {
		return checkMemo;
	}

	public void setCheckMemo(String checkMemo) {
		this.checkMemo = checkMemo;
	}

	public String getProcessCenterName() {
		return processCenterName;
	}

	public void setProcessCenterName(String processCenterName) {
		this.processCenterName = processCenterName;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
