package com.capspay.dao.timecard;

import java.math.BigDecimal;
import java.util.List;

import com.capspay.dto.timecard.FringeDto;
import com.capspay.dto.timecard.FringeRuleDetailDto;
import com.capspay.model.timecard.Fringe;

public interface FringeDao {
	
	public List<FringeDto> getTimecardFringeList(Long timecardHeaderId, Integer isShowFringesByDay, Integer isShowEmployeeFringes);
	
	public Fringe saveOrUpdateFringes(Fringe fringe);

	public BigDecimal fetchCurrentPaycardGrossFringeForTimecardHeader(long timecardHeaderId);

	public boolean deleteTimecardGrossFringeByPrimaryHeaderKey(long timecardHeaderId);

	public boolean deleteFringeByPrimaryHeaderKey(long timecardHeaderId);

	public boolean deleteEmployerFringeByPrimaryHeaderKey(long timecardHeaderId);

	public boolean getContractCalculateFringes(long timecardHeaderId);
	
	public List<FringeRuleDetailDto> getFringeRuleDetailList(Long timecardHeaderId, Integer pass, Integer calculateAccruals);
	
	public boolean updateTimecardHeaderNoPensionFlag(long timecardHeaderId, Integer noPension);
	
	public boolean updateTimecardHeaderTotalGross(long timecardHeaderId, Integer timecardHeaderUpdateCount, BigDecimal fringeDifference);
	
}
