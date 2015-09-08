package com.capspay.dto.eor;

import java.io.Serializable;

public class EorDto implements Serializable {

	private static final long serialVersionUID = 3306151670891795224L;

	private Long eorId;
	private String corpCode;
	private String corpName;
	private String accountmateDb;
	private Integer deleted;
	private Integer updateCount;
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
