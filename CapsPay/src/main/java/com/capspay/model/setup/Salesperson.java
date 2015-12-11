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
 * model for set up Salesperson
 * 
 * @author apuppala
 * 
 */
@NamedQueries({ 
	@NamedQuery(name = "Salesperson.getSalespersonList",
							query = "SELECT s FROM Salesperson s WHERE s.deleted = 0  "),
	@NamedQuery(name = "Salesperson.getSalespersonComboList", 
							query = "SELECT b FROM Salesperson b WHERE b.deleted = 0 ORDER BY b.name,b.salespersonCode ") 
})


@Entity
@Table(name = "ax_salesperson")
public class Salesperson implements Serializable {

	private static final long serialVersionUID = 6133259940667012450L;
	
	public static final String GET_SALES_PERSON_LIST = "Salesperson.getSalespersonList";
	public static final String GET_SALES_PERSON_COMBO_LIST = "Salesperson.getSalespersonComboList";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idSalesperson")
	private Long salespersonId;

	@Column(name = "salesperson_code")
	private String salespersonCode;

	@Column(name = "name")
	private String name;

	@Column(name = "is_active")
	private Integer isActive;

	@Column(name = "Deleted")
	private Integer deleted ;

	@Column(name = "update_count")
	private Integer updateCount;

	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;

	@Column(name = "update_datetime")
	private Date updateDatetime;

	@Column(name = "update_user")
	private Long updateUser;

	public Long getSalespersonId() {
		return salespersonId;
	}

	public void setSalespersonId(Long salespersonId) {
		this.salespersonId = salespersonId;
	}

	public String getSalespersonCode() {
		return salespersonCode;
	}

	public void setSalespersonCode(String salespersonCode) {
		this.salespersonCode = salespersonCode;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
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
