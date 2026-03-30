package com.capspay.service.timecard.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.HtgConstants.FRINGE;
import static com.capspay.utils.HtgConstants.RATE_UNIT_WEEK;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Comparator;
import java.util.Date;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;

import com.capspay.dao.common.CommonDao;
import com.capspay.model.eor.EorEmployeeDeduction;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dao.timecard.FringeDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.timecard.FringeDto;
import com.capspay.dto.timecard.FringeRuleDetailDto;
import com.capspay.dto.timecard.OneDayPayAssignmentDto;
import com.capspay.dto.timecard.TimecardFringeDayDataDto;
import com.capspay.dto.timecard.TimecardFringeDto;
import com.capspay.dto.timecard.TimecardGrossDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.client.TimecardFringe;
import com.capspay.model.eor.TimecardMessage;
import com.capspay.model.timecard.Fringe;
import com.capspay.model.timecard.TimecardGross;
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
	
	@Autowired
	private HourTimecardDao hourTimecardDao;

	@Autowired
	private CrewTimecardDao crewTimecardDao;

	@Autowired
	CommonDao commonDao;
	
	private TimecardMessage timecardMessage = new TimecardMessage();

	private BigDecimal employeeTotal = BigDecimal.ZERO;
	private BigDecimal employerTotal = BigDecimal.ZERO;
	BigDecimal timecardTotalFringeHours = BigDecimal.ZERO;
	private Integer calculationError = 0;

	private boolean isFringeWritten = false;
	
	private Long batchId = 0L;
    private int timecardHeaderUpdateCount = 0;
	private long previousTimecardDayId = 0L;
	SimpleDateFormat sdfTs = new SimpleDateFormat("MM/dd/yyyy hh:mm:ss.SSS");
	SimpleDateFormat sdfDayOfWeek = new SimpleDateFormat("E");
	SimpleDateFormat sdfShort = new SimpleDateFormat("MM/dd");
	Calendar cal = Calendar.getInstance();
	Map<Integer, BigDecimal> maxHoursMap = new HashMap<>();
	BigDecimal employeeMatchValue = BigDecimal.ZERO;
	Integer is401KAmountReached = 0;

	@Override
	public List<FringeDto> getTimecardFringeList(Long timecardHeaderId, Integer isShowFringesByDay, Integer isShowEmployeeFringes) throws Exception {
		logger.info("FringeServiceImpl -> getTimecardFringeList");
		List<FringeDto> fringeDtoList = new ArrayList<FringeDto>();
		try {
			fringeDtoList = fringeDao.getTimecardFringeList(timecardHeaderId, isShowFringesByDay, isShowEmployeeFringes);		
			return fringeDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	static public String getDOW(int i) {

		String[] dow = new String[] {"", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"};
		return dow[i];

	}
	@Override
	public List<FringeDto> saveOrUpdateFringes(List<FringeDto> fringeList) throws Exception {
		List<FringeDto> fringeDtoList = new ArrayList<FringeDto>();
		for (FringeDto fringeDto : fringeList) {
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
				//checkConcurrencyControl(fringe.getUpdateCount(), fringeDto.getUpdateCount());
			}
			BeanUtils.copyProperties(fringeDto, fringe);
			//Update fringe
			fringe.setUpdateCount(fringeDto.getUpdateCount() + 1);
			fringe.setUpdateDatetime(new Date());
			if (fringe.getClientProdJobNumId() == null || fringe.getClientProdJobNumId() == 0) {
				fringe.setClientProdJobNumId(null);
			}
			if (fringe.getScheduleOccupationId() == null || fringe.getScheduleOccupationId() == 0) {
				fringe.setScheduleOccupationId(null);
			}
	        
			fringeDao.saveOrUpdateFringes(fringe);
		}
		//fringeDtoList = fringeDao.getTimecardFringeList(fringeList.get(0).getTimecardHeaderId(), 1, 0);
		return fringeDtoList;
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRED)
	public Integer calculateTimeCardFringes(long timecardHeaderId, int userId, boolean calculateEmployeeFringes, boolean calculateAccruals) {
		Integer result = 1; // 1-success, 0- Has Warnings, -1-Errored
		String methodName=new Throwable().getStackTrace()[0].getMethodName();
		@SuppressWarnings("unused")
		BigDecimal currentEmployeeFringeTotal = BigDecimal.ZERO;
		try {
			// Fringe Calculation
			result = this.calculateFringes(timecardHeaderId, userId, calculateEmployeeFringes, calculateAccruals);

		} catch (Exception e) {
			logger.info(e.getLocalizedMessage());
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			commonDao.saveAPILog(methodName,"calculateTimeCardFringes","Exception during Fringe processing: "+ ExceptionUtils.getStackTrace(e), "");
			if (e.getMessage() != null && e.getMessage().contains("This contract requires pay period setup at the client level, please contact system support to add pay period")) {
				timecardMessage.setComputeMessage("This contract requires pay period setup at the client level, please contact system support to add pay period");
			} else {
				timecardMessage.setComputeMessage("Exception during Fringe processing");
			}
			timecardMessage.setSeverity("E");
			timecardMessage.setTimecardHeaderId(timecardHeaderId);
			timecardMessage.setIsDeleted(0);
			timecardMessage.setUpdateUser(userId);
			timecardMessage.setCreatedOn(new Date());
			timecardMessage.setProcessType(FRINGE);
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			//timecardMessage.setComputeMessage(e.toString());
			//timecardMessageDao.insertTimecardMessageData(timecardMessage);
			result = -1;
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Error deleting Employer Fringes for TCH " + timecardHeaderId + " for IdUser " + userId + ", contact System Support");
			if (timecardMessage.getBatchId() == null || timecardMessage.getBatchId() == 0) {
				timecardMessage.setBatchId(null);
			}
			if (timecardMessage.getTimecardHeaderId() == null || timecardMessage.getTimecardHeaderId() == 0) {
				timecardMessage.setTimecardHeaderId(null);
			}
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			//timecardMessage.setComputeMessage(e.toString());
			//timecardMessageDao.insertTimecardMessageData(timecardMessage);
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Error deleting Fringe TC Fringes for TCH " + timecardHeaderId + " for IdUser " + userId + ", contact System Support");
			if (timecardMessage.getBatchId() == null || timecardMessage.getBatchId() == 0) {
				timecardMessage.setBatchId(null);
			}
			if (timecardMessage.getTimecardHeaderId() == null || timecardMessage.getTimecardHeaderId() == 0) {
				timecardMessage.setTimecardHeaderId(null);
			}
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			//timecardMessage.setComputeMessage(e.toString());
			//timecardMessageDao.insertTimecardMessageData(timecardMessage);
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Error deleting Fringe TC_TIMECARD_GROSS for TCH " + timecardHeaderId + " for IdUser " + userId + ", contact System Support");
			if (timecardMessage.getBatchId() == null || timecardMessage.getBatchId() == 0) {
				timecardMessage.setBatchId(null);
			}
			if (timecardMessage.getTimecardHeaderId() == null || timecardMessage.getTimecardHeaderId() == 0) {
				timecardMessage.setTimecardHeaderId(null);
			}
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			//timecardMessage.setComputeMessage(e.toString());
			//timecardMessageDao.insertTimecardMessageData(timecardMessage);
		}
		return result;
	}
	
	private BigDecimal fetchCurrentPaycardGrossFringeForTimecardHeader(long timecardHeaderId) {
		BigDecimal result = fringeDao.fetchCurrentPaycardGrossFringeForTimecardHeader(timecardHeaderId);
		return result;
	}

	public Integer processResultSet(int pass, long timecardHeaderId, int userId, FringeRuleDetailDto previousFringeRuleDetails, BigDecimal currentEmployeeFringeTotal, int calculateAccruals, List<Map<String, Object>>  deduction401KDetails ) throws Exception {
		logger.info("FringeServiceImpl -> processResultSet");
		Integer result = 1; //1-success, 0- Has Warnings, -1-Errored

		List<FringeRuleDetailDto> fringeDetailList = null;
		FringeRuleDetailDto fringeDetails = new FringeRuleDetailDto();
		fringeDetailList = fringeDao.getFringeRuleDetailList(timecardHeaderId, pass, calculateAccruals);
		Map<String,Boolean> flatDW = new HashMap<>();
		Iterator<FringeRuleDetailDto> listIterator = null;
		if (fringeDetailList != null) {

			listIterator = fringeDetailList.iterator();

			if (listIterator.hasNext()) {
				fringeDetails = (FringeRuleDetailDto) listIterator.next();
				batchId = fringeDetails.getBatchId();
			} else {
				fringeDetails = null;
				previousFringeRuleDetails = null;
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
			// Update TimecardHeader No Pension Flag
			updateTimecardHeaderNoPensionFlag(timecardHeaderId, noPension);
		}
		maxHoursMap.clear();
		employeeMatchValue = BigDecimal.ZERO;
		is401KAmountReached = 0;
		while (fringeDetails != null) {

			long previousTimecardHeaderId = fringeDetails.getTimecardHeaderId();

			if (fringeDetails.getTimecardDayId() > 0) {
				previousTimecardDayId = fringeDetails.getTimecardDayId();
			}
			timecardHeaderUpdateCount = fringeDetails.getTimecardHeaderUpdateCount();

			clearFringes(fringeDetails);
			previousFringeRuleDetails = new FringeRuleDetailDto();

			while (fringeDetails != null && fringeDetails.getTimecardHeaderId() == previousTimecardHeaderId) {

				if (fringeDetails.getIsExpired() == 1) {

					timecardMessage.setSeverity("E");
					timecardMessage.setBatchId(fringeDetails.getBatchId());
					timecardMessage.setUpdateUser(fringeDetails.getUpdateUser());
					timecardMessage.setTimecardHeaderId(fringeDetails.getTimecardHeaderId());
					timecardMessage.setSSN(fringeDetails.getSsn());
					timecardMessage.setComputeMessage("Fringe "+ fringeDetails.getFringeType() + " has expired");
					timecardMessage.setProcessType(FRINGE);
					timecardMessage.setIsDeleted(0);
					if (timecardMessage.getBatchId() == null || timecardMessage.getBatchId() == 0) {
						timecardMessage.setBatchId(null);
					}
					if (timecardMessage.getTimecardHeaderId() == null || timecardMessage.getTimecardHeaderId() == 0) {
						timecardMessage.setTimecardHeaderId(null);
					}
					timecardMessage.setCreatedOn(new Date());
                    if ("HRC".equalsIgnoreCase(CommonUtil.nullCheck(fringeDetails.getTimecardType()))) {
                        List<String> fringeMsg = new ArrayList<>();
                        fringeMsg.add(timecardMessage.getComputeMessage());
                        List<String> unresolvedMsgs = timecardMessageDao.checkUnresolvedMsgExists(timecardMessage.getTimecardHeaderId(), fringeMsg);
                        if (!unresolvedMsgs.contains(timecardMessage.getComputeMessage())) {
                            timecardMessageDao.insertTimecardMessageData(timecardMessage);
                        }
                    } else {
                        timecardMessageDao.insertTimecardMessageData(timecardMessage);
                    }
					result = -1;
				}

				if(fringeDetails.getCapDaily().compareTo(BigDecimal.ZERO) != 0.00 && !fringeDetails.getWorkStartDate().equals(fringeDetails.getWorkEndDate())) {
					fringeDetails.setIsMultiDayError(1);
				}
				if (fringeDetails.getIsMultiDayError() == 1) {
					result = 0;
					timecardMessage.setSeverity("W");
					timecardMessage.setBatchId(fringeDetails.getBatchId());
					timecardMessage.setProcessType(FRINGE);
					timecardMessage.setTimecardHeaderId(fringeDetails.getTimecardHeaderId());
					//timecardMessage.setComputeMessage("Fringe " + fringeDetails.getFringeType() + " cannot be used with a date-range of more than one day");
					timecardMessage.setComputeMessage("This contract has fringes that are limited per day. Please key as individual days");
					if (timecardMessage.getBatchId() == null || timecardMessage.getBatchId() == 0) {
						timecardMessage.setBatchId(null);
					}
					if (timecardMessage.getTimecardHeaderId() == null || timecardMessage.getTimecardHeaderId() == 0) {
						timecardMessage.setTimecardHeaderId(null);
					}
					timecardMessage.setIsDeleted(0);
					timecardMessage.setCreatedOn(new Date());
					
					timecardMessage.setUpdateUser(fringeDetails.getUpdateUser());
					timecardMessageDao.insertTimecardMessageData(timecardMessage);
				}

				String previousFringeCode = fringeDetails.getFringeCode();
				String previousFringeType = fringeDetails.getFringeType();
			    fringeDetails.setWeekProcessed(false);
				int previoudScheduleOccupationId = fringeDetails.getScheduleOccupationId();
				int previousFringeRuleId = fringeDetails.getFringeRuleId();
				int previousFringeRuleAssignmentId = fringeDetails.getFringeRuleAssignmentId();

				while (fringeDetails != null && fringeDetails.getTimecardHeaderId() == previousTimecardHeaderId
						&& fringeDetails.getFringeCode().equals(previousFringeCode)
						&& fringeDetails.getFringeType().equals(previousFringeType)) {

					String previousWorkStartDate = fringeDetails.getWorkStartDate();
					String previousJobTittle = fringeDetails.getJobTitle();

					previousFringeRuleDetails.setScheduleOccupationId(fringeDetails.getScheduleOccupationId());
					previousFringeRuleDetails.setOccupationId(fringeDetails.getOccupationId());
					previousFringeRuleDetails.setTimecardDayId(fringeDetails.getTimecardDayId());

					if (fringeDetails.getTimecardDayId() > 0) {
						previousTimecardDayId = fringeDetails.getTimecardDayId();
					}	
					  fringeDetails.setDayProcessed(false);
					  previousFringeRuleDetails.setTotalGross(BigDecimal.ZERO);
					  previousFringeRuleDetails.setPayUnits(BigDecimal.ZERO);
					  previousFringeRuleDetails.setActualWorkHours(BigDecimal.ZERO);
					  previousFringeRuleDetails.setPaidWorkHours(BigDecimal.ZERO);
					  previousFringeRuleDetails.setFringeableAmount(BigDecimal.ZERO);
					  previousFringeRuleDetails.setNonFringeableAmount(BigDecimal.ZERO);
					  previousFringeRuleDetails.setPensionHours(BigDecimal.ZERO); 
					  previousFringeRuleDetails.setHourlyOTRate(BigDecimal.ZERO);
					  previousFringeRuleDetails.setIsHoliday(0);
					  previousFringeRuleDetails.setHolidayAmount(BigDecimal.ZERO);
					  previousFringeRuleDetails.setHolidayRate(BigDecimal.ZERO);
					  previousFringeRuleDetails.setIsVacation(0);
					  previousFringeRuleDetails.setVacationAmount(BigDecimal.ZERO);
					  previousFringeRuleDetails.setVacationRate(BigDecimal.ZERO);
					 

					while (fringeDetails != null && fringeDetails.getTimecardHeaderId() == previousTimecardHeaderId
							&& fringeDetails.getFringeCode().equals(previousFringeCode)
							&& fringeDetails.getFringeType().equals(previousFringeType)
							&& fringeDetails.getWorkStartDate().equals(previousWorkStartDate)
							&& fringeDetails.getTimecardDayId() == previousTimecardDayId
							&& fringeDetails.getJobTitle().equals(previousJobTittle)) {

						 previousJobTittle = fringeDetails.getJobTitle();

						if (fringeDetails.getScheduleOccupationId() != previoudScheduleOccupationId) {
							previoudScheduleOccupationId = fringeDetails.getScheduleOccupationId();
							previousFringeRuleDetails.setScheduleOccupationId(previoudScheduleOccupationId);
							previousFringeRuleAssignmentId = fringeDetails.getFringeRuleAssignmentId();
							previousFringeRuleId = fringeDetails.getFringeRuleId();
						}

						if (previousFringeRuleAssignmentId == fringeDetails.getFringeRuleAssignmentId() && (previousFringeRuleId == fringeDetails.getFringeRuleId())) {
							// duplicate Rules from different assignments 
							saveFringes(previousFringeRuleDetails, fringeDetails);
						}
						if (listIterator.hasNext()) {
							fringeDetails = (FringeRuleDetailDto)listIterator.next();
	        			} else {
	        				fringeDetails = null;
	        			}
					}
					
					if (fringeDetails != null && fringeDetails.getTimecardDayId() == 0) {

						fringeDetails.setTimecardDayId(previousTimecardDayId);

					}
					
					//Either EOF, change of Timecard, Fringe Type, or Day
					if (previousFringeRuleDetails.getFringeableAmount().compareTo(BigDecimal.ZERO) > 0 
					  || previousFringeRuleDetails.getPensionHours().compareTo(BigDecimal.ZERO) > 0
					  || (previousFringeRuleDetails.getNonFringeableAmount().compareTo(BigDecimal.ZERO) > 0
					    && (previousFringeRuleDetails.getMultiplierCode().equalsIgnoreCase("GROSS")
							||previousFringeRuleDetails.getMultiplierCode().equalsIgnoreCase("TTGROSS")) )) {

	        			computeFringe(previousFringeRuleDetails, BigDecimal.ZERO, deduction401KDetails,flatDW );
		        		postCalc(previousFringeRuleDetails);
						previousFringeRuleDetails.setUpdateUser(userId);

	        			//Insert Fringe
		        		if (!saveTCFringe(previousFringeRuleDetails)) {
		        			result = -1;
		        		}
		        		
		        		if (previousFringeRuleDetails.getPayToEmployee() == 1) {
			        		employeeTotal = employeeTotal.add(previousFringeRuleDetails.getFringeAmount());
		        		}

		        		if (previousFringeRuleDetails.getBillToClient() == 1) {
			        		employerTotal = employerTotal.add(previousFringeRuleDetails.getFringeAmount());
		        		}
					}
				}
				if (previousFringeRuleDetails != null 
		    			  && previousFringeRuleDetails.getMinimumUnits().compareTo(BigDecimal.ZERO) > 0 
		    			  && (previousFringeRuleDetails.getMultiplierCode().equalsIgnoreCase("HWG")
		    			    || previousFringeRuleDetails.getMultiplierCode().equalsIgnoreCase("SCHWG")
		    			    || previousFringeRuleDetails.getMultiplierCode().equalsIgnoreCase("SCPTM")
		    			    || previousFringeRuleDetails.getMultiplierCode().equalsIgnoreCase("STNGHWG")
		    			    || previousFringeRuleDetails.getMultiplierCode().equalsIgnoreCase("1XNGHWG")
		    			    || previousFringeRuleDetails.getMultiplierCode().equalsIgnoreCase("STSCHWG")
		    			    || previousFringeRuleDetails.getMultiplierCode().equalsIgnoreCase("1XSCHWG")
		    			    || previousFringeRuleDetails.getMultiplierCode().equalsIgnoreCase("1XSC"))) {
		    				
		    				if (timecardTotalFringeHours.compareTo(previousFringeRuleDetails.getMinimumUnits()) < 0) {

		    					//Min for TC not reached - override hours and write additional row
			        			computeFringe(previousFringeRuleDetails, previousFringeRuleDetails.getMinimumUnits().subtract(timecardTotalFringeHours), deduction401KDetails,flatDW);
				        		postCalc(previousFringeRuleDetails);
				        		previousFringeRuleDetails.setUpdateUser(userId);

			        			//Insert Fringe
				        		if (!saveTCFringe(previousFringeRuleDetails)) {
				        			
				        			result = -1;
				        			
				        		}

				        		if (previousFringeRuleDetails.getPayToEmployee() == 1) {
					        		employeeTotal = employeeTotal.add(previousFringeRuleDetails.getFringeAmount());
				        		}

				        		if (previousFringeRuleDetails.getBillToClient() == 1) {
					        		employerTotal = employerTotal.add(previousFringeRuleDetails.getFringeAmount());
				        		}
		    					
		    				}
		    				
		    			}

			}

		}

		if (pass == 1 && previousFringeRuleDetails != null && previousFringeRuleDetails.getClientType().equalsIgnoreCase("VENUE")) {
			BigDecimal diff = employeeTotal.subtract(currentEmployeeFringeTotal);
			if (diff.compareTo(BigDecimal.ZERO) != 0) {
				// Update TCH Total Gross
				updateTimecardHeaderTotalGross(timecardHeaderId, timecardHeaderUpdateCount, diff);
			}
		}
		return result;
	}
	
	public boolean saveTCFringe(FringeRuleDetailDto fringeDetails) {

		if (fringeDetails.getCapDaily() != null && fringeDetails.getCapDaily().compareTo(BigDecimal.ZERO) != 0.00) {
			BigDecimal fringedata = BigDecimal.ZERO;

				fringedata = fringeDao.getFringeDayData(fringeDetails.getTimecardHeaderId(), fringeDetails.getWorkStartDate(), fringeDetails.getClientId(), fringeDetails.getFringeLineId());
			
			if(fringedata != null) {
				if (fringedata.compareTo(fringeDetails.getCapDaily()) >= 0) {
					fringeDetails.setFringeAmount(BigDecimal.ZERO);
				}
				else {
					BigDecimal cap= fringeDetails.getCapDaily().subtract(fringedata);
					if(cap.compareTo(fringeDetails.getFringeAmount())<=0){
						fringeDetails.setFringeAmount(cap);
					}
				}
			}
			else {
				
				if(fringeDetails.getCapDaily().compareTo(fringeDetails.getFringeAmount())<0) {
					fringeDetails.setFringeAmount(fringeDetails.getCapDaily());
				}
				
			}
			
			if(fringeDetails.getMinAmtDaily().compareTo(fringeDetails.getFringeAmount()) > 0 && 
					(fringeDetails.getMinAmtDaily().compareTo(fringeDetails.getCapDaily()) < 0
					)) {
				fringeDetails.setFringeAmount(fringeDetails.getMinAmtDaily());
			}
		}
		
		boolean result = true;
		
		TimecardFringeDto tcf = new TimecardFringeDto();

		if (fringeDetails.getFringeAmount().compareTo(BigDecimal.ZERO) > 0 && fringeDetails.getIsExpired() == 0) {            
			if(fringeDetails.getMinAmtDaily().compareTo(fringeDetails.getFringeAmount()) > 0) {
				fringeDetails.setFringeAmount(fringeDetails.getMinAmtDaily());
			}
	    	tcf.setTimecardHeaderId(fringeDetails.getTimecardHeaderId());
	    	
	    	if (fringeDetails.getTimecardDayId() > 0) {
	        	tcf.setTimecardDayId(fringeDetails.getTimecardDayId());
	    	} else {
	        	fringeDetails.setTimecardDayId(previousTimecardDayId);
	        	tcf.setTimecardDayId(previousTimecardDayId);
	    	}
	    	
	    	tcf.setClientId(fringeDetails.getClientId());
	    	tcf.setFringeLineId( fringeDetails.getFringeLineId());
	    	tcf.setFringeEffectiveDate(fringeDetails.getFringeEffectiveDate());
	    	tcf.setScheduleOccupationId(fringeDetails.getScheduleOccupationId());
			tcf.setFringeRate(fringeDetails.getFringeRate());
			tcf.setCalculatedBy(fringeDetails.getCalculatedBy());
			tcf.setFringeQuantity(fringeDetails.getFringeQuantity());
			tcf.setFringeEpisode(fringeDetails.getFringeEpisode());
			
			tcf.setFringeAmount(fringeDetails.getFringeAmount());
			tcf.setTk1Value(fringeDetails.getTk1Value());
			tcf.setTk2Value(fringeDetails.getTk2Value());
			tcf.setTk3Value(fringeDetails.getTk3Value());
			tcf.setTk4Value(fringeDetails.getTk4Value());
			tcf.setTk5Value(fringeDetails.getTk5Value());
			tcf.setTk6Value(fringeDetails.getTk6Value());
			tcf.setTk7Value(fringeDetails.getTk7Value());
			tcf.setTk8Value(fringeDetails.getTk8Value());
			tcf.setTk9Value(fringeDetails.getTk9Value());
			tcf.setTk10Value(fringeDetails.getTk10Value());
			tcf.setMultiplierCode(fringeDetails.getFringeMultiplier());
	    	tcf.setPayoutPending(0);
	        tcf.setDeleted(0);
	        tcf.setUpdateCount(0);
	        tcf.setUpdateUser(fringeDetails.getUpdateUser());
	        tcf.setUpdateDatetime(new Date());
			tcf.setErMatchMaxPercentRate(fringeDetails.getErMatchMaxPercentRate());
			tcf.setFrFringeLineDetailId(fringeDetails.getFrFringeLineDetailId());
			tcf.setIsWelfareDayFringe(fringeDetails.getIsWelfareDayFringe());
			tcf.setPayPeriodWeekNumber(fringeDetails.getPayPeriodWeekNumber());
	        TimecardFringe fringe = new TimecardFringe();
	    	//Insert/Update Fringe Data
	        BeanUtils.copyProperties(tcf, fringe);
	        
	        if (fringe.getClientProdJobNumberId() == null || fringe.getClientProdJobNumberId() == 0) {
				fringe.setClientProdJobNumberId(null);
			}
			if (fringe.getScheduleOccupationId() == null || fringe.getScheduleOccupationId() == 0) {
				fringe.setScheduleOccupationId(null);
			}

	        if(fringeDetails.getMultiplierCode().equalsIgnoreCase("TTGROSS") && fringeDetails.getTotalGross().compareTo(BigDecimal.ZERO) > 0){
				fringeDao.updateTimecardFringeData(fringe);
	        }else {
				fringeDao.updateTimecardFringeData(fringe);
			}

	        isFringeWritten = true;
	    	
	        if (result) {
	    		if (fringeDetails.getPayToEmployee() == 1) {
	    			//Also write to TC_Gross
	    			result = saveGross(fringeDetails);
	    		}
	        }

			if (result) {
				// update tracking keys using client fringe-mapping
				tcf.setClientId(fringeDetails.getClientId());
				// result = tcfIO.updateTKValsOnTcFringeData(tcf);
			} else {
	        	
	        	//Update/Insert failed
	        	timecardMessage.setSeverity("E");
				timecardMessage.setComputeMessage("aving TC_Fringe for TCH " + fringeDetails.getTimecardHeaderId() + ", contact System Support");
				if (timecardMessage.getBatchId() == null || timecardMessage.getBatchId() == 0) {
					timecardMessage.setBatchId(null);
				}
				if (timecardMessage.getTimecardHeaderId() == null || timecardMessage.getTimecardHeaderId() == 0) {
					timecardMessage.setTimecardHeaderId(null);
				}
				timecardMessageDao.insertTimecardMessageData(timecardMessage);
				result = false;
	        }
		}
	    return result;
	}
	
	public boolean saveGross(FringeRuleDetailDto fringeDetails) {
	
		boolean result = true;
		
		TimecardGrossDto tcg = new TimecardGrossDto();
		
		tcg.setTimecardHeaderId(fringeDetails.getTimecardHeaderId());
		tcg.setTimecardDayId(fringeDetails.getTimecardDayId());
		tcg.setPensionHours(BigDecimal.ONE);
		tcg.setTk1Value(fringeDetails.getTk1Value());
		tcg.setTk2Value(fringeDetails.getTk2Value());
		tcg.setTk3Value(fringeDetails.getTk3Value());
		tcg.setTk4Value(fringeDetails.getTk4Value());
		tcg.setTk5Value(fringeDetails.getTk5Value());
		tcg.setTk6Value(fringeDetails.getTk6Value());
		tcg.setTk7Value(fringeDetails.getTk7Value());
		tcg.setTk8Value(fringeDetails.getTk8Value());
		tcg.setTk9Value(fringeDetails.getTk9Value());
		tcg.setTk10Value(fringeDetails.getTk10Value());

	    tcg.setPayTypeCode(fringeDetails.getFringePayTypeCode());
		tcg.setIsCompable(0);
		tcg.setIsHoliday(0);
		tcg.setIsPensionable(1);
		tcg.setIsVacation(0);

		tcg.setCalcPayRate(fringeDetails.getFringeAmount());
		tcg.setMultiplier(new BigDecimal(100));
		tcg.setHours(new BigDecimal("1.00"));
		tcg.setGross(fringeDetails.getFringeAmount());
		tcg.setHourlyScaleRate(fringeDetails.getHourlyScaleRate());
		tcg.setBenefitHourlyScaleRate(BigDecimal.ZERO);
		tcg.setSickTimeHours(BigDecimal.ZERO);
		tcg.setBenefitHourlyScaleRate(BigDecimal.ZERO);
		tcg.setScale(BigDecimal.ONE);
		tcg.setIsHideRate(0);
		tcg.setIsActualWork(0);
		tcg.setActualWorkHours(BigDecimal.ZERO);
		tcg.setMp1Units(0);
		tcg.setMp2Units(0);
		tcg.setIsForce(0);
		tcg.setIsTaxable(1);
		tcg.setIsBillable(1);
		tcg.setIsMultiple(0);
		tcg.setIsUsage(0);
		tcg.setIsOverrideSickTimeHours(0);
		tcg.setSortOrder(300);
		tcg.setPayRate(fringeDetails.getPayRate());
		tcg.setHourlyPayRate(fringeDetails.getHourlyPayRate());
		tcg.setHourlyOtRate(fringeDetails.getHourlyOTRate());
		tcg.setIsProduction(fringeDetails.getIsOnProd());
		tcg.setDayNumber(fringeDetails.getWorkDayNumber());
		tcg.setIsOverridePayAmount(0);
		if (fringeDetails.getTimecardType().equals("HRC")) {
			tcg.setIsFromCalculation(0);
		} else {
			tcg.setIsFromCalculation(1);
		}
		tcg.setWorkStartDate(fringeDetails.getWorkStartDate());
		tcg.setWorkEndDate(fringeDetails.getWorkEndDate());
		tcg.setWorkState(fringeDetails.getWorkState());
		tcg.setProjectEmployeeId(fringeDetails.getProjectEmployeeId());
		tcg.setContractId(fringeDetails.getContractId());
		tcg.setUnionId(fringeDetails.getUnionId());
		tcg.setUnionLocalId(fringeDetails.getUnionLocalId());
		tcg.setProjectLocationId(fringeDetails.getProjectLocationId());
		tcg.setLocationId(fringeDetails.getLocationId());
		tcg.setGeoCode(fringeDetails.getGeocode());
		tcg.setOccupationId(fringeDetails.getOccupationId());
		tcg.setContractUnionScheduleOccupationId(fringeDetails.getScheduleOccupationId());
		tcg.setDeleted(0);
	    tcg.setUpdateCount(0);
	    tcg.setUpdateUser(fringeDetails.getUpdateUser());
	    tcg.setUpdateDatetime(new Date());
		tcg.setIsCfwtExempt(CommonUtil.nullCheck(fringeDetails.getIsCfwtExempt()));
		
		boolean oneDay = false;
	    if (fringeDetails.getTimecardType() != null && "1DSAG".equalsIgnoreCase(fringeDetails.getTimecardType())) {
	    	oneDay = true;
	    }

		boolean venue = false;
	    if (fringeDetails.getTimecardType() != null && "VENUE".equalsIgnoreCase(fringeDetails.getTimecardType())) {
	    	venue = true;
	    }

		boolean hourcard = false;
	    if (fringeDetails.getTimecardType() != null 
	    && "HRC".equalsIgnoreCase(fringeDetails.getTimecardType())) {
	    	hourcard = true;
	    }

		if (oneDay || venue || hourcard) { 				

			try {
				OneDayPayAssignmentDto odpResult = null;
				OneDayPayAssignmentDto odpfringeDetails = null;
				odpfringeDetails = new OneDayPayAssignmentDto();
				odpfringeDetails.setClientId(fringeDetails.getClientId());
				odpfringeDetails.setBatchId(fringeDetails.getBatchId());
				odpfringeDetails.setContractId(fringeDetails.getContractId());
				if (fringeDetails.getUnionContractId() != null) {
					odpfringeDetails.setUnionContractId(fringeDetails.getUnionContractId());
				}
				odpfringeDetails.setScheduleId(fringeDetails.getScheduleId());
				odpfringeDetails.setScheduleOccupationId(fringeDetails.getScheduleOccupationId());

				if (fringeDetails.getWorkDayNumber() < 6) {
					odpfringeDetails.setDayNumber(5);
				} else {
					odpfringeDetails.setDayNumber(fringeDetails.getWorkDayNumber());
				}

				Date tempDate = fringeDetails.getDateWorkStartDate(); 
				tempDate = new Date(tempDate.getTime() + (4*3600000));
				cal.setTime(tempDate);
				int day = cal.get(Calendar.DAY_OF_WEEK);
	            String dow = getDOW(day);

	            if (dow != null && ("1".equals(dow) || "7".equals(dow) || "H".equalsIgnoreCase(dow))) {
					odpfringeDetails.setDayOfWeek(dow);
				} else {
					odpfringeDetails.setDayOfWeek(EMPTY_STRING);
				}

					odpfringeDetails.setMultiplier(tcg.getMultiplier());
					odpfringeDetails.setHtgPayCode(tcg.getPayTypeCode());
					odpResult = fringeDao.fetchOneDayPayAssignmentData(odpfringeDetails);

					if (odpResult != null) {
						
						if (odpResult.getTk1Value() != null && odpResult.getTk1Value().length() > 0) {
							tcg.setTk1Value(odpResult.getTk1Value());
						}
						if (odpResult.getTk2Value() != null && odpResult.getTk2Value().length() > 0) {
							tcg.setTk2Value(odpResult.getTk2Value());
						}
						if (odpResult.getTk3Value() != null && odpResult.getTk3Value().length() > 0) {
							tcg.setTk3Value(odpResult.getTk3Value());
						}
						if (odpResult.getTk4Value() != null && odpResult.getTk4Value().length() > 0) {
							tcg.setTk4Value(odpResult.getTk4Value());
						}
						if (odpResult.getTk5Value() != null && odpResult.getTk5Value().length() > 0) {
							tcg.setTk5Value(odpResult.getTk5Value());
						}
						if (odpResult.getTk6Value() != null && odpResult.getTk6Value().length() > 0) {
							tcg.setTk6Value(odpResult.getTk6Value());
						}
						if (odpResult.getTk7Value() != null && odpResult.getTk7Value().length() > 0) {
							tcg.setTk7Value(odpResult.getTk7Value());
						}
						if (odpResult.getTk8Value() != null && odpResult.getTk8Value().length() > 0) {
							tcg.setTk8Value(odpResult.getTk8Value());
						}
						if (odpResult.getTk9Value() != null && odpResult.getTk9Value().length() > 0) {
							tcg.setTk9Value(odpResult.getTk9Value());
						}
						if (odpResult.getTk10Value() != null && odpResult.getTk10Value().length() > 0) {
							tcg.setTk10Value(odpResult.getTk10Value());
						}					
				}
	    	
			} catch (Exception e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				timecardMessage.setSeverity("E");
				timecardMessage.setComputeMessage("Error with client costcode lookup for TCH " + fringeDetails.getTimecardHeaderId() + ", contact System Support");
				if (timecardMessage.getBatchId() == null || timecardMessage.getBatchId() == 0) {
					timecardMessage.setBatchId(null);
				}
				if (timecardMessage.getTimecardHeaderId() == null || timecardMessage.getTimecardHeaderId() == 0) {
					timecardMessage.setTimecardHeaderId(null);
				}
				timecardMessageDao.insertTimecardMessageData(timecardMessage);
				result = false;
			}
		
		}
	    
	    if (result) {	    	
	    	//Insert/Update Time Card Gross Data
	    	TimecardGross timecardGross = new TimecardGross();
	    	BeanUtils.copyProperties(tcg, timecardGross);
	    	
			if (timecardGross.getProjectLocationId() == null || timecardGross.getProjectLocationId() == 0) {
				timecardGross.setProjectLocationId(null);
			}
			if (timecardGross.getContractUnionScheduleOccupationId() == null || timecardGross.getContractUnionScheduleOccupationId() == 0) {
				timecardGross.setContractUnionScheduleOccupationId(null);
			}
			if (timecardGross.getTimecardHeaderId() == null || timecardGross.getTimecardHeaderId() == 0) {
				timecardGross.setTimecardHeaderId(null);
			}
	    	if (timecardGross.getTimecardDayId() == null || timecardGross.getTimecardDayId() == 0) {
	    		timecardGross.setTimecardDayId(null);
	    	}
	    	if (timecardGross.getClientProductionJobNumberId() == null || timecardGross.getClientProductionJobNumberId() == 0) {
	    		timecardGross.setClientProductionJobNumberId(null);
	    	}
	    	if (timecardGross.getContractId() == null || timecardGross.getContractId() == 0) {
	    		timecardGross.setContractId(null);
	    	}
	    	if (timecardGross.getLocationId() == null || timecardGross.getLocationId() == 0) {
	    		timecardGross.setLocationId(null);
	    	}
	    	if (timecardGross.getOccupationId() == null || timecardGross.getOccupationId() == 0) {
	    		timecardGross.setOccupationId(null);
	    	}
	    	if (timecardGross.getPayTypeId() == null || timecardGross.getPayTypeId() == 0) {
	    		timecardGross.setPayTypeId(null);
	    	}
	    	if (timecardGross.getProjectEmployeeId() == null || timecardGross.getProjectEmployeeId() == 0) {
	    		timecardGross.setProjectEmployeeId(null);
	    	}
	    	if (timecardGross.getTimecardDayHnwPayoutId() == null || timecardGross.getTimecardDayHnwPayoutId() == 0) {
	    		timecardGross.setTimecardDayHnwPayoutId(null);
	    	}
	    	if (timecardGross.getUnionLocalId() == null || timecardGross.getUnionLocalId() == 0) {
	    		timecardGross.setUnionLocalId(null);
	    	}
	    	if (timecardGross.getTcFringePayoutId() == null || timecardGross.getTcFringePayoutId() == 0) {
	    		timecardGross.setTcFringePayoutId(null);
	    	}

			if (isVacationPayType(timecardGross.getPayTypeCode())) {
				Integer resolved = hourTimecardDao.resolveScheduleOccupationId(
						timecardGross.getTimecardDayId(),
						timecardGross.getOccupationId()
				);

				if (resolved != null && resolved > 0) {
					timecardGross.setContractUnionScheduleOccupationId(resolved);
				}
			}

			hourTimecardDao.saveOrUpdateTimecardGross(timecardGross);
	    }
	    
	    if (!result) {    	
	    	//Update/Insert failed
	    	timecardMessage.setSeverity("E");
	    	timecardMessage.setComputeMessage("Error saving Time Card Gross, changes have been discarded for TCH " + fringeDetails.getTimecardHeaderId() + ", contact System Support");
	    	if (timecardMessage.getBatchId() == null || timecardMessage.getBatchId() == 0) {
				timecardMessage.setBatchId(null);
			}
			if (timecardMessage.getTimecardHeaderId() == null || timecardMessage.getTimecardHeaderId() == 0) {
				timecardMessage.setTimecardHeaderId(null);
			}
	    	timecardMessageDao.insertTimecardMessageData(timecardMessage);
			return result;
	    }
		
	    return result;
	}
	
	/**
	 * Clear Fringes 
	 *
	 */
	public void clearFringes(FringeRuleDetailDto fringeRuleDetails) {  
		fringeRuleDetails.setFringeEpisodeLine(-1);
		fringeRuleDetails.setFringeEpisodeAmount(BigDecimal.ZERO);
		fringeRuleDetails.setCurrentEpisodeFringe(-1);
		fringeRuleDetails.setFringeProjectLine(-1);
		fringeRuleDetails.setFringeProjectAmount(BigDecimal.ZERO);
		fringeRuleDetails.setCurrentProjectFringe(-1);
		fringeRuleDetails.setFringeAnnualLine(-1);
		fringeRuleDetails.setFringeAnnualAmount(BigDecimal.ZERO);
		fringeRuleDetails.setCurrentAnnualFringe(-1);
		fringeRuleDetails.setTotalEmployerFringes(BigDecimal.ZERO);
		fringeRuleDetails.setTotalEmployeeFringes(BigDecimal.ZERO);
		fringeRuleDetails.setTotalAccrueFringes(BigDecimal.ZERO);	
	}
	
	/**
	 * Save Row.
	 */
	public void saveFringes(FringeRuleDetailDto previousFringeDetails, FringeRuleDetailDto fringeDetails) {  

		previousFringeDetails.setFringeCode(fringeDetails.getFringeCode());
		previousFringeDetails.setClientId(fringeDetails.getClientId());
		previousFringeDetails.setClientType(fringeDetails.getClientType());
		previousFringeDetails.setBatchId(fringeDetails.getBatchId());
		previousFringeDetails.setContractId(fringeDetails.getContractId());
		previousFringeDetails.setUnionId(fringeDetails.getUnionId());
		previousFringeDetails.setUnionLocalId(fringeDetails.getUnionLocalId());
		previousFringeDetails.setEmployeeId(fringeDetails.getEmployeeId());
		previousFringeDetails.setProjectEmployeeId(fringeDetails.getProjectEmployeeId());
		previousFringeDetails.setTimecardHeaderId(fringeDetails.getTimecardHeaderId());
		previousFringeDetails.setLocationId(fringeDetails.getLocationId());
		previousFringeDetails.setProjectLocationId(fringeDetails.getProjectLocationId());
		previousFringeDetails.setGeocode(fringeDetails.getGeocode());
		//previousFringeDetails.setTotalGross(fringeDetails.getTotalGross());
		previousFringeDetails.setTimecardDayId(fringeDetails.getTimecardDayId());
		previousFringeDetails.setTimecardGrossId(fringeDetails.getTimecardGrossId());
		previousFringeDetails.setTimecardType(fringeDetails.getTimecardType());
		previousFringeDetails.setIsAllowPartialWorkWeek(fringeDetails.getIsAllowPartialWorkWeek());
		previousFringeDetails.setPreviousTimecardType(fringeDetails.getPreviousTimecardType());
		previousFringeDetails.setWorkStartDate(fringeDetails.getWorkStartDate());
		previousFringeDetails.setWorkEndDate(fringeDetails.getWorkEndDate());
		previousFringeDetails.setWorkState(fringeDetails.getWorkState());
		previousFringeDetails.setDateWorkStartDate(fringeDetails.getDateWorkStartDate());
		previousFringeDetails.setShortWorkStartDate(fringeDetails.getShortWorkStartDate());
		previousFringeDetails.setGuaranteeDays(fringeDetails.getGuaranteeDays());
		previousFringeDetails.setWorkDayNumber(fringeDetails.getWorkDayNumber());
		previousFringeDetails.setScheduleOccupationId(fringeDetails.getScheduleOccupationId());
		previousFringeDetails.setOccupationId(fringeDetails.getOccupationId());
		previousFringeDetails.setPayTypeCode(fringeDetails.getPayTypeCode());
		previousFringeDetails.setDayProcessed(fringeDetails.isDayProcessed());
		previousFringeDetails.setWeekProcessed(fringeDetails.isWeekProcessed());
		previousFringeDetails.setIsExpired(fringeDetails.getIsExpired());
		previousFringeDetails.setFringeRuleAssignmentId(fringeDetails.getFringeRuleAssignmentId());
		previousFringeDetails.setFringeRuleId(fringeDetails.getFringeRuleId());
		previousFringeDetails.setFringeLineId(fringeDetails.getFringeLineId());
		previousFringeDetails.setFringeType(fringeDetails.getFringeType());
		previousFringeDetails.setDescription(fringeDetails.getDescription());
		previousFringeDetails.setFringePayTypeCode(fringeDetails.getFringePayTypeCode());
		previousFringeDetails.setMultiplierCode(fringeDetails.getMultiplierCode());
		previousFringeDetails.setFringeEffectiveDate(fringeDetails.getFringeEffectiveDate());
		previousFringeDetails.setMultiplierAmount(fringeDetails.getMultiplierAmount() == null ? BigDecimal.ZERO : fringeDetails.getMultiplierAmount());
		previousFringeDetails.setRoundingCode(fringeDetails.getRoundingCode());
		previousFringeDetails.setMinimumUnits(fringeDetails.getMinimumUnits());
		previousFringeDetails.setMaximumUnits(fringeDetails.getMaximumUnits());
		previousFringeDetails.setMinimumUnitsDaily(fringeDetails.getMinimumUnitsDaily());
		previousFringeDetails.setMaximumUnitsDaily(fringeDetails.getMaximumUnitsDaily());
		previousFringeDetails.setCapDaily(fringeDetails.getCapDaily());
		previousFringeDetails.setMinAmtDaily(fringeDetails.getMinAmtDaily());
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
		previousFringeDetails.setMaxUnitsPerWeek(fringeDetails.getMaxUnitsPerWeek() == null ? BigDecimal.ZERO : fringeDetails.getMaxUnitsPerWeek());
		previousFringeDetails.setErMatchMaxPercent(fringeDetails.getErMatchMaxPercent() == null ? BigDecimal.ZERO : fringeDetails.getErMatchMaxPercent());
		previousFringeDetails.setIsPaytypeTaxable(CommonUtil.nullCheck(fringeDetails.getIsPaytypeTaxable()));
		
		if (((fringeDetails.getPayTypeCode() != null && !fringeDetails.getPayTypeCode().startsWith("FR-")) || previousFringeDetails.getHourlyPayRate().compareTo(BigDecimal.ZERO) == 0)
				&& fringeDetails.getFringeableAmount().compareTo(BigDecimal.ZERO) > 0) {		
			//Don't save Fringe Hourly rate unless previously saved amount is zero and it's Fringeable
			previousFringeDetails.setHourlyPayRate(fringeDetails.getHourlyPayRate());
		}

		if (((fringeDetails.getPayTypeCode() != null && !fringeDetails.getPayTypeCode().startsWith("FR-")) || previousFringeDetails.getHourlyOTRate().compareTo(BigDecimal.ZERO) == 0) 
				&& fringeDetails.getFringeableAmount().compareTo(BigDecimal.ZERO) > 0) {		
			//Don't save Fringe Hourly rate unless previously saved amount is zero and it's Fringeable
			previousFringeDetails.setHourlyOTRate(fringeDetails.getHourlyOTRate());
		}

		if ((fringeDetails.getPayTypeCode() != null && !fringeDetails.getPayTypeCode().startsWith("FR-")) ||  previousFringeDetails.getHourlyScaleRate().compareTo(BigDecimal.ZERO) == 0) {
			//Don't save Fringe Hourly rate unless previously saved amount is zero
			previousFringeDetails.setHourlyScaleRate(fringeDetails.getHourlyScaleRate());
		}

		//previousFringeDetails.setPensionHours(fringeDetails.getPensionHours());
		previousFringeDetails.setGuaranteeHours(fringeDetails.getGuaranteeHours());
		previousFringeDetails.setUpdateUser(fringeDetails.getUpdateUser());
		previousFringeDetails.setTimecardHeaderUpdateCount(fringeDetails.getTimecardHeaderUpdateCount());
		timecardHeaderUpdateCount = fringeDetails.getTimecardHeaderUpdateCount();
		previousFringeDetails.setCalculationError(fringeDetails.getCalculationError());
		calculationError = fringeDetails.getCalculationError();

		//Accumulate Fringeable Amount and Hours
		previousFringeDetails.setPayUnits(previousFringeDetails.getPayUnits().add(fringeDetails.getPayUnits()));
		previousFringeDetails.setActualWorkHours(previousFringeDetails.getActualWorkHours().add(fringeDetails.getActualWorkHours()));
		previousFringeDetails.setScaleMultiplier(fringeDetails.getScaleMultiplier());
		BigDecimal currentHours = fringeDetails.getActualWorkHours().multiply(fringeDetails.getScaleMultiplier().setScale(4, RoundingMode.UP));
		previousFringeDetails.setPaidWorkHours(previousFringeDetails.getPaidWorkHours().add(currentHours));
		
		if (fringeDetails.getIsHoliday() == 1) {
			previousFringeDetails.setIsHoliday(1);
			previousFringeDetails.setHolidayAmount(previousFringeDetails.getHolidayAmount().add(fringeDetails.getFringeableAmount().add(fringeDetails.getNonFringeableAmount())));
			previousFringeDetails.setHolidayRate(fringeDetails.getPayTypeFringeAmount());
			//previousFringeDetails.setHolidayRate(new BigDecimal("0.032920"));
			
		}
		
		if (fringeDetails.getIsVacation() == 1) {
			previousFringeDetails.setIsVacation(1);
			previousFringeDetails.setVacationAmount(previousFringeDetails.getVacationAmount().add(fringeDetails.getFringeableAmount().add(fringeDetails.getNonFringeableAmount())));
			previousFringeDetails.setVacationRate(fringeDetails.getPayTypeFringeAmount());
			// previousFringeDetails.setVacationRate(new BigDecimal("0.040000"));
		}
		if(previousFringeDetails.getMultiplierCode().equalsIgnoreCase("TTGROSS")){
			if(previousFringeDetails.getIsPaytypeTaxable() == 1){
				previousFringeDetails.setFringeableAmount(previousFringeDetails.getFringeableAmount().add(fringeDetails.getFringeableAmount()));
				previousFringeDetails.setNonFringeableAmount(previousFringeDetails.getNonFringeableAmount().add(fringeDetails.getNonFringeableAmount()));
				previousFringeDetails.setTotalGross(previousFringeDetails.getFringeableAmount().add(previousFringeDetails.getNonFringeableAmount()));
			}
		}else{
			previousFringeDetails.setFringeableAmount(previousFringeDetails.getFringeableAmount().add(fringeDetails.getFringeableAmount()));
			previousFringeDetails.setNonFringeableAmount(previousFringeDetails.getNonFringeableAmount().add(fringeDetails.getNonFringeableAmount()));
			previousFringeDetails.setTotalGross(previousFringeDetails.getFringeableAmount().add(previousFringeDetails.getNonFringeableAmount()));
		}
		previousFringeDetails.setPensionHours(previousFringeDetails.getPensionHours().add(fringeDetails.getPensionHours()));
		previousFringeDetails.setErMatchMaxPercentRate(BigDecimal.ZERO);
		previousFringeDetails.setIs401kFringeType(CommonUtil.nullCheck(fringeDetails.getIs401kFringeType()));
		previousFringeDetails.setIsWelfareDayFringe(0);
		previousFringeDetails.setPayPeriodWeekNumber(null);
		previousFringeDetails.setFrFringeLineDetailId(null);
		previousFringeDetails.setIsShiftFringes(CommonUtil.nullCheck(fringeDetails.getIsShiftFringes()));
		previousFringeDetails.setTimecardTypeId(CommonUtil.nullCheck(fringeDetails.getTimecardTypeId()));
		previousFringeDetails.setHasPayPeriod(CommonUtil.nullCheck(fringeDetails.getHasPayPeriod()));
		previousFringeDetails.setPayPeriodSOW(CommonUtil.nullCheck(fringeDetails.getPayPeriodSOW()));
		previousFringeDetails.setPayPeriodStartDate(CommonUtil.nullCheck(fringeDetails.getPayPeriodStartDate()));
		previousFringeDetails.setIsCfwtExempt(CommonUtil.nullCheck(fringeDetails.getIsCfwtExempt()));
	}

	
	
	public void computeFringe(FringeRuleDetailDto fringeDetails, BigDecimal additionalHours, List<Map<String, Object>>  deduction401KDetails,Map<String,Boolean> flatDW) throws Exception {
		
		/* Valid Options
				{ "NONE",        "None" },
				{ "GROSS",       "Total Gross" },
				{ "GGROSS",      "Guaranteed Gross" },
				{ "1/5GGROSS",   "1/5 of Weekly Guaranteed Gross" },
				{ "GROSSPEN",    "Total Fringeable Gross" },
				{ "HWG",         "Max. of Hours Worked or Guaranteed" },
				{ "SCHWG",       "Scale on Max. of hours Worked or Guaranteed" },
				{ "STNGHWG",     "Only Straight Time X Neg. Rate on Max. of hours Worked or Guaranteed" },
				{ "1XNGHWG",     "1 X Neg. Rate on Max. of hours Worked or Guaranteed" },
				{ "STSCHWG",     "Only Straight Time X Scale on Max. of hours Worked or Guaranteed" },
				{ "1XSCHWG",     "1 X Scale on Max. of hours Worked or Guaranteed" },
				{ "1XSC",        "1 X Scale" },
				{ "DAY",         "Flat Daily amount" },
				{ "WEEK",        "Flat Weekly amount" } 
		 */
		//define matchMaxPercentage
		BigDecimal matchMaxPercent = BigDecimal.ZERO,finalDedPercentage = BigDecimal.ZERO,finalDedAmount = BigDecimal.ZERO;
		if (fringeDetails.getIs401kFringeType() == 1) {
			for(Map<String,Object> ded:deduction401KDetails){
				if("P".equalsIgnoreCase(ded.get("calcBy").toString())){
					BigDecimal prate = new BigDecimal(ded.get("calcRate").toString()),dedAmnt = new BigDecimal(ded.get("deductionAmount").toString());
					finalDedPercentage = finalDedPercentage.add(prate);
					finalDedAmount = finalDedAmount.add(dedAmnt);
				}
				if("F".equalsIgnoreCase(ded.get("calcBy").toString())){
					BigDecimal dedAmnt = new BigDecimal(ded.get("deductionAmount").toString()),dedGross = new BigDecimal(ded.get("gGross").toString()),
							   grossDedAsPercentage=dedAmnt.multiply(new BigDecimal(100));
					grossDedAsPercentage=grossDedAsPercentage.divide(dedGross, 4, RoundingMode.HALF_UP);
					finalDedPercentage = finalDedPercentage.add(grossDedAsPercentage);
					finalDedAmount = finalDedAmount.add(dedAmnt);
				}
			}
			finalDedPercentage = finalDedPercentage.divide(new BigDecimal(100),4,RoundingMode.HALF_UP);
			BigDecimal frPercentage = fringeDetails.getErMatchMaxPercent();
			matchMaxPercent= finalDedPercentage.compareTo(frPercentage)<0?finalDedPercentage:frPercentage;
		}
		if(finalDedAmount.compareTo(BigDecimal.ZERO) <= 0){
				finalDedAmount = fringeDetails.getTotalGross();
				matchMaxPercent = 	fringeDetails.getErMatchMaxPercent();
		}

		if ((!fringeDetails.getMultiplierCode().equalsIgnoreCase("NONE")) 
		  && (!fringeDetails.getMultiplierCode().equalsIgnoreCase("GGROSS"))
		  && (!fringeDetails.getMultiplierCode().equalsIgnoreCase("1/5GGROSS"))
		  && (!fringeDetails.getMultiplierCode().equalsIgnoreCase("GROSS"))
		  && (!fringeDetails.getMultiplierCode().equalsIgnoreCase("GROSSPEN"))
		  && (!fringeDetails.getMultiplierCode().equalsIgnoreCase("HWG"))
		  && (!fringeDetails.getMultiplierCode().equalsIgnoreCase("SCHWG"))
		  && (!fringeDetails.getMultiplierCode().equalsIgnoreCase("SCPTM"))
		  && (!fringeDetails.getMultiplierCode().equalsIgnoreCase("STNGHWG"))
		  && (!fringeDetails.getMultiplierCode().equalsIgnoreCase("1XNGHWG"))
		  && (!fringeDetails.getMultiplierCode().equalsIgnoreCase("STSCHWG"))
		  && (!fringeDetails.getMultiplierCode().equalsIgnoreCase("1XSCHWG"))
		  && (!fringeDetails.getMultiplierCode().equalsIgnoreCase("1XSC"))
		  && (!fringeDetails.getMultiplierCode().equalsIgnoreCase("DAY"))
		  && (!fringeDetails.getMultiplierCode().equalsIgnoreCase("WEEK"))
		  && (!fringeDetails.getMultiplierCode().equalsIgnoreCase("TTGROSS"))) {

			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Unsupported Fringe Multipler Code found for TCH " + fringeDetails.getTimecardHeaderId());
			if (timecardMessage.getBatchId() == null || timecardMessage.getBatchId() == 0) {
				timecardMessage.setBatchId(null);
			}
			if (timecardMessage.getTimecardHeaderId() == null || timecardMessage.getTimecardHeaderId() == 0) {
				timecardMessage.setTimecardHeaderId(null);
			}
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			fringeDetails.setFringeQuantity(new BigDecimal("0.0000"));
			fringeDetails.setFringeAmount(BigDecimal.ZERO);
			fringeDetails.setFringeRate(new BigDecimal("0.000000"));
			return;
			
		}

		if(ApplicationConstants.TRAVEL_PAY_TYPE_CODE.equalsIgnoreCase(fringeDetails.getPayTypeCode())) {
			// CHECK IF MINIMUM UNITS DAILY APPLY
			BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
			BigDecimal adjustmentTotalFringeableGross = BigDecimal.ZERO;
			if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {

				BigDecimal originalHours = fringeDetails.getPensionHours();
				BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

				// Only adjust when evaluatedHours exceeds the original value
				if (evaluatedHours.compareTo(originalHours) >= 0) {
					BigDecimal adjustment = evaluatedHours.subtract(originalHours);
					timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
					fringeDetails.setPensionHours(originalHours.add(adjustment));
					adjustmentTotalFringeableGross = adjustmentTotalFringeableGross.add(fringeDetails.getPensionHours().multiply(fringeDetails.getScaleMultiplier()).multiply(fringeDetails.getHourlyPayRate()));
					fringeDetails.setTotalGross(adjustmentTotalFringeableGross);
					fringeDetails.setFringeableAmount(adjustmentTotalFringeableGross);
				}
			}
		}

		if ((fringeDetails.getMultiplierCode().equalsIgnoreCase("1/5GGROSS"))
		  && (!fringeDetails.getRateUnits().equalsIgnoreCase(RATE_UNIT_WEEK))) {

			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Fringe Multipler Code '1/5GGROSS' can only be used for Weekly Schedules - TCH " + fringeDetails.getTimecardHeaderId());
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			fringeDetails.setFringeQuantity(new BigDecimal("0.0000"));
			fringeDetails.setFringeAmount(BigDecimal.ZERO);
			fringeDetails.setFringeRate(new BigDecimal("0.000000"));
			return;
			
		}
		
		fringeDetails.setFringeMultiplier(fringeDetails.getMultiplierCode());
		
		if (fringeDetails.getMultiplierCode().equalsIgnoreCase("NONE")) {

			//Nothing to do
			// CHECK IF MINIMUM UNITS DAILY APPLY
			BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
			BigDecimal adjustmentTotalFringeableGross = BigDecimal.ZERO;
			if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {

				BigDecimal originalHours = fringeDetails.getPensionHours();
				BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

				// Only adjust when evaluatedHours exceeds the original value
				if (evaluatedHours.compareTo(originalHours) > 0) {
					BigDecimal adjustment = evaluatedHours.subtract(originalHours);
					timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
					fringeDetails.setPensionHours(originalHours.add(adjustment));
					adjustmentTotalFringeableGross = adjustmentTotalFringeableGross.add(fringeDetails.getPensionHours().multiply(fringeDetails.getScaleMultiplier()).multiply(fringeDetails.getHourlyPayRate()));
				}
			}

			fringeDetails.setFringeQuantity(adjustmentTotalFringeableGross);
			fringeDetails.setFringeAmount(BigDecimal.ZERO);
			fringeDetails.setFringeRate(new BigDecimal("0.000000"));
			fringeDetails.setCalculatedBy(EMPTY_STRING);
			return;

		}

		if ((fringeDetails.getMultiplierCode().equalsIgnoreCase("DAY"))
				&& (!flatDW.isEmpty()  && "true".equals(CommonUtil.nullCheck(flatDW.get(fringeDetails.getTimecardHeaderId()+"-"+fringeDetails.getFringeLineId()+"-"+fringeDetails.getTimecardDayId())+"")))) {

			//Day calculation already performed
			// CHECK IF MINIMUM UNITS DAILY APPLY
			BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
			BigDecimal adjustmentTotalFringeableGross = BigDecimal.ZERO;
			if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {

				BigDecimal originalHours = fringeDetails.getPensionHours();
				BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

				// Only adjust when evaluatedHours exceeds the original value
				if (evaluatedHours.compareTo(originalHours) > 0) {
					BigDecimal adjustment = evaluatedHours.subtract(originalHours);
					timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
					fringeDetails.setPensionHours(originalHours.add(adjustment));
					adjustmentTotalFringeableGross = adjustmentTotalFringeableGross.add(fringeDetails.getPensionHours().multiply(fringeDetails.getScaleMultiplier()).multiply(fringeDetails.getHourlyPayRate()));
				}
			}

			fringeDetails.setFringeQuantity(adjustmentTotalFringeableGross);
			fringeDetails.setFringeAmount(BigDecimal.ZERO);
			fringeDetails.setFringeRate(new BigDecimal("0.000000"));
			fringeDetails.setCalculatedBy("FLATD");
			return;

		}

		if ((fringeDetails.getMultiplierCode().equalsIgnoreCase("1/5GGROSS"))
				&& (!flatDW.isEmpty()  && "true".equals(CommonUtil.nullCheck(flatDW.get(fringeDetails.getTimecardHeaderId()+"-"+fringeDetails.getFringeLineId()+"-"+fringeDetails.getTimecardDayId())+"")))) {

			// CHECK IF MINIMUM UNITS DAILY APPLY
			BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
			BigDecimal adjustmentTotalFringeableGross = BigDecimal.ZERO;
			if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {

				BigDecimal originalHours = fringeDetails.getPensionHours();
				BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

				// Only adjust when evaluatedHours exceeds the original value
				if (evaluatedHours.compareTo(originalHours) > 0) {
					BigDecimal adjustment = evaluatedHours.subtract(originalHours);
					timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
					fringeDetails.setPensionHours(originalHours.add(adjustment));
					adjustmentTotalFringeableGross = adjustmentTotalFringeableGross.add(fringeDetails.getPensionHours().multiply(fringeDetails.getScaleMultiplier()).multiply(fringeDetails.getHourlyPayRate()));
				}
			}

			//Day calculation already performed
			fringeDetails.setFringeQuantity(adjustmentTotalFringeableGross);
			fringeDetails.setFringeAmount(BigDecimal.ZERO);
			fringeDetails.setFringeRate(new BigDecimal("0.000000"));
			fringeDetails.setCalculatedBy("%");
			return;

		}

		if ((fringeDetails.getMultiplierCode().equalsIgnoreCase("WEEK"))
				&& (!flatDW.isEmpty()  && "true".equals(CommonUtil.nullCheck(flatDW.get(fringeDetails.getTimecardHeaderId()+"-"+fringeDetails.getFringeLineId())+"")))) {

			//Week calculation already performed
			// CHECK IF MINIMUM UNITS DAILY APPLY
			BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
			BigDecimal adjustmentTotalFringeableGross = BigDecimal.ZERO;
			if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {

				BigDecimal originalHours = fringeDetails.getPensionHours();
				BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

				// Only adjust when evaluatedHours exceeds the original value
				if (evaluatedHours.compareTo(originalHours) > 0) {
					BigDecimal adjustment = evaluatedHours.subtract(originalHours);
					timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
					fringeDetails.setPensionHours(originalHours.add(adjustment));
					adjustmentTotalFringeableGross = adjustmentTotalFringeableGross.add(fringeDetails.getPensionHours().multiply(fringeDetails.getScaleMultiplier()).multiply(fringeDetails.getHourlyPayRate()));
				}
			}
			fringeDetails.setFringeQuantity(adjustmentTotalFringeableGross);
			fringeDetails.setFringeAmount(BigDecimal.ZERO);
			fringeDetails.setFringeRate(new BigDecimal("0.000000"));
			fringeDetails.setCalculatedBy("FLATW");
			return;

		}

		BigDecimal quantity = BigDecimal.ZERO;
		BigDecimal npAmount;
		if (fringeDetails.getIncludeNP() == 1) {
			npAmount = fringeDetails.getNpAmount();
		} else {
			npAmount = BigDecimal.ZERO;
		}
		
		if (fringeDetails.getMultiplierCode().equalsIgnoreCase("DAY") && fringeDetails.getPensionHours().compareTo(BigDecimal.ZERO) > 0) {
			//Payment based on a Day

			// CHECK IF MINIMUM UNITS DAILY APPLY
			BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
			if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {

				BigDecimal originalHours = fringeDetails.getPensionHours();
				BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

				// Only adjust when evaluatedHours exceeds the original value
				if (evaluatedHours.compareTo(originalHours) > 0) {
					BigDecimal adjustment = evaluatedHours.subtract(originalHours);
					timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
					fringeDetails.setPensionHours(originalHours.add(adjustment));
				}
			}

			//Total Fringeable Gross for the day
			fringeDetails.setFringeQuantity(new BigDecimal("1"));

			if (fringeDetails.getIsShiftFringes().equals(1) && fringeDetails.getTimecardTypeId().equals(5)) {
				if (fringeDetails.getHasPayPeriod().equals(1) && !fringeDetails.getPayPeriodSOW().isEmpty() && !fringeDetails.getPayPeriodStartDate().isEmpty()) {
					List<Map<String, Object>> result = fringeDao.getWelfareDaysByTimecard(fringeDetails.getTimecardHeaderId().intValue(),fringeDetails.getFringeLineId());
					if(result!=null && !result.isEmpty()) {
						fringeDetails.setFringeAmount(BigDecimal.ZERO);
						for (Map<String, Object> shiftDays : result) {
							if (fringeDetails.getFringeableAmount().compareTo(BigDecimal.ZERO) == 1 && result != null &&
									shiftDays.get("workStartDate").equals(fringeDetails.getWorkStartDate())) {
								BigDecimal welfareDays = new BigDecimal(String.valueOf(shiftDays.get("welfareDays")));
								Integer frFringeLineDetailId = (Integer) shiftDays.get("frFringeLineDetailId");
								Integer payPeriodWeekNumber =  (shiftDays.get("payPeriodWeekNumber") instanceof Integer)
										? (Integer) shiftDays.get("payPeriodWeekNumber")
										: Integer.parseInt((String) shiftDays.get("payPeriodWeekNumber"));
								fringeDetails.setFringeAmount(welfareDays.multiply(fringeDetails.getMultiplierAmount()).setScale(2, RoundingMode.HALF_UP));
								fringeDetails.setFringeQuantity(welfareDays);
								fringeDetails.setFrFringeLineDetailId(frFringeLineDetailId);
								fringeDetails.setIsWelfareDayFringe(1);
								fringeDetails.setPayPeriodWeekNumber(payPeriodWeekNumber);
							}
						}
					} else {
						fringeDetails.setFringeAmount(new BigDecimal("1").multiply(fringeDetails.getMultiplierAmount()).setScale(2, RoundingMode.HALF_UP));
					}
				} else {
					updateTimecardHeaderErrorFlag(fringeDetails.getTimecardHeaderId(), true);
					timecardMessage.setBatchId(fringeDetails.getBatchId());
					throw new Exception("This contract requires pay period setup at the client level, please contact system support to add pay period.");
				}
			} else {
				fringeDetails.setFringeAmount(new BigDecimal("1").multiply(fringeDetails.getMultiplierAmount()).setScale(2, RoundingMode.HALF_UP));
			}
			fringeDetails.setFringeRate(fringeDetails.getMultiplierAmount().setScale(6, RoundingMode.HALF_UP));
			fringeDetails.setDayProcessed(true);
			flatDW.put(fringeDetails.getTimecardHeaderId()+"-"+fringeDetails.getFringeLineId()+"-"+fringeDetails.getTimecardDayId(),true);
			fringeDetails.setCalculatedBy("FLATD");
			return;
		}

		if (fringeDetails.getMultiplierCode().equalsIgnoreCase("1/5GGROSS")) {

			// CHECK IF MINIMUM UNITS DAILY APPLY
			BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
			BigDecimal adjustmentTotalFringeableGross = BigDecimal.ZERO;
			if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {

				BigDecimal originalHours = fringeDetails.getPensionHours();
				BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

				// Only adjust when evaluatedHours exceeds the original value
				if (evaluatedHours.compareTo(originalHours) > 0) {
					BigDecimal adjustment = evaluatedHours.subtract(originalHours);
					timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
					fringeDetails.setPensionHours(originalHours.add(adjustment));
					adjustmentTotalFringeableGross = adjustmentTotalFringeableGross.add(fringeDetails.getPensionHours().multiply(fringeDetails.getScaleMultiplier()).multiply(fringeDetails.getHourlyPayRate()));
				}
			}

			if ((fringeDetails.getPayRate().compareTo(BigDecimal.ZERO) > 0)
					&& (fringeDetails.getWorkDayNumber() >= 1)
					&& (fringeDetails.getWorkDayNumber() <= 5)
					&& ((fringeDetails.getPayTypeCode().equalsIgnoreCase("WEEK"))
					|| (fringeDetails.getPayTypeCode().equalsIgnoreCase("DAY"))
					|| (fringeDetails.getPayTypeCode().equalsIgnoreCase("REG"))
					|| (fringeDetails.getPayTypeCode().equalsIgnoreCase("COGST"))
					|| (fringeDetails.getPayTypeCode().equalsIgnoreCase("REG+"))
					|| (fringeDetails.getPayTypeCode().equalsIgnoreCase("HOLPAY")))) {

				if (fringeDetails.getPayTypeCode().equalsIgnoreCase("WEEK")) {

					fringeDetails.setFringeQuantity(fringeDetails.getPayRate());

				} else {

					fringeDetails.setFringeQuantity(fringeDetails.getPayRate().divide(new BigDecimal("5.00"), 2, RoundingMode.HALF_UP).max(adjustmentTotalFringeableGross));

					if (((fringeDetails.getPayTypeCode().equalsIgnoreCase("COGST+"))
							|| (fringeDetails.getPayTypeCode().equalsIgnoreCase("REG+")))
							&& (fringeDetails.getIsAllowPartialWorkWeek() == 0)) {

						//Completion of Guarantee e.g. if 3 days worked 6 - 3 = 3, multiply daily amount by 3
						//if 5 days worked 6 - 5 = 1, 1X amount as all 5 days worked
						BigDecimal outstandingDays = new BigDecimal("6.00").subtract(new BigDecimal(fringeDetails.getWorkDayNumber()));
						fringeDetails.setFringeQuantity(fringeDetails.getFringeQuantity().multiply(outstandingDays));
						fringeDetails.setFringeQuantity(fringeDetails.getFringeQuantity().setScale(2, RoundingMode.HALF_UP));

					}

				}
				fringeDetails.setFringeAmount(fringeDetails.getFringeQuantity().multiply(fringeDetails.getMultiplierAmount()).setScale(2, RoundingMode.HALF_UP));
				fringeDetails.setDayProcessed(true);
				if(fringeDetails.getPayTypeCode().equalsIgnoreCase("DAY")) {
					flatDW.put(fringeDetails.getTimecardHeaderId() + "-" + fringeDetails.getFringeLineId() + "-" + fringeDetails.getTimecardDayId(), true);
				} else if(fringeDetails.getPayTypeCode().equalsIgnoreCase("WEEK")) {
					flatDW.put(fringeDetails.getTimecardHeaderId()+"-"+fringeDetails.getFringeLineId(),true);
				}
			} else {

					fringeDetails.setFringeQuantity(BigDecimal.ZERO);
					fringeDetails.setFringeAmount(BigDecimal.ZERO);

				}
			
			fringeDetails.setFringeRate(fringeDetails.getMultiplierAmount().setScale(6, RoundingMode.HALF_UP));
			fringeDetails.setCalculatedBy("%");
			return;
		}
		
		if (fringeDetails.getMultiplierCode().equalsIgnoreCase("WEEK")) {
			
			//Payment based on a Week
			// CHECK IF MINIMUM UNITS DAILY APPLY
			BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
			if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {

				BigDecimal originalHours = fringeDetails.getPensionHours();
				BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

				// Only adjust when evaluatedHours exceeds the original value
				if (evaluatedHours.compareTo(originalHours) > 0) {
					BigDecimal adjustment = evaluatedHours.subtract(originalHours);
					timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
					fringeDetails.setPensionHours(originalHours.add(adjustment));
				}
			}

			fringeDetails.setFringeQuantity(new BigDecimal("1"));
			fringeDetails.setFringeAmount(new BigDecimal("1").multiply(fringeDetails.getMultiplierAmount()).setScale(2, RoundingMode.HALF_UP));
			fringeDetails.setFringeRate(fringeDetails.getMultiplierAmount().setScale(6, RoundingMode.HALF_UP));
			fringeDetails.setWeekProcessed(true);
			flatDW.put(fringeDetails.getTimecardHeaderId()+"-"+fringeDetails.getFringeLineId(),true);
			fringeDetails.setCalculatedBy("FLATW");
			return;
			
		}
			
		if (fringeDetails.getMultiplierCode().equalsIgnoreCase("GROSS")) {

			//Total Gross for the day
			// CHECK IF MINIMUM UNITS DAILY APPLY
			BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
			BigDecimal adjustmentTotalFringeableGross = BigDecimal.ZERO;
			if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {

				BigDecimal originalHours = fringeDetails.getPensionHours();
				BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

				// Only adjust when evaluatedHours exceeds the original value
				if (evaluatedHours.compareTo(originalHours) > 0) {
					BigDecimal adjustment = evaluatedHours.subtract(originalHours);
					timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
					fringeDetails.setPensionHours(originalHours.add(adjustment));
					adjustmentTotalFringeableGross = adjustmentTotalFringeableGross.add(fringeDetails.getPensionHours().multiply(fringeDetails.getScaleMultiplier()).multiply(fringeDetails.getHourlyPayRate()));
				}
			}

			fringeDetails.setFringeQuantity(fringeDetails.getTotalGross().add(npAmount).max(adjustmentTotalFringeableGross));
			fringeDetails.setFringeAmount(fringeDetails.getFringeQuantity().multiply(fringeDetails.getMultiplierAmount()).setScale(2, RoundingMode.HALF_UP));
			fringeDetails.setFringeRate(fringeDetails.getMultiplierAmount().setScale(6, RoundingMode.HALF_UP));
			fringeDetails.setCalculatedBy("%");
			return;
		}
		
		if (fringeDetails.getMultiplierCode().equalsIgnoreCase("GGROSS")) {

			if ((fringeDetails.getPayTypeCode().equalsIgnoreCase("WEEK"))
			  || (((fringeDetails.getPayTypeCode().equalsIgnoreCase("DAY"))
			    || (fringeDetails.getPayTypeCode().equalsIgnoreCase("REG"))
			    || (fringeDetails.getPayTypeCode().equalsIgnoreCase("COGST"))
			    || (fringeDetails.getPayTypeCode().equalsIgnoreCase("REG+"))
			    || (fringeDetails.getPayTypeCode().equalsIgnoreCase("HOLPAY")))
			    && ((fringeDetails.getGuaranteeDays() == 0)
			      || (fringeDetails.getGuaranteeDays() >= fringeDetails.getWorkDayNumber())))) {

				// CHECK IF MINIMUM UNITS DAILY APPLY
				BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
				BigDecimal adjustmentTotalFringeableGross = BigDecimal.ZERO;
				if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {

					BigDecimal originalHours = fringeDetails.getPensionHours();
					BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

					// Only adjust when evaluatedHours exceeds the original value
					if (evaluatedHours.compareTo(originalHours) > 0) {
						BigDecimal adjustment = evaluatedHours.subtract(originalHours);
						timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
						fringeDetails.setPensionHours(originalHours.add(adjustment));
						adjustmentTotalFringeableGross = adjustmentTotalFringeableGross.add(fringeDetails.getPensionHours().multiply(fringeDetails.getScaleMultiplier()).multiply(fringeDetails.getHourlyPayRate()));
					}
				}

				fringeDetails.setFringeQuantity(fringeDetails.getFringeableAmount().add(npAmount).max(adjustmentTotalFringeableGross));
				fringeDetails.setFringeAmount(fringeDetails.getFringeQuantity().multiply(fringeDetails.getMultiplierAmount()).setScale(2, RoundingMode.HALF_UP));
				fringeDetails.setFringeRate(fringeDetails.getMultiplierAmount().setScale(6, RoundingMode.HALF_UP));
				fringeDetails.setCalculatedBy("%");
				
			}
			else {
				
				fringeDetails.setFringeQuantity(BigDecimal.ZERO);
				fringeDetails.setFringeAmount(BigDecimal.ZERO);
				fringeDetails.setFringeRate(fringeDetails.getMultiplierAmount().setScale(6, RoundingMode.HALF_UP));
				fringeDetails.setCalculatedBy("%");

			}

			return;

		}
		
		if (fringeDetails.getMultiplierCode().equalsIgnoreCase("GROSSPEN")) {

			// CHECK IF MINIMUM UNITS DAILY APPLY
			BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
			BigDecimal adjustmentTotalFringeableGross = BigDecimal.ZERO;
			if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {

				BigDecimal originalHours = fringeDetails.getPensionHours();
				BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

				// Only adjust when evaluatedHours exceeds the original value
				if (evaluatedHours.compareTo(originalHours) >= 0) {
					BigDecimal adjustment = evaluatedHours.subtract(originalHours);
					timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
					fringeDetails.setPensionHours(originalHours.add(adjustment));
					adjustmentTotalFringeableGross = adjustmentTotalFringeableGross.add(fringeDetails.getFringeableAmount());
				}
			}

			fringeDetails.setFringeQuantity(fringeDetails.getFringeableAmount().add(npAmount).max(adjustmentTotalFringeableGross));
			fringeDetails.setFringeAmount(fringeDetails.getFringeQuantity().multiply(fringeDetails.getMultiplierAmount()).setScale(2, RoundingMode.HALF_UP));
			fringeDetails.setFringeRate(fringeDetails.getMultiplierAmount().setScale(6, RoundingMode.HALF_UP));
			fringeDetails.setCalculatedBy("%");
			//fringeDetails.setMinAmtDaily(fringeDetails.getFringeAmount().add(fringeDetails.getTotalEmployerFringes()));
			return;
		}
		
		if (fringeDetails.getMultiplierCode().equalsIgnoreCase("HWG")) {

			BigDecimal maxHours = fringeDetails.getPensionHours();				//	<<<============= Pension Hours

			if (additionalHours.compareTo(BigDecimal.ZERO) > 0) {

				maxHours = additionalHours;	

			}

			if (fringeDetails.getMaximumUnitsDaily().compareTo(BigDecimal.ZERO) > 0) {
				
				if (maxHours.compareTo(fringeDetails.getMaximumUnitsDaily()) > 0) {

					//Cap Hours for Day
					maxHours = fringeDetails.getMaximumUnitsDaily();
					
				}
				
			}

			if (fringeDetails.getMaximumUnits().compareTo(new BigDecimal("0.00")) > 0) {
				
				if (timecardTotalFringeHours.compareTo(fringeDetails.getMaximumUnits()) >= 0) {

					//Max for TC already reached
					maxHours = BigDecimal.ZERO;
					
				}
				else {
					
					if (timecardTotalFringeHours.add(maxHours).compareTo(fringeDetails.getMaximumUnits()) >= 0) {

						//Max for TC reached
						maxHours = fringeDetails.getMaximumUnits().subtract(timecardTotalFringeHours);
						timecardTotalFringeHours = fringeDetails.getMaximumUnits();
						
					}
					else {

						timecardTotalFringeHours = timecardTotalFringeHours.add(maxHours);

					}
					
				}
				
			}
			else {

				timecardTotalFringeHours = timecardTotalFringeHours.add(maxHours);

			}

			// CHECK IF MINIMUM UNITS DAILY APPLY
			BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
			if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {

				BigDecimal originalHours = fringeDetails.getPensionHours();
				BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

				// Only adjust when evaluatedHours exceeds the original value
				if (evaluatedHours.compareTo(originalHours) > 0) {
					BigDecimal adjustment = evaluatedHours.subtract(originalHours);
					timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
					fringeDetails.setPensionHours(originalHours.add(adjustment));
					maxHours = fringeDetails.getPensionHours();
				}
			}

			fringeDetails.setFringeQuantity(roundTime(maxHours, fringeDetails.getRoundingCode(), fringeDetails.getMultiplierCode()));
			fringeDetails.setFringeAmount(fringeDetails.getFringeQuantity().multiply(fringeDetails.getMultiplierAmount()).setScale(2, RoundingMode.HALF_UP));
			fringeDetails.setFringeRate(fringeDetails.getMultiplierAmount().setScale(6, RoundingMode.HALF_UP));
			fringeDetails.setCalculatedBy("FLATH");
			return;
			
		}
		
		if (fringeDetails.getMultiplierCode().equalsIgnoreCase("SCHWG")) {

			BigDecimal maxHours = fringeDetails.getPensionHours();				//	<<<============= Pension Hours

			if (additionalHours.compareTo(BigDecimal.ZERO) > 0) {

				maxHours = additionalHours;	

			}

			if (fringeDetails.getMaximumUnitsDaily().compareTo(BigDecimal.ZERO) > 0) {
				
				if (maxHours.compareTo(fringeDetails.getMaximumUnitsDaily()) > 0) {

					//Cap Hours for Day
					maxHours = fringeDetails.getMaximumUnitsDaily();
					
				}
				
			}

			if (fringeDetails.getMaximumUnits().compareTo(BigDecimal.ZERO) > 0) {
				
				if (timecardTotalFringeHours.compareTo(fringeDetails.getMaximumUnits()) >= 0) {

					//Max for TC already reached
					maxHours = BigDecimal.ZERO;
					
				}
				else {
					
					if (timecardTotalFringeHours.add(maxHours).compareTo(fringeDetails.getMaximumUnits()) >= 0) {

						//Max for TC reached
						maxHours = fringeDetails.getMaximumUnits().subtract(timecardTotalFringeHours);
						timecardTotalFringeHours = fringeDetails.getMaximumUnits();
						
					}
					else {

						timecardTotalFringeHours = timecardTotalFringeHours.add(maxHours);

					}
					
				}
				
			}
			else {

				timecardTotalFringeHours = timecardTotalFringeHours.add(maxHours);

			}

			// CHECK IF MINIMUM UNITS DAILY APPLY
			BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
			if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {

				BigDecimal originalHours = fringeDetails.getPensionHours();
				BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

				// Only adjust when evaluatedHours exceeds the original value
				if (evaluatedHours.compareTo(originalHours) > 0) {
					BigDecimal adjustment = evaluatedHours.subtract(originalHours);
					timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
					fringeDetails.setPensionHours(originalHours.add(adjustment));
					maxHours = fringeDetails.getPensionHours();
				}
			}

			BigDecimal hourlyRate = fringeDetails.getHourlyScaleRate();			

			if (fringeDetails.getHourlyScaleRate().compareTo(BigDecimal.ZERO) == 0) {

				//If Scale Rate is zero, use Negotiated Rate - per Deepthi 8/2012 
				hourlyRate = fringeDetails.getHourlyPayRate();			

			}
			
			if ((hourlyRate.compareTo(BigDecimal.ZERO) > 0) 
			  && (maxHours.compareTo(BigDecimal.ZERO) > 0)) {
				
				quantity = roundTime(maxHours, fringeDetails.getRoundingCode(), fringeDetails.getMultiplierCode()).multiply(hourlyRate);
			}
			else {
				
				quantity = BigDecimal.ZERO;
				
			}
			
			fringeDetails.setFringeQuantity(quantity);
			fringeDetails.setFringeAmount(quantity.multiply(fringeDetails.getMultiplierAmount()).setScale(2, RoundingMode.HALF_UP));
			fringeDetails.setFringeRate(fringeDetails.getMultiplierAmount().setScale(6, RoundingMode.HALF_UP));
			fringeDetails.setCalculatedBy("%");
			return;
		}
		
		if(fringeDetails.getMultiplierCode().equalsIgnoreCase("SCPTM")) {

			boolean hasGross  = true;
			BigDecimal maxHours = fringeDetails.getPaidWorkHours();				//	<<<============= Pension Hours
			
			if (maxHours.compareTo(BigDecimal.ZERO) == 0) {
				try {
					maxHours = fringeDao.getActualWorkedHours(fringeDetails.getTimecardHeaderId(), fringeDetails.getTimecardDayId());
				} catch (Exception e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
				hasGross = false;
			}
			
			if (additionalHours.compareTo(BigDecimal.ZERO) > 0) {

				maxHours = additionalHours;	

			}

			if (fringeDetails.getMaximumUnitsDaily().compareTo(BigDecimal.ZERO) > 0) {
				
				if (maxHours.compareTo(fringeDetails.getMaximumUnitsDaily()) > 0) {

					//Cap Hours for Day
					maxHours = fringeDetails.getMaximumUnitsDaily();
					
				}
				
			}

			if (fringeDetails.getMaximumUnits().compareTo(BigDecimal.ZERO) > 0) {
				
				if (timecardTotalFringeHours.compareTo(fringeDetails.getMaximumUnits()) >= 0) {

					//Max for TC already reached
					maxHours = BigDecimal.ZERO;
					
				}
				else {
					
					if (timecardTotalFringeHours.add(maxHours).compareTo(fringeDetails.getMaximumUnits()) >= 0) {

						//Max for TC reached
						maxHours = fringeDetails.getMaximumUnits().subtract(timecardTotalFringeHours);
						timecardTotalFringeHours = fringeDetails.getMaximumUnits();
						
					}
					else {

						timecardTotalFringeHours = timecardTotalFringeHours.add(maxHours);

					}
					
				}
				
			}
			else {

				timecardTotalFringeHours = timecardTotalFringeHours.add(maxHours);

			}

			BigDecimal hourlyRate = fringeDetails.getHourlyScaleRate();			

					
			if ((hourlyRate.compareTo(BigDecimal.ZERO) > 0) 
			  && (maxHours.compareTo(BigDecimal.ZERO) > 0)) {
				
				quantity = roundTime(maxHours, fringeDetails.getRoundingCode(), fringeDetails.getMultiplierCode()).multiply(hourlyRate);				
			}
			else {
				
				quantity = BigDecimal.ZERO;
		
			}

			// CHECK IF MINIMUM UNITS DAILY APPLY
			BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
			BigDecimal adjustmentTotalFringeableGross = BigDecimal.ZERO;
			if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {

				BigDecimal originalHours = fringeDetails.getPensionHours();
				BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

				// Only adjust when evaluatedHours exceeds the original value
				if (evaluatedHours.compareTo(originalHours) > 0) {
					BigDecimal adjustment = evaluatedHours.subtract(originalHours);
					timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
					fringeDetails.setPensionHours(originalHours.add(adjustment));
					adjustmentTotalFringeableGross = adjustmentTotalFringeableGross.add(fringeDetails.getPensionHours().multiply(fringeDetails.getScaleMultiplier()).multiply(fringeDetails.getHourlyPayRate()));
				}
			}

			BigDecimal grossQuantity = quantity;
			
			if (fringeDetails.getIsHoliday() == 1) {
				quantity = quantity.add(quantity.multiply(fringeDetails.getHolidayRate()));
			}
			
			if (fringeDetails.getIsVacation() == 1) {
				quantity = quantity.add(quantity.multiply(fringeDetails.getVacationRate()));
			}

			if (!hasGross && quantity.compareTo(BigDecimal.ZERO) > 0) {
				quantity = quantity.subtract(grossQuantity);
			}

			quantity = quantity.max(adjustmentTotalFringeableGross);

			fringeDetails.setFringeQuantity(quantity);
			fringeDetails.setFringeAmount(quantity.multiply(fringeDetails.getMultiplierAmount()).setScale(2, RoundingMode.HALF_UP));
			fringeDetails.setFringeRate(fringeDetails.getMultiplierAmount().setScale(6, RoundingMode.HALF_UP));
			fringeDetails.setCalculatedBy("%");
			return;
		}
		
		if ((fringeDetails.getMultiplierCode().equalsIgnoreCase("STNGHWG")) 
		  || (fringeDetails.getMultiplierCode().equalsIgnoreCase("1XNGHWG"))) {

			BigDecimal maxHours = fringeDetails.getPensionHours();			//	<<<============= Pension Hours
			
			if (additionalHours.compareTo(BigDecimal.ZERO) > 0) {

				maxHours = additionalHours;	

			}

			if (fringeDetails.getMaximumUnitsDaily().compareTo(BigDecimal.ZERO) > 0) {
				
				if (maxHours.compareTo(fringeDetails.getMaximumUnitsDaily()) > 0) {

					//Cap Hours for Day
					maxHours = fringeDetails.getMaximumUnitsDaily();
					
				}
				
			}

			if (fringeDetails.getMaximumUnits().compareTo(BigDecimal.ZERO) > 0) {
				
				if (timecardTotalFringeHours.compareTo(fringeDetails.getMaximumUnits()) >= 0) {

					//Max for TC already reached
					maxHours = BigDecimal.ZERO;
					
				}
				else {
					
					if (timecardTotalFringeHours.add(maxHours).compareTo(fringeDetails.getMaximumUnits()) >= 0) {

						//Max for TC reached
						maxHours = fringeDetails.getMaximumUnits().subtract(timecardTotalFringeHours);
						timecardTotalFringeHours = fringeDetails.getMaximumUnits();
						
					}
					else {

						timecardTotalFringeHours = timecardTotalFringeHours.add(maxHours);

					}
					
				}
				
			}
			else {

				timecardTotalFringeHours = timecardTotalFringeHours.add(maxHours);

			}

			// CHECK IF MINIMUM UNITS DAILY APPLY
			BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
			BigDecimal adjustmentTotalFringeableGross = BigDecimal.ZERO;
			if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {
				BigDecimal originalHours = fringeDetails.getPensionHours();
				BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

				// Only adjust when evaluatedHours exceeds the original value
				if (evaluatedHours.compareTo(originalHours) > 0) {
					BigDecimal adjustment = evaluatedHours.subtract(originalHours);
					timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
					fringeDetails.setPensionHours(originalHours.add(adjustment));
					adjustmentTotalFringeableGross = adjustmentTotalFringeableGross.add(fringeDetails.getPensionHours().multiply(fringeDetails.getScaleMultiplier()).multiply(fringeDetails.getHourlyPayRate()));
				}
			}

			// Weekly Hours calculation
			if(CommonUtil.nullCheck(fringeDetails.getMaxUnitsPerWeek()).compareTo(BigDecimal.ZERO) > 0){
				maxHours = this.calculatedMaxHours(maxHours, fringeDetails.getFringeLineId(), fringeDetails.getMaxUnitsPerWeek());
			}
			if ((fringeDetails.getHourlyPayRate().compareTo(BigDecimal.ZERO) > 0)
					&& (maxHours.compareTo(BigDecimal.ZERO) > 0)) {
				quantity = (roundTime(maxHours, fringeDetails.getRoundingCode(), fringeDetails.getMultiplierCode()).multiply(fringeDetails.getHourlyPayRate())).add(npAmount);
				quantity = quantity.max(adjustmentTotalFringeableGross);
			}else {
				quantity = BigDecimal.ZERO;
			}

			//Er Match Max Calculation
			BigDecimal frAmount = BigDecimal.ZERO;
			if (fringeDetails.getIs401kFringeType() == 1) {
				if(fringeDetails.getErMatchMaxPercent().compareTo(BigDecimal.ZERO) > 0 && finalDedAmount.compareTo(BigDecimal.ZERO) > 0){
					if(quantity.compareTo(BigDecimal.ZERO) > 0){
						frAmount = this.getFinalFringeRateCalculation(finalDedAmount, matchMaxPercent, quantity.multiply(fringeDetails.getMultiplierAmount()));
						fringeDetails.setErMatchMaxPercentRate(frAmount.divide(quantity.multiply(fringeDetails.getMultiplierAmount()), 8, RoundingMode.HALF_UP));
					}
				} else {
					frAmount = BigDecimal.ZERO;
				}
			} else {
				frAmount = quantity.multiply(fringeDetails.getMultiplierAmount()).setScale(2, RoundingMode.HALF_UP);
			}
			fringeDetails.setFringeQuantity(quantity);
			fringeDetails.setFringeAmount(frAmount);
			fringeDetails.setFringeRate(fringeDetails.getMultiplierAmount().setScale(6, RoundingMode.HALF_UP));
			fringeDetails.setCalculatedBy("%");
			return;
		}
		
		if ((fringeDetails.getMultiplierCode().equalsIgnoreCase("STSCHWG")) 
		  || (fringeDetails.getMultiplierCode().equalsIgnoreCase("1XSCHWG"))
		  || (fringeDetails.getMultiplierCode().equalsIgnoreCase("1XSC"))) {

			BigDecimal maxHours = BigDecimal.ZERO;

			if (fringeDetails.getMultiplierCode().equalsIgnoreCase("1XSC")) {

				maxHours = new BigDecimal("1.00");				
				
			}
			else {

				maxHours = fringeDetails.getPensionHours();				//	<<<============= Pension Hours

				if (additionalHours.compareTo(BigDecimal.ZERO) > 0) {

					maxHours = additionalHours;	

				}

				if (fringeDetails.getMaximumUnitsDaily().compareTo(BigDecimal.ZERO) > 0) {
					
					if (maxHours.compareTo(fringeDetails.getMaximumUnitsDaily()) > 0) {

						//Cap Hours for Day
						maxHours = fringeDetails.getMaximumUnitsDaily();
						
					}
					
				}
				
			}

			if (fringeDetails.getMaximumUnits().compareTo(BigDecimal.ZERO) > 0) {
				
				if (timecardTotalFringeHours.compareTo(fringeDetails.getMaximumUnits()) >= 0) {

					//Max for TC already reached
					maxHours = BigDecimal.ZERO;
					
				}
				else {
					
					if (timecardTotalFringeHours.add(maxHours).compareTo(fringeDetails.getMaximumUnits()) >= 0) {

						//Max for TC reached
						maxHours = fringeDetails.getMaximumUnits().subtract(timecardTotalFringeHours);
						timecardTotalFringeHours = fringeDetails.getMaximumUnits();
						
					}
					else {

						timecardTotalFringeHours = timecardTotalFringeHours.add(maxHours);

					}
					
				}
				
			}
			else {

				timecardTotalFringeHours = timecardTotalFringeHours.add(maxHours);

			}

			// CHECK IF MINIMUM UNITS DAILY APPLY
			BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
			BigDecimal adjustmentTotalFringeableGross = BigDecimal.ZERO;
			if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {
				BigDecimal originalHours = fringeDetails.getPensionHours();
				BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

				// Only adjust when evaluatedHours exceeds the original value
				if (evaluatedHours.compareTo(originalHours) > 0) {
					BigDecimal adjustment = evaluatedHours.subtract(originalHours);
					timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
					fringeDetails.setPensionHours(originalHours.add(adjustment));
					adjustmentTotalFringeableGross = adjustmentTotalFringeableGross.add(fringeDetails.getPensionHours().multiply(fringeDetails.getScaleMultiplier()).multiply(fringeDetails.getHourlyPayRate()));
				}
			}

			BigDecimal hourlyRate = fringeDetails.getHourlyScaleRate();			

			if (fringeDetails.getHourlyScaleRate().compareTo(BigDecimal.ZERO) == 0) {

				//If Scale Rate is zero, use Negotiated Rate - per Deepthi 8/2012 
				hourlyRate = fringeDetails.getHourlyPayRate();			

			}
			
			if ((hourlyRate.compareTo(BigDecimal.ZERO) > 0) 
			  && (maxHours.compareTo(BigDecimal.ZERO) > 0)) {
				
				quantity = (roundTime(maxHours, fringeDetails.getRoundingCode(), fringeDetails.getMultiplierCode()).multiply(hourlyRate)).add(npAmount).max(adjustmentTotalFringeableGross);
			}
			else {
				
				quantity = BigDecimal.ZERO;
				
			}
			
			fringeDetails.setFringeQuantity(quantity);
			fringeDetails.setFringeAmount(quantity.multiply(fringeDetails.getMultiplierAmount()).setScale(2, RoundingMode.HALF_UP));
			fringeDetails.setFringeRate(fringeDetails.getMultiplierAmount().setScale(6, RoundingMode.HALF_UP));
			fringeDetails.setCalculatedBy("%");
			return;
			
		}

		if (fringeDetails.getMultiplierCode().equalsIgnoreCase("TTGROSS") && fringeDetails.getTotalGross().compareTo(BigDecimal.ZERO) > 0) {
			// CHECK IF MINIMUM UNITS DAILY APPLY
			BigDecimal minimumUnitsDaily = fringeDetails.getMinimumUnitsDaily();
			BigDecimal adjustmentTotalFringeableGross = BigDecimal.ZERO;
			if (minimumUnitsDaily != null && minimumUnitsDaily.compareTo(BigDecimal.ZERO) > 0) {
				BigDecimal originalHours = fringeDetails.getPensionHours();
				BigDecimal evaluatedHours = evaluateFringeMinimumUnitsDaily(fringeDetails, originalHours);

				// Only adjust when evaluatedHours exceeds the original value
				if (evaluatedHours.compareTo(originalHours) > 0) {
					BigDecimal adjustment = evaluatedHours.subtract(originalHours);
					timecardTotalFringeHours = timecardTotalFringeHours.add(adjustment);
					fringeDetails.setPensionHours(originalHours.add(adjustment));
					adjustmentTotalFringeableGross = adjustmentTotalFringeableGross.add(fringeDetails.getPensionHours().multiply(fringeDetails.getScaleMultiplier()).multiply(fringeDetails.getHourlyPayRate()));
				}
			}
			BigDecimal frAmount = BigDecimal.ZERO;
			fringeDetails.setFringeQuantity(fringeDetails.getTotalGross().add(npAmount).max(adjustmentTotalFringeableGross));
			if (fringeDetails.getIs401kFringeType() == 1) {
				if(fringeDetails.getErMatchMaxPercent().compareTo(BigDecimal.ZERO) > 0 && finalDedAmount.compareTo(BigDecimal.ZERO) > 0){
					frAmount = this.getFinalFringeRateCalculation(finalDedAmount, matchMaxPercent, fringeDetails.getFringeQuantity().multiply(fringeDetails.getMultiplierAmount()));
					fringeDetails.setErMatchMaxPercentRate(frAmount.divide(fringeDetails.getFringeQuantity().multiply(fringeDetails.getMultiplierAmount()), 8, RoundingMode.HALF_UP));
				} else {
					frAmount = BigDecimal.ZERO;
				}
			} else {
				frAmount = fringeDetails.getFringeQuantity().multiply(fringeDetails.getMultiplierAmount()).setScale(2, RoundingMode.HALF_UP);
			}

			fringeDetails.setFringeAmount(frAmount);
			fringeDetails.setFringeRate(fringeDetails.getMultiplierAmount().setScale(6, RoundingMode.HALF_UP));
			fringeDetails.setCalculatedBy("%");
			return;
		}
	}

	public BigDecimal evaluateFringeMinimumUnitsDaily(FringeRuleDetailDto fringeDetails, BigDecimal fringeHours) {
		//fringeHours has been added, now check fringeHours for Minimum Units Daily
		//Check if Minimum Units Daily applies
		if (fringeDetails.getMinimumUnitsDaily().compareTo(BigDecimal.ZERO) > 0) {
			return fringeHours.max(fringeDetails.getMinimumUnitsDaily());
		}
		return fringeHours;
	}

	public void postCalc(FringeRuleDetailDto fringeDetails) { 
		 
				int episodeKey = -1;
				String episodeValue = "";
				
				if (fringeDetails.getCapEpisode().compareTo(BigDecimal.ZERO) > 0) {
					
					//Episode Cap
					if (fringeDetails.getTk1Name().equalsIgnoreCase("EPISODE")) {
					
						episodeKey = 1;
						episodeValue = fringeDetails.getTk1Value();
						
					}
					else {
						
						if (fringeDetails.getTk2Name().equalsIgnoreCase("EPISODE")) {
							
							episodeKey = 2;
							episodeValue = fringeDetails.getTk2Value();
							
						}
						else {
							
							if (fringeDetails.getTk3Name().equalsIgnoreCase("EPISODE")) {
								
								episodeKey = 3;
								episodeValue = fringeDetails.getTk3Value();
								
							}
							else {
								
								if (fringeDetails.getTk4Name().equalsIgnoreCase("EPISODE")) {
									
									episodeKey = 4;
									episodeValue = fringeDetails.getTk4Value();
									
								}
								else {
									
									if (fringeDetails.getTk5Name().equalsIgnoreCase("EPISODE")) {
										
										episodeKey = 5;
										episodeValue = fringeDetails.getTk5Value();
										
									}
									else {
										if (fringeDetails.getTk6Name().equalsIgnoreCase("EPISODE")) {
											
											episodeKey = 6;
											episodeValue = fringeDetails.getTk6Value();
											
										}
										else {
											
											if (fringeDetails.getTk7Name().equalsIgnoreCase("EPISODE")) {
												
												episodeKey = 7;
												episodeValue = fringeDetails.getTk7Value();
												
											}
											else {
												
												if (fringeDetails.getTk8Name().equalsIgnoreCase("EPISODE")) {
													
													episodeKey = 8;
													episodeValue = fringeDetails.getTk8Value();
													
												}
												else {
													
													if (fringeDetails.getTk9Name().equalsIgnoreCase("EPISODE")) {
														
														episodeKey = 9;
														episodeValue = fringeDetails.getTk9Value();
														
													}
													else {
														
														if (fringeDetails.getTk10Name().equalsIgnoreCase("EPISODE")) {
															
															episodeKey = 10;
															episodeValue = fringeDetails.getTk10Value();
															
														}
														else {
															
															episodeKey = -1;
															episodeValue = "";
															
														}
														
													}
													
												}
												
											}
											
										}
										
									}
									
								}
								
							}
							
						}
						
					}
					
				}
				else {
					
					episodeKey = -1;
					episodeValue = "";
					
				}
				
				checkCaps(fringeDetails, episodeKey, episodeValue);
				
				fringeDetails.setFringeEpisode(episodeValue);

				if (fringeDetails.getPayToEmployee() == 1) {

					fringeDetails.setTotalEmployeeFringes(fringeDetails.getTotalEmployeeFringes().add(fringeDetails.getFringeAmount()));

				}
				else {

					if (fringeDetails.getBillToClient() == 1) {

						fringeDetails.setTotalEmployerFringes(fringeDetails.getTotalEmployeeFringes().add(fringeDetails.getFringeAmount()));
						
					}
					else {

						fringeDetails.setTotalAccrueFringes(fringeDetails.getTotalEmployeeFringes().add(fringeDetails.getFringeAmount()));
						
					}

				}
	}
	
	public void checkCaps(FringeRuleDetailDto fringeDetails, int episodeKey, String episodeValue) {
		  
				
				if (fringeDetails.getCapDaily().compareTo(BigDecimal.ZERO) > 0) {
					
					//Daily Cap
					//processDailyCap(fringeDetails);
					
				}
					
				if (fringeDetails.getCapEpisode().compareTo(BigDecimal.ZERO) > 0 
				  && (episodeKey >= 1)
				  && (episodeValue.compareTo(" ") > 0)) {
						
					//processEpisodeCap(fringeDetails, episodeValue);
					
				}
		
				if (fringeDetails.getCapProject().compareTo(BigDecimal.ZERO) > 0) {
					
					//Project Cap
					//processProjectCap(fringeDetails);
					
				}
				
				if (fringeDetails.getCapAnnual().compareTo(BigDecimal.ZERO) > 0) {
					
					//Annual Cap
					//processAnnualCap(fringeDetails);
					
				}
				
				if (fringeDetails.getCapAnnualPerClient().compareTo(BigDecimal.ZERO) > 0) {
					
					//Annual Cap Per Client
					//processAnnualPerClientCap(fringeDetails);
					
				}
				
				return;
				
			
		
	}
	
	
	
	
	public TimecardFringeDto getTimecardFringeDayTotalsList(TimecardFringeDto timecardFringeDto) {
		
		int returnedRows = 0;
		List<TimecardFringeDto> timecardFringeList = null;
		timecardFringeList = fringeDao.getTimecardFringeDayTotalsList(timecardFringeDto);

		if (timecardFringeList != null) {
			for (TimecardFringeDto timecardFringe : timecardFringeList) {
				timecardFringeDto.setFringeAmount(timecardFringe.getFringeAmount());
				timecardFringeDto.setFringeLineId(timecardFringe.getFringeLineId());
				timecardFringeDto.setDeleted(timecardFringe.getDeleted());
				timecardFringeDto.setUpdateCount(timecardFringe.getUpdateCount());
				timecardFringeDto.setUpdateUser(timecardFringe.getUpdateUser());
				returnedRows++;
			}
		}
		timecardFringeDto.setReturnedRows(returnedRows);
		return timecardFringeDto;	
		
	}
	
    // Rounded. Rounds an input time.

	public BigDecimal rounded(BigDecimal timeIn, int roundTo) {  
		
		if (timeIn.compareTo(new BigDecimal(timeIn.intValue())) == 0) {		
			//Input is a whole number, no rounding required
			return timeIn;
			
		}
		
		BigDecimal temp = BigDecimal.ZERO;
		BigDecimal minutes = BigDecimal.ZERO;
		BigDecimal timeOut = BigDecimal.ZERO;
		
		minutes = timeIn.multiply(new BigDecimal("60.00")).setScale(2, RoundingMode.HALF_UP);  //Turn Decimal into actual minutes
		temp = minutes.remainder(new BigDecimal(roundTo));
		
		if (temp.compareTo(BigDecimal.ZERO) > 0) {
			
			temp = new BigDecimal(roundTo).subtract(temp);
			minutes = minutes.add(temp);
            timeOut = minutes.divide(new BigDecimal("60.00"), 4, RoundingMode.HALF_UP);
			
            if (roundTo == 15) {
				
            	timeOut = timeOut.setScale(2, RoundingMode.HALF_UP);
			}
			
			return timeOut;
			
		}
		else {
			
			//No rounding required
			return timeIn;

		}
		
	}
	
	
	 // Round time. Rounds passed hours according to rounding code
	 
	public BigDecimal roundTime(BigDecimal hours, String roundingCode, String multiplierCode) {  

		BigDecimal quantity = BigDecimal.ZERO;
		
		if ((roundingCode.compareToIgnoreCase(" ") > 0) 
		  && (!roundingCode.equalsIgnoreCase("NONE"))
		  && (Integer.parseInt((roundingCode)) > 0)) {

			if ((multiplierCode.equalsIgnoreCase("HWG"))
			  || (multiplierCode.equalsIgnoreCase("SCHWG"))
			  || (multiplierCode.equalsIgnoreCase("SCPTM"))
		      || (multiplierCode.equalsIgnoreCase("STNGHWG"))
		      || (multiplierCode.equalsIgnoreCase("1XNGHWG"))
		      || (multiplierCode.equalsIgnoreCase("STSCHWG"))
		      || (multiplierCode.equalsIgnoreCase("1XSCHWG"))) {
				
				if ((Integer.parseInt(roundingCode) == 10) 
				  || (Integer.parseInt(roundingCode) == 15)) {

					quantity = rounded(hours, getInt(roundingCode));
					
				}
				else {
						
					//Assume 6 minutes (tenths), simply need to set scale for rounding
					quantity = hours.setScale(1, RoundingMode.HALF_UP);
					
				}
				
			}
			else {

				quantity = BigDecimal.ONE;
				
			}
			
		}
		else {

			//No Rounding
			if ((multiplierCode.equalsIgnoreCase("HWG"))
			  || (multiplierCode.equalsIgnoreCase("SCHWG"))
			  || (multiplierCode.equalsIgnoreCase("SCPTM"))
		      || (multiplierCode.equalsIgnoreCase("STNGHWG"))
		      || (multiplierCode.equalsIgnoreCase("1XNGHWG"))
		      || (multiplierCode.equalsIgnoreCase("STSCHWG"))
		      || (multiplierCode.equalsIgnoreCase("1XSCHWG"))) {
				quantity = hours;
			}
			else {
				quantity = BigDecimal.ONE;
			}
			
		}
		
		return quantity;
		
	}
	
	public boolean updateTimecardHeaderNoPensionFlag(long timecardHeaderId, int noPension) {

		boolean result = true;
		String methodName=new Throwable().getStackTrace()[0].getMethodName();
		try {
			logger.info("Updating TCH No Pension Flag " + timecardHeaderId);

			result = fringeDao.updateTimecardHeaderNoPensionFlag(timecardHeaderId, noPension);

		} catch (Exception e) {
			logger.info(e.getLocalizedMessage());
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			commonDao.saveAPILog(methodName,"updateTimecardHeaderNoPensionFlag","Exception during Fringe processing: "+ ExceptionUtils.getStackTrace(e), "");
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Exception during Fringe processing");
			if (timecardMessage.getBatchId() == null || timecardMessage.getBatchId() == 0) {
				timecardMessage.setBatchId(null);
			}
			if (timecardMessage.getTimecardHeaderId() == null || timecardMessage.getTimecardHeaderId() == 0) {
				timecardMessage.setTimecardHeaderId(null);
			}
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			//timecardMessage.setComputeMessage(e.toString());
			//timecardMessageDao.insertTimecardMessageData(timecardMessage);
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Error updating Total Gross with Employee Fringes on TC_TIMECARD_HEADER for TCH " + timecardHeaderId + ", contact System Support");
			if (timecardMessage.getBatchId() == null || timecardMessage.getBatchId() == 0) {
				timecardMessage.setBatchId(null);
			}
			if (timecardMessage.getTimecardHeaderId() == null || timecardMessage.getTimecardHeaderId() == 0) {
				timecardMessage.setTimecardHeaderId(null);
			}
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			//timecardMessage.setComputeMessage(e.toString());
			//timecardMessageDao.insertTimecardMessageData(timecardMessage);
			result = false;

		}

		return result;
	}
	
	@Override
	public boolean updateTimecardHeaderErrorFlag(long timecardHeaderId, boolean error) {

		boolean result = true;
		
		try {
			logger.info("Updating TCH Error Flag for TCH " + timecardHeaderId);
			if (error) {
				result = fringeDao.setTimecardHeaderErrorFlag(timecardHeaderId);
			} else {
				result = fringeDao.clearTimecardHeaderErrorFlag(timecardHeaderId);
			}
		}
		catch (Exception ex) {
			logger.info(ex.getLocalizedMessage());
			logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Error updating Error Flag on TC_TIMECARD_HEADER for TCH " + timecardHeaderId + ", contact System Support");
			if (timecardMessage.getBatchId() == null || timecardMessage.getBatchId() == 0) {
				timecardMessage.setBatchId(null);
			}
			if (timecardMessage.getTimecardHeaderId() == null || timecardMessage.getTimecardHeaderId() == 0) {
				timecardMessage.setTimecardHeaderId(null);
			}
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			//timecardMessage.setComputeMessage(ex.toString());
			//timecardMessageDao.insertTimecardMessageData(timecardMessage);
			result = false;
		}

		return result;

	}
	
	@Override
	public Integer checkTimecardIsErrored(Long timecardHeaderId) {
		return fringeDao.checkTimecardIsErrored(timecardHeaderId);
	}
	
	public List<TimeCardMessageDto> getTimecardMessagesList(Integer timecardHeaderId) {
		
		return 	timecardMessageDao.getTimecardMessagesList(timecardHeaderId);
	}
    // Gets an integer from a passed String.

    private int getInt(String s) {
     int tempInt = 0;
     try {
      tempInt = Integer.parseInt(s);
     } catch (Exception e) {}
     return tempInt;
    }
	public void setTimecardMessageDao(TimecardMessageDao timecardMessageDao) {
		this.timecardMessageDao = timecardMessageDao;
	}

	public void setFringeDao(FringeDao fringeDao) {
		this.fringeDao = fringeDao;
	}

	private BigDecimal calculatedMaxHours(BigDecimal maxHours, Integer fringeLineId, BigDecimal maxUnitsPerWeek){
		BigDecimal totMaxHours = BigDecimal.ZERO;
		if(maxHoursMap.size() > 0){
            if(maxHoursMap.containsKey(fringeLineId)){
				if(maxHoursMap.get(fringeLineId).compareTo(maxUnitsPerWeek) == 1){
					return BigDecimal.ZERO;
				}
				maxHoursMap.put(fringeLineId, maxHoursMap.get(fringeLineId).add(maxHours));
				totMaxHours = maxHoursMap.get(fringeLineId);
				if (totMaxHours.compareTo(maxUnitsPerWeek) == 1) {
					return totMaxHours = maxUnitsPerWeek.subtract(totMaxHours.subtract(maxHours));
				}
				return maxHours;
            }else {
				maxHoursMap.put(fringeLineId, maxHours);
				return maxHours = maxHours.compareTo(maxUnitsPerWeek) == 1 ? maxUnitsPerWeek : maxHours;
			}
		}else {
			maxHoursMap.put(fringeLineId, maxHours);
			return maxHours = maxHours.compareTo(maxUnitsPerWeek) == 1 ? maxUnitsPerWeek : maxHours;
		}
	}

	private BigDecimal getFinalFringeRateCalculation(BigDecimal deduction401KAmount, BigDecimal erMatchMaxPercent, BigDecimal totalGross) {
		BigDecimal totalEmployeeMatchValue = BigDecimal.ZERO;
//		for ( EorEmployeeDeduction employee401KDeduction : eorEmployee401KDeductionList) {
//			if(employee401KDeduction.getCalculateBy().equals("P")){
//				employeeMatchValue = totalGross.multiply(employee401KDeduction.getCalculateRate().divide(new BigDecimal(100), 2));
//			}else if(employee401KDeduction.getCalculateBy().equals("F")){
//				employeeMatchValue = employee401KDeduction.getCalculateRate();
//			}
//			totalEmployeeMatchValue = employeeMatchValue.add(totalEmployeeMatchValue);
//		}
		if(is401KAmountReached == 1){
			return BigDecimal.ZERO;
		}
		totalEmployeeMatchValue = deduction401KAmount.compareTo(totalGross.multiply(erMatchMaxPercent)) == 1 ? totalGross.multiply(erMatchMaxPercent) : deduction401KAmount;
		employeeMatchValue = totalEmployeeMatchValue.add(employeeMatchValue);
		if (employeeMatchValue.compareTo(deduction401KAmount) == 1 && is401KAmountReached == 0) {
			totalEmployeeMatchValue = deduction401KAmount.subtract(employeeMatchValue.subtract(totalEmployeeMatchValue));
			employeeMatchValue = BigDecimal.ZERO;
			is401KAmountReached = 1;
			return totalEmployeeMatchValue;
		}
		return totalEmployeeMatchValue;
	}

	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public Integer calculateFringes(long timecardHeaderId, int userId, boolean calculateEmployeeFringes, boolean calculateAccruals) throws Exception {
		String methodName=new Throwable().getStackTrace()[0].getMethodName();
		Integer result = 0;
		BigDecimal currentEmployeeFringeTotal = BigDecimal.ZERO;
		try {
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("timecardHeaderId", timecardHeaderId);
			params.put("processType", FRINGE);
			params.put("updateUser", userId);
            TimecardHeaderDto timecard = fringeDao.fetchTimecardHeaderDataById(timecardHeaderId);
            if (timecard!=null && CommonUtil.nullCheck(timecard.getTimecardTypeId()) != 5) {
                // Delete timeCardMessages
                timecardMessageDao.deleteTimecardFringeMessage(params);
            }
			//Delete both employer and employee fringe records
			if (calculateEmployeeFringes) {
				currentEmployeeFringeTotal = fetchCurrentPaycardGrossFringeForTimecardHeader(timecardHeaderId);
				deleteTimecardGrossByPrimaryHeaderKey(timecardHeaderId, userId);
				deleteFringeByPrimaryHeaderKey(timecardHeaderId, userId);
			} else {
				// Delete only employer fringe records
				deleteEmployerFringeByPrimaryHeaderKey(timecardHeaderId, userId);
			}

			boolean calculateFringes = getContractCalculateFringes(timecardHeaderId);
			FringeRuleDetailDto previousFringeRuleDetails = null;

			if (calculateFringes) {
				// 1st Pass - Holiday and Vacation (Pay to Employee) only
				previousFringeRuleDetails = null;
				if (calculateEmployeeFringes) {
					isFringeWritten = false;
					if (processResultSet(1, timecardHeaderId, userId, previousFringeRuleDetails, employeeTotal, 0, crewTimecardDao.get401KDeductionDetails (timecardHeaderId)) == 0) {
						result = 0;
					}
					if (result >= 0 && isFringeWritten) {
						hourTimecardDao.updatePayCodesForFringes(timecardHeaderId ,Long.valueOf(batchId));
						TimecardFringeDto fringeDetails = new TimecardFringeDto();
						fringeDetails.setBatchId(batchId);
						fringeDetails.setTimecardHeaderId(timecardHeaderId);
						fringeDetails.setUpdateUser(userId);
						if(timecard!=null) {
							if (CommonUtil.nullCheck(timecard.getTimecardTypeId()) == 5) {
								//Write "Pay To Employee" Fringe Rows to Pay Card Gross using tc_employee_fringe_to_pc_pay_card_gross_insert
								fringeDao.insertPayCardGrossForEmployeeFringe(fringeDetails);
								fringeDao.refreshTimecardHeader(timecard);
							} else {
								//Write "Pay To Employee" Fringe Rows to Pay Card Gross using sp_accept_batch
								//sqlMapper.insert("TcFringeSqlMap.insertPayCardGross", fringeDetails);
								commonDao.saveAPILog(methodName,"calculateFringes" + timecardHeaderId, "Timecard details are not found", String.valueOf(userId));
							}
						}
					}
				}

				result = processResultSet(2, timecardHeaderId, userId, previousFringeRuleDetails, null, calculateAccruals ? 1: 0, crewTimecardDao.get401KDeductionDetails (timecardHeaderId));

				if (result < 0 && calculationError != 1) {
					//hourTimecardDao.updatePayCodes(timecardHeaderId ,new Long(batchId));
					updateTimecardHeaderErrorFlag(timecardHeaderId, true);
				}
				fringeDao.saveIdleDayFringes(timecardHeaderId, userId);
			}else {
				result =2;
			}
			//update firngescheduleoccupation to avoid mismatch
			fringeDao.updateFringeScheduleOccupationDetails(timecardHeaderId,userId);
		} catch (Exception e) {
			result = -1;
			String exceptionMsg = "Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage()+ ":" + ExceptionUtils.getStackTrace(e);
			commonDao.saveAPILog(methodName,"calculateFringes" + timecardHeaderId, exceptionMsg, String.valueOf(userId));
			throw new Exception(exceptionMsg);
		}
		return result;
	}

	private boolean isVacationPayType(String payTypeCode) {

		if (payTypeCode == null || payTypeCode.trim().isEmpty()) {
			return false;
		}

		String code = payTypeCode.trim().toUpperCase();

		// Exact known values (fast path)
		if (ApplicationConstants.FR_VAC.equals(code)) {
			return true;
		}

		// Normalize separators
		String normalized = code
				.replace("_", "-")
				.replace(" ", "");

		/*
		 * Valid vacation examples:
		 *  FR-VAC
		 *  VAC
		 *  VACATION
		 *  VAC-PAY
		 *  PAY-VAC
		 *  FRVAC
		 *  FR-VAC-ADJ
		 */
		if (normalized.contains(ApplicationConstants.VACATION)
				|| normalized.endsWith(ApplicationConstants.VAC)
				|| normalized.contains("-VAC")
				|| normalized.startsWith("VAC")) {
			return true;
		}

		return false;
	}
}