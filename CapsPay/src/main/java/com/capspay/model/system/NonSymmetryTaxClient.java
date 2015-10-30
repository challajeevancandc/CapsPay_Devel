package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "pr_tax_non_symmetry_client")
public class NonSymmetryTaxClient implements Serializable {

	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idtax_non_symmetry_client")
	private Long nonSymmetryTaxClientId;

	@Column(name = "idtax_non_symmetry")
	private Long nonSymmetryTaxId;
	
	@Column(name = "idclient")
	private Long clientId;
	
	@Column(name = "Deleted")
	private Integer deleted;

	@Column(name = "update_count")
	private Integer updateCount;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Integer updateUser;

	public Long getNonSymmetryTaxClientId() {
		return nonSymmetryTaxClientId;
	}

	public void setNonSymmetryTaxClientId(Long nonSymmetryTaxClientId) {
		this.nonSymmetryTaxClientId = nonSymmetryTaxClientId;
	}

	public Long getNonSymmetryTaxId() {
		return nonSymmetryTaxId;
	}

	public void setNonSymmetryTaxId(Long nonSymmetryTaxId) {
		this.nonSymmetryTaxId = nonSymmetryTaxId;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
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
