package com.capspay.service.batch;

import java.util.List;

import com.capspay.dto.batch.TimecardDto;

public interface TimecardService {
	
	public List<TimecardDto> getTimecardsList(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder, Integer isClientUser, Integer pageSize) throws Exception;
	
	public Integer getTimecardsListTotal(Long batchId, String lastName) throws Exception;
	
	public TimecardDto getTimecardHeaderDetails(Long batchId, Integer isClientUser) throws Exception;
	
	public TimecardDto updateBatch(Long batchId, Integer updateUser, String batchStatus, Integer isFlagged, Integer isErrored, Integer isContainTimecards, Integer isZeroGross, String action) throws Exception;
	
	public TimecardDto deleteTimecards(Integer updateUser, Long timecardHeaderId) throws Exception;
}
