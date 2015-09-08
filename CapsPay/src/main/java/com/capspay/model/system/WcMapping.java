package com.capspay.model.system;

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
 * model for System WcMapping
 * 
 * @author apuppala
 * 
 */
@NamedQueries({
	@NamedQuery(name="WcMapping.getAllWcMappingList" , 
	                      query="SELECT wm FROM WcMapping wm WHERE wm.deleted = 0 and wm.workersCompensationDefinitionId = :workersCompensationDefinitionId ")                      
})


@Entity
@Table(name = "ax_work_comp_mapping")
public class WcMapping implements Serializable {

	private static final long serialVersionUID = -8276331755131310096L;
	
	public static final String GET_WC_MAPPING_LIST = "WcMapping.getAllWcMappingList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idax_work_comp_mapping")
	private Long workersCompenastionMappingId;

	@Column(name = "idax_work_comp_def")
	private Long workersCompensationDefinitionId;

	@Column(name = "state")
	private String state;

	@Column(name = "am_wcomp_code")
	private String workersCompensationCode;

	@Column(name = "Deleted")
	private Integer deleted;

	@Column(name = "update_count")
	private Integer updateCount;

	@Column(name = "update_datetime")
	private Date updateDatetime;

	@Column(name = "update_user")
	private Long updateUser;

	public Long getWorkersCompenastionMappingId() {
		return workersCompenastionMappingId;
	}

	public void setWorkersCompenastionMappingId(Long workersCompenastionMappingId) {
		this.workersCompenastionMappingId = workersCompenastionMappingId;
	}


	public Long getWorkersCompensationDefinitionId() {
		return workersCompensationDefinitionId;
	}

	public void setWorkersCompensationDefinitionId(
			Long workersCompensationDefinitionId) {
		this.workersCompensationDefinitionId = workersCompensationDefinitionId;
	}

	public String getWorkersCompensationCode() {
		return workersCompensationCode;
	}

	public void setWorkersCompensationCode(String workersCompensationCode) {
		this.workersCompensationCode = workersCompensationCode;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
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
