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
	@NamedQuery(name="WcMapping.getAllWcMappingListByWcType" , 
						query="SELECT wm FROM WcMapping wm WHERE wm.deleted = 0 and wm.workersCompensationId = :workersCompensationId "
								+ "ORDER BY wm.state, wm.workersCompensationCode ")                      
})


@Entity
@Table(name = "ax_work_comp_mapping")
public class WcMapping implements Serializable {

	private static final long serialVersionUID = -8276331755131310096L;
	
	public static final String GET_WC_MAPPING_LIST_BY_WC_TYPE = "WcMapping.getAllWcMappingListByWcType";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idax_work_comp_mapping")
	private Long workersCompenastionMappingId;

	@Column(name = "idax_work_comp_def")
	private Long workersCompensationId;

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
		if (workersCompenastionMappingId == null) {
			this.workersCompenastionMappingId = 0L;
		} else {
			this.workersCompenastionMappingId = workersCompenastionMappingId;
		}
	}

	public Long getWorkersCompensationId() {
		return workersCompensationId;
	}

	public void setWorkersCompensationId(Long workersCompensationId) {
		this.workersCompensationId = workersCompensationId;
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
