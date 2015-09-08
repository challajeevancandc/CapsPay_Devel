package com.capspay.model.eor;

import java.io.Serializable;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

@NamedQueries({
	@NamedQuery(name="Eor.getAllEorsForCombo" , 
	                      query="SELECT eor FROM Eor eor WHERE eor.deleted = 0")
})


@Entity
@Table(name = "aa_eor")
public class Eor implements Serializable {

	private static final long serialVersionUID = -7362318275350034038L;
	
	public static String GET_ALL_EORS_FOR_COMBO = "Eor.getAllEorsForCombo";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "ideor")
	private Long eorId;

	@Column(name = "corp_code")
	private String corpCode;

	@Column(name = "corp_name")
	private String corpName;

	@Column(name = "accountmate_db")
	private String accountmateDb;

	@Column(name = "deleted")
	private Integer deleted;

	@Column(name = "update_count")
	private Integer updateCount;

	@Column(name = "update_user")
	private Long updateUser;

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
	}

	public String getCorpCode() {
		return corpCode;
	}

	public void setCorpCode(String corpCode) {
		this.corpCode = corpCode;
	}

	public String getCorpName() {
		return corpName;
	}

	public void setCorpName(String corpName) {
		this.corpName = corpName;
	}

	public String getAccountmateDb() {
		return accountmateDb;
	}

	public void setAccountmateDb(String accountmateDb) {
		this.accountmateDb = accountmateDb;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
