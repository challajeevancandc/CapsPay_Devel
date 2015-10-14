package com.capspay.model.eor;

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
	@NamedQuery(name="EorStatus.getEorStatusList" , 
	                      query="SELECT e FROM EorStatus e WHERE e.eorId = :eorId ORDER BY e.eorYear")
})

@Entity
@Table(name = "aa_eor_status")
public class EorStatus implements Serializable {

	private static final long serialVersionUID = 1L;

	public static String GET_EOR_STATUS_LIST = "EorStatus.getEorStatusList";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "w2_eor_status_id")
	private Long eorStatusId;
	
	@Column(name = "ideor")
	private Long eorId;
	
	@Column(name = "eor_year")
	private String eorYear;
	
	@Column(name = "eor_status")
	private String status;
	
	@Column(name = "update_count")
	private Integer updateCount = 0;
	
	@Column(name = "update_datetime")
	private Date updateDatetime;
	
	@Column(name = "update_user")
	private Long updateUser;

	public Long getEorStatusId() {
		return eorStatusId;
	}

	public void setEorStatusId(Long eorStatusId) {
		this.eorStatusId = eorStatusId;
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
	}

	public String getEorYear() {
		return eorYear;
	}

	public void setEorYear(String eorYear) {
		this.eorYear = eorYear;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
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
