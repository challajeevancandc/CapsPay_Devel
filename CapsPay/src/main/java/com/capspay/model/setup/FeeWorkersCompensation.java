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

@NamedQueries({
	@NamedQuery(name="FeeType.deleteAllFeeWorkersCompensations" , 
	                      query="UPDATE  FeeWorkersCompensation SET deleted = 1 WHERE feeTypeId=:feeTypeId")    
})


@Entity
@Table(name = "cf_fee_wcomp")
public class FeeWorkersCompensation implements Serializable {

	private static final long serialVersionUID = 3559335124908380268L;
	
	public static final String DELETE_ALL_FEE_WORKERS_COMPENSATIONS = "FeeType.deleteAllFeeWorkersCompensations";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idfee_wcomp")
	private Long feeWorkersCompensationId;
	
	@Column(name = "ideor")
	private Long eorId;
	
	@Column(name = "idfee_type")
	private Long feeTypeId;
	
	@Column(name = "idClient")
	private Long clientId;
	
	@Column(name = "work_comp_type")
	private String workersCompensationType;
	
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

	public Long getFeeWorkersCompensationId() {
		return feeWorkersCompensationId;
	}

	public void setFeeWorkersCompensationId(Long feeWorkersCompensationId) {
		this.feeWorkersCompensationId = feeWorkersCompensationId;
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
	}

	public Long getFeeTypeId() {
		return feeTypeId;
	}

	public void setFeeTypeId(Long feeTypeId) {
		this.feeTypeId = feeTypeId;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public String getWorkersCompensationType() {
		return workersCompensationType;
	}

	public void setWorkersCompensationType(String workersCompensationType) {
		this.workersCompensationType = workersCompensationType;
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
