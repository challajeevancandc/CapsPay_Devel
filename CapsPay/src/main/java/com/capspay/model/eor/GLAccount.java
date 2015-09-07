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
  	@NamedQuery(name="GLAccount.getGLAccountComboList" , 
  	                      query="SELECT g FROM GLAccount g WHERE g.deleted = 0 ORDER BY glAcct, description ")	                      
})

@Entity
@Table(name = "pr_gl_acct")
public class GLAccount implements Serializable {

	private static final long serialVersionUID = -6357317823198387167L;
	
	public static final String GET_GLACCOUNT_LIST_BY_EOR = "GLAccount.getGLAccountListByEor";
	public static final String GET_GLACCOUNT_COMBO_LIST_BY_EOR = "GLAccount.getGLAccountComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idglacct")
	private Long id;

	@Column(name = "ideor")
	private Long ideor;

	@Column(name = "gl_acct")
	private String glAcct;

	@Column(name = "description")
	private String description;

	@Column(name = "idoverhead_type")
	private Long idoverheadType;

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

	public String getGlAcct() {
		return glAcct;
	}

	public void setGlAcct(String glAcct) {
		this.glAcct = glAcct;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Long getIdoverheadType() {
		return idoverheadType;
	}

	public void setIdoverheadType(Long idoverheadType) {
		this.idoverheadType = idoverheadType;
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
