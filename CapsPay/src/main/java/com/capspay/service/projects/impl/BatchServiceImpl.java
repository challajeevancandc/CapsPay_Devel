package com.capspay.service.projects.impl;

import com.capspay.Kafka.mapper.utils.MappingUtils;
import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.controller.common.CommonController;
import com.capspay.controller.timecard.HourTimecardController;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.common.NoteDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dao.security.UserDao;
import com.capspay.dao.timecard.ExpenseDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.dto.combo.ArrivalMethodDto;
import com.capspay.dto.combo.BatchComboDto;
import com.capspay.dto.combo.BatchHeaderComboDto;
import com.capspay.dto.combo.PayrollSourceDto;
import com.capspay.dto.combo.ProjectLocationComboDto;
import com.capspay.dto.common.ImportErrorsDto;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.UploadBatchFMSDto;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.dto.projects.BatchGrossDefaultDetailDto;
import com.capspay.dto.projects.BatchGrossDefaultHeaderDto;
import com.capspay.dto.projects.BatchGrossDefaultsDto;
import com.capspay.dto.projects.BatchLastUpdatedByDto;
import com.capspay.dto.projects.MporOtApprovalStatusDto;
import com.capspay.dto.timecard.BatchFileUploadDto;
import com.capspay.dto.timecard.TaxFrequencyHeaderRequest;
import com.capspay.dto.timecard.TimecardDiffTotalDto;
import com.capspay.dto.timecard.TimecardPaidGrossHeaderDto;
import com.capspay.model.batch.FileInput;
import com.capspay.model.common.ImportErrors;
import com.capspay.model.common.Note;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.model.projects.Batch;
import com.capspay.model.projects.BatchDefault;
import com.capspay.model.projects.BatchGrossDefaults;
import com.capspay.model.timecard.TimecardGross;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSUploadUtilVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.GeneratePreSignedURLResponseVO;
import com.capspay.quartz.schedule.vo.MetadataResponseVO;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.common.CommonService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.projects.BatchService;
import com.capspay.service.projects.ProjectLocationService;
import com.capspay.service.security.UserService;
import com.capspay.service.timecard.AutomationTimecardService;
import com.capspay.utils.ApplicationConstants;
import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.CapsPayOneSource;
import static com.capspay.utils.LongUtils.isNullOrNegative;
import static com.capspay.utils.LongUtils.isNullOrNonPositive;
import static com.capspay.utils.SourceUtil.getSourceByValue;

import com.capspay.utils.BatchStatus;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;
import com.capspay.utils.FileStatusEnum;
import com.capspay.utils.HttpClientUtil;
import com.capspay.utils.ReviewFileUploadUtilEnum;
import com.capspay.utils.SourceUtil;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.text.DateFormat;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.time.DayOfWeek;
import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Comparator;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;
import java.util.stream.Collectors;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.commons.lang3.StringEscapeUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.apache.http.HttpResponse;
import org.apache.http.auth.AuthenticationException;
import org.json.simple.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;


@Service(value = "batchService")
@Transactional
public class BatchServiceImpl extends ConcurrencyControllServiceUtility implements BatchService {

	private static final Logger logger = LoggerFactory.getLogger(BatchServiceImpl.class);

	private static final DateTimeFormatter FORMATTER = DateTimeFormatter.ofPattern("yyyy-MM-dd");

	@Autowired
	BatchDao batchDao;
	
	@Autowired
	CommonDao commonDao;
	
	@Autowired
	UserDao userDao;
	
	@Autowired
	ProjectLocationService projectLocationService;

	@Autowired
	ExpenseDao expenseDao;

	@Autowired
	TimecardDao timecardDao;

	@Autowired
	ClientCoordinatorDao clientCoordinatorDao;

	@Autowired
	ProjectDao projectDao;

	@Autowired
	UserService  userService;

	@Autowired
	private CommonService commonService;

	@Autowired
	private CommonController commoncontroller;

	@Autowired
	private AutomationTimecardService automationTimecardService;

	@Autowired
	private Environment environment;

	@Autowired
	private EmailService emailService;

	@Autowired
	private HourTimecardController hourTimecardController;

	@Autowired
	private HourTimecardDao hourTimecardDao;

	@Autowired
	BatchEventProducerFPSProxy batchEventProducerFPSProxy;

	@Autowired
	NoteDao noteDao;

	@Autowired
	TimecardService timecardService;

	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao;

	@Autowired
    PayrollInputDao payrollInputDao;

	@Override
	public List<BatchHeaderComboDto> getBatchHeaderComboList(final Integer projectId, final String batchStatus, final String batchType, final Integer isClientUser, final Integer userId) throws Exception {
		logger.info("BatchServiceImpl -> getBatchHeaderComboList");
		try {
			List<BatchHeaderComboDto> batchDefaultsComboDtoList = batchDao.getBatchHeaderComboList(projectId, batchStatus, batchType, isClientUser, userId);
			return batchDefaultsComboDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Long batchId, final Integer eorId, final Integer clientId) throws Exception {
		logger.info("BatchServiceImpl -> getBatchHeaderComboByBatchNumber");
		try {
			List<BatchHeaderComboDto> batchDefaultsComboDtoList = batchDao.getBatchHeaderComboByBatchNumber(batchId, eorId, clientId);
			return batchDefaultsComboDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<BatchHeaderComboDto> getCurrentBatchDetailByBatchId(final Integer batchId) throws Exception {
		logger.info("BatchServiceImpl -> getCurrentBatchDetailByBatchId");
		try {
			return batchDao.getCurrentBatchDetailByBatchId(batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<BatchDto> getBatchList(Integer clientId, Integer projectId, String batchStatus, Integer clientUser) throws Exception {
		logger.info("BatchServiceImpl -> getBatchList");
		try {
			if (batchStatus.equals(EMPTY_STRING) || batchStatus.equals("All")) {
				batchStatus = null;
			}
			List<BatchDto> batchDtoList = batchDao.getBatchList(clientId, projectId, batchStatus, clientUser);
			return batchDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<BatchDefaultDto> getBatchDefaultList(Long batchId) throws Exception {
		logger.info("BatchServiceImpl -> getBatchDefaultList");
		try {
			List<BatchDefaultDto> batchDefaultDtoList = batchDao.getBatchDefaultList(batchId);
			return batchDefaultDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public BatchDto saveOrUpdateBatch(BatchDto batchDto) throws Exception {
		logger.info("BatchServiceImpl -> saveOrUpdateBatch");
		try {
			Batch batch = new Batch();
			
			String comboDesc = EMPTY_STRING;
			boolean batchCreated = false;
			
			if (batchDto.getIsCopyCommand()) {
				String status = (String) this.batchDao.getBatchStatus(batchDto.getBatchIdTo());
				if ((status == null) || (status.isEmpty())) {
					status = EMPTY_STRING;
				}
				
				if (status.equalsIgnoreCase("open")) {
					//new batch row was inserted, now copy details
					this.batchDao.copyBatch(batchDto.getBatchId(), batchDto.getBatchIdTo(), batchDto.getUpdateUser());
					// Updating Paid gross calculation for the new batch
					List<TimecardDiffTotalDto> timecardDiffTotalList = this.batchDao.getRoudingGrossDetails(batchDto.getBatchIdTo(), batchDto.getUpdateUser());
					if (!timecardDiffTotalList.isEmpty()) {
						for (TimecardDiffTotalDto objIter : timecardDiffTotalList) {
							if (objIter.getTotalDiff().compareTo(BigDecimal.ZERO) != 0) {
								TimecardGross timecardGross = commonDao.getEntityById(TimecardGross.class, objIter.getTimecardGrossId());
								timecardGross.setUpdateUser(batchDto.getUpdateUser());
								if ((objIter.getTotalDiff().compareTo(BigDecimal.ZERO) > 0 && objIter.getTotalDiff().compareTo(BigDecimal.ONE) < 0) || (objIter.getTotalDiff().compareTo(BigDecimal.ZERO) < 0)) {
									BigDecimal gross = timecardGross.getGross();
									BigDecimal adjustedGross = gross.add(objIter.getTotalDiff());
									timecardGross.setGross(adjustedGross);
								}
								timecardGross.setUpdateDatetime(new Date());
								commonDao.saveAPILog("saveOrUpdateBatch", "saveOrUpdateBatch", "Updating G_gross for the TimecardGross Id : " + objIter.getTimecardGrossId(), batchDto.getUpdateUser() + "");
								hourTimecardDao.saveOrUpdateTimecardGross(timecardGross);
							}
						}
					}
					Batch batchToDto = getEntityById(Batch.class, batchDto.getBatchIdTo());
					List<TimecardDto> timcardList = timecardService.getTimecardsList(batchDto.getBatchIdTo(), null, null, null, null, 0, null, null, 0, 200, "");
					for (TimecardDto  timecardObj : timcardList) {
						if (timecardObj.getTimecardHeaderId() != 0) {
							TaxFrequencyHeaderRequest taxFrequencyHeaderRequest = new TaxFrequencyHeaderRequest();
							taxFrequencyHeaderRequest.setBatchId(batchDto.getBatchIdTo());
							taxFrequencyHeaderRequest.setTimecardHeaderId(timecardObj.getTimecardHeaderId());
							taxFrequencyHeaderRequest.setProjectId(Long.valueOf(batchToDto.getProjectId()));
							taxFrequencyHeaderRequest.setEorEmployeeId(Long.valueOf(timecardObj.getEorEmployeeId()));
							String taxFrequency = hourTimecardDao.getTaxFrequency(taxFrequencyHeaderRequest);
							TimecardHeader timecardHeader = getEntityById(TimecardHeader.class, timecardObj.getTimecardHeaderId());
							if (timecardHeader.getTimecardTypeId() == 5) {
								timecardHeader.setPayFrequency(taxFrequency);
								timecardDao.saveOrUpdateTimecardHeader(timecardHeader);
							}
						}
					}
				} else {
					batchDto.setUpdateCount(-1);
					batchDto.setMessage("Error: You cannot copy timecards into a batch that is not Open");
					return batchDto;
				}
			} else {
				if (batchDto.getBatchId() != null && batchDto.getBatchId() > 0) {
					batch = getEntityById(Batch.class, batchDto.getBatchId());
					checkConcurrencyControl(batch.getUpdateCount(), batchDto.getUpdateCount());
				}

				if(CommonUtil.nullCheck(batchDto.getReportGroupId())==0){
					batchDto.setUpdateCount(-1);
					batchDto.setMessage("Error: You must select a report group for the batch");
					return batchDto;
				}

				if(!"CapsPayOne".equalsIgnoreCase(batchDto.getSource())){
					if (batchDto.getOfficeId() == null || batchDto.getOfficeId() < 1) {
						batchDto.setOfficeId(6);
					}

					// processing office is same as invoice office.
					if (batchDto.getOfficeInvoiceId() == null || batchDto.getOfficeInvoiceId() == 0) {
						batchDto.setOfficeInvoiceId(batchDto.getOfficeId());
					}
				}

				if("CapsPayEXT".equalsIgnoreCase(batchDto.getSource()) && CommonUtil.nullCheck(batchDto.getBatchId())==0) {
					Map<String, String> result = projectDao.getUserIdPrefix(batchDto.getProjectId());
					batchDto.setClientId(Integer.parseInt(String.valueOf(result.get("clientId"))));
					Integer officeId = this.getMainCoordinatorOfficeId(batchDto.getClientId());
					if (CommonUtil.nullCheck(officeId) != 0) {
						batchDto.setOfficeId(officeId);
						batchDto.setOfficeInvoiceId(officeId);
					} else {
						batchDto.setNotes("No active coordinator found for processing office");
						batchDto.setOfficeId(null);
						batchDto.setOfficeInvoiceId(null);
					}
				}
				
				if (batchDto.getClientProductionJobNumberId() == null || batchDto.getClientProductionJobNumberId() == 0) {
					batchDto.setClientProductionJobNumberId(null);
				}
				if (batchDto.getProjectLocationId() == null || batchDto.getProjectLocationId() == 0) {
					batchDto.setProjectLocationId(null);
				}
				if (batchDto.getProjectSpecialRuleId() == null || batchDto.getProjectSpecialRuleId() == 0) {
					batchDto.setProjectSpecialRuleId(null);
				}
				if (batchDto.getPayrollSourceId() == null || batchDto.getPayrollSourceId() == 0) {
					batchDto.setPayrollSourceId(null);
				}
				if (batchDto.getPayrollInputId() == null || batchDto.getPayrollInputId() == 0) {
					batchDto.setPayrollInputId(null);
				}
				
				if (batchDto.getDueDate()!=null && batchDto.getDueDate().isEmpty()) {
					batchDto.setDueDate(null);
				}
				
				if (batchDto.getWorkStartDate()==null || batchDto.getWorkStartDate().isEmpty()) {
					batchDto.setWorkStartDate(null);
				}
				if (batchDto.geteCAD()==null || batchDto.geteCAD().isEmpty()) {
					batchDto.seteCAD(null);
				}
				if (batchDto.getFrenchHoursDay1()==null || batchDto.getFrenchHoursDay1().isEmpty()) {
					batchDto.setFrenchHoursDay1(null);
				}
				if (batchDto.getFrenchHoursDay2()==null || batchDto.getFrenchHoursDay2().isEmpty()) {
					batchDto.setFrenchHoursDay2(null);
				}
				if (batchDto.getFrenchHoursDay3()!=null && batchDto.getFrenchHoursDay3().isEmpty()) {
					batchDto.setFrenchHoursDay3(null);
				}
				if (batchDto.getFrenchHoursDay4()!=null && batchDto.getFrenchHoursDay4().isEmpty()) {
					batchDto.setFrenchHoursDay4(null);
				}
				if (batchDto.getFrenchHoursDay5()!=null && batchDto.getFrenchHoursDay5().isEmpty()) {
					batchDto.setFrenchHoursDay5(null);
				}
				if (batchDto.getFrenchHoursDay6()!=null && batchDto.getFrenchHoursDay6().isEmpty()) {
					batchDto.setFrenchHoursDay6(null);
				}
				if (batchDto.getFrenchHoursDay7()!=null && batchDto.getFrenchHoursDay7().isEmpty()) {
					batchDto.setFrenchHoursDay7(null);
				}
				
				if (batchDto.getIsEtcBatch() == null) {
					batchDto.setIsEtcBatch(0);
				}
				
				if (batchDto.getInvoiceId() == null || batchDto.getInvoiceId() == 0) {
					batchDto.setInvoiceId(null);
				}
				if (batchDto.getSubmittedDate()!=null && batchDto.getSubmittedDate().isEmpty()) {
					batchDto.setSubmittedDate(null);
				}
				if (batchDto.getArrivalDate()!=null && batchDto.getArrivalDate().isEmpty()) {
					batchDto.setArrivalDate(null);
				}
				if (batchDto.getArrivalTime() != null && batchDto.getArrivalTime().isEmpty()) {
					batchDto.setArrivalTime(null);
				}
				if (batchDto.getArrivalMethodId() == null || batchDto.getArrivalMethodId() == 0) {
					batchDto.setArrivalMethodId(null);
				}
				if (batchDto.getCheckPrintDate() != null && batchDto.getCheckPrintDate().isEmpty()) {
					batchDto.setCheckPrintDate(null);
				}
				if(batch.getDirectDepositDate() != null && !batch.getDirectDepositDate().isEmpty()) {
					batchDto.setDirectDepositDate(batch.getDirectDepositDate());
					//batchDto.setClientReqCheckPrintedDate(batch.getDirectDepositDate());
				}
				if(batchDto.getDirectDepositDate() != null && batchDto.getDirectDepositDate().isEmpty()) {
					batchDto.setDirectDepositDate(null);
				}
				if (batchDto.getTaxFrequency() == null || batchDto.getTaxFrequency().isEmpty()) {
					batchDto.setTaxFrequency(null);
				}

				if (batchDto.getClientReqCheckPrintedDate() != null && batchDto.getClientReqCheckPrintedDate().isEmpty()) {
					batchDto.setClientReqCheckPrintedDate(null);
				}

				Integer isExternalUser = userService.isExternalUser(batchDto.getUpdateUser(),batchDto.getClientId(), batchDto.getProjectId());
				if (isExternalUser == 1 && !"CapsPayOne".equalsIgnoreCase(batchDto.getSource())) {
					if (batchDto.getPayrollSourceId() == null)	{
						List<PayrollSourceDto> payrollSourceDtoList = this.getPayrollSourceComboList();
						if (payrollSourceDtoList != null && !payrollSourceDtoList.isEmpty()) {
							Integer payrollSourceId = payrollSourceDtoList.stream()
									.filter(payrollSourceDto -> payrollSourceDto.getPayrollSource().equalsIgnoreCase("CAPS EXTERNAL"))
									.map(PayrollSourceDto::getPayrollSourceId).findFirst().orElse(null);
							batchDto.setPayrollSourceId(payrollSourceId);
						}
					}
					if (batchDto.getArrivalMethodId() == null)	{
						List<ArrivalMethodDto> arrivalMethodDtoList = this.batchDao.getArrivalMethodComboList();
						if (arrivalMethodDtoList != null && !arrivalMethodDtoList.isEmpty()) {
							Integer arrivalMethodId = arrivalMethodDtoList.stream()
									.filter(arrivalMethodDto -> arrivalMethodDto.getArrivalMethod().equalsIgnoreCase("CAPS EXTERNAL"))
									.map(ArrivalMethodDto::getArrivalMethodId).findFirst().orElse(null);
							batchDto.setArrivalMethodId(arrivalMethodId);
						}
					}
				}

				BeanUtils.copyProperties(batchDto, batch);

				if (batch.getBatchId() == null || batch.getBatchId() <= 0) {
					// create new batch 
					batch.setBatchId(null);
					Date todaysDate = new Date();
				    DateFormat df = new SimpleDateFormat("yyyy-MM-dd");
				    String payDate = df.format(todaysDate);
					batch.setPayDate(payDate);
					if(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(batch.getSource()))) {
						batch.setSource("CapsPay");
					}
					batch.setUpdateCount(0);
					batch.setDeleted(0);
					batch.setUpdateDatetime(new Date());
					batch.setCreateDatetime(new Date());
					batch.setCreatedUser(batchDto.getCreatedUser());
					batch.setisDoNotDisplayChecks(0);
					batch.setIsPaySheetPerTimecard(CommonUtil.nullCheck(batch.getIsPaySheetPerTimecard()));
					batch = batchDao.saveOrUpdateBatch(batch);
					batchDao.updateBatchArrivalDate(batch.getBatchId(), batch.getArrivalDate(), batch.getArrivalTime());
					
					if (batch.getBatchId() > 0) {
						BeanUtils.copyProperties(batch, batchDto);
						batchCreated = true;
						comboDesc = EMPTY_STRING + batchDto.getBatchId();
						try {
							comboDesc = comboDesc + " - " + batchDto.getWorkStartDate() + " - " + leftStr(batchDto.getBatchDescription(), 10);
						} catch (Exception e) {
							logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
						}
						batchDto.setComboDesc(comboDesc);
					}
				} else {
					// update or delete row
					boolean okToUpdate = true;
					if (batchDto.getDeleted() == 1) {

						if("FeeOnly".equalsIgnoreCase(batchDto.getBatchType()) && !"Open".equalsIgnoreCase(batchDto.getBatchStatus())){
							batchDto.setUpdateCount(-2);
							batchDto.setMessage("Cannot delete FeeOnly batch when status is not OPEN");
							batchDto.setDeleted(0);
							batch.setDeleted(0);
							okToUpdate = false;
							return batchDto;
						}

						else if("FeeOnly".equalsIgnoreCase(batchDto.getBatchType()) && "Open".equalsIgnoreCase(batchDto.getBatchStatus())){
						 	batchDao.deleteBatchFee(batchDto.getBatchId(),batchDto.getUpdateUser());
						}

						String inUse = (String) this.batchDao.checkRowInUse(batchDto.getBatchId());
						if ((inUse == null) || (inUse.length() == 0)) {
							okToUpdate = true;
						} else {
							batchDto.setUpdateCount(-2);
							batchDto.setMessage("Cannot delete batch - it has timecards");
							batchDto.setDeleted(0);
							batch.setDeleted(0);
							okToUpdate = false;
							return batchDto;
						}
						if ((batchDto.getIsEtcBatch() == 1 && batchDto.getBatchDescription().toUpperCase().contains("UNCLAIMED")) ||
								("CapsPayOne".equalsIgnoreCase(batchDto.getSource()) && "Unclaimed".equalsIgnoreCase(batchDto.getBatchStatus()))) {
							batchDto.setUpdateCount(-2);
							batchDto.setMessage("Cannot delete unclaimed batch");
							batchDto.setDeleted(0);
							batch.setDeleted(0);
							okToUpdate = false;
							return batchDto;
						}
					}
					
					if (okToUpdate) {
						if (batchDto.getBatchStatus()!=null && batchDto.getBatchStatus().isEmpty()) {
							batch.setBatchStatus("Open");
						}
						if (ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(batch.getSource())) && (batch.getIsEtcBatch() == null || batch.getIsEtcBatch() == 0)) {
							batch.setSource("CapsPay");
						}
						batch.setUpdateCount(batchDto.getUpdateCount() + 1);
						batch.setUpdateDatetime(new Date());
						batch = batchDao.saveOrUpdateBatch(batch);
						batchDao.updateBatchArrivalDate(batchDto.getBatchId(), batchDto.getArrivalDate(), batchDto.getArrivalTime());
						if (batch.getCheckPrintDate() != null) {
							List<Long> batchesList = batchDao.checkForConsolidatedBatches(batch.getBatchId());
							if (batchesList != null && batchesList.size() > 1) {
								for (Long batchId : batchesList) {
									if (batchId.longValue() != batch.getBatchId().longValue()) {
										Batch batch1 = getEntityById(Batch.class, batchId);
										batch1.setCheckPrintDate(batch.getCheckPrintDate());
										batchDao.saveOrUpdateBatch(batch1);
									}
								}
							}
						}
						BeanUtils.copyProperties(batch, batchDto);
					}
				}
				if (batchDto.getUpdateTaxFrequenciesForTimecards() == 1 && batchDto.getTaxFrequency() == null) {
					Batch batchToDto = getEntityById(Batch.class, batchDto.getBatchIdTo());
					List<TimecardDto> timcardList = timecardService.getTimecardsList(batchDto.getBatchIdTo(), null, null, null, null, 0, null, null, 0, 200, "");
					for (TimecardDto  timecardObj : timcardList) {
						if (timecardObj.getTimecardHeaderId() != 0) {
							TaxFrequencyHeaderRequest taxFrequencyHeaderRequest = new TaxFrequencyHeaderRequest();
							taxFrequencyHeaderRequest.setBatchId(batchDto.getBatchIdTo());
							taxFrequencyHeaderRequest.setTimecardHeaderId(timecardObj.getTimecardHeaderId());
							taxFrequencyHeaderRequest.setProjectId(Long.valueOf(batchToDto.getProjectId()));
							taxFrequencyHeaderRequest.setEorEmployeeId(Long.valueOf(timecardObj.getEorEmployeeId()));
							String taxFrequency = hourTimecardDao.getTaxFrequency(taxFrequencyHeaderRequest);
							TimecardHeader timecardHeader = getEntityById(TimecardHeader.class, timecardObj.getTimecardHeaderId());
							if (timecardHeader.getTimecardTypeId() == 5) {
								timecardHeader.setPayFrequency(taxFrequency);
								timecardDao.saveOrUpdateTimecardHeader(timecardHeader);
							}
						}
					}
				}
				//if batch inserted or updated, insert/update defaults
				if (batchDto.getBatchDefaultDtoList() != null && !batchDto.getBatchDefaultDtoList().isEmpty()) {
					for (BatchDefaultDto defaultDto : batchDto.getBatchDefaultDtoList()) {
						BatchDefault batchDefault = new BatchDefault();
						BeanUtils.copyProperties(defaultDto, batchDefault);
						if (batchDefault.getBatchDefaultId() == null || batchDefault.getBatchDefaultId() <= 0) {
							// create batch defaults
							batchDefault.setBatchDefaultId(null);
							batchDefault.setDeleted(0);
							
						}
						if (batchDefault.getProjectLocationId() == null || batchDefault.getProjectLocationId() == 0) {
							batchDefault.setProjectLocationId(null);
						}
						batchDefault.setBatchId(batchDto.getBatchId());
						batchDefault.setUpdateCount(batchDto.getUpdateCount());
						batchDefault.setUpdateDatetime(new Date());
						batchDefault.setUpdateUser(batchDto.getUpdateUser());
						batchDefault = this.batchDao.saveOrUpdateBatchDefault(batchDefault);
						BeanUtils.copyProperties(batchDefault, defaultDto);
					}
					
				}
				
				this.batchDao.deleteOldPaBatchDefaults(batchDto.getBatchId(), batchDto.getUpdateCount(),batchDto.getUpdateUser());
				
				if (batchCreated) {
					this.batchDao.newBatchProc(batchDto.getBatchId(), batchDto.getUpdateUser());
				}
			}
			return batchDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<BatchComboDto> getBatchComboList(Long batchId, Boolean isOpenDiffProject) throws Exception {
		logger.info("BatchServiceImpl -> getBatchComboList");
		try {
			List<BatchComboDto> batchComboDtoList = batchDao.getBatchComboList(batchId, isOpenDiffProject);
			return batchComboDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	private String leftStr(String s, int n) {
		String tempStr = EMPTY_STRING;
		if (s != null) {
			if (s.length() < n) {
				tempStr = s;
			} else {
				try {
					tempStr = s.substring(0, n);
				} catch (Exception e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}
		} 
		return tempStr;
	}
	
	@Override
	public List<PayrollSourceDto> getPayrollSourceComboList() throws Exception {
		logger.info("BatchServiceImpl -> getPayrollSourceComboList");
		try {
			List<PayrollSourceDto> payrollSourceDtoList = batchDao.getPayrollSourceComboList();
			return payrollSourceDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<BatchHeaderComboDto> getWorkListBatchComboList(final Integer projectId) throws Exception {
		logger.info("BatchServiceImpl -> getWorkListBatchComboList");
		try {
			List<BatchHeaderComboDto> batchDefaultsComboDtoList = batchDao.getWorkListBatchComboList(projectId);
			return batchDefaultsComboDtoList;
		} catch(Exception e) {
			throw e;
		}
	}
	
	@Override
	public List<BatchLastUpdatedByDto> getBatchesLastUpdatedByComboList(String updatedBy) throws Exception {
		logger.info("BatchServiceImpl -> getBatchesLastUpdatedByComboList");
		try {
			List<BatchLastUpdatedByDto> userComboDtoList = batchDao.getBatchesLastUpdatedByComboList(updatedBy);
			return userComboDtoList;
		} catch(Exception e) {
			throw e;
		}
	}
	
	public void setBatchDao(final BatchDao batchDao) {
		this.batchDao = batchDao;
	}
	
	@Override
	public Long automateSaveOrUpdateBatch(Long payrollId, Integer userId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "Save/Update Batch", "BatchServiceImpl -> automateSaveOrUpdateBatch "+payrollId ,userId.toString());
		BatchDto batchDto = batchDao.getAutomateBatchDetails(payrollId, userId);
		Calendar cal = Calendar.getInstance();
		SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
		int arraivalTime = Integer.parseInt(batchDto.getArrivalTime().split(":")[0]);
		try {
			cal.setTime(sdf.parse(batchDto.getArrivalDate()));
		} catch (java.text.ParseException e) {
			commonDao.saveAPILog(methodName, "Save/Update Batch", "Parse error : "+batchDto.getBatchId() ,userId.toString());
		}
		int days;
		if(cal.get(Calendar.DAY_OF_WEEK)==Calendar.SATURDAY || cal.get(Calendar.DAY_OF_WEEK)==Calendar.SUNDAY){
			days = cal.get(Calendar.DAY_OF_WEEK)==Calendar.SATURDAY ? 3 : 2;
		}else {
			if(arraivalTime>=16) {
				if(cal.get(Calendar.DAY_OF_WEEK)==Calendar.THURSDAY || cal.get(Calendar.DAY_OF_WEEK)==Calendar.FRIDAY) {
					days = 4;
				}else {
					days = 2;
				}
				
			}else {
				days = cal.get(Calendar.DAY_OF_WEEK)==Calendar.FRIDAY ? 3 : 1;			
			}
		}
		cal.add(Calendar.DATE, days);
		batchDto.setDueDate(sdf.format(cal.getTime()));
		commonDao.saveAPILog(methodName, "Save/Update Batch", "getAutomateBatchDetails : "+batchDto.getBatchId() ,userId.toString());
		if(batchDto.getErrorMessage()!=null && batchDto.getErrorMessage().isEmpty()) {
			batchDto.setLiveChecksOnly(0);
			batchDto.setBatchStatus(ApplicationConstants.STATUS_OPEN);
			batchDto=saveOrUpdateBatch(batchDto);
		}else {
			throw new Exception("Error while creating Automation batch");
		}		
		return batchDto.getBatchId();
	}
	
	@Override
	public Integer getClientActiveStatus(Integer projectId, Integer clientId) {
		return batchDao.getClientActiveStatus(projectId, clientId);
	}

	@Override
	public void updateFileRefIdByFileInputId(Integer fileInputId, String fileRefId,Integer updateUser) {
		batchDao.updateFileRefIdByFileInputId(fileInputId , fileRefId, updateUser);
	}
	
	@Override
	public void updatingIsReviewedAndIsProcessedFlags(Long batchId,Integer userId) {
		batchDao.updatingIsReviewedAndIsProcessedFlags(batchId,userId);
	}
	
	@Override
	public void updatingIsMasterFiledAndIsCheckKeyedFlags(Long batchId, Integer userId) {
		batchDao.updatingIsMasterFiledAndIsCheckKeyedFlags(batchId, userId);
	}

	@Override
	public BatchDto SetBatchDefaults(BatchDto batchDto, String step) throws Exception {

		List<BatchDto> detailsList = new ArrayList<>();
		BatchDto details = null;
		StringBuilder batchStatus = new StringBuilder();
		List<PayrollSourceDto> payrollSourceDtoList = this.getPayrollSourceComboList();
		List<ArrivalMethodDto> arrivalMethodDtoList = this.getArrivalMethodComboList();
		String sow = null;
		Map<String, Object> projectDetails = new HashMap<String, Object>();
		List<Map<String, Object>> officeList = new ArrayList<>();
		DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");

		projectDetails = projectDao.checkProjectId(batchDto.getProjectId());
			
		batchDto.setMessage(null);

		if ("CapsPayOne".equalsIgnoreCase(batchDto.getSource())) {
			batchDto.setIsExternalUser(1);
			batchDto.setIsInternalUse(0);
			batchDto.setPayrollSource("FPS");
			batchDto.setArrivalMethod("FPS");
			batchDto.setIsStandardTime(1);
			MporOtApprovalStatusDto mporOtApprovalStatusDto = isLineProducerAndMpApproved(batchDto.getProjectId());
			batchDto.setIs111MpApproved(mporOtApprovalStatusDto.getClIs111MpApproved());
			batchDto.setIs111LineProducerOtApproved(mporOtApprovalStatusDto.getClIs111LineProducerOtApproved());

			if (projectDetails != null && projectDetails.containsKey("isPaySheetPerTimecard")
					&& projectDetails.get("isPaySheetPerTimecard") != null) {
				Boolean isPaySheetPerTimecard = (Boolean) projectDetails.get("isPaySheetPerTimecard");
                batchDto.setIsPaySheetPerTimecard(isPaySheetPerTimecard==true? 1:0);
			}

		} else {
			String currentDate = LocalDate.now().format(dateFormatter);
			if(EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getFirstEarnedDate()))){
				batchDto.setFirstEarnedDate(currentDate);
			}
			if(EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getLastEarnedDate()))){
				batchDto.setLastEarnedDate(currentDate);
			}
			
			if (projectDetails != null) {
				sow = (String) projectDetails.get("timecardSow");
			}
			String workStartDate = this.calculateWorkStartDate(batchDto.getFirstEarnedDate(), sow);
			String weekEndingDate = this.calculateWorkEndingDate(workStartDate, batchDto.getLastEarnedDate());
			batchDto.setWorkStartDate(workStartDate);

			batchStatus = batchStatus.append("WE ").append(weekEndingDate).append("-").append(batchDto.getFileName());
			if (!"".equals(CommonUtil.nullCheck(batchDto.getWorkSheetName()))) {
				batchStatus = batchStatus.append("-").append(batchDto.getWorkSheetName());
			}
			batchStatus = batchStatus.append(batchDto.getFileFormat());
			batchDto.setBatchDescription(batchStatus.toString());

			String dueDate = this.calculateDueDate(batchDto.getArrivalDate(), batchDto.getArrivalTime());
			batchDto.setDueDate(dueDate);

			List<ProjectLocationComboDto> projectLocationComboDto = projectLocationService.getProjectLocationComboList(batchDto.getProjectId(), batchDto.getIsExternalUser());
			projectLocationComboDto = projectLocationComboDto.stream().sorted(Comparator.comparing(ProjectLocationComboDto::getProjectLocationId)).collect(Collectors.toList());
			if (projectLocationComboDto != null && !projectLocationComboDto.isEmpty()) {
				batchDto.setProjectLocationId(projectLocationComboDto.get(0).getProjectLocationId());
				batchDto.setLocationId(projectLocationComboDto.get(0).getLocationId());
			}
			batchDto.setIsExternalUser(CommonUtil.nullCheck(batchDto.getIsExternalUser()));
			batchDto.setBatchStatus("Open");

			if(!"".equals(CommonUtil.nullCheck(batchDto.getDirectDepositDate()))){
				batchDto.setClientReqCheckPrintedDate(batchDto.getDirectDepositDate());
				//String checkPrintDate = this.calculateCheckPrintDate(batchDto.getDirectDepositDate());
				batchDto.setCheckPrintDate(batchDto.getCheckPrintDate());
			}
		}

		if (batchDto.getIsExternalUser() == 1) {
			detailsList = userDao.getExternalUserDetails(batchDto.getUpdateUser(), batchDto.getProjectId());
			if (CollectionUtils.isEmpty(detailsList)) {
				batchDto.setIsErrored(1);
				batchDto.setErrorMessage("Invalid User");
				return batchDto;
			}
		} else {
			detailsList = this.getBatchDefaultSetting(batchDto.getProjectId());
			if (detailsList == null || detailsList.isEmpty()) {
				batchDto.setIsErrored(1);
				batchDto.setErrorMessage("Invalid project");
				return batchDto;
			}
		}

		details = detailsList.get(0);

		//batchDto.setIsStandardTime(0);

		officeList = this.getOfficeId(CommonUtil.nullCheck(batchDto.getClientId()) == 0 ? details.getClientId() : batchDto.getClientId(), batchDto.getEmail());
		if (officeList != null && !officeList.isEmpty()) {
			Integer userId = officeList.get(0).get("userId") != null ? Integer.parseInt(officeList.get(0).get("userId").toString()) : 0;
			batchDto.setUpdateUser(userId);
			batchDto.setCreatedUser(userId);
		} else {
			batchDto.setIsErrored(1);
			batchDto.setErrorMessage("No active coordinator found");
			return batchDto;
		}

		if (!getSourceByValue(13).equalsIgnoreCase(batchDto.getSource())) {
			Integer officeId = this.getMainCoordinatorOfficeId(CommonUtil.nullCheck(batchDto.getClientId()) == 0 ? details.getClientId() : batchDto.getClientId());
			if (CommonUtil.nullCheck(officeId) == 0) {
				batchDto.setNotes("No active coordinator found for processing office");
			} else {
				Map<String, Object> officeMap = new HashMap<>();
				officeMap.put("officeId", officeId);
				officeList.add(officeMap);
			}
		}

		Integer isClientActive = CommonUtil.nullCheck(this.getClientActiveStatus(batchDto.getProjectId(), details.getClientId()));
		if (isClientActive == null || isClientActive == 0) {
			batchDto.setIsErrored(1);
			batchDto.setErrorMessage("Client is Inactive.");
			return batchDto;
		}

		if (CommonUtil.nullCheck(batchDto.getPayrollSourceId()) == 0) {
			if (payrollSourceDtoList != null && !payrollSourceDtoList.isEmpty()) {
				Integer payrollSourceId = payrollSourceDtoList.stream()
						.filter(payrollSourceDto -> payrollSourceDto.getPayrollSource().equalsIgnoreCase(batchDto.getPayrollSource()))
						.map(PayrollSourceDto::getPayrollSourceId).findFirst().orElse(null);
				batchDto.setPayrollSourceId(payrollSourceId);
			}
		}

		if (CommonUtil.nullCheck(batchDto.getArrivalMethodId()) == 0) {
			if (arrivalMethodDtoList != null && !arrivalMethodDtoList.isEmpty()) {
				Integer arrivalMethodId = arrivalMethodDtoList.stream()
						.filter(arrivalMethodDto -> arrivalMethodDto.getArrivalMethod().equalsIgnoreCase(batchDto.getArrivalMethod()))
						.map(ArrivalMethodDto::getArrivalMethodId).findFirst().orElse(null);
				batchDto.setArrivalMethodId(arrivalMethodId);
			}
		}


		if (ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(batchDto.getBatchStatus()))) {
			batchDto.setBatchStatus("Open");
		} else if (!BatchStatus.Open.getStatus().equalsIgnoreCase(batchDto.getBatchStatus())) {
			if (!BatchStatus.Unclaimed.getStatus().equalsIgnoreCase(batchDto.getBatchStatus())
					&& !BatchStatus.Open.getStatus().equalsIgnoreCase(batchDto.getBatchStatus())) {
				batchDto.setIsErrored(1);
				batchDto.setErrorMessage("Invalid Batch Status to Create/Update batch.");
				return batchDto;
			} else if (BatchStatus.Unclaimed.getStatus().equalsIgnoreCase(batchDto.getBatchStatus())) {
				Long batchId = batchDao.isUnclaimedBatchExist(batchDto.getProjectId(), details.getProjectName());
				if (batchId == 0 || "UpdateBatch".equalsIgnoreCase(step)) {
					batchDto.setBatchStatus(BatchStatus.Unclaimed.getStatus());
					batchDto.setBatchDescription("Unclaimed batch for " + details.getProjectName());
				} else {
					batchDto.setBatchId(batchId);
					batchDto.setIsErrored(1);
					batchDto.setErrorMessage("Unclaimed batch already exists for this project");
					return batchDto;
				}
			}
		}
		if (!"UpdateBatch".equalsIgnoreCase(step)) {
			if (ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(batchDto.getBatchType()))) {
				batchDto.setBatchType("Crew");
			}
			if (CommonUtil.nullCheck(details.getClientId()) > 0 && (!"COMMERCIAL".equalsIgnoreCase(details.getClientType()) && CommonUtil.nullCheck(details.getDefaultWorkZone()) != null)) {
				batchDto.setDefaultWorkZone(details.getDefaultWorkZone());
			}
			if ("COMMERCIAL".equalsIgnoreCase(details.getClientType())) {
				batchDto.setIsWaiveMp(0);
			} else {
				if (details.getIsWaiveMp() != null) {
					batchDto.setIsWaiveMp(details.getIsWaiveMp());
				}
			}
			if (batchDto.getIsIgnorePremiumOT() == null) {
				batchDto.setIsIgnorePremiumOT(CommonUtil.nullCheck(details.getIsIgnorePremiumOT()));
			}
			if (batchDto.getIsAllowWalkingMeals() == null) {
				batchDto.setIsAllowWalkingMeals(details.getIsAllowWalkingMeals());
			}
			if (batchDto.getIsUseFrenchHours() == null) {
				batchDto.setIsUseFrenchHours(details.getIsUseFrenchHours());
			}
			if (batchDto.getProjectSpecialRuleId() == null) {
				batchDto.setProjectSpecialRuleId(details.getProjectSpecialRuleId());
			}
			if (batchDto.getIsTravelAtOTPremRate() == null) {
				batchDto.setIsTravelAtOTPremRate(details.getIsTravelAtOTPremRate());
			}
			if (batchDto.getIsDefaultOnProd() == null) {
				batchDto.setIsDefaultOnProd(details.getIsDefaultOnProd());
			}
			if (batchDto.getSignatoryNumber() == null) {
				batchDto.setSignatoryNumber(details.getSignatoryNumber());
			}
			if (batchDto.getIsCfwtExempt() == null) {
				batchDto.setIsCfwtExempt(details.getIsCfwtExempt());
			}
			if (batchDto.getLiveChecksOnly() == null) {
				batchDto.setLiveChecksOnly(CommonUtil.nullCheck(batchDto.getLiveChecksOnly()));
			}
			if (batchDto.getisDoNotDisplayChecks() == null) {
				batchDto.setisDoNotDisplayChecks(CommonUtil.nullCheck(batchDto.getisDoNotDisplayChecks()));
			}
			if (batchDto.getClientId() == null) {
				batchDto.setClientId(CommonUtil.nullCheck(details.getClientId()));
			}
			if (batchDto.getReportGroupId() == null) {
				batchDto.setReportGroupId(CommonUtil.nullCheck(details.getReportGroupId()));
			}
			if (batchDto.getBatchId() != null) {
				batchDto.setUpdateCount(CommonUtil.nullCheck(batchDao.getBatchUpdateCount(batchDto.getBatchId())));
			}
			if (batchDto.getCreatedUser() == null) {
				batchDto.setCreatedUser(batchDto.getUpdateUser());
			}
			if (CommonUtil.nullCheck(batchDto.getPayrollSourceId()) == 0) {
				batchDto.setPayrollSourceId(1);
			}
			if (batchDto.getIsInternalUse() == null) {
				batchDto.setIsInternalUse(CommonUtil.nullCheck(batchDto.getIsInternalUse()));
			}

			batchDto.setDeleted(CommonUtil.nullCheck(batchDto.getDeleted()));

			if (officeList != null && !officeList.isEmpty()) {
				batchDto.setOfficeId(CommonUtil.nullCheck((Integer) officeList.get(0).get("officeId")));
				batchDto.setOfficeInvoiceId(CommonUtil.nullCheck((Integer) officeList.get(0).get("officeId")));
			}

			List<BatchDefaultDto> batchDefaultDtoList = batchDto.getBatchDefaultDtoList();
			if (batchDefaultDtoList != null) {
				for (BatchDefaultDto defaults : batchDefaultDtoList) {
					defaults.setCrewCallTime(CommonUtil.nullCheck(defaults.getCrewCallTime()));
					defaults.setIsNdbFlag(CommonUtil.nullCheck(defaults.getIsNdbFlag()));
					defaults.setIsWalkingMeal(CommonUtil.nullCheck(defaults.getIsWalkingMeal()));
					defaults.setIsGraceMeal1(CommonUtil.nullCheck(defaults.getIsGraceMeal1()));
					defaults.setIsGraceMeal2(CommonUtil.nullCheck(defaults.getIsGraceMeal2()));
					defaults.setIsGraceWrap(CommonUtil.nullCheck(defaults.getIsGraceWrap()));
				}
			}
			if (CommonUtil.nullCheck(batchDto.getIsPaySheetPerTimecard()) == 0) {
				batchDto.setIsPaySheetPerTimecard(CommonUtil.nullCheck(details.getIsPaySheetPerTimecard()));
			}
		} else {
			BatchDto batchDtoDb = new BatchDto();
			Batch batch = commonDao.getEntityById(Batch.class, batchDto.getBatchId());
			BeanUtils.copyProperties(batch, batchDtoDb);

			batchDtoDb.setProjectId(batchDto.getProjectId());
			batchDtoDb.setProjectLocationId(batchDto.getProjectLocationId());
			batchDtoDb.setBatchDescription(batchDto.getBatchDescription());
			batchDtoDb.setWorkStartDate(batchDto.getWorkStartDate());
			batchDtoDb.setUpdateUser(batchDto.getUpdateUser());
			batchDtoDb.setIsPaySheetPerTimecard(CommonUtil.nullCheck(batchDto.getIsPaySheetPerTimecard()));
			batchDtoDb.setFileName(batchDto.getFileName());
			batchDtoDb.setFileFormat(batchDto.getFileFormat());
			batchDtoDb.setFileReferenceId(batchDto.getFileReferenceId());
			batchDtoDb.setWorkSheetName(batchDto.getWorkSheetName());
			batchDtoDb.setNotes(batchDto.getNotes());
			List<BatchDefaultDto> batchDefault = batchDao.getBatchDefaultList(batch.getBatchId());
			if (batchDefault != null) {
				batchDefault.stream().forEach(p -> p.setShootDate(p.getsDate()));
				batchDtoDb.setBatchDefaultDtoList(batchDefault);
			}

			BeanUtils.copyProperties(batchDtoDb, batchDto);
		}

		return batchDto;
	}

	@Override
	public String batchServiceValidations(BatchDto batchDto, String step) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, step, "Batch Screen Validations ", CommonUtil.nullCheck(batchDto.getUpdateUser()) == 0 ? null : batchDto.getUpdateUser().toString());
		Map<String, Object> clientDetails = new HashMap<String, Object>();
		Map<String, Object> projectDetails = new HashMap<String, Object>();
		DateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
		formatter.setLenient(false);
		Boolean isExisting = false;
		Integer isExternalUser = 0;
		Integer isActive = null;
		String sow = null;

		BatchStatus[] batchstatus = BatchStatus.values();
		for (BatchStatus bStatus : batchstatus) {
			if (bStatus.getStatus().equalsIgnoreCase("".equalsIgnoreCase(CommonUtil.nullCheck(batchDto.getBatchStatus())) ? "Open" : batchDto.getBatchStatus())) {
				isExisting = true;
				break;
			}
		}
		if (!isExisting) {
			return "Invalid Batch Status";
		}

		if (CommonUtil.nullCheck(batchDto.getProjectId()) == 0
				|| ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getSource()))
				|| (CommonUtil.nullCheck(batchDto.getUpdateUser()) == 0 && !getSourceByValue(13).equalsIgnoreCase(CommonUtil.nullCheck(batchDto.getSource())))){
			return CommonUtil.invalidParams.getMessage();
		}

		if(CommonUtil.nullCheck(batchDto.getUpdateUser()) != 0){
			isExternalUser = CommonUtil.nullCheck(userService.isExternalUser(batchDto.getUpdateUser(), batchDto.getClientId(), batchDto.getProjectId()));
		}

		projectDetails = projectDao.checkProjectId(batchDto.getProjectId());
		if (projectDetails != null) {
			isActive = (Integer) projectDetails.get("isActive");
			sow = (String) projectDetails.get("timecardSow");
		}

		if (CapsPayOneSource.equalsIgnoreCase(batchDto.getSource())) {
			if ((CommonUtil.nullCheck(batchDto.getBatchDescription()).isEmpty() && !BatchStatus.Unclaimed.getStatus().equalsIgnoreCase(CommonUtil.nullCheck(batchDto.getBatchStatus())))
					|| CommonUtil.nullCheck(batchDto.getProjectLocationId()) == 0
					|| CommonUtil.nullCheck(batchDto.getWorkStartDate()).isEmpty()) {
				return CommonUtil.invalidParams.getMessage();
			}
			if (isExternalUser == 0) {
				return "Invalid User";
			}
			if (CommonUtil.nullCheck(batchDto.getBatchDescription()).length() > 255) {
				return "Description can accept up to 255 characters";
			}
			List<ProjectLocationComboDto> projectLocationComboDto = projectLocationService.getProjectLocationComboList(batchDto.getProjectId(), batchDto.getIsExternalUser()).stream()
					.filter(e -> e.getProjectLocationId().equals(batchDto.getProjectLocationId())).collect(Collectors.toList());

			if (projectLocationComboDto.isEmpty()) {
				return "Invalid Project Location ";
			} else {
				Integer locationId = projectLocationComboDto.get(0).getLocationId();
				batchDto.setLocationId(locationId);
			}
			if (batchDto.getWorkStartDate() != null && batchDto.getWorkStartDate() != ApplicationConstants.EMPTY_STRING) {
				Date workStartDate = null;
				String inputDateWorkStartDate = CommonUtil.nullCheck(batchDto.getWorkStartDate());
				try {
					workStartDate = formatter.parse(inputDateWorkStartDate);
				} catch (ParseException e) {
					return "Invalid Work Start Date";
				}

				if (("SUNONLY").equals(CommonUtil.nullCheck(sow)) && workStartDate.getDay() != 0) {
					return "Work Start Date should only be on SUNDAY";
				} else if (("MONONLY").equals(CommonUtil.nullCheck(sow)) && workStartDate.getDay() != 1) {
					return "Work Start Date should only be on MONDAY";
				}
			}

		} else {
			if (CommonUtil.nullCheck(batchDto.getUpdateUser()) != 0 && isExternalUser == 1) {
				return "Invalid User";
			}
			if (EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getFileName()))) {
				return "Invalid File Name.";
			}
			if (EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getFileFormat()))) {
				return "Invalid File Format.";
			} else if(!".xls".equalsIgnoreCase(batchDto.getFileFormat()) && !".xlsm".equalsIgnoreCase(batchDto.getFileFormat())
					&& !".xlsx".equalsIgnoreCase(batchDto.getFileFormat()) && !".csv".equalsIgnoreCase(batchDto.getFileFormat())) {
				return "Invalid File Format. Only CSV, XLS, XLSM and XLSX are allowed.";
			}
			if (EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getPayrollSource())) && CommonUtil.nullCheck(batchDto.getPayrollSourceId()) == 0) {
				return "Invalid Payroll Source";
			}
			if (EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getArrivalMethod())) && CommonUtil.nullCheck(batchDto.getArrivalMethodId()) == 0) {
				return "Invalid Arrival Method";
			}
			if (EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getArrivalDate())) || batchDto.getArrivalDate().length() > 10) {
				return "Invalid Arrival Date";
			}
			if (EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getArrivalTime()))) {
				return "Invalid Arrival Time";
			}
			if (EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getBatchType()))) {
				return "Invalid Batch Type";
			}
			if (batchDto.getIsInternalUse() == null) {
				return "Invalid Internal Use";
			}
		}

		if (!EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getFirstEarnedDate())) && !EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getLastEarnedDate()))) {
			Date first = null;
			Date last = null;

			try {
				first = formatter.parse(batchDto.getFirstEarnedDate());
				last = formatter.parse(batchDto.getLastEarnedDate());
			} catch (ParseException e) {
				return "Invalid First/Last Date format";
			}
			if (first.after(last)) {
				return "First Earned Date should be before or same as Last Earned Date";
			}
		}

		if (!EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getArrivalDate()))) {
			try {
				formatter.parse(batchDto.getArrivalDate());
			} catch (ParseException e) {
				return "Invalid Arrival Date";
			}
			LocalDate priorDays = LocalDate.now().minusDays(10);
			LocalDate date = LocalDate.parse(batchDto.getArrivalDate());
			if(date.isBefore(priorDays)) {
				return "Arrival Date cannot be more than 10 days prior of current date.";
			}
		}
		if (!EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getArrivalTime()))) {
			String[] time = batchDto.getArrivalTime().split(":");
			if (time.length != 2) {
				return "Invalid Arrival Time";
			}
			if (Integer.parseInt(CommonUtil.nullCheck(time[0])) > 23 || Integer.parseInt(CommonUtil.nullCheck(time[1])) > 59) {
				return "Invalid Arrival Time";
			}
		}

		if (!EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getArrivalDate())) && !EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getArrivalTime()))) {
			DateFormat format = new SimpleDateFormat("yyyy-MM-dd HH:mm");
			String arrivalDateTimeString = batchDto.getArrivalDate() + " " + batchDto.getArrivalTime();
			Date arrivalDateTime = null;
			try {
				arrivalDateTime = format.parse(arrivalDateTimeString);
			} catch (ParseException e) {
				return "Invalid Arrival Date/Time";
			}
			if (arrivalDateTime.after(new Date())) {
				return "Arrival Date/Time should not be greater than current date/time";
			}
		}
		if(!EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getDirectDepositDate()))){
			try {
				formatter.parse(batchDto.getDirectDepositDate());
			} catch (ParseException e) {
				return "Invalid Direct Deposit Date";
			}

			LocalDate today = LocalDate.now();
			LocalDate clientDate = LocalDate.parse(batchDto.getDirectDepositDate(), FORMATTER);

			LocalDate finalDepositDate;
			batchDto.setClientReqCheckPrintedDate(batchDto.getDirectDepositDate());
			if (clientDate.isBefore(today) || clientDate.isEqual(today)) {
				batchDto.setCheckPrintDate(today.format(FORMATTER));
				String clietCheckPrintDatemsg =  "The entered Client Requested Deposit Date is in the past. "
						+ "The system has defaulted the Check Print Date to today. "
						+ "Please contact the client to confirm the correct deposit date.";

				batchDto.setWarnings(clietCheckPrintDatemsg);
			} else {
				switch (clientDate.getDayOfWeek()) {
					case SATURDAY:
					case SUNDAY:
						finalDepositDate = clientDate.with(DayOfWeek.THURSDAY);
						break;
					case MONDAY:
						finalDepositDate = clientDate.minusDays(3); // Friday
						break;
					case TUESDAY:
						finalDepositDate = clientDate.minusDays(1); // Monday
						break;
					default:
						finalDepositDate = clientDate.minusDays(1); // previous day (Wed–Fri case)
				}
				batchDto.setCheckPrintDate(finalDepositDate.format(FORMATTER));
			}
		}

		if (CommonUtil.nullCheck(isActive) == 0) {
			return "Invalid Project";
		}

		if (!SourceUtil.checkSource(batchDto.getSource())) {
			return "Invalid Source";
		}
		if (CommonUtil.nullCheck(batchDto.getBatchId()) != 0) {
			Batch batch = commonDao.getEntityById(Batch.class, batchDto.getBatchId());
			if (batch == null) {
				return "Batch not found";
			} else {
				if (CommonUtil.nullCheck(batch.getDeleted()) == 1)
					return "Batch not found";

				if (batchDto.getProjectId().compareTo(CommonUtil.nullCheck(batch.getProjectId())) != 0)
					return "Batch does not belong to the given project";
			}
		}

		if (CommonUtil.nullCheck(batchDto.getWorkStartDate()).length() == 10) {
			LocalDate currentDate = LocalDate.now();
			LocalDate currentDateMinus6Months = currentDate.minusMonths(6);
			LocalDate currentDateMaxus6Months = currentDate.minusMonths(-6);
			LocalDate date1 = LocalDate.parse(batchDto.getWorkStartDate());
			if (date1.isBefore(currentDateMinus6Months) || date1.isAfter(currentDateMaxus6Months)) {
				batchDto.setWarnings(" Work Start Date is 6 months before/after the current date. Please verify.");
			}
		}

		List<BatchDefaultDto> batchDefaultDtoList = batchDto.getBatchDefaultDtoList();
		if (batchDefaultDtoList != null) {
			if (batchDefaultDtoList.size() > 10) {
				return "Only 10 Shoot days are allowed";
			} else if (!batchDefaultDtoList.isEmpty()) {
				for (BatchDefaultDto defaults : batchDefaultDtoList) {
					if (CommonUtil.nullCheck(defaults.getShootDate()).isEmpty()) {
						return "You must select a Shoot Date for each shoot day";
					}
					Date date = null;
					String inputDate = CommonUtil.nullCheck(defaults.getShootDate());
					try {

						date = formatter.parse(inputDate);
					} catch (ParseException e) {
						return "Invalid Shoot Date";
					}
					if (CommonUtil.nullCheck(defaults.getWorkZone()).isEmpty()) {
						return "You must select a Work Zone for each shoot days";
					}
					List<String> WorkZoneList = batchDao.validateContractType(batchDto.getProjectId()).stream()
							.filter(e -> e.equalsIgnoreCase(defaults.getWorkZone())).collect(Collectors.toList());
					if (WorkZoneList != null && WorkZoneList.isEmpty()) {
						return "Invalid work zone.";
					}
					if ((CommonUtil.nullCheck(defaults.getIsNdbFlag()) == 1 && CommonUtil.nullCheck(defaults.getCrewCallTime()).floatValue() <= 0.0)) {
						return "You must enter a Crew Call Time if there is an NDB on a shoot day";
					}
				}
			}
		}
		return ApplicationConstants.EMPTY_STRING;
	}
	
	@Override
	public String validateDeleteTimecard(Long batchId, List<Long> timecardHeaderIds) throws Exception {
		StringBuilder timecards = new StringBuilder();

		for (int i = 0; i < timecardHeaderIds.size(); i++) {
			timecards.append(i == 0 ? timecardHeaderIds.get(i) : ", ".concat(timecardHeaderIds.get(i).toString()) );
		}
		Integer count = timecardDao.getTimecardCountByTimecardHeaderId(batchId, timecards.toString());
		if (count != timecardHeaderIds.size()) {
			return "No's of timecard is not matching";
		}
		String batchStatus = null;
		batchStatus = batchDao.getBatchStatus(batchId);
		return "".equalsIgnoreCase(CommonUtil.nullCheck(batchStatus)) ? "Batch not found" : batchStatus;
	}

	@Override
	public String getBatchStatusByBatchId(Long batchId){
		String batchStatus = batchDao.getBatchStatus(batchId);
		return CommonUtil.nullCheck(batchStatus);
	}

	@Override
	public String updateBatchValidation(Long batchId,String batchStatus) {
		List<Map<String, Object>> details = new ArrayList<>();
		details = batchDao.updateBatchValidation(batchId);
		if(!details.isEmpty()){
			for(Map<String, Object> detail : details) {
				if (!CommonUtil.isNullOrEmpty(detail)) {
					String status = (String) detail.get("batchStatus");
					BigDecimal totalGross = (BigDecimal) detail.get("totalGross");
					Long timecardHedaerId = (Long) detail.get("timecardHeaderId");
					if (CommonUtil.nullCheck(timecardHedaerId) == 0) {
						return "No timecard found under this batch, please save and compute timecard before submit to CAPS.";
					} else if (BigDecimal.ZERO.setScale(2).equals(CommonUtil.nullCheck(totalGross))) {
						return "There are timecards with zero gross, please compute before submit batch to CAPS.";
					} else if ("Complete".equalsIgnoreCase(CommonUtil.nullCheck(batchStatus)) && !"Open".equalsIgnoreCase(CommonUtil.nullCheck(status))) {
						return "Batch is not in open status.";
					} else if ("Submit".equalsIgnoreCase(CommonUtil.nullCheck(batchStatus)) && (!"Open".equalsIgnoreCase(CommonUtil.nullCheck(status)) && !"Completed".equalsIgnoreCase(CommonUtil.nullCheck(status)))) {
						return "Batch is not in open or completed status.";
					}else if("ReOpen".equalsIgnoreCase(CommonUtil.nullCheck(batchStatus)) && !"Completed".equalsIgnoreCase(CommonUtil.nullCheck(status))) {
						return "Batch is not in completed status.";
					}
				}
			}
		}else{
			return ApplicationConstants.BatchING_Not_Exist;
		}
		return "";
	}

	@Override
	public String deleteBatch(Long batchId, Integer updateUser) throws Exception {
		Map<String, Object> updateBatchValidation = new HashMap<>();
		updateBatchValidation = batchDao.deleteBatchValidation(batchId);

		if (updateBatchValidation == null) {
			return "Invalid batch";
		}

		String batchStaus = updateBatchValidation.get("batchStatus").toString();
		Long timecardHeaderId = updateBatchValidation.get("timecardHeaderId") == null ? null : Long.parseLong(updateBatchValidation.get("timecardHeaderId").toString());

		if (CommonUtil.nullCheck(timecardHeaderId) != 0) {
			return "Batch is in use";
		}

		if (!BatchStatus.Open.toString().equalsIgnoreCase(batchStaus)) {
			return "Batch is not in open status";
		}
		Batch batch = getEntityById(Batch.class, batchId);
		batch.setDeleted(1);
		batch.setUpdateCount(batch.getUpdateCount() + 1);
		batch.setUpdateUser(updateUser);
		batch.setUpdateDatetime(new Date());

		batchDao.saveOrUpdateBatch(batch);
		return "Success";
	}

	@Override
	public List<BatchGrossDefaultHeaderDto> getBatchGrossDefaultList(Long batchId) {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "Get Batch Defaults", "BatchServiceImpl -> getBatchGrossDefaultList "+batchId ,null);
		List<Map<String, Object>> details = new ArrayList<>();
		try {
			List<BatchGrossDefaultHeaderDto> batchGrossDefaultHeaderList = batchDao.getBatchGrossDefaultList(batchId);
			return batchGrossDefaultHeaderList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public BatchGrossDefaultDetailDto saveOrUpdateBatchGrossHeader(BatchGrossDefaultDetailDto batchGrossDefaultDetailDto) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "saveOrUpdateBatchGrossHeader", "BatchServiceImpl -> saveOrUpdateBatchGrossHeader "+"","");
		Batch batch = new Batch();
		batch = getEntityById(Batch.class, batchGrossDefaultDetailDto.getBatchId());
		batch.setWorkStartDate(batchGrossDefaultDetailDto.getWorkStartDate());
		batch.setIsExcludeWeekends(batchGrossDefaultDetailDto.getIsExcludeWeekends());
		batch.setIsCombineToOneLine(batchGrossDefaultDetailDto.getIsCombinedToOneLine());
		batchDao.saveOrUpdateBatch(batch);
		batchEventProducerFPSProxy.sendEvent(new BatchEventDto(batch.getBatchId()), ActionType.UPDATE);
		for (BatchGrossDefaultsDto batchGrossDefaultsDto : batchGrossDefaultDetailDto.getBatchGrossDefaults()) {
			BatchGrossDefaults batchGrossDefaults = new BatchGrossDefaults();
			BeanUtils.copyProperties(batchGrossDefaultsDto, batchGrossDefaults);
			batchDao.saveOrUpdateBatchGrossDefaults(batchGrossDefaults);
		}
		return batchGrossDefaultDetailDto;
	}

	@Override
	public List<BatchGrossDefaultsDto> saveOrUpdateBatchDefaultDetail(List<BatchGrossDefaultsDto> batchGrossDefaultsDto) throws Exception {
		BatchGrossDefaults batchGrossDefaults = new BatchGrossDefaults();
		Batch batch = new Batch();
		batch = getEntityById(Batch.class, batchGrossDefaultsDto.get(0).getBatchId());
		batch.setWorkStartDate(batchGrossDefaultsDto.get(0).getBatchWorkStartDate());
		batch.setWorkEndDate(batchGrossDefaultsDto.get(0).getBatchWorkEndDate());
		batch.setIsExcludeWeekends(batchGrossDefaultsDto.get(0).getIsExcludeWeekends());
		batch.setIsCombineToOneLine(batchGrossDefaultsDto.get(0).getIsCombinedToOneLine());
		batchDao.saveOrUpdateBatch(batch);
		batchEventProducerFPSProxy.sendEvent(new BatchEventDto(batch.getBatchId()), ActionType.UPDATE);
		Integer isbatchHasDefaults = batchDao.isbatchHasDefaults(batchGrossDefaultsDto.get(0).getBatchId());

		for(int i=0;i<batchGrossDefaultsDto.size();i++){
				batchGrossDefaults.setBatchId(batchGrossDefaultsDto.get(i).getBatchId());
				batchGrossDefaults.setProjectLocationId(batchGrossDefaultsDto.get(i).getProjectLocationId());
				batchGrossDefaults.setBatchWorkStartDate(batchGrossDefaultsDto.get(i).getWorkStartDate());
				batchGrossDefaults.setBatchWorkEndDate(batchGrossDefaultsDto.get(i).getWorkEndDate());
				batchGrossDefaults.setPaymentTypeId(batchGrossDefaultsDto.get(i).getPaymentTypeId());
				batchGrossDefaults.setGrossAmount(batchGrossDefaultsDto.get(i).getAmount());
				batchGrossDefaults.setGrossUnits(batchGrossDefaultsDto.get(i).getUnits());
				batchGrossDefaults.setIsDeleted(0);
				batchGrossDefaults.setUpdateUser(batchGrossDefaultsDto.get(i).getUpdatedBy());
				batchGrossDefaults.setIsHomeState(CommonUtil.nullCheck(batchGrossDefaultsDto.get(i).getIsHomeState()));
				batchGrossDefaults.setIdentifier(batchGrossDefaultsDto.get(i).getIdentifier());
				batchGrossDefaults.setColumnIdentifier(batchGrossDefaultsDto.get(i).getColumnIdentifier());
                batchGrossDefaults.setUpdatedOn(new Date());
				batchGrossDefaultsDto.get(i).setUpdatedOn(new Date());
				batchGrossDefaultsDto.get(i).setUpdatedUserName(batchGrossDefaultsDto.get(i).getUpdatedUserName());

            batchDao.saveOrUpdateBatchGrossDefaults(batchGrossDefaults);
		}

		return batchGrossDefaultsDto;
	}

	@Override
	public List<BatchGrossDefaultsDto> deleteBatchGrossDefaults(List<BatchGrossDefaultsDto> batchGrossDefaultsDto) throws Exception {
		BatchGrossDefaults batchGrossDefaults = new BatchGrossDefaults();
		SimpleDateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
			for (int i = 0; i < batchGrossDefaultsDto.size(); i++) {
				batchDao.deleteBatchGrossDefaults(batchGrossDefaultsDto.get(i).getIdentifier(), batchGrossDefaultsDto.get(0).getBatchId(),CommonUtil.nullCheck(batchGrossDefaultsDto.get(0).getIsDeleteAll()),batchGrossDefaultsDto.get(0).getUpdatedBy());
				if(CommonUtil.nullCheck(batchGrossDefaultsDto.get(0).getIsDeleteAll()) != 0 && batchGrossDefaultsDto.get(0).getIsDeleteAll() == 1){
					Batch batch = new Batch();
					batch = getEntityById(Batch.class, batchGrossDefaultsDto.get(0).getBatchId());
					batch.setWorkEndDate(null);
					batch.setIsCombineToOneLine(0);
					batch.setIsExcludeWeekends(0);
					batchDao.saveOrUpdateBatch(batch);
					batchEventProducerFPSProxy.sendEvent(new BatchEventDto(batch.getBatchId()), ActionType.UPDATE);
					break;
				}
			}
		return batchGrossDefaultsDto;
	}

	@Override
	@Transactional
	public JSONObject uploadToFMSPayrollBackupTemplate(BatchFileUploadDto batchFileUploadDto ) throws Exception {
		JSONObject jsonVo = new JSONObject();
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		String params= StringEscapeUtils.escapeHtml4(batchFileUploadDto.getBatchId()+"");
		String jobType=StringEscapeUtils.escapeHtml4("PRBKP");
		Integer isWhiteListed =batchDao.isProjectWhiteListed(batchFileUploadDto.getProjectId());
		try {
			Integer fileInputId;
			if(batchFileUploadDto.isFMSUpload() == true){
				commonDao.saveAPILog(methodName, "File upload to FMS", batchFileUploadDto.getBatchId()+" FMS upload request. File Name is "+batchFileUploadDto.getFile().getOriginalFilename(),batchFileUploadDto.getCreatedBy()+"");
				fileInputId = timecardDao.getFileInputIdByFileName(batchFileUploadDto.getFile().getOriginalFilename().endsWith(".pdf")? batchFileUploadDto.getFile().getOriginalFilename().substring(0,batchFileUploadDto.getFile().getOriginalFilename().length()-4) :batchFileUploadDto.getFile().getOriginalFilename());
			}else {
				commonDao.saveAPILog(methodName, "File upload to FMS", batchFileUploadDto.getBatchId()+" Batch upload request. File Name is "+batchFileUploadDto.getFile().getOriginalFilename(),batchFileUploadDto.getCreatedBy()+"");
				fileInputId = timecardDao.uploadReviewTimecardFile(batchFileUploadDto.getFileName(), batchFileUploadDto.getBatchId(), batchFileUploadDto.getCreatedBy()
						, ReviewFileUploadUtilEnum.payrollInputType3.getStatus(), FileStatusEnum.Batch.getStatus()
						, FileStatusEnum.FileUploadInitiated.getStatus(), ApplicationConstants.EMPTY_STRING);
			}
			commonDao.saveAPILog(methodName, "File upload to FMS", batchFileUploadDto.getBatchId()+" File Input Id is "+fileInputId, batchFileUploadDto.getCreatedBy()+"");
			UploadBatchFMSDto uploadBatchFMSDto= commonService.getBatchFileMetaData(batchFileUploadDto.getBatchId());
			AuthResponse ar= commoncontroller.fmsAuthentication(jobType);
			if (ar == null) {
				commonDao.saveScheduleJobLog("", jobType, "FMS Authentication failed");
				throw new AuthenticationException();
			}
			String token= URLEncoder.encode(ar.getAccessToken());
			automationTimecardService.updatedReviewLogByFileName(batchFileUploadDto.getFileName(), FileStatusEnum.Completed_Auth.getStatus(), batchFileUploadDto.getBatchId(), batchFileUploadDto.getCreatedBy());
			FileDataVO fileDataVO = new FileDataVO();
			MetadataResponseVO getTenantMetadata=null;
			getTenantMetadata=commoncontroller.getTenantMetadata(token,environment.getProperty("PRBKP_TEMPLATE_ID"),jobType,params);
			Map<String,Object> md=new HashMap<String, Object>();
			md=commoncontroller.prepareMetaDataForuploadBatchFileToFMS(uploadBatchFMSDto,jobType,params);
			String metadataStr = this.commoncontroller.prepareMetadata(getTenantMetadata, md,jobType,params);
			fileDataVO.setMetadata(metadataStr);
			automationTimecardService.updatedReviewLogByFileName(batchFileUploadDto.getFileName(), FileStatusEnum.Prepared_METADATA.getStatus(), batchFileUploadDto.getBatchId() ,batchFileUploadDto.getCreatedBy());

			FMSUploadUtilVO fMSUploadUtilVO;
			ResponseVO responseVO = null;
			if(isWhiteListed==null){
				fileDataVO.setTemplateId(environment.getProperty("SDE_TEMPLATE_ID"));
				jobType="SDE";
			}else{
				fileDataVO.setTemplateId(environment.getProperty("PRBKP_TEMPLATE_ID"));
			}
			fileDataVO.setFileName(batchFileUploadDto.getFileName());
			fileDataVO.setProjectId(uploadBatchFMSDto.getProjectId());
			fileDataVO.setBatchId(uploadBatchFMSDto.getBatch());
			fileDataVO.setClientOrganizationId(uploadBatchFMSDto.getClientOrgId());
			fileDataVO.setDestinationSourceId(0);
			fileDataVO.setProjectName(StringEscapeUtils.escapeHtml4(uploadBatchFMSDto.getProjectName()));
			fileDataVO.setClientName(StringEscapeUtils.escapeHtml4(uploadBatchFMSDto.getClientName()));
			fileDataVO.setClientId(uploadBatchFMSDto.getClientId());
			fileDataVO.setProjectOrganizationId(uploadBatchFMSDto.getProjectOrgId());
			fileDataVO.setDefaultOrganizationId(String.valueOf(uploadBatchFMSDto.getProjectOrgId()));
			fileDataVO.setDefaultOrganizationId(fileDataVO.getProjectOrganizationId()+"");

			fileDataVO.setIsClientRequest(true);
			fileDataVO.setIsProjectRequest(true);
			fileDataVO.setCreatedBy(batchFileUploadDto.getUpdateUser());
			fileDataVO.setToken(token);
			GeneratePreSignedURLResponseVO getPreSignedURLResponseVO = this.commoncontroller.uploadStep1API(token, "SDE".equals(jobType)?"SDE": StringEscapeUtils.escapeHtml4("payRollBackUPUpload"),jobType,params);
			fileDataVO.setFileRefId(getPreSignedURLResponseVO.getFileKey());
			ObjectMapper objectMapper = new ObjectMapper();
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			boolean status = this.commoncontroller.uploadMultiPartByteFileToS3(getPreSignedURLResponseVO, batchFileUploadDto.getFile(), fileDataVO,jobType,params);
			if(status) {
				automationTimecardService.updatedReviewLogByFileName(batchFileUploadDto.getFileName(), FileStatusEnum.Started.getStatus(), batchFileUploadDto.getBatchId(), batchFileUploadDto.getCreatedBy());
				fMSUploadUtilVO= this.commoncontroller.saveFileDetailsToFMS(fileDataVO,jobType,params);
				HttpResponse httpResponse =  HttpClientUtil.postAPI(fMSUploadUtilVO.getURL(), fMSUploadUtilVO.getBody(), fMSUploadUtilVO.getHeaders());
				if(httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
					automationTimecardService.updatedReviewLogByFileName(batchFileUploadDto.getFileName(), FileStatusEnum.Completed.getStatus(), batchFileUploadDto.getBatchId(), batchFileUploadDto.getCreatedBy());
					responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
					String refId = String.valueOf(responseVO.getResult());
					automationTimecardService.updatedReviewLogByFileName(batchFileUploadDto.getFileName(), FileStatusEnum.File_uploaded_To_FMS.getStatus(), batchFileUploadDto.getBatchId(), batchFileUploadDto.getCreatedBy());
					updateFileRefIdByFileInputId(fileInputId,refId,batchFileUploadDto.getCreatedBy());
					commonDao.saveAPILog(methodName, "File upload to FMS", batchFileUploadDto.getBatchId()+"payrollBackUp uploaded to S3 and details updated to FMS successfully with the reference Id: "+ refId ,null);
					jsonVo.put("status", "Success" );
					jsonVo.put("msg", "Files uploaded successfully for BatchId " + batchFileUploadDto.getBatchId());
				}else{
					commonDao.saveAPILog(methodName, "File upload to FMS", "Error occured for batch "+params+" :"+httpResponse.getStatusLine().getStatusCode(),batchFileUploadDto.getCreatedBy()+"");
				}
			}
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "File upload to FMS", "Error occured for batch "+params+" :"+ ExceptionUtils.getStackTrace(e),batchFileUploadDto.getCreatedBy()+"");
			jsonVo.put("status", "Error");
			jsonVo.put("msg", e.getMessage());
			timecardDao.uploadReviewTimecardFile(batchFileUploadDto.getFileName() ,batchFileUploadDto.getBatchId(), batchFileUploadDto.getCreatedBy()
					, ReviewFileUploadUtilEnum.payrollInputType3.getStatus(), FileStatusEnum.Batch.getStatus()
					, FileStatusEnum.FileUploadInitiated.getStatus(),e.getMessage());
			//file.delete();
			SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
			Date date = new Date();
			ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
			String serverEnvironment = resource.getString("serverEnvironment");
			String environmentName = "";
			if (!"PROD".equals(serverEnvironment)) {
				environmentName = serverEnvironment;
			}
			//logger.info("environmentName : " + environmentName);
			String subject = "Errored: Batch File Upload to FMS - " + environmentName + "" + format.format(date);
			emailService.sendEmail(environment.getProperty("CAPSPAY_DEV_EMAIL"), null, subject,
					"Batch ("+params+") file upload failed due to Error : " + e.getLocalizedMessage()+e.getMessage());
			throw new Exception("Error while uploading file for "+ batchFileUploadDto.getBatchId()+"\n"+e.getMessage());
		}
		return jsonVo;
	}

	@Override
	public void updatePaidGrossForTimecards(List<TimecardPaidGrossHeaderDto> timecardPaidGrossHeaderDtos) throws Exception {
		if (!timecardPaidGrossHeaderDtos.isEmpty()) {
			commonDao.saveAPILog("updatePaidGrossForTimecards", "Update Timecard from batch default", "Timecards Paid gross update for the Batch "+timecardPaidGrossHeaderDtos.get(0).getBatchId(),timecardPaidGrossHeaderDtos.get(0).getUpdateUser()+"");
			for (TimecardPaidGrossHeaderDto timecardPaidGrossHeaderIter : timecardPaidGrossHeaderDtos) {
				timecardPaidGrossHeaderIter.setUpdateCount(1);
				hourTimecardController.updateTimeCardPaidGrosses(timecardPaidGrossHeaderIter, false);
			}
		}
	}

    @Override
    public List<TimecardPaidGrossHeaderDto> checkForExistingTimecards(Long batchId) throws Exception {
		commonDao.saveAPILog("checkForExistingTimecards", "Check for Existing Timecards for a Batch", "Timecards Paid gross update for the Batch "+ batchId,"");
        List<TimecardPaidGrossHeaderDto> timecardPaidGrossHeaderDtos = batchDao.checkForExistingTimecards(batchId);
		for(TimecardPaidGrossHeaderDto timecardPaidGrossHeaderDto : timecardPaidGrossHeaderDtos){
			TimecardHeader timecardHeader = getEntityById(TimecardHeader.class, timecardPaidGrossHeaderDto.getTimecardHeaderId());
			timecardHeader.setIsBatchDefault(1);
			timecardDao.saveOrUpdateTimecardHeader(timecardHeader);
		}
        return timecardPaidGrossHeaderDtos;
    }

	@Override
	public Map<String,Object> getBatchDetailsByBatchId(Long batchId)throws Exception{

		List<Map<String, Object>> batchDetailsList = batchDao.getBatchDetailsByBatchId(batchId, 1);
		if(batchDetailsList == null || batchDetailsList.isEmpty())
			return null;

		List<Map<String, Object>> batchDefaultDetailsList = batchDao.getBatchDetailsByBatchId(batchId, 2);

		if(batchDefaultDetailsList != null && !batchDefaultDetailsList.isEmpty()){
			batchDefaultDetailsList.forEach(map -> {
				map.computeIfPresent("isNdbFlag", (k, v) -> (boolean) v ? 1 : 0);
				map.computeIfPresent("isWalkingMeal", (k, v) -> (boolean) v ? 1 : 0);
				map.computeIfPresent("isGraceMeal1", (k, v) -> (boolean) v ? 1 : 0);
				map.computeIfPresent("isGraceMeal2", (k, v) -> (boolean) v ? 1 : 0);
				map.computeIfPresent("isGraceWrap", (k, v) -> (boolean) v ? 1 : 0);
			});
		}

		Map<String,Object> batchDetailsMap = batchDetailsList.get(0);
		batchDetailsMap.put("batchDefaultDetails", (batchDefaultDetailsList == null || batchDefaultDetailsList.isEmpty()) ? null : batchDefaultDetailsList);

		Integer ingestedCount = MappingUtils.safeInteger(
				payrollInputDao.getIngestedTimecardCountByBatchId(batchId));

		Integer distinctCount = MappingUtils.safeInteger(
				payrollInputDao.getDistinctIngestedTimecardCountByBatchId(batchId));

		if (distinctCount > 0 && distinctCount != ingestedCount) {
			logger.warn("Duplicate timecards detected for batchId={}. ingestedCount={}, distinctCount={}",
					batchId, ingestedCount, distinctCount);
		}

		int finalCount = (distinctCount > 0) ? distinctCount : ingestedCount;

		batchDetailsMap.put("ingestedTimecardCount", finalCount);

		return batchDetailsMap;
	}

	@Override
	public Integer getIsTimecardsAvailable(Long batchId) throws Exception {
		return batchDao.getIsTimecardsAvailable(batchId);
	}

	@Override
	public List<Map<String, Object>> getFilesUploadedToFMS(Long batchId) throws Exception {
		try {
			return batchDao.getFilesUploadedToFMS(batchId);
		} catch (Exception e) {
			throw e;
		}
	}

	@Override
	public List<ArrivalMethodDto> getArrivalMethodComboList() throws Exception {
		logger.info("BatchServiceImpl -> getArrivalMethodComboList");
		try {
			List<ArrivalMethodDto> arrivalMethodDtoList = batchDao.getArrivalMethodComboList();
			return arrivalMethodDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<BatchDto> getBatchDefaultSetting(Integer projectId) throws Exception{
		List<BatchDto> batchDtoList = new ArrayList<>();
		batchDtoList = batchDao.getBatchDefaultSetting(projectId);
		return batchDtoList;
	}

	@Override
	public List<Map<String, Object>> getOfficeId(Integer clientId, String email) throws Exception{
		List<Map<String, Object>> officeIdList = new ArrayList<>();
		List<Map<String, Object>> filterList = new ArrayList<>();
		officeIdList = batchDao.getOfficeId(clientId, email);
		if(officeIdList != null && !officeIdList.isEmpty()) {
			filterList = officeIdList.stream()
					.filter(map -> map.get("email") != null && CommonUtil.nullCheck(email).equalsIgnoreCase(map.get("email").toString())
							&&(map.get("clientId") == null ||( map.get("clientId") != null && CommonUtil.nullCheck(Integer.parseInt(map.get("clientId").toString())) == 0))
							&& (map.get("projectId") == null || (map.get("projectId") != null && CommonUtil.nullCheck(Integer.parseInt(map.get("projectId").toString())) == 0)))
					.collect(Collectors.toList());
			if(filterList != null && !filterList.isEmpty()) {
				return filterList;
			} else {
				filterList = officeIdList;
			}
		}
		return filterList;
	}

	public String calculateWorkStartDate(String firstEarnedDate, String SOW) {
		LocalDate firstEarned = LocalDate.parse(firstEarnedDate);
		LocalDate workStartDate;
		String date;
		DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");

		switch (SOW) {
			case "ANY":
				workStartDate = firstEarned;
				break;
			case "SUNPRIOR":
				workStartDate = firstEarned.minusDays(firstEarned.getDayOfWeek().getValue() % 7);
				break;
			case "SUNONLY":
				workStartDate = firstEarned.minusDays(firstEarned.getDayOfWeek().getValue() % 7);
				break;
			case "MONONLY":
				workStartDate = firstEarned.minusDays((firstEarned.getDayOfWeek().getValue() + 6) % 7);
				break;
			default:
				throw new IllegalArgumentException("Invalid SOW value");
		}
		date =  workStartDate.format(formatter);
		return date;
	}

	public String calculateWorkEndingDate(String workStartDate, String lastEarnedDate) {
		LocalDate workStart = LocalDate.parse(workStartDate);
		LocalDate lastEarned = LocalDate.parse(lastEarnedDate);
		DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MM/dd/yy");

		DayOfWeek workStartDay = workStart.getDayOfWeek();
		DayOfWeek lastEarnedDay = lastEarned.getDayOfWeek();

		// Calculate the difference in days to reach the next workStartDay from lastEarnedDate
		int daysToNextWorkStartDay = (workStartDay.getValue() - lastEarnedDay.getValue() - 1 + 7) % 7;

		// Calculate the work ending date
		LocalDate workEndingDate = lastEarned.plusDays(daysToNextWorkStartDay);

		return workEndingDate.format(formatter);
	}

	@Override
	public String calculateDueDate(String arrivalDate, String arrivalTime) {
		DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
		DateTimeFormatter timeFormatter = DateTimeFormatter.ofPattern("HH:mm");
		LocalDateTime dueDateTime;

		LocalDateTime arrivalDateTime = LocalDateTime.of(
				LocalDate.parse(arrivalDate, dateFormatter),
				LocalTime.parse(arrivalTime, timeFormatter)
		);

		// Adjust for the Arrival Date time  after Friday 6:00 PM to Monday 5:00 AM PST
		if (arrivalDateTime.getDayOfWeek() == DayOfWeek.SATURDAY ||
				arrivalDateTime.getDayOfWeek() == DayOfWeek.SUNDAY ||
				(arrivalDateTime.getDayOfWeek() == DayOfWeek.FRIDAY && arrivalDateTime.getHour() >= 18) ||
				(arrivalDateTime.getDayOfWeek() == DayOfWeek.MONDAY && arrivalDateTime.getHour() < 5)) {
			dueDateTime = arrivalDateTime.with(TemporalAdjusters.nextOrSame(DayOfWeek.TUESDAY)).withHour(5).withMinute(0);
		}else{
			dueDateTime = arrivalDateTime.plusHours(24);
		}

		// Adjust for the exclusion period from Friday 6:00 PM to Monday 5:00 AM PST
		if (dueDateTime.getDayOfWeek() == DayOfWeek.SATURDAY ||
				dueDateTime.getDayOfWeek() == DayOfWeek.SUNDAY ||
				(dueDateTime.getDayOfWeek() == DayOfWeek.FRIDAY && dueDateTime.getHour() >= 18) ||
				(dueDateTime.getDayOfWeek() == DayOfWeek.MONDAY && dueDateTime.getHour() < 5)) {

			// Find the upcoming Friday at 18:00
			LocalDateTime nextFriday18 = arrivalDateTime.with(TemporalAdjusters.nextOrSame(DayOfWeek.FRIDAY)).withHour(18).withMinute(0);

			// Calculate the hours before the exclusion period starts
			long minutesBeforeExclusion = Duration.between(arrivalDateTime, nextFriday18).toMinutes();
			if (minutesBeforeExclusion < 0) {
				dueDateTime = arrivalDateTime.with(TemporalAdjusters.next(DayOfWeek.TUESDAY)).withHour(5).withMinute(0);
			}
			// Calculate the remaining hours to reach 24 hours after the exclusion period
			long remainingMinutes = 1440 - minutesBeforeExclusion;

			// Move dueDateTime to Monday 5:00 AM PST and then add the remaining hours
			dueDateTime = arrivalDateTime.with(TemporalAdjusters.next(DayOfWeek.MONDAY)).withHour(5).withMinute(0).plusMinutes(remainingMinutes);
		}
		return dueDateTime.format(dateFormatter);
	}


	public String calculateCheckPrintDate(String directDepositDateStr) {
		DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
		LocalDate directDepositDate = LocalDate.parse(directDepositDateStr, formatter);
		DayOfWeek dayOfWeek = directDepositDate.getDayOfWeek();
		LocalDate checkPrintingDate;

		switch (dayOfWeek) {
			case MONDAY:
				checkPrintingDate = directDepositDate.minusDays(3); // Friday
				break;
			case SATURDAY:
				checkPrintingDate = directDepositDate.minusDays(2); // Thursday
				break;
			case SUNDAY:
				checkPrintingDate = directDepositDate.minusDays(3); // Thursday
				break;
			default:
				checkPrintingDate = directDepositDate.minusDays(1); // One day before
				break;
		}

		return checkPrintingDate.format(formatter);

	}

	@Override
	public List<Long> getBatchIdsByInvoiceGroupId(Long invoiceGroupId) throws Exception {
		return batchDao.getBatchIdsByInvoiceGroupId(invoiceGroupId);
	}

	@Override
	public void updateTaxFrequenciesForTimecards(Long batchId, String taxFrequency) throws Exception {
		Long isFinalized = projectDao.getBatchIsFinalized(batchId);
		if (isNullOrNonPositive(isFinalized)) {
			List<Integer> timecardHeaderIds = timecardService.getTimecardHeaderIdByBatchId(batchId);
			if (timecardHeaderIds.isEmpty()) {
				return;
			}
			for (Integer timecardHeaderId : timecardHeaderIds) {
				TimecardHeader timecardHeader = getEntityById(TimecardHeader.class, timecardHeaderId.longValue());
				if (timecardHeader.getTimecardTypeId() == 5) {
					if (timecardHeader != null) {
						timecardHeader.setPayFrequency(taxFrequency);
						timecardDao.saveOrUpdateTimecardHeader(timecardHeader);
					}
				}
			}
		}
	}

	@Override
	public Integer getMainCoordinatorOfficeId(Integer clientId) throws Exception{
		Integer officeId = batchDao.getMainCoordinatorOfficeId(clientId);
		return officeId;
	}

	@Override
	public void updateCheckPrintDate(List<Long> batchIds, String checkPrintDate, int fromBatch) throws Exception {
		if (fromBatch != 1) {
			for (Long batchId : batchIds) {
				Batch batch = getEntityById(Batch.class, batchId);
				batch.setCheckPrintDate(checkPrintDate);
				batchDao.saveOrUpdateBatch(batch);
			}
		} else {
			Long invoiceGroupId = batchDao.getInvoiceGroupIdByBatchId(batchIds.get(0));
			if (invoiceGroupId != null) {
			InvoiceGroup invoiceGroup = getEntityById(InvoiceGroup.class, invoiceGroupId);
				try {
					SimpleDateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
					Date date = formatter.parse(checkPrintDate);
					invoiceGroup.setCheckPrintDate(date);
					preInvoiceAuditDao.saveOrUpdateInvoiceGroup(invoiceGroup);
				} catch (ParseException e) {
					e.printStackTrace();
				}
			}
		}
	}

	@Override
	public Integer getIsStandardTimeData(Integer projectId) {
		return batchDao.getIsStandardTimeData(projectId);
	}

    @Override
    public Batch getBatchById(Long batchId) throws Exception {
        return batchDao.findById(batchId);
    }


	public static void validateClientRequestDate(String clientDateStr) {
		LocalDate today = LocalDate.now();
		LocalDate clientDate = LocalDate.parse(clientDateStr, FORMATTER);

		LocalDate finalDepositDate;
		String warning = null;

		if (clientDate.isBefore(today)) {
			// Case 1: Past date entered
			finalDepositDate = today;
			warning = "The entered Client Requested Deposit Date is in the past. "
					+ "The system has defaulted the Check Print Date to today. "
					+ "Please contact the client to confirm the correct deposit date.";
		} else {
			// Case 2: Valid or future date
			finalDepositDate = clientDate;

			// Adjust weekends -> Tuesday
			if (clientDate.getDayOfWeek() == DayOfWeek.SATURDAY) {
				finalDepositDate = clientDate.plusDays(3); // move to Tuesday
			} else if (clientDate.getDayOfWeek() == DayOfWeek.SUNDAY) {
				finalDepositDate = clientDate.plusDays(2); // move to Tuesday
			} else if (clientDate.isEqual(today)) {
				// Not allowed to be today, must be future
				finalDepositDate = today.plusDays(1);

				// If next day is weekend, push to Tuesday
				if (finalDepositDate.getDayOfWeek() == DayOfWeek.SATURDAY) {
					finalDepositDate = finalDepositDate.plusDays(3);
				} else if (finalDepositDate.getDayOfWeek() == DayOfWeek.SUNDAY) {
					finalDepositDate = finalDepositDate.plusDays(2);
				}
			}
		}

		System.out.println("Client Provided: " + clientDate);
		System.out.println("Final Deposit Date: " + finalDepositDate);
		if (warning != null) {
			System.out.println("⚠️ Warning: " + warning);
		}
		System.out.println("--------------------------------------------------");
	}

	@Override
	public MporOtApprovalStatusDto isLineProducerAndMpApproved(Integer projectId) {
		MporOtApprovalStatusDto mporOtApprovalStatusDto = batchDao.isLineProducerAndMpApproved(projectId);
		return mporOtApprovalStatusDto;
	}
}
