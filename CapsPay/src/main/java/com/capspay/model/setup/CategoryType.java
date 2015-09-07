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
 * model for set up CategoryType
 * 
 * @author pdevi
 * 
 */
@NamedQueries({
		@NamedQuery(name = "CategoryType.getCategoryTypeList", query = "SELECT cateType FROM CategoryType cateType WHERE cateType.deleted = 0  "),
		@NamedQuery(name = "CategoryType.getCategoryTypeComboList", query = "SELECT id,catType FROM CategoryType cateType WHERE cateType.deleted = 0 AND ideor = 1 ORDER BY catType ") })
@Entity
@Table(name = "cc_cat_type")
public class CategoryType implements Serializable {

	private static final long serialVersionUID = 3390364342172578954L;
	public static final String GET_CATEGORY_TYPE_LIST = "CategoryType.getCategoryTypeList";
	public static final String GET_CATEGORY_TYPE_COMBO_LIST = "CategoryType.getCategoryTypeComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idcat_type")
	private Long id;

	@Column(name = "idEor")
	private Long ideor;

	@Column(name = "cat_type")
	private String catType;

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

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public Long getIdeor() {
		return ideor;
	}

	public void setIdeor(Long ideor) {
		this.ideor = ideor;
	}

	public String getCatType() {
		return catType;
	}

	public void setCatType(String catType) {
		this.catType = catType;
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
