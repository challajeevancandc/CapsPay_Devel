package com.capspay.model.setup;

import java.io.Serializable;
import java.util.Date;
import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

/**
 * model for set up office
 * 
 * @author pdevi
 * 
 */

@NamedQueries({
	@NamedQuery(name = "Office.getOfficeList", 
				            query = "SELECT f FROM Office f WHERE f.deleted = 0 ORDER BY f.officeAbbreviation"),
	@NamedQuery(name = "Office.getOfficeComboList", 
		                    query = "SELECT f FROM Office f WHERE f.deleted = 0 AND f.isVirtualOffice = :isVirtualOffice ORDER BY f.officeName ") 
		
})


@Entity
@Table(name = "ax_office")
public class Office implements Serializable {

	private static final long serialVersionUID = -6510368946599596199L;
	public static final String GET_OFFICE_LIST = "Office.getOfficeList";
	public static final String GET_OFFICE_COMBO_LIST = "Office.getOfficeComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idOffice")
	private Long officeId;

	@Column(name = "Process_Center_Name")
	private String officeName;

	@Column(name = "Addr_Line_1")
	private String addressLine1 ;

	@Column(name = "Addr_Line_2")
	private String addressLine2 ;

	@Column(name = "Addr_City")
	private String city;

	@Column(name = "Addr_State")
	private String state;

	@Column(name = "Addr_Zip")
	private String zip;

	@Column(name = "Addr_Country")
	private String country;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "office_abrev")
	private String officeAbbreviation;

	@Column(name = "phone")
	private String phone;

	@Column(name = "fax")
	private String fax;

	@Column(name = "email")
	private String email;

	@Column(name = "is_virtual_office")
	private Integer isVirtualOffice = 0;

	@Column(name = "check_memo")
	private String checkMemo;

	@Column(name = "update_user")
	private Long updateUser;

	

	public Long getOfficeId() {
		return officeId;
	}

	public void setOfficeId(Long officeId) {
		if(officeId == null){
			this.officeId = 0L;
		}else{
			this.officeId = officeId;
		}
	}

	public String getOfficeName() {
		return officeName;
	}

	public void setOfficeName(String officeName) {
		this.officeName = officeName;
	}

	public String getAddressLine1() {
		return addressLine1;
	}

	public void setAddressLine1(String addressLine1) {
		this.addressLine1 = addressLine1;
	}

	public String getAddressLine2() {
		return addressLine2;
	}

	public void setAddressLine2(String addressLine2) {
		this.addressLine2 = addressLine2;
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
		if (deleted == null) {
			this.deleted = 0;
		} else {
			this.deleted = deleted;
		}
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		if (updateCount == null) {
			this.updateCount = 0;
		} else {
			this.updateCount = updateCount + 1;
		}
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		Date today = new Date();
		if (updateDatetime == null) {
			this.updateDatetime = today;
		} else {
			this.updateDatetime = updateDatetime;
		}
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

	public Integer getIsVirtualOffice() {
		return isVirtualOffice;
	}

	public void setIsVirtualOffice(Integer isVirtualOffice) {
		this.isVirtualOffice = isVirtualOffice;
	}

	public String getCheckMemo() {
		return checkMemo;
	}

	public void setCheckMemo(String checkMemo) {
		this.checkMemo = checkMemo;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public String getOfficeAbbreviation() {
		return officeAbbreviation;
	}

	public void setOfficeAbbreviation(String officeAbbreviation) {
		this.officeAbbreviation = officeAbbreviation;
	}

}
