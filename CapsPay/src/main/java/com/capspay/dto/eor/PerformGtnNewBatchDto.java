package com.capspay.dto.eor;

import java.util.List;

public class PerformGtnNewBatchDto {
	
	Integer updateUser;
	List<Long> batchList;
	
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	public List<Long> getBatchList() {
		return batchList;
	}
	public void setBatchList(List<Long> batchList) {
		this.batchList = batchList;
	}	
}
