package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.List;

public class EorEmployeeCloneSSNListDto implements Serializable {

	private static final long serialVersionUID = 1501392672484073170L;

	private String ssn;
	private Integer isMatch;
	private List<EorEmployeeSearchDto> eorEmployeeSearchDto;

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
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