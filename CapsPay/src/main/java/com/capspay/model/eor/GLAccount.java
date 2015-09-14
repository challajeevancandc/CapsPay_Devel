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
 * model for GLAccount
 * 
 * @author svangara
 * 
 */

@NamedQueries({
	@NamedQuery(name="GLAccount.getGLAccountListByEor" , 
	                      query="SELECT g FROM GLAccount g WHERE g.deleted = 0  "),
	@NamedQuery(name="GLAccount.getGLAccountList" , 
	                      query="SELECT g FROM GLAccount g WHERE g.deleted = 0  "),
  	@NamedQuery(name="GLAccount.getGLAccountComboList" , 
  	                      query="SELECT g FROM GLAccount g WHERE g.deleted = 0 ORDER BY g.glAccount, g.description "),
  	@NamedQuery(name="GLAccount.getGLAccountCount" , 
	                      query="SELECT COUNT(g.glAccountId) FROM GLAccount g WHERE g.deleted = 0 ")  	                      
})

@Entity
@Table(name = "pr_gl_acct")
public class GLAccount implements Serializable {

	private static final long serialVersionUID = -6357317823198387167L;
	
	public static final String GET_GLACCOUNT_LIST_BY_EOR = "GLAccount.getGLAccountListByEor";
	public static final String GET_GLACCOUNT_LIST = "GLAccount.getGLAccountList";
	public static final String GET_GLACCOUNT_COMBO_LIST_BY_EOR = "GLAccount.getGLAccountComboList";
	public static final String GET_GLACCOUNT_COUNT = "GLAccount.getGLAccountCount";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idglacct")
	private Long glAccountId;

	@Column(name = "ideor")
	private Long eorId;

	@Column(name = "gl_acct")
	private String glAccount;

	@Column(name = "description")
	private String description;

	@Column(name = "idoverhead_type")
	private Long overheadTypeId;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getGlAccountId() {
		return glAccountId;
	}

	public void setGlAccountId(Long glAccountId) {
		if (glAccountId == null) {
			this.glAccountId = 0L;
		} else {
			this.glAccountId = glAccountId;
		}
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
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

	public Long getOverheadTypeId() {
		return overheadTypeId;
	}

	public void setOverheadTypeId(Long overheadTypeId) {
		this.overheadTypeId = overheadTypeId;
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
