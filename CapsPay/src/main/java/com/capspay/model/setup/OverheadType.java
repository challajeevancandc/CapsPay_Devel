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
 * model for set up Overhead Type
 * 
 * @author pdevi
 * 
 */
@NamedQueries({
	@NamedQuery(name = "OverheadType.getOverheadTypeList", 
							query = "SELECT o FROM OverheadType o WHERE o.deleted = 0 ORDER BY o.overheadType ,o.description "),
	@NamedQuery(name = "OverheadType.getOverheadTypeComboList", 
							query = "SELECT o FROM OverheadType o WHERE o.deleted = 0 AND o.eorId = 1 ORDER BY o.overheadType ") 
	})


@Entity
@Table(name = "cc_overhead_type")
public class OverheadType implements Serializable {

	private static final long serialVersionUID = -2412633387918183957L;
	public static final String GET_OVERHEAD_TYPE_LIST = "OverheadType.getOverheadTypeList";
	public static final String GET_OVERHEAD_TYPE_COMBO_LIST = "OverheadType.getOverheadTypeComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idoverhead_type")
	private Long overheadTypeId;

	@Column(name = "idEor")
	private Long eorId;

	@Column(name = "overhead_type")
	private String overheadType;

	@Column(name = "description")
	private String description;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	

	public Long getOverheadTypeId() {
		return overheadTypeId;
	}

	public void setOverheadTypeId(Long overheadTypeId) {
		if(overheadTypeId == null){
			this.overheadTypeId = 0L;
		}else{
			this.overheadTypeId = overheadTypeId;
		}
		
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
