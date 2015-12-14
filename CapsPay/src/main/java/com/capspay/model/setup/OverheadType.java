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
 * 
 * @author pdevi
 * 
 */
@NamedQueries({
	@NamedQuery(name = "OverheadType.getOverheadTypeList", 
							query = "SELECT o FROM OverheadType o WHERE o.deleted = 0 "
									+ "AND o.eorId = :eorId ORDER BY o.overheadType ,o.description ")	
	})


@Entity
@Table(name = "Cc_Overhead_Type")
public class OverheadType implements Serializable {

	private static final long serialVersionUID = -2412633387918183957L;
	
	public static final String GET_OVERHEAD_TYPE_LIST = "OverheadType.getOverheadTypeList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Overhead_Type_Id")
	private Long overheadTypeId;

	@Column(name = "Eor_Id")
	private Long eorId;

	@Column(name = "Overhead_Type")
	private String overheadType;

	@Column(name = "Description")
	private String description;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Long updateUser;


	public Long getOverheadTypeId() {
		return overheadTypeId;
	}

	public void setOverheadTypeId(Long overheadTypeId) {
		this.overheadTypeId = overheadTypeId;
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
	}

	public String getOverheadType() {
		return overheadType;
	}

	public void setOverheadType(String overheadType) {
		this.overheadType = overheadType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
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
