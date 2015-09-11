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
							query = "SELECT s FROM Salesperson s WHERE s.deleted = 0  ") 
})


@Entity
@Table(name = "ax_salesperson")
public class Salesperson implements Serializable {

	private static final long serialVersionUID = 6133259940667012450L;
	public static final String GET_SALES_PERSON_LIST = "Salesperson.getSalespersonList";
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idSalesperson")
	private Long salesPersonId;

	@Column(name = "salesperson_code")
	private String salespersonCode;

	@Column(name = "name")
	private String name;

	@Column(name = "is_active")
	private Integer isActive;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getSalesPersonId() {
		return salesPersonId;
	}
	
	public void setSalesPersonId(Long salesPersonId) {
		 if(salesPersonId == null){
           this.salesPersonId =0L;
      }else{
    	  this.salesPersonId = salesPersonId;
      }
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		if (createDatetime == null) {
			this.createDatetime = new Date();
		} else {
			this.createDatetime = createDatetime;
		}
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		if (updateDatetime == null) {
			this.updateDatetime = new Date();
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
