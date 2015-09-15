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
		                    query = "SELECT u.unionId,u.description FROM Union u WHERE u.deleted = 0 ORDER BY u.unionId ") 
		
})

@Entity
@Table(name = "ax_union_local")
public class Union implements Serializable {

	private static final long serialVersionUID = -1886606832187395987L;
	public static final String GET_UNION_LIST = "Union.getUnionList";
	public static final String GET_UNION_COMBO_LIST = "Union.getUnionComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idUnionLocal")
	private Long unionLocalId;

	@Column(name = "union_id")
	private String unionId;

	@Column(name = "description")
	private String description;

	@Column(name = "parent_union")
	private String parentUnion;

	@Column(name = "non_union")
	private Integer nonUnion;

	@Column(name = "allow_ot_premium")
	private Integer allowOtPremium;

	@Column(name = "address_1")
	private String address1;

	@Column(name = "address_2")
	private String address2;

	@Column(name = "city")
	private String city;

	@Column(name = "state")
	private String state;

	@Column(name = "zip")
	private String zip;

	@Column(name = "country")
	private String country;

	@Column(name = "phone1")
	private String phone1;

	@Column(name = "phone2")
	private String phone2;

	@Column(name = "fax")
	private String fax;

	@Column(name = "email")
	private String email;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
