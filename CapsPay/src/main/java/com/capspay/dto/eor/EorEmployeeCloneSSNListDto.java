package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.List;

public class EorEmployeeCloneSSNListDto implements Serializable {

	private static final long serialVersionUID = 1501392672484073170L;

	private String sscn;
	private Integer isMatch;

	private Integer clientId;


	private List<EorEmployeeSearchDto> eorEmployeeSearchDto;


	public String getSscn() {
		return sscn;
	}

	public void setSscn(String sscn) {
		this.sscn = sscn;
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
	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

}