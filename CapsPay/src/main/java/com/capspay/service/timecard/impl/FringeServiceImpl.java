package com.capspay.service.timecard.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dao.timecard.FringeDao;
import com.capspay.dto.timecard.FringeDto;
import com.capspay.dto.timecard.FringeRuleDetailDto;
import com.capspay.model.eor.TimecardMessage;
import com.capspay.model.timecard.Fringe;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.timecard.FringeService;

@Service(value = "fringeService")
@Transactional
public class FringeServiceImpl extends ConcurrencyControllServiceUtility implements FringeService {
	
	private static final Logger logger = LoggerFactory.getLogger(FringeServiceImpl.class);

	@Autowired
	private FringeDao fringeDao;
	
	@Autowired
	TimecardMessageDao timecardMessageDao;
	
	// @Autowired

/*		private static final SimpleDateFormat DATE_FORMAT_WITH_TIME = new SimpleDateFormat("MM/dd/yyyy hh:mm:ss.SSS");
		private static final SimpleDateFormat DATE_FORMAT_LOGGER = new SimpleDateFormat("hh:mm:ss MM/dd/yyyy");
		private static final SimpleDateFormat DATE_FORMATE_DAY_OF_WEEK = new SimpleDateFormat("E");
		private static final SimpleDateFormat DATE_FORMAT_SHORT = new SimpleDateFormat("MM/dd");
		private static final Calendar calendar = Calendar.getInstance();*/

		private TimecardMessage timecardMessage = new TimecardMessage();

		private BigDecimal employeeTotal = new BigDecimal("0.00");
		private BigDecimal employerTotal = new BigDecimal("0.00");
		private BigDecimal totalFringeHours = new BigDecimal("0.00");
		private String calculationError = "";

		private boolean isFringeWritten = false;
		
		private int batchId = 0;
	    private int timecardHeaderUpdateCount = 0;
		private String previousTimecardDayId = "";


	@Override
	public List<FringeDto> getTimecardFringeList(Long timecardHeaderId, Integer isShowFringesByDay, Integer isShowEmployeeFringes) throws Exception {
		logger.info("FringeServiceImpl -> getTimecardFringeList");
		List<FringeDto> fringeDtoList = new ArrayList<FringeDto>();
		try {
			fringeDtoList = fringeDao.getTimecardFringeList(timecardHeaderId, isShowFringesByDay, isShowEmployeeFringes);		
			return fringeDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<FringeDto> saveOrUpdateFringes(List<FringeDto> fringeList) throws Exception {
		List<FringeDto> fringeDtoList = new ArrayList<FringeDto>();
		for(FringeDto fringeDto : fringeList) {
			Fringe fringe = new Fringe();
			//Concurrency Control
			if (fringeDto.getTimecardFringeId() != null && fringeDto.getTimecardFringeId() > 0) {
				fringe = getEntityById(Fringe.class, fringeDto.getTimecardFringeId());
				if(fringeDto.getUpdateCount() == null) {
					fringeDto.setUpdateCount(0);
				}
				if(fringe.getUpdateCount() == null) {
					fringe.setUpdateCount(0);
				}
				checkConcurrencyControl(fringe.getUpdateCount(), fringeDto.getUpdateCount());
			}
			BeanUtils.copyProperties(fringeDto, fringe);
			//Update fringe
			fringe.setUpdateCount(fringeDto.getUpdateCount() + 1);
			fringe.setUpdateDatetime(new Date());
			fringeDao.saveOrUpdateFringes(fringe);
		}
		//fringeDtoList = fringeDao.getTimecardFringeList(fringeList.get(0).getTimecardHeaderId(), 1, 0);
		return fringeDtoList;
	}
	
	@Override
	public boolean calculateTimeCardFringes(long timecardHeaderId, int userId, boolean calculateEmployeeFringes, boolean calculateAccruals) {

		boolean result = true;
		@SuppressWarnings("unused")
		BigDecimal currentEmployeeFringeTotal = new BigDecimal("0.00");
		employeeTotal = new BigDecimal("0.00");
		employerTotal = new BigDecimal("0.00");
		try {
		
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("timecardHeaderId", timecardHeaderId);
			params.put("batchId", 0);
			params.put("processType", "Fringe");
			params.put("updateUser", userId);
			
			// Delete timeCardMessages
			timecardMessageDao.deleteTimecardMessage(params);	
			
			//Delete both employer and employee fringe records
			if (calculateEmployeeFringes) {
				currentEmployeeFringeTotal = fetchCurrentPaycardGrossFringeForTimecardHeader(timecardHeaderId);
				deleteTimecardGrossByPrimaryHeaderKey(timecardHeaderId, userId);
				deleteFringeByPrimaryHeaderKey(timecardHeaderId, userId);
			}
			// Delete only employer fringe records
			else {
				deleteEmployerFringeByPrimaryHeaderKey(timecardHeaderId, userId);
			}

			boolean calculateFringes = getContractCalculateFringes(timecardHeaderId);
			FringeRuleDetailDto previousFringeRuleDetails = null;

			if (calculateFringes) {

				// 1st Pass - Holiday and Vacation (Pay to Employee) only
				// ======================================================
				previousFringeRuleDetails = null;

				if (calculateEmployeeFringes) {

					isFringeWritten = false;
					
					//processResultSet(1, timecardHeaderId, userId, previousFringeRuleDetails, employeeTotal, 0)

			
				}
			}
		} catch (Exception e) {
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Exception during Fringe processing");
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			timecardMessage.setComputeMessage(e.toString());
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			result = false;
		}

		return result;
	
	}
	
	private boolean getContractCalculateFringes(long timecardHeaderId) {
		boolean result;
		result = fringeDao.getContractCalculateFringes(timecardHeaderId);
		return result;
	}

	private boolean deleteEmployerFringeByPrimaryHeaderKey(long timecardHeaderId, int userId) {
		boolean result = true;
		try {
			result = fringeDao.deleteEmployerFringeByPrimaryHeaderKey(timecardHeaderId);
		} catch (Exception e) {
			result = false;
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Error deleting Employer Fringes for TCH " + timecardHeaderId + " for IdUser " + userId + ", contact System Support");
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			timecardMessage.setComputeMessage(e.toString());
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
		}
		return result;
	}

	private boolean deleteFringeByPrimaryHeaderKey(long timecardHeaderId, int userId) {
		boolean result = true;
		try {
			result = fringeDao.deleteFringeByPrimaryHeaderKey(timecardHeaderId);
		} catch (Exception e) {
			result = false;
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Error deleting Fringe TC Fringes for TCH " + timecardHeaderId + " for IdUser " + userId + ", contact System Support");
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			timecardMessage.setComputeMessage(e.toString());
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
		}
		return result;
	}

	private boolean deleteTimecardGrossByPrimaryHeaderKey(long timecardHeaderId, int userId) {
		boolean result = true;
		try {
			result = fringeDao.deleteTimecardGrossFringeByPrimaryHeaderKey(timecardHeaderId);
		} catch (Exception e) {
			result = false;
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Error deleting Fringe TC_TIMECARD_GROSS for TCH " + timecardHeaderId + " for IdUser " + userId + ", contact System Support");
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			timecardMessage.setComputeMessage(e.toString());
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
		}
		return result;
	}
	
	private BigDecimal fetchCurrentPaycardGrossFringeForTimecardHeader(long timecardHeaderId) {
		BigDecimal result = fringeDao.fetchCurrentPaycardGrossFringeForTimecardHeader(timecardHeaderId);
		return result;
	}

	public boolean processResultSet(int pass, long timecardHeaderId, int userId, FringeRuleDetailDto previousFringeRuleDetails, BigDecimal currentEmployeeFringeTotal, int calculateAccruals) {
		boolean result = true;
		int timecardHeaderUpdateCount = 0;

		List<FringeRuleDetailDto> fringeDetailList = null;
		FringeRuleDetailDto fringeDetails = new FringeRuleDetailDto();;

		fringeDetailList = fringeDao.getFringeRuleDetailList(timecardHeaderId, pass, calculateAccruals);
			
		if (fringeDetailList != null) {
			
			for (FringeRuleDetailDto fringeRuleDetailDtoObj : fringeDetailList) {
				BeanUtils.copyProperties(fringeRuleDetailDtoObj, fringeDetails);
				batchId = fringeRuleDetailDtoObj.getBatchId();
			}
			
		} else {
			fringeDetails = null;
			previousFringeRuleDetails = null;

		}
		
		if (pass != 1) {
			
			int noPension = 1;
			
			if (fringeDetails != null) {

				noPension = 0;

			}
			//Update TCH No Pension Flag
			updateTimecardHeaderNoPensionFlag(timecardHeaderId, noPension);
			
		}
		
		while (fringeDetails != null) {

			long previousTimecardHeaderId = fringeDetails.getTimecardHeaderId();
			
			if (Integer.parseInt(fringeDetails.getTimecardDayId()) > 0) {
				previousTimecardDayId = fringeDetails.getTimecardDayId();
			}
			timecardHeaderUpdateCount = fringeDetails.getTimecardHeaderUpdateCount();
			employeeTotal = new BigDecimal("0.00");
			employerTotal = new BigDecimal("0.00");
			clearFringes(fringeDetails);
			previousFringeRuleDetails = new FringeRuleDetailDto();
			
			while (fringeDetails.getTimecardHeaderId() == previousTimecardHeaderId) {
				
    			if (fringeDetails.getIsExpired().equals("1")) {
    				timecardMessage.setSeverity("E");
    				timecardMessage.setBatchId(fringeDetails.getBatchId());
    				//timecardMessage.setTimecardHeaderId(fringeDetails.getTimecardHeaderId());
    				timecardMessage.setComputeMessage("Fringe " + fringeDetails.getFringeType() + " has expired");
    				timecardMessageDao.insertTimecardMessageData(timecardMessage);
    				result = false;
    			}
    			
				if (fringeDetails.getIsMultiDayError() == 1) {
					timecardMessage.setSeverity("W");
					timecardMessage.setBatchId(fringeDetails.getBatchId());
					timecardMessage.setComputeMessage("Fringe " + fringeDetails.getFringeType() + " cannot be used with a date-range of more than one day");
					timecardMessageDao.insertTimecardMessageData(timecardMessage);
				}
				
    			String previousFringeCode = fringeDetails.getFringeCode();
    			String previousFringeType = fringeDetails.getFringeType();
    			fringeDetails.setWeekProcessed(false);
    			int prevIdScheduleOccupation = fringeDetails.getScheduleOccupationId();
    			int prevIdfrFringeRule = fringeDetails.getFringeRuleId();
    			int prevIdfrFringeRuleAssignment = fringeDetails.getFringeRuleAssignmentId();
    			//totalFringeHours = new BigDecimal("0.00");
    			
        		while ((fringeDetails != null) 
              		  && (fringeDetails.getTimecardHeaderId() == previousTimecardHeaderId)
      	        		  && (fringeDetails.getFringeCode().equals(previousFringeCode))
      	        		  && (fringeDetails.getFringeType().equals(previousFringeType))) {
        			
        			String previousWorkStartDate = fringeDetails.getWorkStartDate();
        			String previousJobTittle = fringeDetails.getJobTitle();
        			
        	    	if (Integer.parseInt(fringeDetails.getTimecardDayId()) > 0) {
        	    		previousTimecardDayId= fringeDetails.getTimecardDayId();
        	    	}
        	    	
        	    	fringeDetails.setDayProcessed(false);
    				previousFringeRuleDetails.setTotalGross("0.00");
    				previousFringeRuleDetails.setPayUnits("0.00");
    				previousFringeRuleDetails.setActualWorkHours("0.00");
    				previousFringeRuleDetails.setPaidWorkHours("0.00");
    				previousFringeRuleDetails.setFringeableAmount("0.00");
    				previousFringeRuleDetails.setNonFringeableAmount("0.00");
    				previousFringeRuleDetails.setPensionHours("0.00");									//Day Split between 2 Occs???????????????
    				previousFringeRuleDetails.setHourlyOTRate("0.00");
        			previousFringeRuleDetails.setIsHoliday("0");
        			previousFringeRuleDetails.setHolidayAmt("0.00");
        			previousFringeRuleDetails.setHolidayRate("0.00");
        			previousFringeRuleDetails.setIsVacation("0");
        			previousFringeRuleDetails.setVacationAmt("0.00");
        			previousFringeRuleDetails.setVacationRate("0.00");
        			
	        		while ((fringeDetails != null) 
	  	        		  && (fringeDetails.getTimecardHeaderId() == previousTimecardHeaderId)
	  	        		  && (fringeDetails.getFringeCode().equals(previousFringeCode))
	  	        		  && (fringeDetails.getFringeType().equals(previousFringeType))
	  	        		  && (fringeDetails.getWorkStartDate().equals(previousWorkStartDate))
	  	        		  && (fringeDetails.getTimecardDayId().equals(previousTimecardDayId))
	  	        		  && (fringeDetails.getJobTitle().equals(previousJobTittle))) {
	        			
	        			//previousJobTittle = fringeDetails.getJobTitle();
	        			
	        			if (fringeDetails.getScheduleOccupationId() != prevIdScheduleOccupation) {
	        				
	            			prevIdScheduleOccupation = fringeDetails.getScheduleOccupationId();
	            			prevIdfrFringeRuleAssignment = fringeDetails.getFringeRuleAssignmentId();
	            			prevIdfrFringeRule = fringeDetails.getFringeRuleId();
        				
	        			}
	        			if (prevIdfrFringeRuleAssignment == fringeDetails.getFringeRuleAssignmentId() 	//Attempt to block duplicate Rules from different assignments
	  		        		  && (prevIdfrFringeRule == fringeDetails.getFringeRuleId())) {

	        				   saveFringes(previousFringeRuleDetails, fringeDetails);

	  	        			}
	        		
	        		}
        		}
    			
			}
			
		}
		
	    if ((pass == 1)		
	  	      && (previousFringeRuleDetails != null)
	  	      && (previousFringeRuleDetails.getClientType().equalsIgnoreCase("VENUE")) ) {
	  	    	
	  	    	BigDecimal diff = employeeTotal.subtract(currentEmployeeFringeTotal);
	  	    	if(diff.compareTo(BigDecimal.ZERO) != 0){
	  	    		//Update TCH Total Gross  
	  	    	updateTimecardHeaderTotalGross(timecardHeaderId, timecardHeaderUpdateCount, diff);
	  	    
	  	    }
	    }
		return true;

	}
	
	/**
	 * Clear Fringes 
	 *
	 */
	public void clearFringes(FringeRuleDetailDto fringeRuleDetails) {  
		fringeRuleDetails.setFringeEpisodeLine(-1);
		fringeRuleDetails.setFringeEpisodeAmount(new BigDecimal("0"));
		fringeRuleDetails.setCurrentEpisodeFringe(-1);
		fringeRuleDetails.setFringeProjectLine(-1);
		fringeRuleDetails.setFringeProjectAmount(new BigDecimal("0"));
		fringeRuleDetails.setCurrentProjectFringe(-1);
		fringeRuleDetails.setFringeAnnualLine(-1);
		fringeRuleDetails.setFringeAnnualAmount(new BigDecimal("0"));
		fringeRuleDetails.setCurrentAnnualFringe(-1);
		fringeRuleDetails.setTotalEmployerFringes(new BigDecimal("0"));
		fringeRuleDetails.setTotalEmployeeFringes(new BigDecimal("0"));
		fringeRuleDetails.setTotalAccrueFringes(new BigDecimal("0"));	
	}
	
	/**
	 * Save Row.
	 *
	 * @param FrFringeRuleDetailSqlMap - prev sql row
	 * @param FrFringeRuleDetailSqlMap - sql row
	 */
	public void saveFringes(FringeRuleDetailDto previousFringeDetails, FringeRuleDetailDto fringeDetails) {  

		previousFringeDetails.setFringeCode(fringeDetails.getFringeCode());
		previousFringeDetails.setClientId(fringeDetails.getClientId());
		previousFringeDetails.setClientType(fringeDetails.getClientType());
		previousFringeDetails.setBatchId(fringeDetails.getBatchId());
		previousFringeDetails.setEmployeeId(fringeDetails.getEmployeeId());
		previousFringeDetails.setProjectEmployeeId(fringeDetails.getProjectEmployeeId());
		previousFringeDetails.setTimecardHeaderId(fringeDetails.getTimecardHeaderId());
		//previousFringeDetails.setTotalGross(fringeDetails.getTotalGross());
		previousFringeDetails.setTimecardDayId(fringeDetails.getTimecardDayId());
		previousFringeDetails.setTimecardType(fringeDetails.getTimecardType());
		previousFringeDetails.setAllowPartialWorkWeek(fringeDetails.getAllowPartialWorkWeek());
		previousFringeDetails.setPreviousTimecardType(fringeDetails.getPreviousTimecardType());
		previousFringeDetails.setWorkStartDate(fringeDetails.getWorkStartDate());
		previousFringeDetails.setDateWorkStartDate(fringeDetails.getDateWorkStartDate());
		previousFringeDetails.setShortWorkStartDate(fringeDetails.getShortWorkStartDate());
		previousFringeDetails.setGuaranteeDays(fringeDetails.getGuaranteeDays());
		previousFringeDetails.setWorkDayNum(fringeDetails.getWorkDayNum());
		previousFringeDetails.setScheduleOccupationId(fringeDetails.getScheduleOccupationId());
		previousFringeDetails.setPayTypeCode(fringeDetails.getPayTypeCode());
		previousFringeDetails.setDayProcessed(fringeDetails.isDayProcessed());
		previousFringeDetails.setWeekProcessed(fringeDetails.isWeekProcessed());

		previousFringeDetails.setFringeRuleAssignmentId(fringeDetails.getFringeRuleAssignmentId());
		previousFringeDetails.setFringeRuleId(fringeDetails.getFringeRuleId());
		//previousFringeDetails.setIdfrFringeLine(fringeDetails.getfringer());
		previousFringeDetails.setFringeType(fringeDetails.getFringeType());
		previousFringeDetails.setDescription(fringeDetails.getDescription());
		previousFringeDetails.setFringePayTypeCode(fringeDetails.getFringePayTypeCode());
		previousFringeDetails.setMultiplierCode(fringeDetails.getMultiplierCode());
		previousFringeDetails.setFringeEffectiveDate(fringeDetails.getFringeEffectiveDate());
		previousFringeDetails.setMultiplierAmount(fringeDetails.getMultiplierAmount());
		previousFringeDetails.setRoundingCode(fringeDetails.getRoundingCode());
		previousFringeDetails.setMinimumUnits(fringeDetails.getMinimumUnits());
		previousFringeDetails.setMaximumUnits(fringeDetails.getMaximumUnits());
		previousFringeDetails.setMaximumUnitsDaily(fringeDetails.getMaximumUnitsDaily());
		previousFringeDetails.setCapDaily(fringeDetails.getCapDaily());
		previousFringeDetails.setCapEpisode(fringeDetails.getCapEpisode());
		previousFringeDetails.setCapProject(fringeDetails.getCapProject());
		previousFringeDetails.setCapAnnual(fringeDetails.getCapAnnual());
		previousFringeDetails.setCapAnnualPerClient(fringeDetails.getCapAnnualPerClient());
		
		previousFringeDetails.setTk1Name(fringeDetails.getTk1Name());
		previousFringeDetails.setTk1Value(fringeDetails.getTk1Value());
		previousFringeDetails.setTk2Name(fringeDetails.getTk2Name());
		previousFringeDetails.setTk2Value(fringeDetails.getTk2Value());
		previousFringeDetails.setTk3Name(fringeDetails.getTk3Name());
		previousFringeDetails.setTk3Value(fringeDetails.getTk3Value());
		previousFringeDetails.setTk4Name(fringeDetails.getTk4Name());
		previousFringeDetails.setTk4Value(fringeDetails.getTk4Value());
		previousFringeDetails.setTk5Name(fringeDetails.getTk5Name());
		previousFringeDetails.setTk5Value(fringeDetails.getTk5Value());
		previousFringeDetails.setTk6Name(fringeDetails.getTk6Name());
		previousFringeDetails.setTk6Value(fringeDetails.getTk6Value());
		previousFringeDetails.setTk7Name(fringeDetails.getTk7Name());
		previousFringeDetails.setTk7Value(fringeDetails.getTk7Value());
		previousFringeDetails.setTk8Name(fringeDetails.getTk8Name());
		previousFringeDetails.setTk8Value(fringeDetails.getTk8Value());
		previousFringeDetails.setTk9Name(fringeDetails.getTk9Name());
		previousFringeDetails.setTk9Value(fringeDetails.getTk9Value());
		previousFringeDetails.setTk10Name(fringeDetails.getTk10Name());
		previousFringeDetails.setTk10Value(fringeDetails.getTk10Value());
		
		previousFringeDetails.setPayToEmployee(fringeDetails.getPayToEmployee());
		previousFringeDetails.setBillToClient(fringeDetails.getBillToClient());
		previousFringeDetails.setPayTypeCode(fringeDetails.getPayTypeCode());
		previousFringeDetails.setMultiplier(fringeDetails.getMultiplier());
		previousFringeDetails.setRateUnits(fringeDetails.getRateUnits());
		previousFringeDetails.setPayRate(fringeDetails.getPayRate());
		
		previousFringeDetails.setIncludeNP(fringeDetails.getIncludeNP());
		previousFringeDetails.setNpAmount(fringeDetails.getNpAmount());

		/*if (((!fringeDetails.getPayTypeCode().startsWith("FR-"))
		  || (previousFringeDetails.getHourlyPayRateBD().compareTo(new BigDecimal("0.00")) == 0)) 
		&& (fringeDetails.getFringeableAmountBD().compareTo(new BigDecimal("0.00")) > 0)) {		

			//Don't save Fringe Hourly rate unless previously saved amount is zero and it's Fringeable
			previousFringeDetails.setHourlyPayRate(fringeDetails.getHourlyPayRate());

		}

		if (((!fringeDetails.getPayTypeCode().startsWith("FR-"))
		  || (new BigDecimal(previousFringeDetails.getHourlyOTRate()).compareTo(new BigDecimal("0.00")) == 0)) 
		&& (fringeDetails.getFringeableAmountBD().compareTo(new BigDecimal("0.00")) > 0)) {		

			//Don't save Fringe Hourly rate unless previously saved amount is zero and it's Fringeable
			previousFringeDetails.setHourlyOTRate(fringeDetails.getHourlyOTRate());

		}

		if (((!fringeDetails.getPayTypeCode().startsWith("FR-"))
		  || (previousFringeDetails.getHourlyScaleRateBD().compareTo(new BigDecimal("0.00")) == 0))) { 
		//&& (fringeDetails.getFringeableAmountBD().compareTo(new BigDecimal("0.00")) > 0)) {						//Ticket #1943

			//Don't save Fringe Hourly rate unless previously saved amount is zero
			previousFringeDetails.setHourlyScaleRate(fringeDetails.getHourlyScaleRate());

		}
		*/

		//previousFringeDetails.setPensionHours(fringeDetails.getPensionHours());
		previousFringeDetails.setGuaranteeHours(fringeDetails.getGuaranteeHours());
		previousFringeDetails.setUpdateUser(fringeDetails.getUpdateUser());
		previousFringeDetails.setTimecardHeaderUpdateCount(fringeDetails.getTimecardHeaderUpdateCount());
		timecardHeaderUpdateCount = fringeDetails.getTimecardHeaderUpdateCount();
		previousFringeDetails.setCalculationError(fringeDetails.getCalculationError());
		calculationError = fringeDetails.getCalculationError();

		//Accumulate Fringeable Amount and Hours
		/*previousFringeDetails.setPayUnits(previousFringeDetails.getPayUnitsBD().add(fringeDetails.getPayUnitsBD()).toString());
		previousFringeDetails.setActualWorkHours(previousFringeDetails.getActualWorkHoursBD().add(fringeDetails.getActualWorkHoursBD()).toString());
		previousFringeDetails.setScaleMultiplier(fringeDetails.getScaleMultiplier());
		BigDecimal currentHours = fringeDetails.getActualWorkHoursBD().multiply(new BigDecimal(fringeDetails.getScaleMultiplier()).setScale(4, RoundingMode.UP));
		previousFringeDetails.setPaidWorkHours(previousFringeDetails.getPaidWorkHoursBD().add(currentHours).toString());
		
		if(fringeDetails.getIsHoliday() != null && fringeDetails.getIsHoliday().equals("1")){
			previousFringeDetails.setIsHoliday("1");
			previousFringeDetails.setHolidayAmt(previousFringeDetails.getHolidayAmtBD().add(fringeDetails.getFringeableAmountBD().add(fringeDetails.getNonFringeableAmountBD())).toString());
			previousFringeDetails.setHolidayRate(fringeDetails.getPayTypeFringeAmount());
		}
		if(fringeDetails.getIsVacation() != null && fringeDetails.getIsVacation().equals("1")){
			previousFringeDetails.setIsVacation("1");
			previousFringeDetails.setVacationAmt(previousFringeDetails.getVacationAmtBD().add(fringeDetails.getFringeableAmountBD().add(fringeDetails.getNonFringeableAmountBD())).toString());
			previousFringeDetails.setVacationRate(fringeDetails.getPayTypeFringeAmount());
		}
		previousFringeDetails.setFringeableAmount(previousFringeDetails.getFringeableAmountBD().add(fringeDetails.getFringeableAmountBD()).toString());
		previousFringeDetails.setNonFringeableAmount(previousFringeDetails.getNonFringeableAmountBD().add(fringeDetails.getNonFringeableAmountBD()).toString());
		previousFringeDetails.setTotalGross(previousFringeDetails.getFringeableAmountBD().add(previousFringeDetails.getNonFringeableAmountBD()).toString());
		previousFringeDetails.setPensionHours(previousFringeDetails.getPensionHoursBD().add(fringeDetails.getPensionHoursBD()).toString());
		*/
	}

	
	public boolean updateTimecardHeaderNoPensionFlag(long timecardHeaderId, int noPension) {

		boolean result = true;

		try {
			logger.info("Updating TCH No Pension Flag " + timecardHeaderId);

			result = fringeDao.updateTimecardHeaderNoPensionFlag(timecardHeaderId, noPension);

		} catch (Exception e) {
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Exception during Fringe processing");
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			timecardMessage.setComputeMessage(e.toString());
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			result = false;

		}

		return result;

	}
 
	public boolean updateTimecardHeaderTotalGross(long timecardHeaderId, int timecardHeaderUpdateCount, BigDecimal fringeDifference) {
		
		boolean result = true;

		try {
			logger.info("Updating TCH Total Gross with Employee Fringes for TCH " + timecardHeaderId);
			result = fringeDao.updateTimecardHeaderTotalGross(timecardHeaderId, timecardHeaderUpdateCount, fringeDifference);

		} catch (Exception e) {
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Error updating Total Gross with Employee Fringes on TC_TIMECARD_HEADER for TCH " + timecardHeaderId + ", contact System Support");
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			timecardMessage.setComputeMessage(e.toString());
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			result = false;

		}

		return result;
	}
	
	public void setTimecardMessageDao(TimecardMessageDao timecardMessageDao) {
		this.timecardMessageDao = timecardMessageDao;
	}

	public void setFringeDao(FringeDao fringeDao) {
		this.fringeDao = fringeDao;
	}

	
}
