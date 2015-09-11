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
 * @author apuppala
 * 
 */
@NamedQueries({
		@NamedQuery(name = "CategoryType.getCategoryTypeList",
								query = "SELECT c FROM CategoryType c WHERE c.deleted = 0  "),
		@NamedQuery(name = "CategoryType.getCategoryTypeComboList", 
								query = "SELECT c FROM CategoryType c WHERE c.deleted = 0 AND c.eorId = 1 ORDER BY c.categoryType ") 
		})
@Entity
@Table(name = "cc_cat_type")
public class CategoryType implements Serializable {

	private static final long serialVersionUID = 3390364342172578954L;
	public static final String GET_CATEGORY_TYPE_LIST = "CategoryType.getCategoryTypeList";
	public static final String GET_CATEGORY_TYPE_COMBO_LIST = "CategoryType.getCategoryTypeComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idcat_type")
	private Long categoryTypeId;

	@Column(name = "idEor")
	private Long eorId;

	@Column(name = "cat_type")
	private String categoryType;

	@Column(name = "description")
	private String description;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDateTime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	
	
	public Long getCategoryTypeId() {
		return categoryTypeId;
	}

	public void setCategoryTypeId(Long categoryTypeId) {
		 if(categoryTypeId == null){
             this.categoryTypeId =0L;
        }else{
		this.categoryTypeId = categoryTypeId;
        }
	}

	
	
	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
	}

	public String getCategoryType() {
		return categoryType;
	}

	public void setCategoryType(String categoryType) {
		this.categoryType = categoryType;
	}

	public Date getUpdateDateTime() {
		return updateDateTime;
	}
	
	public void setUpdateDateTime(Date updateDateTime) {
		Date today = new Date();
		if (updateDateTime == null) {
			this.updateDateTime = today;
		}else{
			this.updateDateTime = updateDateTime;
		}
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

	/*public void setUpdateDatetime(Date updateDatetime) {
		Date today = new Date();
		if (updateDatetime == null) {
			this.updateDatetime = today;
		} else {
			this.updateDatetime = updateDatetime;
		}
	}
*/
	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
