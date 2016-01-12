package com.capspay.dao.batch;

import java.util.List;

import com.capspay.dto.batch.TimecardDto;

public interface TimecardDao {
	
	public List<TimecardDto> getTimecardsList(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder);
	
	public Integer getTimecardsListTotal(Long batchId, String lastName);
	
	public TimecardDto getTimecardHeaderDetails(Long batchId);

}
