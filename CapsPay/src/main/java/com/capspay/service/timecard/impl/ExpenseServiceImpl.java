package com.capspay.service.timecard.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Date;
import java.util.List;

import com.capspay.dao.common.CommonDao;
import com.capspay.utils.CommonUtil;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.ExpenseDao;
import com.capspay.dao.timecard.HtgCalculationDao;
import com.capspay.dto.timecard.ExpenseDto;
import com.capspay.dto.timecard.HomeStateDto;
import com.capspay.dto.timecard.ModifiedTimecardTrackingKeysDto;
import com.capspay.dto.timecard.TimecardExpenseTrackingKeysDto;
import com.capspay.dto.timecard.TimecardTrackingKeysDto;
import com.capspay.model.timecard.Expense;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.timecard.ExpenseService;
import com.capspay.service.timecard.HourTimecardService;
import com.google.gson.Gson;
import com.itextpdf.text.pdf.PdfStructTreeController.returnType;

@Service(value = "expenseService")
@Transactional
public class ExpenseServiceImpl extends ConcurrencyControllServiceUtility implements ExpenseService {

	private static final Logger logger = LoggerFactory.getLogger(ExpenseServiceImpl.class);

	@Autowired
	private ExpenseDao expenseDao;
	
	@Autowired
	HourTimecardService hourTimecardService;
	
	@Autowired
	HtgCalculationDao htgCalculationDao;
	
	@Autowired
	CrewTimecardDao crewTimecardDao;

	@Autowired
	CommonDao commonDao;
	
	@Override
	public List<ExpenseDto> getTimecardExpenseList(Long timecardHeaderId, Integer isOtherExpenseOnly) throws Exception {
		logger.info("ExpenseServiceImpl -> getTimecardExpenseList");
		List<ExpenseDto> expenseDtoList = new ArrayList<ExpenseDto>();
		try {
			expenseDtoList = expenseDao.getTimecardExpenseList(timecardHeaderId, isOtherExpenseOnly);		
			return expenseDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public BigDecimal getContractExpenseScaleRate(Integer contractId, Integer expenseDefinitionId) throws Exception {
		logger.info("ExpenseServiceImpl -> getContractExpenseScaleRate");
		try {
			return expenseDao.getContractExpenseScaleRate(contractId, expenseDefinitionId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		
	}

	
	@Override
	public ExpenseDto saveOrUpdateExpense(ExpenseDto expenseDto) throws Exception {
		logger.info("ExpenseServiceImpl -> saveOrUpdateExpense");
		try {
			Expense expense = new Expense();
			HomeStateDto homeStateDto = new HomeStateDto();
			//Concurrency Control
			if (expenseDto.getTimecardExpenseId()  != null && expenseDto.getTimecardExpenseId() > 0) {
				expense = getEntityById(Expense.class, expenseDto.getTimecardExpenseId());
				checkConcurrencyControl(expense.getUpdateCount(), expenseDto.getUpdateCount());
			}
			
			//Save/Update/Delete
			
			// TODO: verify this functionality
			/*ExpenseAsignmentDto expenseAsignmentDto = new ExpenseAsignmentDto();
			expenseAsignmentDto.setExpenseCode(expenseDto.getExpenseCode());
			expenseAsignmentDto.setWorkZone(ApplicationConstants.EMPTY_STRING);
			expenseAsignmentDto.setProd("On");
			expenseAsignmentDto.setBudget("");
			expenseAsignmentDto.setTimecardHeaderId(expenseDto.getTimecardHeaderId());
			//first, get the expense definition and tracking key mapping
			if(expenseDto.getTk1Allow() == 0) {
				expenseAsignmentDto = getExpenseAssignmentInfo(expenseAsignmentDto);
				if(expenseAsignmentDto != null) {
					expenseDto.setTk1Value(expenseAsignmentDto.getTk1Value());
					expenseDto.setTk2Value(expenseAsignmentDto.getTk2Value());
					expenseDto.setTk3Value(expenseAsignmentDto.getTk3Value());
					expenseDto.setTk4Value(expenseAsignmentDto.getTk4Value());
					expenseDto.setTk5Value(expenseAsignmentDto.getTk5Value());
					expenseDto.setTk6Value(expenseAsignmentDto.getTk6Value());
					expenseDto.setTk7Value(expenseAsignmentDto.getTk7Value());
					expenseDto.setTk8Value(expenseAsignmentDto.getTk8Value());
					expenseDto.setTk9Value(expenseAsignmentDto.getTk9Value());
					expenseDto.setTk10Value(expenseAsignmentDto.getTk10Value());
				}
			}*/
			
			// Check for duplicate expense 
			if (expenseDto.getDeleted() == 0) {
				expenseDto = expenseDao.checkForDuplicateTimecardExpense(expenseDto);
			}
			//Save/Update/Delete
			expenseDto.setExpenseTaxable(expenseDto.getExpenseTaxable().setScale(2,  RoundingMode.UP));
			
			if (expenseDto.getIsHomeState() == 1 && expenseDto.getDeleted() == 0) {
				
				HomeStateDto homeState = new HomeStateDto();
				homeState.setBatchId(expenseDto.getBatchId()); 
				homeState.setProjectId(expenseDto.getProjectId()); 
				homeState.setEorEmployeeId(expenseDto.getEorEmployeeId());
				homeState.setTimecardHeaderId(expenseDto.getTimecardHeaderId());
				homeState.setUpdateUser(expenseDto.getUpdateUser());
				homeState.setProcessType("EXP");
				homeStateDto = hourTimecardService.validateHomeState(homeState);
				if (homeStateDto != null) {
					if (homeStateDto.getProjectLocationId() != null) {
						expenseDto.setLocationId(homeStateDto.getLocationId());
						expenseDto.setProjectLocationId(homeStateDto.getProjectLocationId());
					} else {
						expenseDto.setMessage(homeStateDto.getErrorMessage());
					}
				}
			}
			
			BeanUtils.copyProperties(expenseDto, expense);
			
			if(expenseDto.getProjectLocationId() != null)  {
				expenseDto.setLocationId(expenseDao.getLocationId(expenseDto.getProjectLocationId()));
			}
			
			if (expense.getTimecardExpenseId() == null || expense.getTimecardExpenseId() <= 0) {
				expense.setTimecardExpenseId(null);
				expense.setUpdateCount(0);
			} else {
				expense.setUpdateCount(expenseDto.getUpdateCount() + 1);
			}
			
			expense.setUpdateDatetime(new Date());
			
			if (expense.getClientProdJobNumberId() == null || expense.getClientProdJobNumberId() == 0) {
				expense.setClientProdJobNumberId(null);
			}
			if (expense.getLocationId() == null || expense.getLocationId() == 0) {
				expense.setLocationId(null);
			}
			if (expense.getProjectLocationId() == null || expense.getProjectLocationId() == 0) {
				expense.setProjectLocationId(null);
			}
			if (expense.getPayTypeId() == null || expense.getProjectLocationId() == 0) {
				expense.setPayTypeId(null);
			}
			if (expense.getTimecardHeaderId() == null || expense.getTimecardHeaderId() == 0) {
				expense.setTimecardHeaderId(null);
			}
			if (expense.getRentalDays()!=null && !expense.getRentalDays().isEmpty() && CommonUtil.nullCheck(expense.getDeleted()) == 0) {
				List<String> dates = Arrays.asList(expense.getRentalDays().split(","));
				List<String> formattedDates = new ArrayList<>();
				DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
				// List of possible input formats
				DateTimeFormatter[] inputFormats = new DateTimeFormatter[] {
						DateTimeFormatter.ofPattern("MM/dd/yy"),
						DateTimeFormatter.ofPattern("MM/dd/yyyy"),
						DateTimeFormatter.ofPattern("yyyy-MM-dd"),
						DateTimeFormatter.ofPattern("dd-MM-yyyy")
				};
				for (String dateStr : dates) {
					if (!CommonUtil.nullCheck(dateStr).isEmpty()) {
						for (DateTimeFormatter inputFormatter : inputFormats) {
							try {
								LocalDate date = LocalDate.parse(dateStr.trim(), inputFormatter);
								formattedDates.add(date.format(outputFormatter));
								break;
							} catch (Exception ignored) {
								// Try next format
							}
						}
					}
				}
				ObjectMapper mapper = new ObjectMapper();
				expense.setRentalDays(mapper.writeValueAsString(formattedDates));
			}
			expense = expenseDao.saveOrUpdateExpense(expense);
			BeanUtils.copyProperties(expense, expenseDto);
			return expenseDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public ExpenseDto updateTimecardHeaderExpenseTotals(ExpenseDto expenseDto) throws Exception {
		logger.info("ExpenseServiceImpl -> updateTimecardHeaderExpenseTotals");
		try {
			expenseDto = this.expenseDao.updateTimecardHeaderExpenseTotals(expenseDto);
			return expenseDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public BigDecimal getTotalGross(Long timecardHeaderId) throws Exception {
		logger.info("ExpenseServiceImpl -> getTotalGross");
		try {
			return expenseDao.getTotalGross(timecardHeaderId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public String checkExpenseDefinitionInUse(Integer expenseDefinitionId) {
		return htgCalculationDao.checkExpenseDefinitionActiveorNot(expenseDefinitionId);
	}
	
	public void setExpenseDao(ExpenseDao expenseDao) {
		this.expenseDao = expenseDao;
	}

	@Override
	public String saveModifiedTkValues(String params) {
		String currentTkJson = params;
		ObjectMapper mapper = new ObjectMapper();
		String previousTkJson = null;
		Integer fieldChanged  = null;
		try {
			TimecardExpenseTrackingKeysDto timecardTrackingKeys = mapper.readValue(params , TimecardExpenseTrackingKeysDto.class);
	
			List<ModifiedTimecardTrackingKeysDto> trackingKeys = crewTimecardDao.getTimecardTrackingKeys(timecardTrackingKeys.getTimecardHeaderId(),"Expense");
			if(trackingKeys != null) {
				previousTkJson = mapper.writeValueAsString(trackingKeys);
			}

			if(crewTimecardDao.getTimecardModifiedTkId(timecardTrackingKeys.getTimecardHeaderId(),"Expense") != null){
				fieldChanged = crewTimecardDao.updateTimecardModifiedTk(timecardTrackingKeys.getTimecardHeaderId(), currentTkJson, previousTkJson, timecardTrackingKeys.getUserId(), "Expense");
			} else {
				fieldChanged = crewTimecardDao.insertTimecardModifiedTk(timecardTrackingKeys.getTimecardHeaderId(), currentTkJson, previousTkJson, timecardTrackingKeys.getUserId(), "Expense");
			}
			if(fieldChanged == 1) {
				crewTimecardDao.updateTrackingKeys(timecardTrackingKeys.getTimecardHeaderId());
			}else {
				return "Fail";
			}
			return "Success";
		}catch(Exception e) {
			logger.info("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			return "Fail";
		}
	}

	@Override
	public Integer isValidContract(Integer contractId, Integer projectId){
		return expenseDao.isValidContract(contractId, projectId);
	}

	@Override
	public List<String> getPaidDatesForEmployee(Integer clientId, Integer eorEmployeeId) throws Exception {
		logger.info("ExpenseServiceImpl -> getPaidDatesForEmployee");
		try {
			List<String> paidDates = expenseDao.getPaidDatesForEmployee(clientId, eorEmployeeId);
			if (paidDates != null) {
				return paidDates;
			}
			return paidDates;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<String> getKitRentalDatesForEmployee(Integer clientId, Integer eorEmployeeId) throws Exception {
		logger.info("ExpenseServiceImpl -> getKitRentalDatesForEmployee");
		try {
			List<String> rentalDates = expenseDao.getKitRentalDatesForEmployee(clientId, eorEmployeeId);
			if (rentalDates != null) {
				return rentalDates;
			}
			return rentalDates;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

    @Override
    public void saveOrUpdateExpenseToDao(Expense expense) {
        expenseDao.saveOrUpdateExpense(expense);
    }
}