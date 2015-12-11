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
 * model for set up Union
 * 
 * @author pdevi
 * 
 */
@NamedQueries({
	@NamedQuery(name = "Union.getUnionList", 
				            query = "SELECT u FROM Union u WHERE u.deleted = 0 ORDER BY u.unionId , u.description , u.parentUnion "),
	@NamedQuery(name = "Union.getUnionComboList", 
		                    query = "SELECT u.unionId, u.unionLocalId , u.parentUnion , u.description FROM Union u WHERE u.deleted = 0 ORDER BY u.unionId ") 
		
})

@Entity
@Table(name = "Ax_Union_Local")
public class Union implements Serializable {

	private static final long serialVersionUID = -1886606832187395987L;
	public static final String GET_UNION_LIST = "Union.getUnionList";
	public static final String GET_UNION_COMBO_LIST = "Union.getUnionComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Union_Local_Id")
	private Long unionLocalId;

	@Column(name = "Union_Id")
	private String unionId;

	@Column(name = "Description")
	private String description;

	@Column(name = "Parent_Union")
	private String parentUnion;

	@Column(name = "Is_Non_Union")
	private Integer nonUnion;

	@Column(name = "Is_Allow_Ot_Premium")
	private Integer allowOtPremium;

	@Column(name = "Addr_Line_1")
	private String address1;

	@Column(name = "Addr_Line_2")
	private String address2;

	@Column(name = "City")
	private String city;

	@Column(name = "State")
	private String state;

	@Column(name = "Zip")
	private String zip;

	@Column(name = "Country")
	private String country;

	@Column(name = "Phone1")
	private String phone1;

	@Column(name = "Phone2")
	private String phone2;

	@Column(name = "Fax")
	private String fax;

	@Column(name = "Email")
	private String email;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Long updateUser;

	public Long getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Long unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public String getUnionId() {
		return unionId;
	}

	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getParentUnion() {
		return parentUnion;
	}

	public void setParentUnion(String parentUnion) {
		this.parentUnion = parentUnion;
	}

	public Integer getNonUnion() {
		return nonUnion;
	}

	public void setNonUnion(Integer nonUnion) {
		this.nonUnion = nonUnion;
	}

	public Integer getAllowOtPremium() {
		return allowOtPremium;
	}

	public void setAllowOtPremium(Integer allowOtPremium) {
		this.allowOtPremium = allowOtPremium;
	}

	public String getAddress1() {
		return address1;
	}

	public void setAddress1(String address1) {
		this.address1 = address1;
	}

	public String getAddress2() {
		return address2;
	}

	public void setAddress2(String address2) {
		this.address2 = address2;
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

	public String getPhone1() {
		return phone1;
	}

	public void setPhone1(String phone1) {
		this.phone1 = phone1;
	}

	public String getPhone2() {
		return phone2;
	}

	public void setPhone2(String phone2) {
		this.phone2 = phone2;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
