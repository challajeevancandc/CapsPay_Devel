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

/**
 * 
 * @author svangara
 * 
 */

@NamedQueries({

  	@NamedQuery(name="GLAccount.getGLAccountComboList" , 
  	                      query="SELECT g FROM GLAccount g WHERE g.deleted = 0 ORDER BY g.glAccount, g.description ")
})

@Entity
@Table(name = "Pr_Gl_Acct")
public class GLAccount implements Serializable {

	private static final long serialVersionUID = -6357317823198387167L;

	public static final String GET_GLACCOUNT_COMBO_LIST_BY_EOR = "GLAccount.getGLAccountComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Glacct_Id")
	private Integer glAccountId;

	@Column(name = "Eor_Id")
	private Integer eorId;

	@Column(name = "Gl_Acct")
	private String glAccount;

	@Column(name = "Description")
	private String description;

	@Column(name = "Overhead_Type_Id")
	private Integer overheadTypeId;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getGlAccountId() {
		return glAccountId;
	}

	public void setGlAccountId(Integer glAccountId) {
		this.glAccountId = glAccountId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public String getGlAccount() {
		return glAccount;
	}

	public void setGlAccount(String glAccount) {
		this.glAccount = glAccount;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getOverheadTypeId() {
		return overheadTypeId;
	}

	public void setOverheadTypeId(Integer overheadTypeId) {
		this.overheadTypeId = overheadTypeId;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

}
