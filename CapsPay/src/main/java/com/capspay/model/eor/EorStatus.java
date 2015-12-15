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
@Table(name = "Aa_Eor_Status")
public class EorStatus implements Serializable {

	private static final long serialVersionUID = -8942409436840980675L;

	public static String GET_EOR_STATUS_LIST = "EorStatus.getEorStatusList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "W2_Eor_Status_Id")
	private Integer eorStatusId;

	@Column(name = "Eor_Id")
	private Integer eorId;

	@Column(name = "Eor_Year")
	private String eorYear;

	@Column(name = "Eor_Status")
	private String status;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getEorStatusId() {
		return eorStatusId;
	}

	public void setEorStatusId(Integer eorStatusId) {
		this.eorStatusId = eorStatusId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

}
