package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.List;

public class EorEmployeeCloneSSNListDto implements Serializable {

	private static final long serialVersionUID = 1501392672484073170L;

	private String sns;
	private Integer isMatch;
	private List<EorEmployeeSearchDto> eorEmployeeSearchDto;

	public String getSns() {
		return sns;
	}

	public void setSsn(String sns) {
		this.sns = sns;
	}

	public Integer getIsMatch() {
		return isMatch;
	}

	public void setIsMatch(Integer isMatch) {
		this.isMatch = isMatch;
	}

	public List<EorEmployeeSearchDto> getEorEmployeeSearchDto() {
		return eorEmployeeSearchDto;
	}

	public void setEorEmployeeSearchDto(List<EorEmployeeSearchDto> eorEmployeeSearchDto) {
		this.eorEmployeeSearchDto = eorEmployeeSearchDto;
	}

}