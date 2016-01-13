package com.capspay.service.batch;

import java.util.List;

import com.capspay.dto.batch.TimecardDto;

public interface TimecardService {
	
	public List<TimecardDto> getTimecardsList(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder, Integer isClientUser) throws Exception;
	
	public Integer getTimecardsListTotal(Long batchId, String lastName) throws Exception;
	
	public TimecardDto getTimecardHeaderDetails(Long batchId, Integer isClientUser) throws Exception;
	
	public Integer approveBatch(Long batchId, Integer updateUser) throws Exception;
}
