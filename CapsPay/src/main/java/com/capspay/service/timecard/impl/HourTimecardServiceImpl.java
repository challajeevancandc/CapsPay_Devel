package com.capspay.service.timecard.impl;

import com.capspay.Kafka.service.EorEmployeeMappingAuditService;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.common.NoteDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.ProjectEmployeeDao;
import com.capspay.dao.setup.ContractUnionDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.ExpenseDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dao.timecard.HtgCalculationDao;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.dto.combo.ContractUnionComboDto;
import com.capspay.dto.common.FileNotesErrorsWarningsDto;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.dto.eor.EorEmployeeDto;
import com.capspay.dto.htg.HtgStateMinimumWage;
import com.capspay.dto.projects.BatchDefaultsDto;
import com.capspay.dto.projects.BatchGrossDefaultHeaderDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.projects.ProjectLocationDto;
import com.capspay.dto.system.LocationDto;
import com.capspay.dto.timecard.*;
import com.capspay.model.batch.TaxOverride;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.common.ImportErrors;
import com.capspay.model.eor.TimecardMessage;
import com.capspay.model.projects.Batch;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.model.projects.ProjectEmployeeOccupation;
import com.capspay.model.setup.Contract;
import com.capspay.model.setup.ContractUnionSchedule;
import com.capspay.model.setup.PaymentType;
import com.capspay.model.timecard.TimecardDay;
import com.capspay.model.timecard.TimecardGross;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.common.FileNotesErrorsWarningsService;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.service.projects.ProjectLocationService;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.FILE_TYPE_EXCEL_IMPORTS;
import static com.capspay.utils.HtgConstants.HOMESTATE;
import com.capspay.utils.SourceUtil;
import com.capspay.utils.TimecardHeaderStatusUtils;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.*;
import java.util.stream.Collectors;
import org.apache.commons.lang.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service(value = "hourTimecardService")
@Transactional
public class HourTimecardServiceImpl extends ConcurrencyControllServiceUtility implements HourTimecardService {

	private static final Logger logger = LoggerFactory.getLogger(HourTimecardServiceImpl.class);

	@Autowired
	private HourTimecardDao hourTimecardDao;
	
	@Autowired
	TimecardMessageDao timecardMsgDao;
	
	@Autowired
	CrewTimecardDao crewTimecardDao;
	
	@Autowired
	CommonDao commonDao;
	
	@Autowired
	CrewTimecardService crewTimecardService;   
	
	@Autowired
	TimecardService timecardService;
	
	@Autowired
	TimecardDao timecardDao;

	@Autowired
	private HtgCalculationDao htgCalculationDao;
	@Autowired
	private BatchDao batchDao;
	@Autowired
	ContractUnionDao contractUnionDao;
	@Autowired
	private ProjectEmployeeDao projectEmployeeDao;

	@Autowired
	private ExpenseDao expensesDao;

	@Autowired
	private ProjectLocationService projectLocationService;

	@Autowired
	EorEmployeeDao eorEmployeeDao;

	@Autowired
	FileNotesErrorsWarningsService fileNotesErrorsWarningsService;

	@Autowired
	private NoteDao noteDao;

    @Autowired
    EorEmployeeService eorEmployeeService;

	@Autowired
	EorEmployeeMappingAuditService eorEmployeeMappingAuditService;

	Integer isProjectLocationCreated = 0;

	ProjectLocationDto projectLocationCreatedDto = new ProjectLocationDto();

	@Override
	public HourTimecardDto getEmployeeDetailsBySSN(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId) throws Exception {
		logger.info("HourTimecardServiceImpl -> getEmployeeDetailsBySSN");
		try {
			HourTimecardDto hourTimecardDto = new HourTimecardDto();
			BatchDefaultsDto batchDefaultsDto = new BatchDefaultsDto();
			List<HourTimecardDto> employeeDetails = new ArrayList<HourTimecardDto>();

			// Reading Employee details that match with SSN
			employeeDetails = hourTimecardDao.getEmployeeDetailsBySSN(eorId, clientId, projectId, batchId, ssn, eorEmployeeId, timecardHeaderId);
			Collections.reverse(employeeDetails);
			for (HourTimecardDto hourTimecardDtoObj : employeeDetails) {
				hourTimecardDto.setFirstName(hourTimecardDtoObj.getFirstName());
				hourTimecardDto.setLastName(hourTimecardDtoObj.getLastName());
				hourTimecardDto.setEorEmployeeId(hourTimecardDtoObj.getEorEmployeeId());
				hourTimecardDto.setHomeDivision(hourTimecardDtoObj.getHomeDivision());
				hourTimecardDto.setFullAddress(hourTimecardDtoObj.getFullAddress());
				hourTimecardDto.setCorporationName(hourTimecardDtoObj.getCorporationName());
				hourTimecardDto.setClientEmployeeAlternateID(hourTimecardDtoObj.getClientEmployeeAlternateID());
				hourTimecardDto.setImportFileReference(hourTimecardDtoObj.getImportFileReference());
				if (clientId.equals(hourTimecardDtoObj.getClientId())) {
					hourTimecardDto.setClientEmployeeId(hourTimecardDtoObj.getClientEmployeeId());
					hourTimecardDto.setIsCorp(hourTimecardDtoObj.getIsCorp());
				}
				// Check for a valid contract
				if (hourTimecardDtoObj.getContractName() != null) {
					hourTimecardDto.setUnionId(hourTimecardDtoObj.getUnionId());
					hourTimecardDto.setContractUnionId(hourTimecardDtoObj.getContractUnionId());
					hourTimecardDto.setUnionLocalId(hourTimecardDtoObj.getUnionLocalId());
					hourTimecardDto.setContractId(hourTimecardDtoObj.getContractId());
					hourTimecardDto.setContractName(hourTimecardDtoObj.getContractName());
					hourTimecardDto.setContractUnionScheduleId(hourTimecardDtoObj.getContractUnionScheduleId());
					hourTimecardDto.setOccupationCode(hourTimecardDtoObj.getOccupationCode());
					hourTimecardDto.setOccupationDescription(hourTimecardDtoObj.getOccupationDescription());
					hourTimecardDto.setOccupationId(hourTimecardDtoObj.getOccupationId());
					hourTimecardDto.setContractUnionScheduleOccupationId(hourTimecardDtoObj.getContractUnionScheduleOccupationId());
					hourTimecardDto.setHourlyPayRate(hourTimecardDtoObj.getPayRate());
					hourTimecardDto.setRateUnits(hourTimecardDtoObj.getRateUnits());
				}
				// Same Project - OK to use rate info
				if (projectId.equals(hourTimecardDtoObj.getProjectId())) {
					hourTimecardDto.setProjectEmployeeId(hourTimecardDtoObj.getProjectEmployeeId());
					hourTimecardDto.setPayRate(hourTimecardDtoObj.getPayRate());
					hourTimecardDto.setProjectName(hourTimecardDtoObj.getProjectName());
				}
				if (batchId.equals(hourTimecardDtoObj.getBatchId())) {
					hourTimecardDto.setLocationId(hourTimecardDtoObj.getLocationId());
					hourTimecardDto.setWorkStartWeek(hourTimecardDtoObj.getWorkStartWeek());
					hourTimecardDto.setClientProductionJobNumberId(hourTimecardDtoObj.getClientProductionJobNumberId());
					hourTimecardDto.setBatchStatus(hourTimecardDtoObj.getBatchStatus());
				}
			}

			// reading Batch defaults
			batchDefaultsDto = hourTimecardDao.getBatchDefaultsByBatchId(batchId);
			hourTimecardDto.setBatchStatus(batchDefaultsDto.getBatchStatus());
			hourTimecardDto.setDueDate(batchDefaultsDto.getDueDate());
			hourTimecardDto.setIsCwftExempt(batchDefaultsDto.getIsCfwtExempt());
			hourTimecardDto.setIsCfwtExemptForBatch(batchDefaultsDto.getIsCfwtExempt());
			hourTimecardDto.setIsSickTimeAccrual(batchDefaultsDto.getIsSickTimeAccrual());
			hourTimecardDto.setIsSickTimeAccrualForProject(batchDefaultsDto.getIsSickTimeAccrual());
			hourTimecardDto.setLocationId(batchDefaultsDto.getLocationId());
			hourTimecardDto.setProjectLocationId(batchDefaultsDto.getProjectLocationId());
			hourTimecardDto.setProjectName(batchDefaultsDto.getProjectName());
			hourTimecardDto.setWorkStartWeek(batchDefaultsDto.getWorkStartDate());

			return hourTimecardDto;

		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public HourTimecardDto saveOrUpdateHourTimecard(HourTimecardDto hourTimecardDto) throws Exception {
		if(hourTimecardDto.getTimecardHeaderId()!=null) {
			List<ImportTimecardMessageDto> errorMessagelist = validateHourTimecard(hourTimecardDto);
			if (errorMessagelist != null && !errorMessagelist.isEmpty()) {
				hourTimecardDto.setHeaderErrors(errorMessagelist);
				return hourTimecardDto;
			}
		}
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		String updatedUser =hourTimecardDto.getUpdateUser()+"";
		Boolean firstCompute = false;
		if (hourTimecardDto.getTimecardTypeId() == null) {
			hourTimecardDto.setTimecardTypeId(5); // Hour card
		}
		if(hourTimecardDto !=null && hourTimecardDto.getHourTimecardGrossList() != null && !hourTimecardDto.getHourTimecardGrossList().isEmpty()) {
			for (HourTimecardGrossDto hourTimecardGrossDto : hourTimecardDto.getHourTimecardGrossList()) {
				if(hourTimecardGrossDto!=null) {
					if (CommonUtil.nullCheck(hourTimecardGrossDto.getIsExpense()) == 1 || CommonUtil.nullCheck(hourTimecardGrossDto.getIsMisc()) == 1 || CommonUtil.nullCheck(hourTimecardGrossDto.getIsHoliday()) == 1 || CommonUtil.nullCheck(hourTimecardGrossDto.getIsVacation()) == 1) {
						hourTimecardGrossDto.setActualWorkHours(BigDecimal.ZERO);
					} else if(hourTimecardGrossDto.getIsExpenseIndicator() == 1) {
						hourTimecardGrossDto.setActualWorkHours(BigDecimal.ZERO);
					} else {
						hourTimecardGrossDto.setActualWorkHours(CommonUtil.nullCheck(hourTimecardGrossDto.getPayUnits()));
					}
				}
			}
		}
		int timecardTypeId = hourTimecardDto.getTimecardTypeId();
		TimecardHeader timecardHeader = new TimecardHeader();
		TimecardHeaderDto timecardHeaderDto = new TimecardHeaderDto();
		TimecardDayDto timecardDayDto = new TimecardDayDto();
		TimecardGrossDto timecardGrossDto = new TimecardGrossDto();
        TimecardGross timecardGross = new TimecardGross();
		hourTimecardDto.setUpdateDatetime(DateUtil.getCurrentDate());
		
		ClientEmployee clientEmployee = new ClientEmployee();
		ProjectEmployeeOccupationDto projectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
		ProjectEmployee projectEmployee = new ProjectEmployee();
		ProjectEmployeeOccupation projectEmployeeOccupation = new ProjectEmployeeOccupation();
		HourTimecardGrossDto hourTimecardGrossDto = new HourTimecardGrossDto();
		Integer contractId = hourTimecardDto.getContractId();
		ProjectEmployeeForTimecardDto projectEmployeeForTimecardDto = new ProjectEmployeeForTimecardDto();
		List<FileNotesErrorsWarningsDto> fileNotesErrorsWarningsList = new ArrayList<FileNotesErrorsWarningsDto>();
		
		TimecardHeaderDto timecardOverride = new TimecardHeaderDto();

		this.calculateHourlyPayRateForHourTimecard(hourTimecardDto);

	Map<String, Integer> saveProjectEmployeeMap = new HashMap<String, Integer>();

		try {
			
			Map<Integer, HashMap<Integer, Integer>> projectOccupationMap = new HashMap<Integer, HashMap<Integer, Integer>>();
			
			if (hourTimecardDto.getHourTimecardGrossList() != null && hourTimecardDto.getHourTimecardGrossList().size() > 0) {

				// for Override TC
				BeanUtils.copyProperties(hourTimecardDto, timecardOverride);
				
				hourTimecardGrossDto = hourTimecardDto.getHourTimecardGrossList().get(0);
				hourTimecardGrossDto.setBatchId(hourTimecardDto.getBatchId());
				hourTimecardGrossDto.setBatchType(hourTimecardDto.getBatchType());
				hourTimecardGrossDto.setEorEmployeeId(hourTimecardDto.getEorEmployeeId());
				hourTimecardGrossDto.setClientEmployeeAlternateID(hourTimecardDto.getClientEmployeeAlternateID());
				hourTimecardGrossDto.setClientEmployeeId(hourTimecardDto.getClientEmployeeId());
				hourTimecardGrossDto.setProjectEmployeeId(hourTimecardDto.getProjectEmployeeId());
				hourTimecardGrossDto.setSsn(hourTimecardDto.getSsn());
				hourTimecardGrossDto.setLastName(hourTimecardDto.getLastName());
				hourTimecardGrossDto.setFirstName(hourTimecardDto.getFirstName());
				if(hourTimecardGrossDto.getIsHomeState() == null)
					hourTimecardGrossDto.setIsHomeState(0);
				if (hourTimecardGrossDto.getDeleted() != 1) {
					BeanUtils.copyProperties(hourTimecardGrossDto, hourTimecardDto);
				}
				
				// Insert Or Update ClientEmployee - Assign clientEmployeeId
				if ((hourTimecardDto.getClientEmployeeId() == null || hourTimecardDto.getClientEmployeeId() < 1) && hourTimecardGrossDto.getDeleted() == 0) {
					BeanUtils.copyProperties(hourTimecardDto, clientEmployee);
					clientEmployee.setSscn(hourTimecardDto.getSsn());
					clientEmployee.setDeleted(0);
					clientEmployee.setUpdateDatetime(new Date());
					clientEmployee.setAmEmployeeNumber(hourTimecardDto.getSsn());
					clientEmployee.setIsCorpInd(0);
					clientEmployee.setUpdateCount(0);
					clientEmployee.setClientEmployeeAlternateId(hourTimecardDto.getClientEmployeeAlternateID());
					
					if (clientEmployee.getEorEmployeeId() == null || clientEmployee.getEorEmployeeId() == 0) {
						clientEmployee.setEorEmployeeId(null);
					}
					clientEmployee.setSource(EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getSource())) ? ApplicationConstants.HRC : hourTimecardDto.getSource());
					clientEmployee = hourTimecardDao.saveOrUpdateClientEmployee(clientEmployee);
					hourTimecardDto.setClientEmployeeId(clientEmployee.getClientEmployeeId());
				}else{
					// Update existing ClientEmployee
					if(CommonUtil.nullCheck(hourTimecardDto.getClientEmployeeId()) > 0) {
						clientEmployee = getEntityById(ClientEmployee.class, hourTimecardDto.getClientEmployeeId());
						if (clientEmployee != null && clientEmployee.getClientEmployeeAlternateId()==null && hourTimecardDto.getClientEmployeeAlternateID()!=null) {
							clientEmployee.setUpdateCount(CommonUtil.nullCheck(clientEmployee.getUpdateCount()) + 1);
							clientEmployee.setUpdateDatetime(new Date());
							clientEmployee.setClientEmployeeAlternateId(hourTimecardDto.getClientEmployeeAlternateID());

							hourTimecardDao.saveOrUpdateClientEmployee(clientEmployee);
						}
					}
				}
				
				if(CommonUtil.nullCheck(hourTimecardDto.getContractUnionScheduleOccupationId()) != 0){
					projectEmployeeForTimecardDto = hourTimecardDao.getExistingProjectEmployee(hourTimecardDto.getClientEmployeeId(), hourTimecardDto.getContractId(), hourTimecardDto.getContractUnionId(), hourTimecardDto.getContractUnionScheduleId(), hourTimecardDto.getProjectId());

					if (projectEmployeeForTimecardDto == null && hourTimecardGrossDto.getDeleted() == 0) {
						// Create EmProjectEmployee
						projectEmployee.setIsActive(1);
						hourTimecardDto.setProjectEmployeeId(null);
						BeanUtils.copyProperties(hourTimecardDto, projectEmployee);
						projectEmployee.setDeleted(0);
						projectEmployee.setUpdateDatetime(new Date());
						if (projectEmployee.getHireLocationId() == null || projectEmployee.getHireLocationId() == 0) {
							projectEmployee.setHireLocationId(null);
						}
						if (projectEmployee.getDepartmentId() == null || projectEmployee.getDepartmentId() == 0) {
							projectEmployee.setDepartmentId(null);
						}
						if (projectEmployee.getContractId() == null || projectEmployee.getContractId() == 0) {
							projectEmployee.setContractId(null);
						}
						if (projectEmployee.getContractUnionId() == null || projectEmployee.getContractUnionId() == 0) {
							projectEmployee.setContractUnionId(null);
						}
						if (projectEmployee.getContractUnionScheduleId() == null || projectEmployee.getContractUnionScheduleId() == 0) {
							projectEmployee.setContractUnionScheduleId(null);
						}
						projectEmployee.setNotes(null);
						clientEmployee.setSource(EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getSource())) ? ApplicationConstants.HRC : hourTimecardDto.getSource());
						projectEmployee = hourTimecardDao.saveOrUpdateProjectEmployee(projectEmployee);
						hourTimecardDto.setProjectEmployeeId(projectEmployee.getProjectEmployeeId());

						// Create EmOccupation
						BeanUtils.copyProperties(hourTimecardDto, projectEmployeeOccupation);
						projectEmployeeOccupation.setOccupationId(null);
						projectEmployeeOccupation.setRateUnits("H");
						projectEmployeeOccupation.setPayRate(hourTimecardDto.getPayRate());
						projectEmployeeOccupation.setHourlyPayRate(hourTimecardDto.getHourlyPayRate());
						projectEmployeeOccupation.setEffectiveDate(hourTimecardDto.getWorkStartWeek());
						projectEmployeeOccupation.setDeleted(0);
						projectEmployeeOccupation.setUpdateDatetime(new Date());
						projectEmployeeOccupation = hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
						hourTimecardDto.setOccupationId(projectEmployeeOccupation.getOccupationId());
						hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());

						HashMap<Integer, Integer> occupation = new HashMap<Integer, Integer>();
						occupation.put(projectEmployeeOccupation.getContractUnionScheduleOccupationId(), projectEmployeeOccupation.getOccupationId());
						projectOccupationMap.put(projectEmployee.getProjectEmployeeId(), occupation);
					} else {
						if (projectEmployeeForTimecardDto != null && projectEmployeeForTimecardDto.getProjectEmployeeId() != null && hourTimecardGrossDto.getDeleted() == 0) {
							hourTimecardDto.setProjectEmployeeId(projectEmployeeForTimecardDto.getProjectEmployeeId());
							projectEmployeeOccupationDto = hourTimecardDao.getOccupationDetail(projectEmployeeForTimecardDto.getProjectEmployeeId(), hourTimecardDto.getHourTimecardGrossList().get(0).getContractUnionScheduleOccupationId());

							if (projectEmployeeOccupationDto != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() > 0) {
								hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupationDto.getContractUnionScheduleOccupationId());
								hourTimecardDto.setHourlyPayRate(projectEmployeeOccupationDto.getHourlyPayRate());
								hourTimecardDto.setOccupationId(projectEmployeeOccupationDto.getOccupationId());
								projectEmployeeOccupation = getEntityById(ProjectEmployeeOccupation.class, projectEmployeeOccupationDto.getOccupationId());
								if(projectEmployeeOccupation != null) {
									projectEmployeeOccupation.setUpdateCount(CommonUtil.nullCheck(projectEmployeeOccupation.getUpdateCount()) + 1);
									projectEmployeeOccupation.setPayRate(hourTimecardDto.getPayRate());
									projectEmployeeOccupation.setHourlyPayRate(hourTimecardDto.getHourlyPayRate());
									hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
								}
							} else if (!projectOccupationMap.isEmpty() && projectOccupationMap.containsKey(projectEmployee.getProjectEmployeeId())
									&& !projectOccupationMap.get(projectEmployee.getProjectEmployeeId()).isEmpty()
									&& projectOccupationMap.get(projectEmployee.getProjectEmployeeId()).containsKey(projectEmployeeOccupation.getContractUnionScheduleOccupationId())) {
								hourTimecardDto.setOccupationId(projectOccupationMap.get(projectEmployee.getProjectEmployeeId()).get(projectEmployeeOccupation.getContractUnionScheduleOccupationId()));
								hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
							} else {
								// Create EmOccupation
								hourTimecardDto.setOccupationId(null);
								BeanUtils.copyProperties(hourTimecardDto, projectEmployeeOccupation);
								if (projectEmployeeOccupation.getOccupationId() == null || projectEmployeeOccupation.getOccupationId() < 1) {
									projectEmployeeOccupation.setOccupationId(null);
									projectEmployeeOccupation.setUpdateCount(0);
								} else {
									projectEmployeeOccupation.setUpdateCount(hourTimecardDto.getUpdateCount() + 1);
								}
								projectEmployeeOccupation.setUpdateDatetime(new Date());
								projectEmployeeOccupation.setRateUnits("H");
								projectEmployeeOccupation.setPayRate(hourTimecardDto.getPayRate());
								projectEmployeeOccupation.setHourlyPayRate(hourTimecardDto.getHourlyPayRate());
								projectEmployeeOccupation.setEffectiveDate(hourTimecardDto.getWorkStartWeek());
								projectEmployeeOccupation.setDeleted(0);
								projectEmployeeOccupation = hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
								hourTimecardDto.setOccupationId(projectEmployeeOccupation.getOccupationId());
								hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
								hourTimecardDto.setHourlyPayRate(projectEmployeeOccupation.getHourlyPayRate());

								HashMap<Integer, Integer> occupation = projectOccupationMap.get(projectEmployeeOccupation.getProjectEmployeeId());

								if (occupation == null) {
									occupation = new HashMap<Integer, Integer>();
								}
								occupation.put(projectEmployeeOccupation.getContractUnionScheduleOccupationId(), projectEmployeeOccupation.getOccupationId());
								projectOccupationMap.put(projectEmployeeOccupation.getProjectEmployeeId(), occupation);
							}
						}
					}
				}

				// Save new or Update existing TcTimecardHeader
				BeanUtils.copyProperties(hourTimecardDto, timecardHeaderDto);
				if (timecardHeaderDto.getTimecardHeaderId() == null || timecardHeaderDto.getTimecardHeaderId() < 1) {
					timecardHeaderDto.setTimecardHeaderId(null);
					timecardHeaderDto.setCreatedBy(hourTimecardDto.getUpdateUser());
					timecardHeaderDto.setUpdateCount(0);
					firstCompute = true;
				} else {
					timecardHeaderDto.setUpdateCount(hourTimecardDto.getUpdateCount() + 1);
				}
				
				timecardHeaderDto.setRateUnit(hourTimecardDto.getRateUnit());
				timecardHeaderDto.setPayRate(hourTimecardGrossDto.getPayRate());
				timecardHeaderDto.setStartOfWeek(hourTimecardDto.getHourTimecardGrossList().get(0).getWorkStartDate());
				timecardHeaderDto.setTimecardTypeId(5); // 5-HRC
				timecardHeaderDto.setVoucherNumber(hourTimecardGrossDto.getVoucherNumber() == null || hourTimecardGrossDto.getVoucherNumber().equals(ApplicationConstants.EMPTY_STRING)  ? null : hourTimecardGrossDto.getVoucherNumber());
				timecardHeaderDto.setClientProductionJobNumberId(hourTimecardGrossDto.getClientProductionJobNumberId());
				timecardHeaderDto.setResidentGeoCode(hourTimecardGrossDto.getGeoCode());
				timecardHeaderDto.setUnionLocalId(hourTimecardDto.getHourTimecardGrossList().get(0).getUnionLocalId());
				timecardHeaderDto.setProjectLocationId(hourTimecardDto.getHourTimecardGrossList().get(0).getProjectLocationId());
				timecardHeaderDto.setContractId(contractId);
				timecardHeaderDto.setLocationId(hourTimecardDto.getHourTimecardGrossList().get(0).getLocationId());
				
				if (hourTimecardDto.getHourTimecardGrossList().get(0).getLocationCode() != null && hourTimecardDto.getHourTimecardGrossList().get(0).getLocationCode().equals(HOMESTATE) && hourTimecardDto.getHomeStateLocationId() != null) {
					timecardHeaderDto.setLocationId(hourTimecardDto.getHomeStateLocationId());
					timecardHeaderDto.setProjectLocationId(hourTimecardDto.getHomeStateProjectLocationId());
				}
				
				// Setting defaults - as these are required for CREW TC
				
				timecardHeaderDto.setIsPayPremiumOT(0);
				timecardHeaderDto.setHourlyOTRate(BigDecimal.ZERO);
				timecardHeaderDto.setPriorPeriodWorkDays(0);
				timecardHeaderDto.setIsOverrideConsecDays(0);
				timecardHeaderDto.setMinCallHours(BigDecimal.ZERO);
				timecardHeaderDto.setIsPayoutHoliday(0);
				timecardHeaderDto.setIsPayoutOtOnly(0);
				timecardHeaderDto.setIsPayoutVacation(0);
				timecardHeaderDto.setIsPayoutStOnly(0);
				timecardHeaderDto.setTotalOtherPay(BigDecimal.ZERO);
				timecardHeaderDto.setWorkPeriodA(0);
				timecardHeaderDto.setWorkPeriodBW(0);
				timecardHeaderDto.setWorkPeriodD(0);
				timecardHeaderDto.setWorkPeriodM(0);
				timecardHeaderDto.setWorkPeriodQ(0);
				timecardHeaderDto.setWorkPeriodSA(0);
				timecardHeaderDto.setWorkPeriodSM(0);
				timecardHeaderDto.setWorkPeriodW(0);
				timecardHeaderDto.setOtPremiumBasedOn(BigDecimal.ZERO);
				timecardHeaderDto.setTotalExpenses(BigDecimal.ZERO);
				timecardHeaderDto.setIsDeductionCalculated(0);
				timecardHeaderDto.setIsFringesCalculated(0);
				timecardHeaderDto.setCalcError(hourTimecardDto.getCalcError());
				
				timecardHeaderDto.setGuaranteeHours(timecardOverride.getGuaranteeHours());
				timecardHeaderDto.setGuaranteeDays(timecardOverride.getGuaranteeDays());
				
				if (timecardHeaderDto.getPrevTypeCardTypeId() == null) {
					timecardHeaderDto.setRateUnit("H");
					timecardHeaderDto.setGuaranteeHours(BigDecimal.ZERO);
					timecardHeaderDto.setGuaranteeDays(0);
				}				
				//timecardHeaderDto.setPayFrequency("W");
				timecardHeaderDto.setIsAllowPartialWorkWeek(0);
				timecardHeaderDto.setIsNewCommercial(0);
				timecardHeaderDto.setIsSickTimeAccrual(hourTimecardDto.getHourTimecardGrossList().get(0).getIsSickTimeAccrual());
				//timecardHeaderDto.setIsCfwtExempt(hourTimecardDto.getHourTimecardGrossList().get(0).getIsCwftExempt());
				timecardHeaderDto.setIsFlagged(0);
				if (hourTimecardDto.getIsPaidGrossFlow() == null) {
					hourTimecardDto.setIsPaidGrossFlow(0);
				}
				if (!EMPTY_STRING.equals(CommonUtil.nullCheck(timecardHeaderDto.getStartOfWeek()))) {
					SimpleDateFormat sdf = null;

					if (isValidFormat("MM/dd/yyyy", timecardHeaderDto.getStartOfWeek())) {
						sdf = new SimpleDateFormat("MM/dd/yyyy");
					} else if (isValidFormat("yyyy-MM-dd", timecardHeaderDto.getStartOfWeek())) {
						sdf = new SimpleDateFormat("yyyy-MM-dd");
					}

					Date startOfWeek = sdf.parse(timecardHeaderDto.getStartOfWeek());
					
					Calendar cal = Calendar.getInstance();
					cal.setTime(startOfWeek);
				    Integer dayOftheYear = cal.get(Calendar.DAY_OF_YEAR); // Dy
				    Integer weekOfStartOfweek = cal.get(Calendar.WEEK_OF_YEAR); //Wk
				    Integer yearOfStartOfweek = cal.get(Calendar.YEAR);
					Integer monthOfStartOfweek = cal.get(Calendar.MONTH) + 1;
					Integer dayOfStartOfweek = cal.get(Calendar.DAY_OF_MONTH);
					Integer quarterOfStartOfweek = ((monthOfStartOfweek-1)/3) + 1;
				    
					timecardHeaderDto.setWorkPeriodD(yearOfStartOfweek * 1000 + dayOftheYear);
					timecardHeaderDto.setWorkPeriodW(yearOfStartOfweek * 100 + weekOfStartOfweek);
					timecardHeaderDto.setWorkPeriodBW((int) (yearOfStartOfweek * 100 + java.lang.Math.floor(weekOfStartOfweek / 2)));
					timecardHeaderDto.setWorkPeriodSM(yearOfStartOfweek * 100 + (dayOfStartOfweek <= 15 ? (monthOfStartOfweek * 2) - 1 : monthOfStartOfweek * 2));
					timecardHeaderDto.setWorkPeriodM(yearOfStartOfweek * 100 + monthOfStartOfweek);
					timecardHeaderDto.setWorkPeriodQ(yearOfStartOfweek * 100 + quarterOfStartOfweek);
					timecardHeaderDto.setWorkPeriodSA(yearOfStartOfweek * 100 + (monthOfStartOfweek < 7 ? 1 : 2));
					timecardHeaderDto.setWorkPeriodA(yearOfStartOfweek);
				}
				timecardHeaderDto.setDeleted(0);
				timecardHeaderDto.setUpdateDatetime(new Date());
				BeanUtils.copyProperties(timecardHeaderDto, timecardHeader);
				
				if (timecardHeader.getTimecardHeaderId() == null || timecardHeader.getTimecardHeaderId() == 0) {
					timecardHeader.setTimecardHeaderId(null);
				}
				if (timecardHeader.getClientProductionJobNumberId() == null || timecardHeader.getClientProductionJobNumberId() == 0) {
					timecardHeader.setClientProductionJobNumberId(null);
				}
				if (timecardHeader.getContractId() == null || timecardHeader.getContractId() == 0) {
					timecardHeader.setContractId(null);
				}
				if (timecardHeader.getLocationId() == null || timecardHeader.getLocationId() == 0) {
					timecardHeader.setLocationId(null);
				}
				if (timecardHeader.getOccupationId() == null || timecardHeader.getOccupationId() == 0) {
					timecardHeader.setOccupationId(null);
				}
				if (timecardHeader.getProjectEmployeeId() == null || timecardHeader.getProjectEmployeeId() == 0) {
					timecardHeader.setProjectEmployeeId(null);
				}
				if (timecardHeader.getProjectLocationId() == null || timecardHeader.getProjectLocationId() == 0) {
					timecardHeader.setProjectLocationId(null);
				}
				if (timecardHeader.getUnionLocalId() == null || timecardHeader.getUnionLocalId() == 0) {
					timecardHeader.setUnionLocalId(null);
				}
				if (timecardHeader.getBatchId() == null || timecardHeader.getBatchId() == 0) {
					timecardHeader.setBatchId(null);
				}
				if (timecardHeader.getEorEmployeeId() == null || timecardHeader.getEorEmployeeId() == 0) {
					timecardHeader.setEorEmployeeId(null);
				}
				if (timecardHeader.getPrevTypeCardTypeId() == null || timecardHeader.getPrevTypeCardTypeId() == 0) {
					timecardHeader.setPrevTypeCardTypeId(null);
				}
				if (timecardHeader.getTimecardHeaderAdjustedFromId() == null || timecardHeader.getTimecardHeaderAdjustedFromId() == 0) {
					timecardHeader.setTimecardHeaderAdjustedFromId(null);
				}
				if (timecardHeader.getTimecardTypeId() == null || timecardHeader.getTimecardTypeId() == 0) {
					timecardHeader.setTimecardTypeId(null);
				}
				if (timecardHeader.getTimecardHeaderId() != null && hourTimecardDto.getIsPaidGrossFlow() != 1) {
					Integer messagesCount = 0;
					List<ImportTimecardMessageDto> importTimecardMessageDtos = hourTimecardDao.getHourTimecardIssues(timecardHeader.getTimecardHeaderId());
					if (importTimecardMessageDtos != null) {
						if (importTimecardMessageDtos.size() > 0) {
							for (ImportTimecardMessageDto importTimecardMessageDto : importTimecardMessageDtos) {
								if (importTimecardMessageDto.getSeverity() != null && importTimecardMessageDto.getSeverity().equalsIgnoreCase("E") && importTimecardMessageDto.getIsResolved() == 0) {
									if (messagesCount < 1)
										messagesCount++;
								}
							}
						}
					}
                    if (messagesCount > 0) {
                        timecardHeader.setCalcError(1);
                    }
				}

				if (timecardHeader.getCalcError() == null) {
					timecardHeader.setCalcError(0);
				}

				if (hourTimecardDto.getIsPaidGrossFlow() == null) {
					hourTimecardDto.setIsPaidGrossFlow(0);
				}

				if (hourTimecardDto.getIsManageExcludedPaidGross() == null) {
					hourTimecardDto.setIsManageExcludedPaidGross(0);
				}
				timecardHeader.setCreateDatetime(new Date());
				if (hourTimecardDto.getPayFrequency() != null &&  !hourTimecardDto.getPayFrequency().equals(ApplicationConstants.EMPTY_STRING)) {
					timecardHeader.setPayFrequency(hourTimecardDto.getPayFrequency());
				}
				BigDecimal grossMultiplierScales = new BigDecimal(0);
				for (int i = 0; i < hourTimecardDto.getHourTimecardGrossList().size(); i++) {
					if (hourTimecardDto.getHourTimecardGrossList().get(i).getDeleted() != 1 && (hourTimecardDto.getHourTimecardGrossList().get(i).getIsExpenseIndicator() == 0))
						grossMultiplierScales = grossMultiplierScales.add(hourTimecardDto.getHourTimecardGrossList().get(i).getScale().
								multiply(hourTimecardDto.getHourTimecardGrossList().get(i).getPayUnits().setScale(4, 0)));
				}
				if(hourTimecardDto.getEstimatedGross() != null ){
				BigDecimal totalExpenses= hourTimecardDto.getTotalExpenses()==null? BigDecimal.ZERO : hourTimecardDto.getTotalExpenses();
				if (hourTimecardDto.getEstimatedGross().compareTo(BigDecimal.ZERO) > 0 && hourTimecardDto.getEstimatedGross().compareTo(hourTimecardDto.getTotalGross().add(totalExpenses).setScale(2, 0)) != 0) {
					timecardHeader.setIsFlagged(1);
					hourTimecardDto.getMessageList().add(new MessageDto(0, "Estimated Gross does not match Calculated Gross, Time Card Flag has been set"));
				} else {
					timecardHeader.setIsFlagged(0);
				}
				}
				if(hourTimecardDto.getIsPaidGrossFlow() == 1) {
					if (timecardHeader.getPaidGross() != null && timecardHeader.getPaidGross().compareTo(BigDecimal.ZERO) > 0 && timecardHeader.getPaidGross().equals(timecardHeader.getTotalGross())) {
						if (grossMultiplierScales.compareTo(BigDecimal.ZERO) > 0) {
							BigDecimal calcRate = timecardHeader.getPaidGross().divide(grossMultiplierScales, 4, 0);
							timecardHeader.setHourlyPayRate(calcRate);
							timecardHeader.setPayRate(calcRate);
						} else {
							timecardHeader.setHourlyPayRate(timecardHeader.getPaidGross());
							timecardHeader.setPayRate(timecardHeader.getPaidGross());
						}
					}
					timecardHeader.setStatus(2);
				}

				timecardHeader.setIsBatchDefault(hourTimecardDto.getIsBatchDefault());
				timecardHeader = hourTimecardDao.saveOrUpdateTimecardHeader(timecardHeader);
				//Calculating payFrequency
				if(timecardHeader.getPayFrequency() == null){
					String payFrequency = crewTimecardDao.getPayFrequencyByTimecardHeaderId(timecardHeader.getBatchId(),timecardHeader.getEorEmployeeId(),timecardHeader.getTimecardHeaderId());
					if (payFrequency != null && !payFrequency.isEmpty()) {
						timecardHeader.setPayFrequency(payFrequency);
						timecardHeader = hourTimecardDao.saveOrUpdateTimecardHeader(timecardHeader);
					}

				}
				if(CommonUtil.nullCheck(timecardHeader.getTimecardHeaderId()) != 0) {
					ObjectMapper mapper = new ObjectMapper();
					FileNotesErrorsWarningsDto fileNotesErrorsWarningsDto = new FileNotesErrorsWarningsDto();

					fileNotesErrorsWarningsDto.setFileName(null);
					fileNotesErrorsWarningsDto.setFileReferenceId(null);
					fileNotesErrorsWarningsDto.setBatchId(hourTimecardDto.getBatchId());
					fileNotesErrorsWarningsDto.setProjectId(hourTimecardDto.getProjectId());
					fileNotesErrorsWarningsDto.setUpdateUser(hourTimecardDto.getUpdateUser());
					fileNotesErrorsWarningsDto.setFileType(FILE_TYPE_EXCEL_IMPORTS);
					fileNotesErrorsWarningsDto.setSourceType("TIMECARD_HEADER");
					fileNotesErrorsWarningsDto.setSourceId(timecardHeader.getTimecardHeaderId());
					fileNotesErrorsWarningsDto.setParentTable("TCH");
					fileNotesErrorsWarningsDto.getNotes().addAll( hourTimecardDto.getNoteList());
					if(hourTimecardDto.getHeaderErrors() != null && hourTimecardDto.getHeaderErrors().size() > 0) {
						fileNotesErrorsWarningsDto.setErrors(mapper.writeValueAsString(hourTimecardDto.getHeaderErrors()));
					}

					if(hourTimecardDto.getHeaderWarnings() != null && hourTimecardDto.getHeaderWarnings().size() > 0) {
						fileNotesErrorsWarningsDto.setWarnings(mapper.writeValueAsString(hourTimecardDto.getHeaderWarnings()));
					}

					fileNotesErrorsWarningsList.add(fileNotesErrorsWarningsDto);
				}
				BeanUtils.copyProperties(timecardHeader, timecardHeaderDto);
				BeanUtils.copyProperties(timecardHeader, hourTimecardDto, "contractId", "contractUnionId", "contractUnionScheduleId", "contractUnionScheduleOccupationId");
				BigDecimal totalGrossLineAmount = BigDecimal.ZERO;
				if (timecardHeader != null) {
					List<TimecardDay> timecardDayList = new ArrayList<TimecardDay>();
					List<HourTimecardGrossDto> hourTimecardGrossList = hourTimecardDto.getHourTimecardGrossList();
					hourTimecardGrossList.sort(Comparator.comparing(HourTimecardGrossDto::getActualWorkHours));
					for (int i = 0; i < hourTimecardGrossList.size(); i++) {
						TimecardDayDto existingRecord = new TimecardDayDto();
                        Long timecardGrossId = null;
						projectEmployeeOccupation = new ProjectEmployeeOccupation();
						HourTimecardGrossDto hourTimecardGross = new HourTimecardGrossDto();
						ProjectEmployeeOccupationDto detailProjectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
						hourTimecardGross = hourTimecardDto.getHourTimecardGrossList().get(i);

						if(hourTimecardGross.isSkipDayTC()) {
							continue; // Skip this day for Excel Imports logic
						}
						// Check Existing time card day record with same work start date
						existingRecord = hourTimecardDao.getExistingTimecardDetails(timecardHeader.getTimecardHeaderId(), hourTimecardGross.getWorkStartDate());
						boolean existingRecourdFound = false;
						Long timecardDayId = null;
						if (existingRecord != null) {
							// Existing record found.
							BeanUtils.copyProperties(existingRecord, timecardDayDto);
							timecardDayId = existingRecord.getTimecardDayId();
						} else {
							// Existing record not found.  Check whether we have already created DayDTO in transaction.
							existingRecourdFound = false;
							for (TimecardDay savedTxRecord : timecardDayList) {
								if (savedTxRecord.getGridDate().equals(hourTimecardGross.getWorkStartDate())) {
									BeanUtils.copyProperties(savedTxRecord, timecardDayDto);
									existingRecourdFound = true;
									timecardDayId = savedTxRecord.getTimecardDayId();
								} else {
									timecardDayDto.setTimecardDayId(null);
								}
							}
							if (!existingRecourdFound) {
								// Create hour card DTO
								BeanUtils.copyProperties(hourTimecardDto, timecardDayDto);
							}
						}
						
						// Save/update Time Card day details
						if (timecardDayDto.getTimecardDayId() == null || timecardDayDto.getTimecardDayId() < 1) {
							timecardDayDto.setTimecardDayId(null);
							timecardDayDto.setUpdateCount(0);
						} else {
							timecardDayDto.setUpdateCount(timecardDayDto.getUpdateCount() + 1);
						}
						
						if (!existingRecourdFound) {
							TimecardDay timecardDay = new TimecardDay();
							BeanUtils.copyProperties(timecardDayDto, timecardDay);
							timecardDay.setTimecardHeaderId(timecardHeader.getTimecardHeaderId());
							timecardDay.setGridDate(hourTimecardGross.getWorkStartDate());
							timecardDay.setOccupationId(timecardHeader.getOccupationId()); 
							timecardDay.setContractUnionScheduleOccupationId(hourTimecardDto.getContractUnionScheduleOccupationId());
							timecardDay.setPayRate(hourTimecardGrossDto.getCalculateRate());
							timecardDay.setHourlyOTRate(hourTimecardGrossDto.getHourlyOTRate());
							timecardDay.setWorkStatus(hourTimecardGrossDto.getWorkStatus());
							timecardDay.setWorkZone(hourTimecardGrossDto.getWorkZone());
							timecardDay.setIsHoliday(hourTimecardGross.getIsHoliday());
							timecardDay.setContractUnionScheduleOccupationId(hourTimecardGross.getContractUnionScheduleOccupationId());
							timecardDay.setSickOrVacationHours(hourTimecardGross.getSickTimeHours()); 
							timecardDay.setProjectLocationId(hourTimecardGross.getProjectLocationId());
							timecardDay.setLocationId(hourTimecardGross.getLocationId());
							timecardDay.setUpdateDatetime(timecardHeader.getUpdateDatetime());
							timecardDay.setUpdateUser(timecardHeader.getUpdateUser());
							
							// Additional Fields
							timecardDay.setIsProduction(hourTimecardGross.getIsProduction());
							timecardDay.setWorkStatus(hourTimecardGross.getWorkStatus());
							timecardDay.setIsProduction(hourTimecardGross.getIsProduction());
							timecardDay.setClientProductionJobNumberId(hourTimecardGross.getClientProductionJobNumberId());
							timecardDay.setGridWorkDayNumber(timecardDayDto.getGridDayNumber());
							timecardDay.setIsWaiveMp1(1);
							timecardDay.setIsWaiveMp2(1);
							timecardDay.setGridDayOfWeek(timecardDayDto.getGridDayOfWeek());
							
							// Setting defaults - as these are required for CREW TC
							timecardDay.setGuaranteeHours(BigDecimal.ZERO);
							timecardDay.setIsApplyGracePeriod1(0);
							timecardDay.setIsApplyGracePeriod2(0);
							timecardDay.setIsApplyWrapPeriod(0);
							timecardDay.setIsWork(0);
							timecardDay.setIsIdle(0);
							timecardDay.setIsTravel(0);
							timecardDay.setTravelToLeave(BigDecimal.ZERO);
							timecardDay.setSagMakeUpWardFromIn(BigDecimal.ZERO);
							timecardDay.setSagMakeUpWardFromOut(BigDecimal.ZERO);
							timecardDay.setTimeIn(BigDecimal.ZERO);
							timecardDay.setIsNdb(0);
							timecardDay.setNdbTimeIn(BigDecimal.ZERO);
							timecardDay.setNdbTimeOut(BigDecimal.ZERO);
							timecardDay.setMeal1TimeIn(BigDecimal.ZERO);
							timecardDay.setMeal1TimeOut(BigDecimal.ZERO);
							timecardDay.setIsWalkingMeal1(0);
							timecardDay.setIsWalkingMeal2(0);
							timecardDay.setMeal2TimeIn(BigDecimal.ZERO);
							timecardDay.setMeal2TimeOut(BigDecimal.ZERO);
							timecardDay.setTimeOut(BigDecimal.ZERO);
							timecardDay.setSagMakeUpWardToIn(BigDecimal.ZERO);
							timecardDay.setSagMakeUpWardToOut(BigDecimal.ZERO);
							timecardDay.setTravelFromLeave(BigDecimal.ZERO);
							timecardDay.setTravelFromArrive(BigDecimal.ZERO);
							timecardDay.setSagWardrobe(BigDecimal.ZERO);
							timecardDay.setSagStuntAdjustment(BigDecimal.ZERO);
							timecardDay.setSagSmokePay(BigDecimal.ZERO);
							timecardDay.setSagWetPay(BigDecimal.ZERO);
							timecardDay.setSagNudePay(BigDecimal.ZERO);
							timecardDay.setTravelToArrive(BigDecimal.ZERO);
							timecardDay.setUnPaidTravelHoursTo(BigDecimal.ZERO);
							timecardDay.setUnPaidTravelHoursFrom(BigDecimal.ZERO);
							timecardDay.setTimeSetDismissal(BigDecimal.ZERO);
							timecardDay.setIsWet(0);
							timecardDay.setIsSmoke(0);
							timecardDay.setIsDust(0);
							timecardDay.setIsSnow(0);
							timecardDay.setIsWig(0);
							timecardDay.setIsAdditionalSpot(0);
							timecardDay.setIsPhotoDouble(0);
							timecardDay.setIsIntegration(0);
							timecardDay.setIsForeignUse(0);
							timecardDay.setBump(BigDecimal.ZERO);
							timecardDay.setAllowance(BigDecimal.ZERO);
							timecardDay.setIsHalfDay(0);							

							if (timecardDay.getClientProductionJobNumberId() == null || timecardDay.getClientProductionJobNumberId() == 0) {
								timecardDay.setClientProductionJobNumberId(null);
							}
							if (timecardDay.getCodRuleId() == null || timecardDay.getCodRuleId() == 0) {
								timecardDay.setCodRuleId(null);
							}
							if (timecardDay.getCdRuleId() == null || timecardDay.getCdRuleId() == 0) {
								timecardDay.setCdRuleId(null);
							}
							if (timecardDay.getRvRuleId() == null || timecardDay.getRvRuleId() == 0) {
								timecardDay.setRvRuleId(null);
							}
							if (timecardDay.getMpRuleId() == null || timecardDay.getMpRuleId() == 0) {
								timecardDay.setMpRuleId(null);
							}
							if (timecardDay.getNpRuleId() == null || timecardDay.getNpRuleId() == 0) {
								timecardDay.setNpRuleId(null);
							}
							if (timecardDay.getOtRuleId() == null || timecardDay.getOtRuleId() == 0) {
								timecardDay.setOtRuleId(null);
							}
							if (timecardDay.getProjectLocationId() == null || timecardDay.getProjectLocationId() == 0) {
								timecardDay.setProjectLocationId(null);
							}
							if (timecardDay.getContractUnionScheduleOccupationId() == null || timecardDay.getContractUnionScheduleOccupationId() == 0) {
								timecardDay.setContractUnionScheduleOccupationId(null);
							}
							
							if (hourTimecardGross.getLocationCode() != null && hourTimecardGross.getLocationCode().equals(HOMESTATE) && hourTimecardDto.getHomeStateLocationId() != null) {
								timecardDay.setLocationId(hourTimecardDto.getHomeStateLocationId());
								timecardDay.setProjectLocationId(hourTimecardDto.getHomeStateProjectLocationId());
							}

							if(hourTimecardGross.getLocationId()!=null && hourTimecardGross.getLocationId().compareTo(0) == 0){
								timecardDay.setLocationId(null);
							}
							
							//timecardDay.setDeleted(hourTimecardGross.getDeleted());
							timecardDay = hourTimecardDao.saveOrUpdateTimecardDay(timecardDay);
							timecardDayList.add(timecardDay);
							
							timecardDayId = timecardDay.getTimecardDayId();
							//timecardDayDto.setTimecardDayId(timecardDay.getTimecardDayId());
						}
						// Save/update Time card Gross details
						if (timecardGrossDto != null) {
							
							Integer occupationId = null;
							
							BeanUtils.copyProperties(hourTimecardGross, timecardGrossDto);
							// Check Existing Project Employee with same contractId and unionId and scheduleId
							if(CommonUtil.nullCheck(hourTimecardGross.getContractUnionScheduleOccupationId()) != 0) {
								if (hourTimecardGross.getDeleted() == 0 && hourTimecardDto.getContractId().equals(hourTimecardGross.getContractId()) &&  hourTimecardDto.getContractUnionId().equals(hourTimecardGross.getContractUnionId()) &&
										hourTimecardDto.getContractUnionScheduleId().equals(hourTimecardGross.getContractUnionScheduleId())) {

									timecardGrossDto.setProjectEmployeeId(timecardHeader.getProjectEmployeeId());

									projectEmployeeOccupationDto = hourTimecardDao.getOccupationDetail(timecardGrossDto.getProjectEmployeeId(), timecardGrossDto.getContractUnionScheduleOccupationId());

									if (projectEmployeeOccupationDto != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() > 0) {
										//timecardGrossDto.setContractUnionScheduleOccupationId(projectEmployeeOccupationDto.getContractUnionScheduleOccupationId());
										timecardGrossDto.setHourlyPayRate(projectEmployeeOccupationDto.getHourlyPayRate());
										timecardGrossDto.setOccupationId(projectEmployeeOccupationDto.getOccupationId());
									} else if (!projectOccupationMap.isEmpty() && projectOccupationMap.containsKey(timecardGrossDto.getProjectEmployeeId())
											&& !projectOccupationMap.get(timecardGrossDto.getProjectEmployeeId()).isEmpty()
											&& projectOccupationMap.get(timecardGrossDto.getProjectEmployeeId()).containsKey(timecardGrossDto.getContractUnionScheduleOccupationId())) {
										timecardGrossDto.setOccupationId(projectOccupationMap.get(timecardGrossDto.getProjectEmployeeId()).get(timecardGrossDto.getContractUnionScheduleOccupationId()));
										timecardGrossDto.setContractUnionScheduleOccupationId(timecardGrossDto.getContractUnionScheduleOccupationId());
									}  else {
										// Create EmOccupation
										timecardGrossDto.setOccupationId(null);
										BeanUtils.copyProperties(timecardGrossDto, detailProjectEmployeeOccupationDto);
										detailProjectEmployeeOccupationDto.setUpdateCount(0);
										detailProjectEmployeeOccupationDto.setUpdateDatetime(new Date());
										detailProjectEmployeeOccupationDto.setRateUnits(hourTimecardDto.getRateUnit());
										detailProjectEmployeeOccupationDto.setPayRate(hourTimecardGross.getPayRate());
										detailProjectEmployeeOccupationDto.setHourlyPayRate(hourTimecardGross.getHourlyPayRate());
										detailProjectEmployeeOccupationDto.setEffectiveDate(hourTimecardDto.getWorkStartWeek());
										detailProjectEmployeeOccupationDto.setDeleted(0);
										BeanUtils.copyProperties(detailProjectEmployeeOccupationDto, projectEmployeeOccupation);
										occupationId = saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);

										timecardGrossDto.setOccupationId(occupationId);
										//timecardGrossDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
										timecardGrossDto.setHourlyPayRate(projectEmployeeOccupation.getHourlyPayRate());

										HashMap<Integer, Integer> occupation = projectOccupationMap.get(timecardGrossDto.getProjectEmployeeId());

										if (occupation == null) {
											occupation = new HashMap<Integer, Integer>();
										}
										occupation.put(timecardGrossDto.getContractUnionScheduleOccupationId(), occupationId);
										projectOccupationMap.put(timecardGrossDto.getProjectEmployeeId(), occupation);
									}

								} else if (hourTimecardGross.getDeleted() == 0 ) {

									String projectEmployeeKey = hourTimecardGross.getContractId()+"_"+hourTimecardGross.getContractUnionId()+"_"+hourTimecardGross.getContractUnionScheduleId();
									if (!saveProjectEmployeeMap.containsKey(projectEmployeeKey)) {
										projectEmployeeForTimecardDto = hourTimecardDao.getExistingProjectEmployee(hourTimecardDto.getClientEmployeeId(),
												hourTimecardGross.getContractId(), hourTimecardGross.getContractUnionId(), hourTimecardGross.getContractUnionScheduleId(), hourTimecardDto.getProjectId());
									} else {
										projectEmployeeForTimecardDto = new ProjectEmployeeForTimecardDto();
										projectEmployeeForTimecardDto.setProjectEmployeeId(saveProjectEmployeeMap.get(projectEmployeeKey));
										projectEmployeeForTimecardDto.setContractId(hourTimecardGross.getContractId());
										projectEmployeeForTimecardDto.setContractUnionId(hourTimecardGross.getContractUnionId());
									}

									if (projectEmployeeForTimecardDto == null) {
										ProjectEmployee detailPrjEmployee = new ProjectEmployee();
										hourTimecardGross.setProjectEmployeeId(null);
										BeanUtils.copyProperties(timecardGrossDto, detailPrjEmployee);
										detailPrjEmployee.setClientEmployeeId(hourTimecardDto.getClientEmployeeId());
										detailPrjEmployee.setHireLocationId(hourTimecardDto.getHireLocationId());
										detailPrjEmployee.setIsActive(1);
										detailPrjEmployee.setUpdateUser(hourTimecardDto.getUpdateUser());
										detailPrjEmployee.setUpdateDatetime(new Date());
										detailPrjEmployee.setUpdateCount(0);
										detailPrjEmployee.setProjectId(hourTimecardDto.getProjectId());
										if (detailPrjEmployee.getHireLocationId() == null || detailPrjEmployee.getHireLocationId() == 0) {
											detailPrjEmployee.setHireLocationId(null);
										}
										if (detailPrjEmployee.getDepartmentId() == null || detailPrjEmployee.getDepartmentId() == 0) {
											detailPrjEmployee.setDepartmentId(null);
										}
										if (hourTimecardGross.getContractId() == null || hourTimecardGross.getContractId() == 0) {
											detailPrjEmployee.setContractId(null);
										}
										if (hourTimecardGross.getContractUnionId() == null || hourTimecardGross.getContractUnionId() == 0) {
											detailPrjEmployee.setContractUnionId(null);
										}
										if (hourTimecardGross.getContractUnionScheduleId() == null || hourTimecardGross.getContractUnionScheduleId() == 0) {
											detailPrjEmployee.setContractUnionScheduleId(null);
										}
										detailPrjEmployee.setSource(EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getSource())) ? ApplicationConstants.HRC : hourTimecardDto.getSource());
										detailPrjEmployee = hourTimecardDao.saveOrUpdateProjectEmployee(detailPrjEmployee);
										if (detailPrjEmployee.getProjectEmployeeId() != null) {
											saveProjectEmployeeMap.put(projectEmployeeKey, detailPrjEmployee.getProjectEmployeeId());
										}
										BeanUtils.copyProperties(detailPrjEmployee, timecardGrossDto);

//									// Create EmOccupation
										timecardGrossDto.setOccupationId(null);
										BeanUtils.copyProperties(timecardGrossDto, detailProjectEmployeeOccupationDto);
										detailProjectEmployeeOccupationDto.setRateUnits(hourTimecardDto.getRateUnit());
										detailProjectEmployeeOccupationDto.setPayRate(hourTimecardGross.getPayRate());
										detailProjectEmployeeOccupationDto.setHourlyPayRate(hourTimecardGross.getHourlyPayRate());
										detailProjectEmployeeOccupationDto.setEffectiveDate(hourTimecardDto.getWorkStartWeek());
										detailProjectEmployeeOccupationDto.setUpdateDatetime(new Date());
										BeanUtils.copyProperties(detailProjectEmployeeOccupationDto, projectEmployeeOccupation);
										occupationId = saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
										timecardGrossDto.setOccupationId(occupationId);
//									hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
										//timecardGrossDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());

										HashMap<Integer, Integer> occupation = new HashMap<Integer, Integer>();
										occupation.put(detailProjectEmployeeOccupationDto.getContractUnionScheduleOccupationId(), occupationId);
										projectOccupationMap.put(detailPrjEmployee.getProjectEmployeeId(), occupation);

									} else if (projectEmployeeForTimecardDto.getProjectEmployeeId() != null) {

										BeanUtils.copyProperties(projectEmployeeForTimecardDto, timecardGrossDto);

										projectEmployeeOccupationDto = hourTimecardDao.getOccupationDetail(timecardGrossDto.getProjectEmployeeId(), timecardGrossDto.getContractUnionScheduleOccupationId());

										if (projectEmployeeOccupationDto != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() > 0) {
											//timecardGrossDto.setContractUnionScheduleOccupationId(projectEmployeeOccupationDto.getContractUnionScheduleOccupationId());
											timecardGrossDto.setHourlyPayRate(projectEmployeeOccupationDto.getHourlyPayRate());
											timecardGrossDto.setOccupationId(projectEmployeeOccupationDto.getOccupationId());
										}  else if (!projectOccupationMap.isEmpty() && projectOccupationMap.containsKey(timecardGrossDto.getProjectEmployeeId())
												&& !projectOccupationMap.get(timecardGrossDto.getProjectEmployeeId()).isEmpty()
												&& projectOccupationMap.get(timecardGrossDto.getProjectEmployeeId()).containsKey(timecardGrossDto.getContractUnionScheduleOccupationId())) {
											timecardGrossDto.setOccupationId(projectOccupationMap.get(timecardGrossDto.getProjectEmployeeId()).get(timecardGrossDto.getContractUnionScheduleOccupationId()));
											timecardGrossDto.setContractUnionScheduleOccupationId(timecardGrossDto.getContractUnionScheduleOccupationId());
										}   else {
											// Create EmOccupation
											timecardGrossDto.setOccupationId(null);
											BeanUtils.copyProperties(timecardGrossDto, detailProjectEmployeeOccupationDto);
											detailProjectEmployeeOccupationDto.setUpdateCount(0);
											detailProjectEmployeeOccupationDto.setUpdateDatetime(new Date());
											detailProjectEmployeeOccupationDto.setRateUnits(hourTimecardDto.getRateUnit());
											detailProjectEmployeeOccupationDto.setPayRate(hourTimecardGross.getPayRate());
											detailProjectEmployeeOccupationDto.setHourlyPayRate(hourTimecardGross.getHourlyPayRate());
											detailProjectEmployeeOccupationDto.setEffectiveDate(hourTimecardDto.getWorkStartWeek());
											detailProjectEmployeeOccupationDto.setDeleted(0);
											BeanUtils.copyProperties(detailProjectEmployeeOccupationDto, projectEmployeeOccupation);
											occupationId = saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);

											timecardGrossDto.setOccupationId(occupationId);
											//timecardGrossDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
											timecardGrossDto.setHourlyPayRate(projectEmployeeOccupation.getHourlyPayRate());

											HashMap<Integer, Integer> occupation = projectOccupationMap.get(timecardGrossDto.getProjectEmployeeId());

											if (occupation == null) {
												occupation = new HashMap<Integer, Integer>();
											}
											occupation.put(timecardGrossDto.getContractUnionScheduleOccupationId(), occupationId);
											projectOccupationMap.put(timecardGrossDto.getProjectEmployeeId(), occupation);
										}
									}
								}
							}
							

							
							if (timecardGrossDto.getTimecardGrossId() == null || timecardGrossDto.getTimecardGrossId() < 1) {
								timecardGrossDto.setTimecardGrossId(null);
								timecardGrossDto.setUpdateCount(0);
							} else {
								timecardGrossDto.setUpdateCount(timecardGrossDto.getUpdateCount() + 1);
							}
							
							timecardGrossDto.setTimecardHeaderId(timecardHeader.getTimecardHeaderId());
							timecardGrossDto.setTimecardDayId(timecardDayId);
							timecardGrossDto.setCalcPayRate(hourTimecardGross.getPayRate());
							timecardGrossDto.setHours(hourTimecardGross.getPayUnits());
							timecardGrossDto.setWorkState(hourTimecardGross.getWorkState());
							timecardGrossDto.setGross(hourTimecardGross.getPayAmount());
							timecardGrossDto.setUpdateDatetime(timecardHeader.getUpdateDatetime());
							timecardGrossDto.setUpdateUser(timecardHeader.getUpdateUser());
							timecardGrossDto.setIsOtherPay(hourTimecardGross.getIsSession());
							
							timecardGrossDto.setTk1Value(timecardGrossDto.getTk1Value() == null || timecardGrossDto.getTk1Value().equals(ApplicationConstants.EMPTY_STRING) ? null : timecardGrossDto.getTk1Value());
							timecardGrossDto.setTk2Value(timecardGrossDto.getTk2Value() == null || timecardGrossDto.getTk2Value().equals(ApplicationConstants.EMPTY_STRING) ? null : timecardGrossDto.getTk2Value());
							timecardGrossDto.setTk3Value(timecardGrossDto.getTk3Value() == null || timecardGrossDto.getTk3Value().equals(ApplicationConstants.EMPTY_STRING) ? null : timecardGrossDto.getTk3Value());
							timecardGrossDto.setTk4Value(timecardGrossDto.getTk4Value() == null || timecardGrossDto.getTk4Value().equals(ApplicationConstants.EMPTY_STRING) ? null : timecardGrossDto.getTk4Value());
							timecardGrossDto.setTk5Value(timecardGrossDto.getTk5Value() == null || timecardGrossDto.getTk5Value().equals(ApplicationConstants.EMPTY_STRING) ? null : timecardGrossDto.getTk5Value());
							timecardGrossDto.setTk6Value(timecardGrossDto.getTk6Value() == null || timecardGrossDto.getTk6Value().equals(ApplicationConstants.EMPTY_STRING) ? null : timecardGrossDto.getTk6Value());
							timecardGrossDto.setTk7Value(timecardGrossDto.getTk7Value() == null || timecardGrossDto.getTk7Value().equals(ApplicationConstants.EMPTY_STRING) ? null : timecardGrossDto.getTk7Value());
							timecardGrossDto.setTk8Value(timecardGrossDto.getTk8Value() == null || timecardGrossDto.getTk8Value().equals(ApplicationConstants.EMPTY_STRING) ? null : timecardGrossDto.getTk8Value());
							timecardGrossDto.setTk9Value(timecardGrossDto.getTk9Value() == null || timecardGrossDto.getTk9Value().equals(ApplicationConstants.EMPTY_STRING) ? null : timecardGrossDto.getTk9Value());
							timecardGrossDto.setTk10Value(timecardGrossDto.getTk10Value() == null || timecardGrossDto.getTk10Value().equals(ApplicationConstants.EMPTY_STRING) ? null : timecardGrossDto.getTk10Value());
							
							
							// Setting defaults - as these are required for CREW TC
							timecardGrossDto.setBenefitHourlyScaleRate(new BigDecimal(0)); // change
							timecardGrossDto.setHourlyScaleRate(new BigDecimal(0)); // change
							timecardGrossDto.setMp1Units(0);
							timecardGrossDto.setMp2Units(0);
							timecardGrossDto.setIsForce(0);
							timecardGrossDto.setMultiplier(hourTimecardGross.getMultiplier());
							timecardGrossDto.setIsFringeable(hourTimecardGross.getIsFringeable());
							timecardGrossDto.setIsFromCalculation(0);
							timecardGrossDto.setIsProduction(hourTimecardGross.getIsProduction());
							timecardGrossDto.setDayNumber(hourTimecardGross.getDay());
							timecardGrossDto.setHourlyOtRate(hourTimecardGrossDto.getHourlyOTRate());
							timecardGrossDto.setHourlyPayRate(hourTimecardGross.getPayRate());
							timecardGrossDto.setIsCfwtExempt(hourTimecardGross.getIsCwftExempt());
							timecardGrossDto.setMp1Units(hourTimecardGross.getMp1Units());
							timecardGrossDto.setMp2Units(hourTimecardGross.getMp2Units());
							
							if (hourTimecardGross.getLocationCode() != null && hourTimecardGross.getLocationCode().equals(HOMESTATE) && hourTimecardDto.getHomeStateLocationId() != null) {
								timecardGrossDto.setLocationId(hourTimecardDto.getHomeStateLocationId());
								timecardGrossDto.setProjectLocationId(hourTimecardDto.getHomeStateProjectLocationId());
								timecardGrossDto.setWorkState(hourTimecardDto.getHomeStateWorkLocation());
							}
							
							BeanUtils.copyProperties(timecardGrossDto, timecardGross);
							timecardGross.setPensionGross(hourTimecardGross.getPensionGross());
							timecardGross.setPensionUnits(hourTimecardGross.getPensionUnits());
							timecardGross.setPayRate(hourTimecardGross.getPayRate());
							timecardGross.setHourlyOtRate(BigDecimal.ZERO);
							timecardGross.setMp1Units(hourTimecardGross.getMp1Units());
							timecardGross.setMp2Units(hourTimecardGross.getMp2Units());
							timecardGross.setAmountBDefault(hourTimecardGross.getAmountBDefault());
							timecardGross.setUnitbDefault(hourTimecardGross.getUnitbDefault());
							if(hourTimecardDto.getIsPaidGrossFlow() == 1) {
								if (timecardHeader.getPaidGross() != null && timecardHeader.getPaidGross().compareTo(BigDecimal.ZERO) > 0 && timecardHeader.getPaidGross().equals(timecardHeader.getTotalGross())) {
									if (timecardGross.getDeleted() != 1 && hourTimecardGross.getIsExpenseIndicator() == 0) {
										BigDecimal calcRate = hourTimecardDto.getExcludedPaidGross().divide(grossMultiplierScales, 6, RoundingMode.HALF_UP);
										timecardGross.setHourlyPayRate(calcRate);
										timecardGross.setPayRate(calcRate);
										timecardGross.setCalcPayRate(calcRate);
										BigDecimal payAmount =  calcRate.multiply(timecardGrossDto.getScale().multiply(hourTimecardGross.getPayUnits())).setScale(2, RoundingMode.HALF_UP);
										totalGrossLineAmount = totalGrossLineAmount.add(payAmount);
										BigDecimal diff = timecardHeaderDto.getPaidGross().subtract(totalGrossLineAmount).setScale(6, RoundingMode.HALF_UP);
										if ((diff.compareTo(BigDecimal.ZERO) > 0 && diff.compareTo(BigDecimal.ONE) < 0) || (diff.compareTo(BigDecimal.ZERO) < 0)) {
											timecardGross.setGross(payAmount.add(diff));
										} else {
											timecardGross.setGross(payAmount);
										}
									} else if (timecardGross.getActualWorkHours().compareTo(BigDecimal.ONE) == 0) {
										BigDecimal calcRate = hourTimecardGross.getPayAmount();
										timecardGross.setHourlyPayRate(calcRate);
										timecardGross.setPayRate(calcRate);
										timecardGross.setCalcPayRate(calcRate);
                                        BigDecimal payAmount = hourTimecardGross.getPayAmount().multiply(hourTimecardGross.getScale()).setScale(2, RoundingMode.HALF_UP);
										totalGrossLineAmount = totalGrossLineAmount.add(payAmount);
										BigDecimal diff = timecardHeaderDto.getPaidGross().subtract(totalGrossLineAmount).setScale(6, RoundingMode.HALF_UP);
										if ((diff.compareTo(BigDecimal.ZERO) > 0 && diff.compareTo(BigDecimal.ONE) < 0) || (diff.compareTo(BigDecimal.ZERO) < 0)) {
											timecardGross.setGross(payAmount.add(diff));
										} else {
											timecardGross.setGross(payAmount);
										}
									} else {
										BigDecimal calcRate = hourTimecardGross.getPayAmount();
										timecardGross.setHourlyPayRate(calcRate);
										timecardGross.setPayRate(calcRate);
										timecardGross.setCalcPayRate(calcRate);
										BigDecimal payAmount = hourTimecardGross.getPayAmount().multiply(hourTimecardGross.getScale()).setScale(2, RoundingMode.HALF_UP);
										timecardGross.setGross(payAmount);
									}
									if (timecardGross.getGross().compareTo(BigDecimal.ZERO) > 0) {
										saveOrUpdateTimecardGross(timecardGross);
									}
								} else {
									if (timecardGross.getDeleted() != 1 && hourTimecardGross.getExpenseOnly() == 1) {
										if (timecardGross.getGross().compareTo(BigDecimal.ZERO) > 0) {
											saveOrUpdateTimecardGross(timecardGross);
										}
									}
								}
							} else {
                                timecardGrossId = saveOrUpdateTimecardGross(timecardGross);
							}
							if(CommonUtil.nullCheck(timecardGross.getTimecardDayId()) != 0) {
								ObjectMapper mapper = new ObjectMapper();
                                // ===== Handle Errors =====
                                if (hourTimecardGross.getGrossErrors() != null && !hourTimecardGross.getGrossErrors().isEmpty()) {
                                    for (ImportTimecardMessageDto error : hourTimecardGross.getGrossErrors()) {
                                        FileNotesErrorsWarningsDto fileNotesErrorsWarningsDto = new FileNotesErrorsWarningsDto();

                                        fileNotesErrorsWarningsDto.setFileName(null);
                                        fileNotesErrorsWarningsDto.setFileReferenceId(null);
                                        fileNotesErrorsWarningsDto.setBatchId(hourTimecardDto.getBatchId());
                                        fileNotesErrorsWarningsDto.setProjectId(hourTimecardDto.getProjectId());
                                        fileNotesErrorsWarningsDto.setUpdateUser(hourTimecardDto.getUpdateUser());
                                        fileNotesErrorsWarningsDto.setFileType(FILE_TYPE_EXCEL_IMPORTS);
                                        fileNotesErrorsWarningsDto.setSourceType("TIMECARD_DAY");
                                        fileNotesErrorsWarningsDto.setSourceId(timecardGrossId);
                                        fileNotesErrorsWarningsDto.setParentTable("TCD");
                                        fileNotesErrorsWarningsDto.getNotes().add(timecardGrossDto.getNotes());

                                        // Wrap single error in a list and convert to JSON array
                                        List<ImportTimecardMessageDto> singleErrorList = new ArrayList<>();
                                        singleErrorList.add(error);
                                        fileNotesErrorsWarningsDto.setErrors(mapper.writeValueAsString(singleErrorList));

                                        fileNotesErrorsWarningsList.add(fileNotesErrorsWarningsDto);
                                    }
                                }
                                // ===== Handle Warnings =====
                                if (hourTimecardGross.getGrossWarnings() != null && !hourTimecardGross.getGrossWarnings().isEmpty()) {
                                    for (ImportTimecardMessageDto warning : hourTimecardGross.getGrossWarnings()) {
                                        FileNotesErrorsWarningsDto fileNotesErrorsWarningsDto = new FileNotesErrorsWarningsDto();

                                        fileNotesErrorsWarningsDto.setFileName(null);
                                        fileNotesErrorsWarningsDto.setFileReferenceId(null);
                                        fileNotesErrorsWarningsDto.setBatchId(hourTimecardDto.getBatchId());
                                        fileNotesErrorsWarningsDto.setProjectId(hourTimecardDto.getProjectId());
                                        fileNotesErrorsWarningsDto.setUpdateUser(hourTimecardDto.getUpdateUser());
                                        fileNotesErrorsWarningsDto.setFileType(FILE_TYPE_EXCEL_IMPORTS);
                                        fileNotesErrorsWarningsDto.setSourceType("TIMECARD_DAY");
                                        fileNotesErrorsWarningsDto.setSourceId(timecardGrossId);
                                        fileNotesErrorsWarningsDto.setParentTable("TCD");
                                        fileNotesErrorsWarningsDto.getNotes().add(timecardGrossDto.getNotes());

                                        // Wrap single warning in a list and convert to JSON array
                                        List<ImportTimecardMessageDto> singleWarningList = new ArrayList<>();
                                        singleWarningList.add(warning);
                                        fileNotesErrorsWarningsDto.setWarnings(mapper.writeValueAsString(singleWarningList));

                                        fileNotesErrorsWarningsList.add(fileNotesErrorsWarningsDto);
                                    }
                                }
							}
						}
					}
					// Save file Notes Error Warning List
					if(fileNotesErrorsWarningsList != null && fileNotesErrorsWarningsList.size() > 0 && firstCompute) {
						for(FileNotesErrorsWarningsDto fileNotesErrorsWarningsDto : fileNotesErrorsWarningsList) {
							fileNotesErrorsWarningsService.saveFileNotesErrorsWarnings(fileNotesErrorsWarningsDto);
						}
					}
				}

				if (timecardTypeId != 5) {
					this.hourTimecardDao.deleteOverridenExpenseOtherPay(hourTimecardDto.getTimecardHeaderId());
				}
				if (hourTimecardDto.getIsOverride() != null && hourTimecardDto.getIsOverride() == 1) {
					this.hourTimecardDao.updateTimecardAdjustment(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getTimecardHeaderOverridenFromId(), hourTimecardDto.getUpdateUser());
				}
				if (!firstCompute) {
					if (hourTimecardDto.getImportTimecardMessageList()!= null && !hourTimecardDto.getImportTimecardMessageList().isEmpty()) {
						this.resolveHourtimecardErrorsAndWarnings(hourTimecardDto.getImportTimecardMessageList());
					}
				}
				timecardHeaderDto = this.getHourTimecardHeaderDetail(timecardHeader.getTimecardHeaderId(), false);
				if (timecardHeaderDto != null) {
					timecardHeaderDto.setIsMinWageError(hourTimecardDto.getIsMinWageError());
					BeanUtils.copyProperties(timecardHeaderDto, hourTimecardDto);
				}
			}

			Map<String,String> result = new HashMap<String,String>();
			result = crewTimecardDao.getClientCOIErrorMessage(hourTimecardDto.getTimecardHeaderId(),hourTimecardDto.getBatchId());
			if(result != null) {
				String coiWarningMsg = CommonUtil.nullCheck(result.get("coiWarningMsg").toString());
				Integer coiEmailSentOn = Integer.valueOf(CommonUtil.nullCheck(String.valueOf(result.get("coiExpireEmailSent"))));
				String amCustomerNumb = CommonUtil.nullCheck(result.get("amCustomerNum").toString());
				if(!"".equalsIgnoreCase(coiWarningMsg)) {
					commonDao.saveAPILog(methodName, "Computing HourTimecard", "Client COI expired for TCHeaderId : -" +hourTimecardDto.getTimecardHeaderId(),updatedUser);
					hourTimecardDto.setCoiExpireWarningMsg(coiWarningMsg);
					if(0==coiEmailSentOn){
						commonDao.saveAPILog(methodName, "Computing HourTimecard", "Sending COI expire email will sent on TCHeaderId" +hourTimecardDto.getTimecardHeaderId(),updatedUser);
						String emailStatus = crewTimecardService.sendCOIErrorEmail(hourTimecardDto.getClientId(), hourTimecardDto.getBatchId(),amCustomerNumb, hourTimecardDto.getTimecardHeaderId());
						if(emailStatus.contains("successfully")) {
							crewTimecardDao.updateCOIExpireMailSentOn(hourTimecardDto.getTimecardHeaderId());
							commonDao.saveAPILog(methodName, "Computing HourTimecard", "mail sent and TCHeader table updated fro TCHeaderId" +hourTimecardDto.getTimecardHeaderId(),updatedUser);
						}
					}
					hourTimecardDto.getMessageList().add(new MessageDto(0, coiWarningMsg));
				}
			}
			/*expiry date warning*/
			List<CrewTimecardHeaderDto> crewTimecardDtoList = timecardDao.checkJobTitleExpiryForHourCard(hourTimecardDto.getTimecardHeaderId());
			if(crewTimecardDtoList != null && !crewTimecardDtoList.isEmpty()) {
				for(CrewTimecardHeaderDto crewTimecardHeaderDto : crewTimecardDtoList) {
					if(crewTimecardHeaderDto.getJobTitle() != null && crewTimecardHeaderDto.getWorkStartDate() != null) {
						String message = "";
						if(crewTimecardHeaderDto.getWorkStartDate().equalsIgnoreCase(crewTimecardHeaderDto.getWorkEndDate())) {
							message =  "Job title "+ crewTimecardHeaderDto.getJobTitle()+" on "+crewTimecardHeaderDto.getWorkStartDate()+" is expired. Please select another job title";
						} else {
							message = "Job title "+ crewTimecardHeaderDto.getJobTitle()+" on "+crewTimecardHeaderDto.getWorkStartDate()+" to "+crewTimecardHeaderDto.getWorkEndDate()+" is expired. Please select another job title";
						}
						hourTimecardDto.getMessageList().add(new MessageDto(1, hourTimecardDto.getFirstName()+" "+hourTimecardDto.getLastName()+" - "+message));
					
						// Updating TimeCard Status to ERRORED
						TimecardPaidGrossHeaderDto timecardPaidGrossHeaderDto = new TimecardPaidGrossHeaderDto();
						timecardPaidGrossHeaderDto.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
						timecardPaidGrossHeaderDto.setUpdateUser(hourTimecardDto.getUpdateUser());
						timecardService.updateTimeCardStatus(timecardPaidGrossHeaderDto, TimecardHeaderStatusUtils.getStatusValue("ERRORED"));
						hourTimecardDto.setCalcError(1);
					}
				}
			}
			if(timecardHeader.getPaidGross() == null) {
				timecardHeader.setPaidGross(BigDecimal.ZERO);
			}
			if (timecardHeader.getIsBatchDefault() == null) {
				timecardHeader.setIsBatchDefault(0);
			}

			if (hourTimecardDto.getCalcError()!=null && hourTimecardDto.getCalcError().compareTo(1)==0 ){
				timecardHeader.setCalcError(1);
			}
			if (hourTimecardDto.getIsMinWageError() == 1) {
				hourTimecardDto.getMessageList().add(new MessageDto(0, "MINIMUM WAGE RATES MAY NOT MEET GUIDELINES (SUCH RATES DIFFER BASED ON EMPLOYER SIZE AND SPECIFIC WORK LOCATION). IT IS THE COMMON LAW EMPLOYERS RESPONSIBILITY TO ENSURE APPROPRIATE MINIMUM WAGE RATES ARE PAID." +
						"\n" + "PLEASE CONTACT CAPS DIRECTLY SHOULD YOU NEED ANY MODIFICATIONS. PROCEEDING WITH THE DEFAULT RATE ASSUMES THE COMMON LAW EMPLOYERS ACKNOWLEDGEMENT AND LIABILITY."));
			}

			if(CommonUtil.nullCheck(hourTimecardDto.getTimecardHeaderId()) != 0 && hourTimecardDto.getMessageList() != null && !hourTimecardDto.getMessageList().isEmpty()) {
				List<String> incomingMessages = hourTimecardDto.getMessageList().stream()
						.map(MessageDto::getMessage)
						.distinct()
						.collect(Collectors.toList());
				List<String> unresolvedMsgs = timecardMsgDao.checkUnresolvedMsgExists(hourTimecardDto.getTimecardHeaderId(), incomingMessages);
				for(MessageDto message : hourTimecardDto.getMessageList()) {
					if (!unresolvedMsgs.contains(message.getMessage())) {
						TimecardMessage timecardMessage = new TimecardMessage();
						timecardMessage.setBatchId(hourTimecardDto.getBatchId());
						timecardMessage.setComputeMessage(message.getMessage());
						timecardMessage.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
						timecardMessage.setSSN(hourTimecardDto.getSsn());
						timecardMessage.setSeverity(message.getIsError() == 1 ? "E" : "W");
						timecardMessage.setUpdateUser(hourTimecardDto.getUpdateUser());
						timecardMessage.setIsDeleted(0);
						timecardMessage.setCreatedOn(DateUtil.getFullDate());
						timecardMessage.setProcessType("HTG");
						timecardMsgDao.insertTimecardMessageData(timecardMessage);
					}
				}
                boolean isErrorExists = hourTimecardDto.getMessageList().stream().anyMatch(msg -> msg.getIsError() == 1);
                if(isErrorExists) timecardDao.updateIsCalcError(hourTimecardDto.getTimecardHeaderId());
			}
            if(CommonUtil.nullCheck(hourTimecardDto.getEorEmployeeId())==0){
                this.mapImportTimeCardEmployee(hourTimecardDto);
            }
			hourTimecardDto.setMessageList(new ArrayList<>());
			return hourTimecardDto;
		} catch (Exception e) {
			TimecardPaidGrossHeaderDto timecardPaidGrossHeaderDto = new TimecardPaidGrossHeaderDto();
			if(hourTimecardDto.getTimecardHeaderId()!=null){
				timecardPaidGrossHeaderDto.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
				timecardPaidGrossHeaderDto.setUpdateUser(hourTimecardDto.getUpdateUser());
				timecardService.updateTimeCardStatus(timecardPaidGrossHeaderDto, TimecardHeaderStatusUtils.getStatusValue("ERRORED"));
			}
			commonDao.saveAPILog(methodName, "UpdateHourtimecard", "Exception occurred for Timecard :"+hourTimecardDto.getTimecardHeaderId()+ " " + ExceptionUtils.getStackTrace(e), hourTimecardDto.getUpdateUser() + "");
			logger.error("Exception in Class : "+ExceptionUtils.getStackTrace(e));
			throw e;
		}
	}

	private static boolean isValidFormat(String format, String value) {
		SimpleDateFormat sdf = new SimpleDateFormat(format);
		sdf.setLenient(false);
		try {
			sdf.parse(value);
			return true;
		} catch (ParseException e) {
			return false;
		}
	}
	


	private Integer saveOrUpdateProjectEmployeeOccupation(ProjectEmployeeOccupation projectEmployeeOccupation) {
		Integer occupationId = null;
		projectEmployeeOccupation = hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
		occupationId = projectEmployeeOccupation.getOccupationId();
		return occupationId;
	}

	private Long saveOrUpdateTimecardGross(TimecardGross timecardGross) {
		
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
		BigDecimal calcTimecardGross = timecardGross.getGross() == null ? BigDecimal.ZERO : timecardGross.getGross().setScale(2, RoundingMode.HALF_UP);
		timecardGross.setGross(calcTimecardGross);
        timecardGross = hourTimecardDao.saveOrUpdateTimecardGross(timecardGross);
        return timecardGross.getTimecardGrossId();
	}

	@Override
	public TimecardHeaderDto getHourTimecardHeaderDetail(Long timecardHeaderId, boolean isOverride) throws Exception {
		logger.info("HourTimecardServiceImpl -> getHourTimecardHeaderDetail");
		try {
			TimecardHeaderDto timecardHeaderDto = new TimecardHeaderDto();
			timecardHeaderDto = this.hourTimecardDao.getTimecardHeaderDetail(timecardHeaderId);
			if(timecardHeaderDto == null) {
				return null;
			}
			List<HourTimecardGrossDto> grossList = new ArrayList<HourTimecardGrossDto>();
			if (isOverride) {
				grossList = hourTimecardDao.getHourTimecardHeaderOverrideDetail(timecardHeaderId);
			} else {
				grossList = hourTimecardDao.getHourTimecardHeaderDetail(timecardHeaderId);
			}

			if (timecardHeaderDto != null && grossList != null) {
				timecardHeaderDto.setHourTimecardGrossList(grossList);
			}
			List<ImportTimecardMessageDto> importTimecardMessageList = hourTimecardDao.getHourTimecardIssues(timecardHeaderId);
			if (importTimecardMessageList != null && !importTimecardMessageList.isEmpty()) {
                timecardHeaderDto.setImportTimecardMessageList(importTimecardMessageList);
            } else {
                timecardHeaderDto.setImportTimecardMessageList(new ArrayList<ImportTimecardMessageDto>());
            }
			List<NoteDto> noteList = noteDao.getHourcardNoteList(Math.toIntExact(timecardHeaderId));
			if (noteList != null && !noteList.isEmpty()) {
				timecardHeaderDto.setNotesData(noteList);
			} else {
				timecardHeaderDto.setNotesData(null);
			}
			return timecardHeaderDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<HourTimecardGrossDto> getHourTimecardGrossList(Long timecardHeaderId) throws Exception {
		logger.info("HourTimecardServiceImpl -> getHourTimecardGrossList");
		try {
			return this.hourTimecardDao.getHourTimecardHeaderDetail(timecardHeaderId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRED, rollbackFor = Exception.class)
	public Integer updateTimecardDay(Long timecardHeaderId) throws Exception {
		logger.info("HourTimecardServiceImpl -> updateTimecardDay");
		return this.hourTimecardDao.updateTimecardDay(timecardHeaderId);
	}
	
	public void setHourTimecardDao(HourTimecardDao hourTimecardDao) {
		this.hourTimecardDao = hourTimecardDao;
	}

	@Override
	public HomeStateDto validateHomeState(HomeStateDto homeState) throws Exception {
		logger.info("HourTimecardServiceImpl -> validateHomeState");
		
		HomeStateDto homeStateDto = new HomeStateDto();
		homeStateDto = hourTimecardDao.getHomeStateLocationId(homeState.getProjectId(), homeState.getEorEmployeeId());

		if (homeStateDto.getEmployeeLocation() != null) {
			homeState.setEmployeeLocation(homeStateDto.getEmployeeLocation());
		}
		if (homeStateDto != null && homeStateDto.getProjectLocationId() != null) {
			homeState.setProjectLocationId(homeStateDto.getProjectLocationId());
			homeState.setLocationId(homeStateDto.getLocationId());
			homeState.setState(homeStateDto.getState());
			homeState.setIsError(0);
		} else {
			homeState.setIsError(1);
			if (homeStateDto != null) {
				homeState.setErrorMessage("Home State location " + homeStateDto.getEmployeeLocation() + " does not exist. Please add the Project Location.");
			} else {
				homeState.setErrorMessage("EOR Employee does not exist to match Home state location.");
			}
		}
		return homeState;
	}

	@Override
	public void deleteTimecardMessages(Map<String, Object> params) throws Exception {
		timecardMsgDao.deleteTimecardMessage(params);
	}

	@Override
	@Transactional(propagation = Propagation.REQUIRED, rollbackFor = Exception.class)
	public void updateTimecardDayOccupation(Long timecardHeaderId) throws Exception {
		logger.info("HourTimecardServiceImpl -> updateTimecardDayOccupation");
		this.hourTimecardDao.updateTimecardDayOccupation(timecardHeaderId);
	}
	
	@Override
	public String saveModifiedTkValues(String timecardTK) throws Exception{
		logger.info("CrewTimecardService -> saveModifiedTkValues");
		String currentTkJson = timecardTK;
		String previousTkJson = null;
		Integer fieldChanged  = null;
		ObjectMapper mapper = new ObjectMapper();
		Long tcHeader=0L;
		String updateUser="";
		try {
			
			TimecardTrackingKeysDto timecardTrackingKeys = mapper.readValue(timecardTK , TimecardTrackingKeysDto.class);
			
			List<HourTimecardTrackingKeysDto> hourTimecardTrackingKeys = timecardTrackingKeys.getHourTimecardTrackingKeys();
			tcHeader=hourTimecardTrackingKeys.get(0).getTimecardHeaderId();
			updateUser=hourTimecardTrackingKeys.get(0).getUserId()+"";
			
			List<ModifiedTimecardTrackingKeysDto> trackingKeys = crewTimecardDao.getTimecardTrackingKeys(tcHeader, "HourTc");
			if(trackingKeys != null) {
				previousTkJson = mapper.writeValueAsString(trackingKeys);
			}

			if(crewTimecardDao.getTimecardModifiedTkId(tcHeader,"HourTc") != null){
				fieldChanged = crewTimecardDao.updateTimecardModifiedTk(tcHeader, currentTkJson, previousTkJson, hourTimecardTrackingKeys.get(0).getUserId(), "HourTc");
			} else {
				fieldChanged = crewTimecardDao.insertTimecardModifiedTk(tcHeader, currentTkJson, previousTkJson, hourTimecardTrackingKeys.get(0).getUserId(), "HourTc");
			}
			if(fieldChanged == 1) {
				commonDao.saveAPILog("saveModifiedTkValues", "Invoking DB to update keys", "prev - "+previousTkJson+"|"+"current - "+currentTkJson, updateUser);
				crewTimecardDao.updateTrackingKeys(tcHeader);
			}else {
				return "Fail";
			}
			
			return "Success";
		}catch(Exception e) {
			commonDao.saveAPILog("saveModifiedTkValues", "Modifing traking keys", "Errored updating tracking keys for "+tcHeader, updateUser);
			logger.info("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			return "Fail";
		}
		
	}

	@Override
	public List<TaxOverrideDto> getTaxTypeList(Long timecardHeaderId) throws Exception {
		List<TaxOverrideDto> taxOverrideDto= new ArrayList<TaxOverrideDto>();
		taxOverrideDto = hourTimecardDao.getTaxTypeList(timecardHeaderId);
		return taxOverrideDto;
	}
			
	@Override
	public List<TaxOverrideDto> saveOrUpdateTaxOverrideAmount(List<TaxOverrideDto> taxOverrideDto) throws Exception {		
	
		TaxOverride taxOverride  = new TaxOverride();
		for(TaxOverrideDto taxOverrideDtoData : taxOverrideDto) { 
			if(CommonUtil.nullCheck(taxOverrideDtoData.getTcTaxOverrideId()) != 0) { 
				TaxOverride taxOverrideData = null; 
			taxOverrideData = commonDao.getEntityById(TaxOverride.class, taxOverrideDtoData.getTcTaxOverrideId());
            if( taxOverrideData.getTaxOverrideAmount() == null || taxOverrideDtoData.getTaxOverrideAmount() == null || taxOverrideData.getTaxOverrideAmount().compareTo(taxOverrideDtoData.getTaxOverrideAmount()) != 0) {
            	taxOverride.setIsDeleted(0);
    			taxOverride.setTcTaxOverrideId(taxOverrideDtoData.getTcTaxOverrideId());
    			taxOverride.setTaxTypeId(taxOverrideDtoData.getTaxTypeId());
    			taxOverride.setTimecardHeaderId(taxOverrideDtoData.getTimecardHeaderId());
    			taxOverride.setTaxOverrideAmount(taxOverrideDtoData.getTaxOverrideAmount());
    			taxOverride.setGtnTaxAmount(taxOverrideDtoData.getGtnTaxAmount());
    			taxOverride.setUpdateUser(taxOverrideDtoData.getUpdateUser());
    			hourTimecardDao.saveOrUpdateTaxOverrideAmount(taxOverride);
            }
			}else { 
				if(taxOverrideDtoData.getTaxOverrideAmount() != null) { 
					taxOverride.setIsDeleted(0);
					taxOverride.setTcTaxOverrideId(taxOverrideDtoData.getTcTaxOverrideId());
					taxOverride.setTaxTypeId(taxOverrideDtoData.getTaxTypeId()); 
					taxOverride.setTimecardHeaderId(taxOverrideDtoData.getTimecardHeaderId()); 
					taxOverride.setTaxOverrideAmount(taxOverrideDtoData.getTaxOverrideAmount());
					taxOverride.setGtnTaxAmount(taxOverrideDtoData.getGtnTaxAmount());
					taxOverride.setUpdateUser(taxOverrideDtoData.getUpdateUser());
					hourTimecardDao.saveOrUpdateTaxOverrideAmount(taxOverride); 
					} 
				} 
			}
          return taxOverrideDto;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public HourTimecardDto getUpdatedTimecardGross(TimecardPaidGrossHeaderDto timecardHeaderDto) throws Exception {
		//TimecardHeader timecardHeader = getEntityById(TimecardHeader.class, timecardHeaderDto.getTimecardHeaderId());
        TimecardHeaderDto timecardHeader = hourTimecardDao.getTimecardHeaderData(timecardHeaderDto.getTimecardHeaderId());
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		HourTimecardDto hourTimecardDto = new HourTimecardDto();
		try {
			Contract contract = getEntityById(Contract.class, timecardHeader.getContractId());
			Batch batch = getEntityById(Batch.class, timecardHeader.getBatchId());

			Map<String, Object> paramsObj = new HashMap<String, Object>();
			paramsObj = new HashMap<String, Object>();
			paramsObj.put("timecardHeaderId", timecardHeaderDto.getTimecardHeaderId());
			deleteTimecardMessages(paramsObj);

			List<HourTimecardGrossDto> hourTimecardGrossList = new ArrayList<>();
			hourTimecardDao.deleteExistingGrosses(timecardHeaderDto.getTimecardHeaderId());
			List<ProjectEmployeeOccupationDto> projectEmployeeOccupationList = projectEmployeeDao.getProjectEmployeeOccupationList(timecardHeader.getProjectEmployeeId());
			ProjectEmployeeOccupationDto projectEmp = new ProjectEmployeeOccupationDto();
			if (projectEmployeeOccupationList != null && !projectEmployeeOccupationList.isEmpty()) {
				for (ProjectEmployeeOccupationDto projEmpOcc : projectEmployeeOccupationList) {
					if (projEmpOcc.getOccupationId().equals(timecardHeader.getOccupationId())) {
						projectEmp = projEmpOcc;
						break;
					}
				}
			}
			List<BatchGrossDefaultHeaderDto> batchGrossDefaultHeaderList = new ArrayList<>();
			batchGrossDefaultHeaderList = batchDao.getBatchGrossDefaultList(timecardHeaderDto.getBatchId());
			List<GrossDto> grossList = crewTimecardDao.getTimecardGrossList(timecardHeader.getTimecardHeaderId());
			List<TimecardDto> timcardList = timecardService.getTimecardsList(timecardHeaderDto.getBatchId(), null, null, null, null, 0, null, null, 0, 200, "");
			TimecardDto timeCardObj = new TimecardDto();
			for (TimecardDto timecardDto : timcardList) {
				if (timecardDto.getTimecardHeaderId().equals(timecardHeaderDto.getTimecardHeaderId())) {
					timeCardObj = timecardDto;
					break;
				}
			}

			org.apache.commons.beanutils.BeanUtils.copyProperties(hourTimecardDto, timeCardObj);
			ProjectEmployee projectEmployee = getEntityById(ProjectEmployee.class, hourTimecardDto.getProjectEmployeeId());
			TimecardHeaderDto timecardHeaderDtoGrossList = this.getHourTimecardHeaderDetail(timecardHeader.getTimecardHeaderId(), false);
			ArrayList<GenericTimecardGrossDto> genericTimecardGrossDtoList = new ArrayList<>();
			if (grossList != null && !grossList.isEmpty()) {
				for (HourTimecardGrossDto iterObj : timecardHeaderDtoGrossList.getHourTimecardGrossList()) {
					GenericTimecardGrossDto genericTimecardGrossDto = new GenericTimecardGrossDto();
					genericTimecardGrossDto.setAmount(iterObj.getAmountBDefault());
					genericTimecardGrossDto.setAmountBDefault(iterObj.getAmountBDefault());
					genericTimecardGrossDto.setUnitbDefault(iterObj.getUnitbDefault());
					genericTimecardGrossDto.setWorkStartDate(iterObj.getWorkStartDate());
					genericTimecardGrossDto.setWorkEndDate(iterObj.getWorkEndDate());
					genericTimecardGrossDto.setProjectLocationId(iterObj.getProjectLocationId());
					genericTimecardGrossDto.setUnits(iterObj.getUnitbDefault());
					genericTimecardGrossDto.setScale(iterObj.getScale());
					genericTimecardGrossDto.setWorkCountry(iterObj.getWorkCountry());
					genericTimecardGrossDto.setWorkCountry(iterObj.getWorkCountry());
					genericTimecardGrossDto.setWorkState(iterObj.getWorkState());
					genericTimecardGrossDto.setGeoCode(iterObj.getGeoCode());
					if (iterObj.getIsHomeState() != null) {
						genericTimecardGrossDto.setIsHomeState(iterObj.getIsHomeState());
					} else {
						genericTimecardGrossDto.setIsHomeState(0);
					}
					genericTimecardGrossDto.setPayType(iterObj.getPayType());
					genericTimecardGrossDto.setPaymentTypeId(iterObj.getPayTypeId());
					genericTimecardGrossDto.setUnionId(iterObj.getUnionId());
					genericTimecardGrossDto.setUnionLocalId(iterObj.getUnionLocalId());
					genericTimecardGrossDto.setContractId(iterObj.getContractId());
					genericTimecardGrossDto.setContractName(iterObj.getContractName());
					genericTimecardGrossDto.setContractUnionId(iterObj.getContractUnionId());
					genericTimecardGrossDto.setContractUnionScheduleId(iterObj.getContractUnionScheduleId());
					genericTimecardGrossDto.setContractUnionScheduleOccupationId(iterObj.getContractUnionScheduleOccupationId());
					genericTimecardGrossDto.setOccupationCode(iterObj.getOccupationCode());
					genericTimecardGrossDto.setOccupationDescription(iterObj.getOccupationDescription());
					if (iterObj.getUnitbDefault().compareTo(BigDecimal.ZERO) != 0
							|| iterObj.getAmountBDefault().compareTo(BigDecimal.ZERO) != 0) {
						genericTimecardGrossDtoList.add(genericTimecardGrossDto);
					}

				}
			} else {
				List<ContractUnionComboDto> contractUnionComboListByContractId = contractUnionDao.getContractUnionComboListByContractId(timecardHeader.getContractId());
				for (ContractUnionComboDto contractUnionComboDto : contractUnionComboListByContractId) {
					if (contractUnionComboDto.getUnionLocalId().equals(timecardHeader.getUnionLocalId())) {
						contractUnionComboListByContractId.clear();
						contractUnionComboListByContractId.add(contractUnionComboDto);
						break;
					}
				}
				if (batchGrossDefaultHeaderList != null && !batchGrossDefaultHeaderList.isEmpty()) {
					for (BatchGrossDefaultHeaderDto iterObj : batchGrossDefaultHeaderList) {
						GenericTimecardGrossDto genericTimecardGrossDto = new GenericTimecardGrossDto();
						genericTimecardGrossDto.setAmount(iterObj.getAmount());
						genericTimecardGrossDto.setAmountBDefault(iterObj.getAmount());
						genericTimecardGrossDto.setUnitbDefault(iterObj.getUnits());
						genericTimecardGrossDto.setWorkStartDate(iterObj.getWorkStartDate());
						genericTimecardGrossDto.setWorkEndDate(iterObj.getWorkEndDate());
						genericTimecardGrossDto.setProjectLocationId(iterObj.getProjectLocationId());
						genericTimecardGrossDto.setUnits(iterObj.getUnits());
						genericTimecardGrossDto.setScale(iterObj.getScale());
						genericTimecardGrossDto.setWorkCountry(iterObj.getWorkCountry());
						genericTimecardGrossDto.setWorkCountry(iterObj.getWorkCountry());
						genericTimecardGrossDto.setWorkState(iterObj.getWorkState());
						genericTimecardGrossDto.setGeoCode(iterObj.getGeoCode());
						if (iterObj.getIsHomeState() != null) {
							genericTimecardGrossDto.setIsHomeState(iterObj.getIsHomeState());
						} else {
							genericTimecardGrossDto.setIsHomeState(0);
						}
						genericTimecardGrossDto.setPayType(iterObj.getPayType());
						genericTimecardGrossDto.setPaymentTypeId(iterObj.getPaymentTypeId());
						genericTimecardGrossDto.setUnionId(contractUnionComboListByContractId.get(0).getUnionId());
						genericTimecardGrossDto.setUnionLocalId(timecardHeader.getUnionLocalId());
						genericTimecardGrossDto.setContractId(contract.getContractId());
						genericTimecardGrossDto.setContractName(contractUnionComboListByContractId.get(0).getDescription());
						genericTimecardGrossDto.setContractUnionId(projectEmployee.getContractUnionId());
						genericTimecardGrossDto.setContractUnionScheduleId(projectEmployee.getContractUnionScheduleId());
						genericTimecardGrossDto.setContractUnionScheduleOccupationId(projectEmp.getContractUnionScheduleOccupationId());
						genericTimecardGrossDto.setOccupationCode(projectEmp.getOccupationCode());
						genericTimecardGrossDto.setOccupationDescription(projectEmp.getDescription());
						genericTimecardGrossDto.setAmountBDefault(iterObj.getAmount());
						genericTimecardGrossDto.setUnitbDefault(iterObj.getUnits());
						genericTimecardGrossDtoList.add(genericTimecardGrossDto);
					}
				}
			}



			hourTimecardDto.setContractUnionScheduleId(timecardHeader.getContractUnionScheduleId());
			hourTimecardDto.setContractUnionId(timecardHeader.getContractUnionId());
			hourTimecardDto.setUnionLocalId(timecardHeader.getUnionLocalId());

			hourTimecardDto.setIsOverride(0);
			hourTimecardDto.setContractId(contract.getContractId());
			hourTimecardDto.setContractName(contract.getContractName());
			hourTimecardDto.setProjectId(projectEmployee.getProjectId());
			if (timecardHeaderDto.getPaidGross() == null) {
				timecardHeaderDto.setPaidGross(BigDecimal.ZERO);
			}
			hourTimecardDto.setTotalGross(timecardHeaderDto.getPaidGross());
			hourTimecardDto.setPaidGross(timecardHeaderDto.getPaidGross());
			hourTimecardDto.setExcludedPaidGross(timecardHeaderDto.getPaidGross());
			hourTimecardDto.setEorId(timecardHeaderDto.getEorId());
			hourTimecardDto.setLocationId(batch.getLocationId());
			hourTimecardDto.setIsManageExcludedPaidGross(0);
			hourTimecardDto.setCalcError(0);
			hourTimecardDto.setIsPaidGrossFlow(1);
//				return hourTimecardDto;
			TimecardPaidGrossHeaderDto timecardPaidGrossHeaderDto = new TimecardPaidGrossHeaderDto();
			timecardPaidGrossHeaderDto.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
			timecardPaidGrossHeaderDto.setUpdateUser(hourTimecardDto.getUpdateUser());
			int isEscapeHourtimecard = 0;
			BigDecimal totalExcludedPaidGross = BigDecimal.ZERO;
			BigDecimal totalNonWorkedHoursAmount = BigDecimal.ZERO;
			int checkIfWorkedhours = 0;
			BigDecimal sumOfWorkedAmount = BigDecimal.ZERO;
			isProjectLocationCreated = 0;
			projectLocationCreatedDto = null;
			if (genericTimecardGrossDtoList != null && !genericTimecardGrossDtoList.isEmpty()) {
				for (GenericTimecardGrossDto batchGrossDefaultHeaderDto : genericTimecardGrossDtoList) {
					HourTimecardGrossDto hourTimecardGrossDto = new HourTimecardGrossDto();
					PaymentType paymentType = getEntityById(PaymentType.class, batchGrossDefaultHeaderDto.getPaymentTypeId());
					TimecardMessage timecardMessage = new TimecardMessage();
					if (batchGrossDefaultHeaderDto.getAmount().compareTo(BigDecimal.ZERO) > 0 || paymentType.getIsWorkedHours() == 1) {
						if (paymentType.getIsWorkedHours() == 1) {
							sumOfWorkedAmount = sumOfWorkedAmount.add(batchGrossDefaultHeaderDto.getAmount());
						}
						hourTimecardGrossDto.setWorkStartDate(batchGrossDefaultHeaderDto.getWorkStartDate());
						hourTimecardGrossDto.setWorkEndDate(batchGrossDefaultHeaderDto.getWorkEndDate());
						hourTimecardGrossDto.setUnionId(batchGrossDefaultHeaderDto.getUnionId());
						hourTimecardGrossDto.setContractName(batchGrossDefaultHeaderDto.getContractName());
						hourTimecardGrossDto.setContractUnionId(batchGrossDefaultHeaderDto.getContractUnionId());
						hourTimecardGrossDto.setUnionLocalId(batchGrossDefaultHeaderDto.getUnionLocalId());

						hourTimecardGrossDto.setContractUnionScheduleId(batchGrossDefaultHeaderDto.getContractUnionScheduleId());
						hourTimecardGrossDto.setContractUnionScheduleOccupationId(batchGrossDefaultHeaderDto.getContractUnionScheduleOccupationId());
						hourTimecardGrossDto.setCalculateRate(timecardHeader.getPayRate());
						hourTimecardGrossDto.setClientProductionJobNumberId(null);
						hourTimecardGrossDto.setContractId(timecardHeader.getContractId());
						hourTimecardGrossDto.setPayAmount(batchGrossDefaultHeaderDto.getAmount());

						//ContractUnionSchedule

						hourTimecardGrossDto.setDay(0);
						hourTimecardGrossDto.setDeleted(0);
						ContractUnionSchedule contractUnionSchedule = getEntityById(ContractUnionSchedule.class, projectEmployee.getContractUnionScheduleId());
						hourTimecardGrossDto.setIsExemptIndicator(contractUnionSchedule.getIsExemptInd());
						// hourTimecardGrossDto.setExpMask(timecardHeader.getExpMask());
						hourTimecardGrossDto.setExpMaskCorp("");
						hourTimecardGrossDto.setExpenseLocation("");

						hourTimecardGrossDto.setGuaranteeHours(BigDecimal.ZERO);
						hourTimecardGrossDto.setHourlyOTRate(timecardHeader.getHourlyOTRate());
						if(paymentType.getIsHoliday() == 1 || paymentType.getIsMisc() == 1 || paymentType.getIsExpense() == 1 || paymentType.getIsVacation() == 1){
							hourTimecardGrossDto.setActualWorkHours(BigDecimal.ZERO);
						}else{
							hourTimecardGrossDto.setActualWorkHours(batchGrossDefaultHeaderDto.getUnits());
						}
						hourTimecardGrossDto.setIsActualWork(0);
						hourTimecardGrossDto.setIsBillable(0);
						hourTimecardGrossDto.setIsCommissionable(paymentType.getIsCommissionable());
						hourTimecardGrossDto.setIsCompable(paymentType.getIsCompable());
						hourTimecardGrossDto.setIsCwftExempt(batch.getIsCfwtExempt());
						hourTimecardGrossDto.setIsExpense(paymentType.getIsExpense());
						hourTimecardGrossDto.setIsFeesable(paymentType.getIsFeesable());
						hourTimecardGrossDto.setIsHideRate(0);
						hourTimecardGrossDto.setIsHoliday(paymentType.getIsHoliday());

						hourTimecardGrossDto.setIsMisc(paymentType.getIsMisc());
						hourTimecardGrossDto.setIsMultiple(paymentType.getIsMultiple());
						hourTimecardGrossDto.setIsOverridePayAmount(0);
						hourTimecardGrossDto.setIsOverrideSickTimeHours(0);
						hourTimecardGrossDto.setIsProduction(0);
						hourTimecardGrossDto.setIsSession(paymentType.getIsSession());
						hourTimecardGrossDto.setIsSickTimeAccrual(paymentType.getIsSickTimeAccrual());
						hourTimecardGrossDto.setIsSupplementalPay(paymentType.getIsSupplementalPay());
						hourTimecardGrossDto.setIsTaxable(paymentType.getIsTaxable());
						hourTimecardGrossDto.setIsUsage(paymentType.getIsUsage());
						hourTimecardGrossDto.setIsVacation(paymentType.getIsVacation());
						hourTimecardGrossDto.setIsRegularPay(paymentType.getIsRegularPay());
						hourTimecardGrossDto.setLocationCode("");
						if (batchGrossDefaultHeaderDto.getIsHomeState() != null && batchGrossDefaultHeaderDto.getIsHomeState() != 1) {
							Integer locationId = expensesDao.getLocationId(batchGrossDefaultHeaderDto.getProjectLocationId());
							hourTimecardGrossDto.setLocationId(locationId);
						} else {
							hourTimecardGrossDto.setLocationId(0);
						}


						hourTimecardGrossDto.setMultiplier(BigDecimal.ZERO);
						hourTimecardGrossDto.setOccupationCode(batchGrossDefaultHeaderDto.getOccupationCode());
						hourTimecardGrossDto.setOccupationDescription(batchGrossDefaultHeaderDto.getOccupationDescription());
						hourTimecardGrossDto.setPayAmount(batchGrossDefaultHeaderDto.getAmount());
						hourTimecardGrossDto.setPayTypeCode(paymentType.getDescription());
						hourTimecardGrossDto.setPayTypeCodeDescription(paymentType.getPaymentType() + " - " + paymentType.getDescription());
						hourTimecardGrossDto.setPayTypeDescription(paymentType.getDescription());
						hourTimecardGrossDto.setPayType(batchGrossDefaultHeaderDto.getPayType());
						hourTimecardGrossDto.setPayTypeId(batchGrossDefaultHeaderDto.getPaymentTypeId());
						hourTimecardGrossDto.setScale(batchGrossDefaultHeaderDto.getScale());
						hourTimecardGrossDto.setPayUnits(batchGrossDefaultHeaderDto.getUnits());
						hourTimecardGrossDto.setPayRate(timecardHeader.getPayRate());
						hourTimecardGrossDto.setHourlyPayRate(timecardHeader.getHourlyPayRate());
						hourTimecardGrossDto.setIsExpenseIndicator(0);
						if (batchGrossDefaultHeaderDto.getAmount().compareTo(BigDecimal.ZERO) > 0) {
							hourTimecardGrossDto.setIsExpenseIndicator(1);
							hourTimecardGrossDto.setPayRate(batchGrossDefaultHeaderDto.getAmount());
							hourTimecardGrossDto.setHourlyPayRate(batchGrossDefaultHeaderDto.getAmount());
							hourTimecardGrossDto.setPayUnits(BigDecimal.ONE);
							if (paymentType.getIsWorkedHours() == 1) {
								checkIfWorkedhours = 1;
								totalExcludedPaidGross = totalExcludedPaidGross.add(batchGrossDefaultHeaderDto.getAmount().multiply(batchGrossDefaultHeaderDto.getScale()));
							}  else {
								hourTimecardGrossDto.setExpenseOnly(1);
								totalNonWorkedHoursAmount = totalNonWorkedHoursAmount.add(batchGrossDefaultHeaderDto.getAmount().multiply(batchGrossDefaultHeaderDto.getScale()));
							}
						} else if (paymentType.getIsWorkedHours() == 1){
							checkIfWorkedhours = 1;
						}
						hourTimecardGrossDto.setPensionHours(BigDecimal.ZERO);
						hourTimecardGrossDto.setPensionGross(BigDecimal.ZERO);
						hourTimecardGrossDto.setPensionUnits(BigDecimal.ZERO);
						hourTimecardGrossDto.setProductionJobNumber(0);
						hourTimecardGrossDto.setProjectLocationId(batchGrossDefaultHeaderDto.getProjectLocationId());
						hourTimecardGrossDto.setRevMask("");
						hourTimecardGrossDto.setRevMaskCorp("");
						hourTimecardGrossDto.setSickTimeHours(BigDecimal.TEN);
						hourTimecardGrossDto.setSortOrder(10); // ?
						hourTimecardGrossDto.setTimecardHeaderId(timecardHeader.getTimecardHeaderId());
						hourTimecardGrossDto.setTimecardDayId(0L);
						hourTimecardGrossDto.setTimecardGrossId(0L);
						hourTimecardGrossDto.setTk1Value(projectEmp.getTk1Default());
						hourTimecardGrossDto.setTk2Value(projectEmp.getTk2Default());
						hourTimecardGrossDto.setTk3Value(projectEmp.getTk3Default());
						hourTimecardGrossDto.setTk4Value(projectEmp.getTk4Default());
						hourTimecardGrossDto.setTk5Value(projectEmp.getTk5Default());
						hourTimecardGrossDto.setTk6Value(projectEmp.getTk6Default());
						hourTimecardGrossDto.setTk7Value(projectEmp.getTk7Default());
						hourTimecardGrossDto.setTk8Value(projectEmp.getTk8Default());
						hourTimecardGrossDto.setTk9Value(projectEmp.getTk9Default());
						hourTimecardGrossDto.setTk10Value(projectEmp.getTk10Default());
						hourTimecardGrossDto.setWorkLocation(batchGrossDefaultHeaderDto.getWorkLocation());
						hourTimecardGrossDto.setWorkCountry(batchGrossDefaultHeaderDto.getWorkCountry());
						hourTimecardGrossDto.setWorkState(batchGrossDefaultHeaderDto.getWorkState());
						hourTimecardGrossDto.setGeoCode(batchGrossDefaultHeaderDto.getGeoCode());
						hourTimecardGrossDto.setWorkStatus("");
						hourTimecardGrossDto.setUpdateCount(0);
						hourTimecardGrossDto.setAmountBDefault(batchGrossDefaultHeaderDto.getAmountBDefault());
						hourTimecardGrossDto.setUnitbDefault(batchGrossDefaultHeaderDto.getUnitbDefault());
						hourTimecardGrossDto.setIsHomeState(batchGrossDefaultHeaderDto.getIsHomeState());
						if (batchGrossDefaultHeaderDto.getIsHomeState() != null && batchGrossDefaultHeaderDto.getIsHomeState() == 1 && batchGrossDefaultHeaderDto.getProjectLocationId() != null) {
							HomeStateForBDDto homeStateDto = new HomeStateForBDDto();
							homeStateDto.setProjectId(hourTimecardDto.getProjectId());
							homeStateDto.setEorEmployeeId(hourTimecardDto.getEorEmployeeId());
							homeStateDto.setEorId(timecardHeaderDto.getEorId());
							homeStateDto.setContractId(contract.getContractId());
							homeStateDto.setUpdateUser(CommonUtil.nullCheck(timecardHeaderDto.getUpdateUser()));
							homeStateDto = validateHomeStateForBatchDefault(homeStateDto);
							if (homeStateDto.getIsError() == 1) {
								isEscapeHourtimecard = 1;
								String message = homeStateDto.getErrorMessage();
								hourTimecardDto.getMessageList().add(new MessageDto(1, message));
								message = hourTimecardDto.getFirstName() + " " + hourTimecardDto.getLastName() + " - " + message;
								timecardMessage.setBatchId(hourTimecardDto.getBatchId());
								timecardMessage.setComputeMessage(message);
								timecardMessage.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
								timecardMessage.setSeverity("E");
								timecardMessage.setUpdateUser(hourTimecardDto.getUpdateUser());
								timecardMessage.setIsDeleted(0);
								timecardMessage.setCreatedOn(DateUtil.getFullDate());
								timecardMessage.setProcessType("HTG-HOMEERROR");
								timecardMsgDao.insertTimecardMessageData(timecardMessage);
								timecardService.updateTimeCardStatus(timecardPaidGrossHeaderDto, TimecardHeaderStatusUtils.getStatusValue("HTGHOMEERROR"));
								hourTimecardDto.setCalcError(1);
							} else {
								hourTimecardGrossDto.setLocationId(homeStateDto.getLocationId());
								hourTimecardGrossDto.setWorkLocation(homeStateDto.getEmployeeLocation());
								hourTimecardGrossDto.setProjectLocationId(homeStateDto.getProjectLocationId());
								hourTimecardGrossDto.setWorkCountry(homeStateDto.getCountry());
								hourTimecardGrossDto.setWorkState(homeStateDto.getState());
								hourTimecardGrossDto.setGeoCode(homeStateDto.getGeoCode());
							}
						}
						hourTimecardGrossList.add(hourTimecardGrossDto);
					}
				}
				if (totalNonWorkedHoursAmount.compareTo(BigDecimal.ZERO) == 0 && checkIfWorkedhours == 0) {
					// to do
					String message = "Expense pay type must have amount or atleast one worked hour pay type should be added in batch default";
					hourTimecardDto.getMessageList().add(new MessageDto(1, message));
					message = hourTimecardDto.getFirstName() + " " + hourTimecardDto.getLastName() + " - " + message;
					TimecardMessage timecardMsg = new TimecardMessage();
					timecardMsg.setBatchId(hourTimecardDto.getBatchId());
					timecardMsg.setComputeMessage(message);
					timecardMsg.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
					timecardMsg.setSeverity("E");
					timecardMsg.setUpdateUser(hourTimecardDto.getUpdateUser());
					timecardMsg.setIsDeleted(0);
					timecardMsg.setCreatedOn(DateUtil.getFullDate());
					timecardMsg.setProcessType("HTG");
					timecardMsgDao.insertTimecardMessageData(timecardMsg);
					timecardService.updateTimeCardStatus(timecardPaidGrossHeaderDto, TimecardHeaderStatusUtils.getStatusValue("HTGHOMEERROR"));
					hourTimecardDto.setCalcError(1);
					return hourTimecardDto;
				}
			}
			if (totalExcludedPaidGross.compareTo(BigDecimal.ZERO) > 0) {
				hourTimecardDto.setIsManageExcludedPaidGross(1);
				if(timecardHeaderDto.getPaidGross().compareTo(BigDecimal.ZERO) > 0) {
					hourTimecardDto.setExcludedPaidGross(timecardHeaderDto.getPaidGross().subtract(totalExcludedPaidGross));
				} else {
					hourTimecardDto.setExcludedPaidGross(totalNonWorkedHoursAmount);
				}
			} else if (totalNonWorkedHoursAmount.compareTo(BigDecimal.ZERO) > 0 && timecardHeaderDto.getPaidGross().compareTo(BigDecimal.ZERO) == 0){
				hourTimecardDto.setExcludedPaidGross(totalNonWorkedHoursAmount);
			}

			if (isEscapeHourtimecard != 1) {
				hourTimecardDto.setWorkedHoursTotal(hourTimecardDto.getPaidGross());
				hourTimecardDto.setHourTimecardGrossList(hourTimecardGrossList);
			}
			return hourTimecardDto;
		} catch (Exception e) {
			TimecardPaidGrossHeaderDto timecardPaidGrossHeaderDto = new TimecardPaidGrossHeaderDto();
			timecardPaidGrossHeaderDto.setTimecardHeaderId(timecardHeaderDto.getTimecardHeaderId());
			timecardPaidGrossHeaderDto.setUpdateUser(timecardHeaderDto.getUpdateUser());
			timecardService.updateTimeCardStatus(timecardPaidGrossHeaderDto, TimecardHeaderStatusUtils.getStatusValue("ERRORED"));
			commonDao.saveAPILog(methodName, "getUpdatedTimecardGross", "Exception occurred for Timecard :"+timecardHeaderDto.getTimecardHeaderId()+ " " +ExceptionUtils.getStackTrace(e), timecardHeaderDto.getUpdateUser() + "");
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}


	@Override
	@Transactional(propagation = Propagation.REQUIRED)
	public List<TimecardHeaderStatusDto> getTimeCardHeaderStatusData(String timecardHeaderId) {
		 List<TimecardHeaderStatusDto> timecardHeaderDtos = hourTimecardDao.getTimeCardHeaderStatusData(timecardHeaderId);
		return timecardHeaderDtos;
	}

	public void calculateHourlyPayRateForHourTimecard(HourTimecardDto hourTimecardDto) throws Exception {
		BigDecimal minimumStateRate = BigDecimal.ZERO;
		BigDecimal dailyMinWageExempt = BigDecimal.ZERO;
		BigDecimal weeklyMinWageExempt = BigDecimal.ZERO;
		if (hourTimecardDto.getIsPaidGrossFlow() == null) {
			hourTimecardDto.setIsPaidGrossFlow(0);
		}
		try {
            if (hourTimecardDto.getHourTimecardGrossList().size() == 1) {
                HourTimecardGrossDto hourTimecardGrossDto = hourTimecardDto.getHourTimecardGrossList().get(0);
                List<Date> dateList = new ArrayList<>();
                SimpleDateFormat formatter;
                if (hourTimecardDto.getIsPaidGrossFlow() == 1) {
                    formatter = new SimpleDateFormat("MM/dd/yyyy");
                } else {
                    formatter = new SimpleDateFormat("yyyy-MM-dd");
                }
                dateList.add(formatter.parse(hourTimecardGrossDto.getWorkStartDate()));
                dateList.add(formatter.parse(hourTimecardGrossDto.getWorkEndDate()));
                boolean isEqual = areDatesareEqual(dateList);
                if (isEqual) {
                    Integer locationId = 0;
                    if (hourTimecardGrossDto.getIsRegularPay() == 1 && "NON".equals(hourTimecardGrossDto.getUnionId())) {
                        List<HtgStateMinimumWage> minimumWages = htgCalculationDao.getStateMinimumWage(hourTimecardGrossDto.getLocationId(), hourTimecardGrossDto.getWorkStartDate(), hourTimecardGrossDto.getWorkState());
                        if (minimumWages != null && !minimumWages.isEmpty()) {
                            for (HtgStateMinimumWage htgStateMinimumWage : minimumWages) {
                                if (!htgStateMinimumWage.getStateCode().equalsIgnoreCase("FED")) {
                                    minimumStateRate = htgStateMinimumWage.getMinimumWage();
                                    dailyMinWageExempt = htgStateMinimumWage.getDailyMinWageExempt();
                                    if (htgStateMinimumWage.getLocationId() > 0) {
                                        locationId = htgStateMinimumWage.getLocationId();
                                        break;
                                    }
                                }
                            }
                        }
                        if (hourTimecardDto.getEorId() == 1 && hourTimecardGrossDto.getIsExemptIndicator() == 1) {
                            if (hourTimecardGrossDto.getPayAmount().compareTo(dailyMinWageExempt) < 0) {
                                hourTimecardDto.setIsMinWageError(1);
                                if (locationId > 0) {
                                    hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than Location " + hourTimecardGrossDto.getLocationCode() + " Minimum Wage of " + dailyMinWageExempt));
                                } else {
                                    hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than State " + hourTimecardGrossDto.getLocationCode() + " Minimum Wage of " + dailyMinWageExempt));
                                }
                            }
                        } else {
                            if (hourTimecardDto.getEorId() == 3 || hourTimecardGrossDto.getIsExemptIndicator() != 1) {
                                if (hourTimecardGrossDto.getPayRate().compareTo(minimumStateRate) < 0) {
                                    hourTimecardDto.setIsMinWageError(1);
                                    if (locationId > 0) {
                                        hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than Location " + hourTimecardGrossDto.getLocationCode() + " Minimum Wage of " + minimumStateRate));
                                    } else {
                                        hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than State " + hourTimecardGrossDto.getLocationCode() + " Minimum Wage of " + minimumStateRate));
                                    }
                                } else if (hourTimecardDto.getEorId() == 3 && hourTimecardGrossDto.getPayAmount().compareTo(dailyMinWageExempt) < 0) {
                                    hourTimecardDto.setIsMinWageError(1);
                                    if (locationId > 0) {
                                        hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than Location " + hourTimecardGrossDto.getLocationCode() + " Minimum Wage of " + dailyMinWageExempt));
                                    } else {
                                        hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than State " + hourTimecardGrossDto.getLocationCode() + " Minimum Wage of " + dailyMinWageExempt));
                                    }
                                }
                            }
                        }
                    }
                } else {
                    Integer locationId = 0;
                    if (hourTimecardGrossDto.getIsRegularPay() == 1 && "NON".equals(hourTimecardGrossDto.getUnionId())) {
                        List<HtgStateMinimumWage> minimumWages = htgCalculationDao.getStateMinimumWage(hourTimecardGrossDto.getLocationId(), hourTimecardGrossDto.getWorkStartDate(), hourTimecardGrossDto.getWorkState());
                        if (minimumWages != null && !minimumWages.isEmpty()) {
                            for (HtgStateMinimumWage htgStateMinimumWage : minimumWages) {
                                if (!htgStateMinimumWage.getStateCode().equalsIgnoreCase("FED")) {
                                    minimumStateRate = htgStateMinimumWage.getMinimumWage();
                                    weeklyMinWageExempt = htgStateMinimumWage.getWeeklyMinWageExempt();
                                    if (htgStateMinimumWage.getLocationId() > 0) {
                                        locationId = htgStateMinimumWage.getLocationId();
                                        break;
                                    }
                                }
                            }
                        }
                        if (hourTimecardDto.getEorId() == 1 && hourTimecardGrossDto.getIsExemptIndicator() == 1) {
                            if (hourTimecardGrossDto.getPayAmount().compareTo(weeklyMinWageExempt) < 0) {
                                hourTimecardDto.setIsMinWageError(1);
                                if (locationId > 0) {
                                    hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than Location " + hourTimecardGrossDto.getLocationCode() + " Minimum Wage of " + weeklyMinWageExempt));
                                } else {
                                    hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than State " + hourTimecardGrossDto.getLocationCode() + " Minimum Wage of " + weeklyMinWageExempt));
                                }
                            }
                        } else if (hourTimecardDto.getEorId() == 3 || hourTimecardGrossDto.getIsExemptIndicator() != 1) {
                            if (hourTimecardDto.getEorId() == 3) {
                                if (hourTimecardGrossDto.getPayAmount().compareTo(weeklyMinWageExempt) < 0) {
                                    hourTimecardDto.setIsMinWageError(1);
                                    if (locationId > 0) {
                                        hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than Location " + hourTimecardGrossDto.getLocationCode() + " Minimum Wage of " + weeklyMinWageExempt));
                                    } else {
                                        hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than State " + hourTimecardGrossDto.getLocationCode() + " Minimum Wage of " + weeklyMinWageExempt));
                                    }
                                }
                            } else {
                                if (hourTimecardGrossDto.getPayRate().compareTo(minimumStateRate) < 0) {
                                    hourTimecardDto.setIsMinWageError(1);
                                    if (locationId > 0) {
                                        hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than Location " + hourTimecardGrossDto.getLocationCode() + " Minimum Wage of " + minimumStateRate));
                                    } else {
                                        hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than State " + hourTimecardGrossDto.getLocationCode() + " Minimum Wage of " + minimumStateRate));
                                    }
                                }
                            }
                        }
                    }
                }
            } else {
                Map<String, List<HourTimecardGrossDto>> groupedByLocOcc = hourTimecardDto.getHourTimecardGrossList().stream()
                        .collect(Collectors.groupingBy(dto -> dto.getLocationId() + "|" + dto.getOccupationCode()));
                for (Map.Entry<String, List<HourTimecardGrossDto>> entry : groupedByLocOcc.entrySet()) {
                    List<Date> dateList = new ArrayList<>();
                    SimpleDateFormat formatter;
                    if (hourTimecardDto.getIsPaidGrossFlow() == 1) {
                        formatter = new SimpleDateFormat("MM/dd/yyyy");
                    } else {
                        formatter = new SimpleDateFormat("yyyy-MM-dd");
                    }
                    boolean isSameDate = true;
                    boolean isEqual = false;
                    for (HourTimecardGrossDto hourTimecardGrossDto : entry.getValue()) {
                        if (hourTimecardGrossDto.getIsRegularPay() == 1) {
                            if ("NON".equals(hourTimecardGrossDto.getUnionId())) {
                                Date workStartDate = formatter.parse(hourTimecardGrossDto.getWorkStartDate());
                                Date workEndDate = formatter.parse(hourTimecardGrossDto.getWorkEndDate());
                                if (!workStartDate.equals(workEndDate)) {
                                    isSameDate = false;
                                }
                                if (isSameDate)
                                    dateList.add(workStartDate);
                                else
                                    break;
                            }
                        }
                    }
                    if (isSameDate)
                        isEqual = areDatesareEqual(dateList);
                    else
                        isEqual = false;

                    if (isEqual) {
                        Integer locationId = 0;
                        BigDecimal totalGrossWage = BigDecimal.ZERO;
                        int hasRegularPayRecord = 0;
                        int inHourlyChecked = 0;
                        for (HourTimecardGrossDto hourTimecardGrossDto : entry.getValue()) {
                            List<HtgStateMinimumWage> minimumWages = htgCalculationDao.getStateMinimumWage(hourTimecardGrossDto.getLocationId(), hourTimecardGrossDto.getWorkStartDate(), hourTimecardGrossDto.getWorkState());
                            if (minimumWages != null && !minimumWages.isEmpty()) {
                                for (HtgStateMinimumWage htgStateMinimumWage : minimumWages) {
                                    if (!htgStateMinimumWage.getStateCode().equalsIgnoreCase("FED")) {
                                        minimumStateRate = htgStateMinimumWage.getMinimumWage();
                                        dailyMinWageExempt = htgStateMinimumWage.getDailyMinWageExempt();
                                        if (htgStateMinimumWage.getLocationId() > 0) {
                                            locationId = htgStateMinimumWage.getLocationId();
                                            break;
                                        }
                                    }
                                }
                            }
                            if (hourTimecardGrossDto.getIsRegularPay() == 1) {
                                hasRegularPayRecord = 1;
                                if (hourTimecardDto.getEorId() == 3 || hourTimecardGrossDto.getIsExemptIndicator() != 1) {
                                    if (hourTimecardGrossDto.getPayRate().compareTo(minimumStateRate) < 0) {
                                        hourTimecardDto.setIsMinWageError(1);
                                        inHourlyChecked = 1;
                                        if (locationId > 0) {
                                            hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than Location " + entry.getValue().get(0).getLocationCode() + " Minimum Wage of " + minimumStateRate));
                                            break;
                                        } else {
                                            hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than State " + entry.getValue().get(0).getLocationCode() + " Minimum Wage of " + minimumStateRate));
                                            break;
                                        }
                                    }
                                }
                                totalGrossWage = totalGrossWage.add(hourTimecardGrossDto.getPayAmount());
                            }
                        }
                        if (hasRegularPayRecord == 1) {
                            if (hourTimecardDto.getEorId() == 1 && entry.getValue().get(0).getIsExemptIndicator() == 1) {
                                if (totalGrossWage.compareTo(dailyMinWageExempt) < 0) {
                                    hourTimecardDto.setIsMinWageError(1);
                                    if (locationId > 0) {
                                        hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than Location " + entry.getValue().get(0).getLocationCode() + " Minimum Wage of " + dailyMinWageExempt));
                                    } else {
                                        hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than State " + entry.getValue().get(0).getLocationCode() + " Minimum Wage of " + dailyMinWageExempt));
                                    }
                                }
                            } else {
                                if (hourTimecardDto.getEorId() == 3 || entry.getValue().get(0).getIsExemptIndicator() != 1) {
                                    if (hourTimecardDto.getEorId() == 3 && inHourlyChecked != 1) {
                                        if (totalGrossWage.compareTo(dailyMinWageExempt) < 0) {
                                            hourTimecardDto.setIsMinWageError(1);
                                            if (locationId > 0) {
                                                hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than Location " + entry.getValue().get(0).getLocationCode() + " Minimum Wage of " + dailyMinWageExempt));
                                            } else {
                                                hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than State " + entry.getValue().get(0).getLocationCode() + " Minimum Wage of " + dailyMinWageExempt));
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        Integer locationId = 0;
                        BigDecimal totalGrossWage = BigDecimal.ZERO;
                        int hasRegularPayRecord = 0;
                        int isHourlyChecked = 0;
                        for (HourTimecardGrossDto hourTimecardGrossDto : entry.getValue()) {
                            List<HtgStateMinimumWage> minimumWages = htgCalculationDao.getStateMinimumWage(hourTimecardGrossDto.getLocationId(), hourTimecardGrossDto.getWorkStartDate(), hourTimecardGrossDto.getWorkState());
                            if (minimumWages != null && !minimumWages.isEmpty()) {
                                for (HtgStateMinimumWage htgStateMinimumWage : minimumWages) {
                                    if (!htgStateMinimumWage.getStateCode().equalsIgnoreCase("FED")) {
                                        minimumStateRate = htgStateMinimumWage.getMinimumWage();
                                        weeklyMinWageExempt = htgStateMinimumWage.getWeeklyMinWageExempt();
                                        if (htgStateMinimumWage.getLocationId() > 0) {
                                            locationId = htgStateMinimumWage.getLocationId();
                                            break;
                                        }
                                    }
                                }
                            }
                            if (hourTimecardGrossDto.getIsRegularPay() == 1) {
                                hasRegularPayRecord = 1;
                                if (hourTimecardDto.getEorId() == 1 && hourTimecardGrossDto.getIsExemptIndicator() != 1) {
                                    if (hourTimecardGrossDto.getPayRate().compareTo(minimumStateRate) < 0) {
                                        hourTimecardDto.setIsMinWageError(1);
                                        isHourlyChecked = 1;
                                        if (locationId > 0) {
                                            hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than Location " + entry.getValue().get(0).getLocationCode() + " Minimum Wage of " + minimumStateRate));
                                            break;
                                        } else {
                                            hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than State " + entry.getValue().get(0).getLocationCode() + " Minimum Wage of " + minimumStateRate));
                                            break;
                                        }
                                    }
                                }
                                totalGrossWage = totalGrossWage.add(hourTimecardGrossDto.getPayAmount());
                            }
                        }
                        if (hasRegularPayRecord == 1) {
                            if (hourTimecardDto.getEorId() == 1 && entry.getValue().get(0).getIsExemptIndicator() == 1) {
                                if (totalGrossWage.compareTo(weeklyMinWageExempt) < 0) {
                                    hourTimecardDto.setIsMinWageError(1);
                                    if (locationId > 0) {
                                        hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than Location " + entry.getValue().get(0).getLocationCode() + " Minimum Wage of " + weeklyMinWageExempt));
                                    } else {
                                        hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than State " + entry.getValue().get(0).getLocationCode() + " Minimum Wage of " + weeklyMinWageExempt));
                                    }
                                }
                            } else {
                                if (hourTimecardDto.getEorId() == 3 || entry.getValue().get(0).getIsExemptIndicator() != 1) {
                                    if (hourTimecardDto.getEorId() == 3 && isHourlyChecked != 1) {
                                        if (totalGrossWage.compareTo(weeklyMinWageExempt) < 0) {
                                            hourTimecardDto.setIsMinWageError(1);
                                            if (locationId > 0) {
                                                hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than Location " + entry.getValue().get(0).getLocationCode() + " Minimum Wage of " + weeklyMinWageExempt));
                                            } else {
                                                hourTimecardDto.getMessageList().add(new MessageDto(0, "Rate is less than State " + entry.getValue().get(0).getLocationCode() + " Minimum Wage of " + weeklyMinWageExempt));
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        } catch (Exception e) {
            commonDao.saveAPILog("calculateHourlyPayRateForHourTimecard", "Calculate Min Wage", "Exception in Class : "+ExceptionUtils.getStackTrace(e), "");
        }
		//return hourTimecardDto;
    }

	private boolean areDatesareEqual(List<Date> dates) {
		if (dates == null || dates.isEmpty()) {
			return false;
		}
		Date firstDate = dates.get(0);
		for (Date date : dates) {
			if (!date.equals(firstDate)) {
				return false;
			}
		}
		return true;
	}


	@Override
	public HomeStateForBDDto validateHomeStateForBatchDefault(HomeStateForBDDto homeState) throws Exception {
		logger.info("HourTimecardServiceImpl -> validateHomeState");
		commonDao.saveAPILog("validateHomeStateForBatchDefault", "Validate HomeState", "Method Started "+ homeState.getEorEmployeeId(), homeState.getUpdateUser().toString());
		HomeStateForBDDto homeStateDto = new HomeStateForBDDto();
		Integer projectLocationValueExists = 0;
		try {
			if (CommonUtil.nullCheck(homeState.getEorEmployeeId()) > 0) {
				homeStateDto = hourTimecardDao.getHomeStateLocationIdforBD(homeState.getProjectId(), homeState.getEorEmployeeId(), homeState.getZip(), homeState.getLocationCode());
				if (homeStateDto != null && homeStateDto.getEmployeeLocation() != null) {
					homeState.setEmployeeLocation(homeStateDto.getEmployeeLocation());
				}
				if (homeStateDto != null && homeStateDto.getProjectLocationId() != null) {
					homeState.setProjectLocationId(homeStateDto.getProjectLocationId());
					homeState.setLocationId(homeStateDto.getLocationId());
					homeState.setState(homeStateDto.getState());
					homeState.setGeoCode(homeStateDto.getGeoCode());
					homeState.setCountry(homeStateDto.getCountry());
					homeState.setZip(homeStateDto.getZip());
					homeState.setIsError(0);
				} else {
					List<EorEmployeeDataDto> eorEmployeeDataDtos = eorEmployeeDao.getEorEmployeeDataDetails(homeState.getEorId(), homeState.getEorEmployeeId(), null);
					if (!eorEmployeeDataDtos.isEmpty() && isProjectLocationCreated == 0) {
						EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
						if (!CommonUtil.nullCheck(eorEmployeeData.getpCountry()).equalsIgnoreCase("US")) {
							if (!CommonUtil.nullCheck(eorEmployeeData.getCurrentW4FederalSuiState()).isEmpty()) {
								List<LocationDto> locationDto = hourTimecardDao.getLocationDetailsByState(eorEmployeeData.getCurrentW4FederalSuiState());
								if (!locationDto.isEmpty() && locationDto.size() == 1) {
									List<ProjectLocationDto> projectLocationDto = hourTimecardDao.getProjectLocationIdByZipCode(homeState.getProjectId(), locationDto.get(0).getZip());
									if (!projectLocationDto.isEmpty()) {
										if (projectLocationDto.size() == 0) {
											homeState.setState(locationDto.get(0).getLocationState());
											homeState.setCity(locationDto.get(0).getCity());
											homeState.setCountry(locationDto.get(0).getCountry());
											homeState.setZip(locationDto.get(0).getZip());
											homeState.setGeoCode(locationDto.get(0).getGeocode());
											homeState.setLocationId(locationDto.get(0).getLocationId());
											homeState.setIsError(0);
										} else if (projectLocationDto.size() == 1) {
											homeState.setLocationId(projectLocationDto.get(0).getLocationId());
											homeState.setProjectLocationId(projectLocationDto.get(0).getProjectLocationId());
											homeState.setCity(projectLocationDto.get(0).getCity());
											homeState.setState(projectLocationDto.get(0).getState());
											homeState.setGeoCode(projectLocationDto.get(0).getGeocode());
											homeState.setCountry(projectLocationDto.get(0).getCountry());
											homeState.setZip(projectLocationDto.get(0).getZip());
											homeState.setIsError(0);
											projectLocationValueExists = 1;
										} else {
											homeState.setIsError(1);
											homeState.setErrorMessage("There are multiple project locations for this zip : " + locationDto.get(0).getZip());
										}
									} else {
										homeState.setState(locationDto.get(0).getLocationState());
										homeState.setCity(locationDto.get(0).getCity());
										homeState.setCountry(locationDto.get(0).getCountry());
										homeState.setZip(locationDto.get(0).getZip());
										homeState.setGeoCode(locationDto.get(0).getGeocode());
										homeState.setLocationId(locationDto.get(0).getLocationId());
										homeState.setIsError(0);
									}
								} else {
									String errMsg = locationDto.isEmpty() || locationDto.size() == 0 ? "No location data found for this state " + eorEmployeeData.getCurrentW4FederalSuiState() : "Multiple state data found for Sui State : " + eorEmployeeData.getCurrentW4FederalSuiState();
									homeState.setIsError(1);
									homeState.setErrorMessage(errMsg);
								}
							} else {
								homeState.setIsError(1);
								homeState.setErrorMessage("No Sui State found for this Eor Employee : " + homeState.getEorEmployeeId());
							}
						} else {
							homeState.setState(eorEmployeeData.getpState());
							homeState.setCity(eorEmployeeData.getpCity());
							homeState.setCountry(eorEmployeeData.getpCountry());
							homeState.setZip(eorEmployeeData.getpZip().substring(0, 5));
							homeState.setGeoCode(eorEmployeeData.getpAddressGeocode());
							homeState.setIsError(0);
						}
						if (CommonUtil.nullCheck(homeState.getIsError()) == 0 && projectLocationValueExists == 0) {
							List<Integer> locationId = new ArrayList<>();
							if (CommonUtil.nullCheck(homeState.getLocationId()) > 0) {
								locationId.add(homeState.getLocationId());
							} else {
								locationId = hourTimecardDao.getLocationIdByZipCode(homeState.getZip());
							}
							// Saving Project Location
							if (!locationId.isEmpty()) {
								if (locationId.size() == 1) {
									// Checking if location exists in contract work location
									Map<String, Object> isLocationExistsInContractWorkLocation = hourTimecardDao.isLocationExistsInContractWorkLocation(homeState.getProjectId(), homeState.getContractId(), locationId.get(0));
									if (isLocationExistsInContractWorkLocation != null && !isLocationExistsInContractWorkLocation.isEmpty()) {
										Integer setupExists = (Integer) isLocationExistsInContractWorkLocation.get("setupExists");
										String locationCode = (String) isLocationExistsInContractWorkLocation.get("locationCode");
										if (setupExists == 0) {
											homeState.setIsError(1);
											homeState.setErrorMessage("This Location '"+locationCode+"' is not part of Contract Work Location");
										} else {
											ProjectLocationDto projectLocationDto = new ProjectLocationDto();
											projectLocationDto.setState(homeState.getState());
											projectLocationDto.setCity(homeState.getCity());
											projectLocationDto.setLocationId(locationId.get(0));
											projectLocationDto.setCountry(homeState.getCountry());
											projectLocationDto.setZip(homeState.getZip());
											projectLocationDto.setProjectId(homeState.getProjectId());
											projectLocationDto.setUpdateUser(homeState.getUpdateUser());
											projectLocationDto.setSource(SourceUtil.getSourceByValue(11));
											projectLocationDto.setDeleted(0);
											projectLocationDto = projectLocationService.saveOrUpdateProjectLocation(projectLocationDto);
											projectLocationCreatedDto = projectLocationDto;
											commonDao.saveAPILog("validateHomeStateForBatchDefault", "Validate HomeState", "Project location created "+ projectLocationDto.getProjectLocationId(), homeState.getUpdateUser().toString());
											if (!CommonUtil.nullCheck(projectLocationDto.getMessage()).isEmpty()) {
												homeState.setIsError(1);
												homeState.setErrorMessage(projectLocationDto.getMessage());
											} else {
												homeState.setLocationId(projectLocationDto.getLocationId());
												homeState.setProjectLocationId(projectLocationDto.getProjectLocationId());
												homeState.setState(projectLocationDto.getState());
												homeState.setGeoCode(projectLocationDto.getGeocode());
												homeState.setCountry(projectLocationDto.getCountry());
												homeState.setZip(projectLocationDto.getZip());
												homeState.setIsError(0);
												isProjectLocationCreated = 1;
											}
										}
									} else {
										homeState.setIsError(1);
										homeState.setErrorMessage("No Contract Work Location found for this project : " + homeState.getProjectId());
									}
								} else {
									homeState.setIsError(1);
									homeState.setErrorMessage("There are multiple location Ids for this zip : " + homeState.getZip());
								}
							} else {
								homeState.setIsError(1);
								homeState.setErrorMessage("No location data found for this zip code " + homeState.getZip());
							}
						}
					} else if (isProjectLocationCreated == 0) {
						homeState.setIsError(1);
						homeState.setErrorMessage("No Eor Employee record found for this eorEmployeeId : " + homeState.getEorEmployeeId());
					} else if (isProjectLocationCreated == 1 && projectLocationCreatedDto != null) {
						homeState.setLocationId(projectLocationCreatedDto.getLocationId());
						homeState.setProjectLocationId(projectLocationCreatedDto.getProjectLocationId());
						homeState.setState(projectLocationCreatedDto.getState());
						homeState.setGeoCode(projectLocationCreatedDto.getGeocode());
						homeState.setCountry(projectLocationCreatedDto.getCountry());
						homeState.setZip(projectLocationCreatedDto.getZip());
						homeState.setIsError(0);
					}
				}
			} else {
				homeState.setIsError(1);
				homeState.setErrorMessage("No Eor Employee record exist to match Home state location.");
			}
		} catch (Exception e) {
			commonDao.saveAPILog("validateHomeStateForBatchDefault", "Validate HomeState", "Exception in Class : "+ExceptionUtils.getStackTrace(e), homeState.getUpdateUser().toString());
			homeState.setIsError(1);
			homeState.setErrorMessage(e.getMessage());
		}
		return homeState;
	}

	public void saveOrUpdateTaxOverrideAmount (List<Map<String, String>> results, Long timecardHeaderId, String ssn) throws Exception{
		TaxOverride taxOverride  = new TaxOverride();
		for (Map<String, String> resultMap : results) {
			if (resultMap.get("ssn").equalsIgnoreCase(ssn)) {
				taxOverride.setTaxTypeId(Integer.parseInt(resultMap.get("taxTypeId")));
				taxOverride.setTimecardHeaderId(timecardHeaderId);
				taxOverride.setTaxOverrideAmount(new BigDecimal(resultMap.get("taxOverrideAmount")));
				taxOverride.setUpdateUser(Integer.parseInt(resultMap.get("updatedBy")));
				taxOverride.setIsDeleted(0);
				hourTimecardDao.saveOrUpdateTaxOverrideAmount(taxOverride);
			}
		}
	}

	@Override
	public BigDecimal calculateSickTimeHours(String workStartDate, String workEndDate,String occDesc, BigDecimal payUnits, Integer eorId) {
		try{
			DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
			LocalDate startDate = LocalDate.parse(workStartDate, formatter);
			LocalDate endDate = LocalDate.parse(workEndDate, formatter);

			BigDecimal eight = BigDecimal.valueOf(8);

			if ((occDesc != null && occDesc.contains("EXEMPT") && !occDesc.contains("NON EXEMPT"))
					|| eorId == 3) {

				long daysBetween = Math.abs(ChronoUnit.DAYS.between(startDate, endDate));

				if (daysBetween > 0 && payUnits.compareTo(BigDecimal.valueOf(1.00)) == 0) {
					return eight.multiply(BigDecimal.valueOf(daysBetween + 1));
				} else if (payUnits.compareTo(BigDecimal.valueOf(1.00)) <= 0) {
					return payUnits.multiply(eight);
				} else {
					return payUnits;
				}
			}
			return payUnits;
		} catch (Exception e) {
			commonDao.saveAPILog("calculateSickTimeHours", "Exception", "Exception in Class : "+ExceptionUtils.getStackTrace(e), "");
			return new BigDecimal(0.00);
		}
	}

	@Override
	public void resolveHourtimecardErrorsAndWarnings (List<ImportTimecardMessageDto> errorwarningMessageDto) throws Exception {
		Integer updateUser = errorwarningMessageDto.get(0).getUpdateUser();
		try{
			Set<String> uniqueImportErrorPairs = errorwarningMessageDto.stream()
					.filter(msg -> msg.getImportErrorId() != null)
                    .map(msg -> msg.getImportErrorId() + "-" + msg.getIsImportError() + "-" + msg.getIsCapsValidation())
					.collect(Collectors.toSet());

			for (String pair : uniqueImportErrorPairs) {
				String[] parts = pair.split("-");
				Long importErrorId = Long.valueOf(parts[0]);
				Integer isImportError = Integer.valueOf(parts[1]);
                Integer isCapsValidation = Integer.valueOf(parts[2]);
                if (isImportError == 1 || (isImportError == 0 && isCapsValidation == 1)) {
					ImportErrors importError = commonDao.getEntityById(ImportErrors.class, importErrorId);
					if (importError != null) {
						importError.setIsResolved(1); // Set resolved flag
						importError.setUpdatedBy(updateUser);
						importError.setUpdatedOn(new Date());
						importError.setUpdateCount(CommonUtil.nullCheck(importError.getUpdateCount()) + 1);
						commonDao.saveOrUpdateImportErrors(importError);
					} else {
						commonDao.saveAPILog("resolveHourtimecardWarnings",
								"resolve Hourtimecard Errors & Warnings",
								"Import Error ID not found: " + importErrorId,
								updateUser.toString());
					}
				} else if (isImportError == 0 && isCapsValidation == 0) {
					TimecardMessage timecardMessage = commonDao.getEntityById(TimecardMessage.class, importErrorId);
					if (timecardMessage != null) {
						timecardMessage.setIsResolved(1); // Set resolved flag
						timecardMessage.setUpdateUser(updateUser);
						timecardMsgDao.insertTimecardMessageData(timecardMessage);
					} else {
						commonDao.saveAPILog("resolveHourtimecardWarnings",
								"resolve Hourtimecard Errors & Warnings",
								"Timecard Message ID not found: " + importErrorId,
								updateUser.toString());
					}
				}
			}
		} catch (Exception e) {
			commonDao.saveAPILog("resolveHourtimecardWarnings", "resolve Hourtimecard Warnings",
					"Exception in Class : "+ExceptionUtils.getStackTrace(e), updateUser.toString());
			throw new Exception("Error resolving hourtimecard warnings");
		}
	}

	@Override
	public void resolveHourtimecardErrors(List<ImportTimecardMessageDto> errorMessageDto) throws Exception {
		resolveHourtimecardErrorsAndWarnings(errorMessageDto);
	}

	private List<ImportTimecardMessageDto> validateHourTimecard(HourTimecardDto hourTimecardDto) {
		List<ImportTimecardMessageDto> errorMsgList = new ArrayList<>();
		List<ImportTimecardMessageDto> timecardMsgList = new ArrayList<>();
		if (hourTimecardDto != null) {
			timecardMsgList=hourTimecardDao.getHourTimecardIssues(hourTimecardDto.getTimecardHeaderId());
			if (hourTimecardDto.getHourTimecardGrossList().size() > 1) {
				List<Integer> contractList= hourTimecardDto.getHourTimecardGrossList().stream().filter(hourcard->!hourcard.getPayTypeCode().startsWith("FR")).map(HourTimecardGrossDto::getContractId).distinct().collect(Collectors.toList());
				if(contractList!=null && contractList.size()>1){
					saveTimeCardMessage("There is more than one contract within this hourcard. Please key only one contract per hourcard.", hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), "W",hourTimecardDto.getBatchId(),hourTimecardDto.getSsn(),errorMsgList,timecardMsgList);
				}
			}
            if(EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getSsn()))) {
                saveTimeCardMessage("SSN cannot be blank.", hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), "E", hourTimecardDto.getBatchId(), hourTimecardDto.getSsn(), errorMsgList,timecardMsgList);
            }
			if (hourTimecardDto.getLastName() == null || hourTimecardDto.getLastName().isEmpty()) {
				saveTimeCardMessage("Last Name cannot be blank.", hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), "E", hourTimecardDto.getBatchId(), hourTimecardDto.getSsn(), errorMsgList,timecardMsgList);
			}
			if (hourTimecardDto.getFirstName() == null || hourTimecardDto.getFirstName().isEmpty()) {
				saveTimeCardMessage("First Name cannot be blank.", hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), "E", hourTimecardDto.getBatchId(), hourTimecardDto.getSsn(), errorMsgList,timecardMsgList);
			}
		}
		return errorMsgList;
	}

	private List<ImportTimecardMessageDto> saveTimeCardMessage(String msg, Long timecardHeaderId, Integer updateUser, String severity,Long batchId,String sscn,List<ImportTimecardMessageDto> errorMsgList,List<ImportTimecardMessageDto> timecardMsgList)  {
		try {
			if (timecardHeaderId != null && timecardHeaderId > 0 && !timecardMsgList.stream().anyMatch(data->msg.equalsIgnoreCase(data.getMessage()) && CommonUtil.nullCheck(data.getIsResolved())==0)) {
				TimecardMessage timecardMessage = new TimecardMessage();
				timecardMessage.setComputeMessage(msg);
				timecardMessage.setTimecardHeaderId(timecardHeaderId);
				timecardMessage.setUpdateUser(updateUser);
				timecardMessage.setSeverity(severity);
				timecardMessage.setCreatedOn(new Date());
				timecardMessage.setBatchId(batchId);
				timecardMessage.setSSN(sscn);
				timecardMessage.setIsDeleted(0);
				timecardMessage.setProcessType("HTG");
				ImportTimecardMessageDto importTimecardMessageDto = new ImportTimecardMessageDto();
				importTimecardMessageDto.setMessage(msg);
				importTimecardMessageDto.setImportErrorId(timecardHeaderId);
				importTimecardMessageDto.setUpdateUser(updateUser);
				importTimecardMessageDto.setSeverity(severity);
				errorMsgList.add(importTimecardMessageDto);
				timecardMsgDao.insertTimecardMessageData(timecardMessage);
			}
			errorMsgList.addAll(timecardMsgList.stream().filter(data->data.getMessage()!=null).collect(Collectors.toList()));
			return errorMsgList;
		}
		catch (Exception e) {
			commonDao.saveAPILog("saveTimeCardMessage", "Save Timecard Message", "Exception in Class : "+ExceptionUtils.getStackTrace(e), updateUser.toString());
		}
		return null;
	}


	public List<ImportTimecardMessageDto> getHourTimecardIssues (Long timecardHeaderId) {
		return hourTimecardDao.getHourTimecardIssues(timecardHeaderId);
	}

	public TimecardHeader saveOrUpdateTimecardHeader(TimecardHeader timecardHeader) {
		return hourTimecardDao.saveOrUpdateTimecardHeader(timecardHeader);
	}

	@Override
	public String getTaxFrequency(TaxFrequencyHeaderRequest taxFrequencyHeaderRequest) {
		String taxFrequency = hourTimecardDao.getTaxFrequency(taxFrequencyHeaderRequest);
		return taxFrequency;
	}

	@Override
	public void savetimecardMessage(HourTimecardDto hourTimecardDto) throws Exception{
		if (CommonUtil.nullCheck(hourTimecardDto.getTimecardHeaderId()) != 0 && hourTimecardDto.getMessageList() != null && !hourTimecardDto.getMessageList().isEmpty()) {
			for (MessageDto message : hourTimecardDto.getMessageList()) {
				TimecardMessage timecardMessage = new TimecardMessage();
				timecardMessage.setBatchId(hourTimecardDto.getBatchId());
				timecardMessage.setComputeMessage(message.getMessage());
				timecardMessage.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
				timecardMessage.setSSN(hourTimecardDto.getSsn());
				timecardMessage.setSeverity(message.getIsError() == 1 ? "E" : "W");
				timecardMessage.setUpdateUser(hourTimecardDto.getUpdateUser());
				timecardMessage.setIsDeleted(0);
				timecardMessage.setCreatedOn(DateUtil.getFullDate());
				timecardMessage.setProcessType("HTG");
				timecardMsgDao.insertTimecardMessageData(timecardMessage);
			}
			boolean isErrorExists = hourTimecardDto.getMessageList().stream().anyMatch(msg -> msg.getIsError() == 1);
			if(isErrorExists) timecardDao.updateIsCalcError(hourTimecardDto.getTimecardHeaderId());
		}
	}

	@Override
	public void deleteExistingGrosses(Long timecardHeaderId) {
		hourTimecardDao.deleteExistingGrosses(timecardHeaderId);
	}

    public void mapImportTimeCardEmployee(HourTimecardDto hourTimecard){
        List<Map<String, Object>> result = new ArrayList<Map<String, Object>>();
        String firstName = CommonUtil.nullCheck(hourTimecard.getFirstName()),lastName = CommonUtil.nullCheck(hourTimecard.getLastName()),sscn = CommonUtil.nullCheck(hourTimecard.getSsn()),taxId=hourTimecard.getTaxId(),last4Ssn = "";
        Integer alternateEmployeeId = hourTimecard.getClientEmployeeAlternateID(), eorId = hourTimecard.getEorId(), projEmpId = hourTimecard.getProjectEmployeeId(),clEmpId = hourTimecard.getClientEmployeeId(), updatedUserId = hourTimecard.getUpdateUser(), clntId = hourTimecard.getClientId();
        Long batchId =hourTimecard.getBatchId(),timecardHeaderId = hourTimecard.getTimecardHeaderId();
        if (sscn.length()>3) {
           last4Ssn = sscn.substring(sscn.length()-4);
        }
        // default message
        TimecardMessage tmsg = new TimecardMessage();
        tmsg.setBatchId(batchId);
        tmsg.setProcessType("EmployeeMapping");
        tmsg.setTimecardHeaderId(timecardHeaderId);
        tmsg.setUpdateUser(updatedUserId);
        tmsg.setSSN(sscn);
        tmsg.setCreatedOn(new Date());
        tmsg.setIsDeleted(0);
        try{
            List<EorEmployeeDto> eorMappingEmpList = this.eorEmployeeService.getEorEmployeeMatchList(firstName, lastName, sscn, eorId, alternateEmployeeId,taxId);
            if (eorMappingEmpList.size() == 1) {
                String resp = timecardService.matchEorEmployeeToTimecard(eorId,batchId ,timecardHeaderId, projEmpId,clEmpId , eorMappingEmpList.get(0).getEorEmployeeId(), updatedUserId,clntId);
                if (!"SUCCESS".equalsIgnoreCase(resp)) {
                    //hourTimecard.getMessageList().add(new MessageDto(1, "The EOR Excel:<<" + lastName + ", " + firstName + ">>  Unable to map the employee."));
                    tmsg.setSeverity("E");
                    tmsg.setComputeMessage("The EOR Excel:<<" + lastName + ", " + firstName + ">>  Unable to map the employee");
                }
                else{
                    hourTimecard.setEorEmployeeId(eorMappingEmpList.get(0).getEorEmployeeId());
                    this.timecardMsgDao.removeErrorMessage(timecardHeaderId);
                }
            } else if (eorMappingEmpList.size() > 1) {
                String ssnStr = eorMappingEmpList.get(0).getSsn();
                String empType = eorMappingEmpList.get(0).getEmployeeType();
                for (EorEmployeeDto eem : eorMappingEmpList) {
                    if (eem != null) {
                        if (!ssnStr.equals(eem.getSsn())) {
                            //hourTimecard.getMessageList().add(new MessageDto(1, "There are multiple EOR’s for the Excel:<<" + lastName + ", " + firstName + ">> Record."));
                            tmsg.setSeverity("E");
                            tmsg.setComputeMessage("There are multiple EOR’s for the Excel:<<" + lastName + ", " + firstName + ">> Record");
                        } else if (!empType.equals(eem.getEmployeeType())) {
                            Integer eorEmpId = this.eorEmployeeService.getLatestEorEmployeeIdByPaySheet(eorId,ssnStr);
                            if(CommonUtil.nullCheck(eorEmpId)==0){
                                //hourTimecard.getMessageList().add(new MessageDto(1, "The EOR Excel:<<" + lastName + ", " + firstName + ">> is assigned to multiple Employee Type’s, Please select the appropriate value."));
                                tmsg.setSeverity("E");
                                tmsg.setComputeMessage("The EOR Excel:<<" + lastName + ", " + firstName + ">> is assigned to multiple Employee Type’s, Please select the appropriate value");
                                break;
                            }
                            if((eorMappingEmpList.get(0).getEorEmployeeId()+"").equals(CommonUtil.nullCheck(eorEmpId+""))
                                    || (eorMappingEmpList.get(1).getEorEmployeeId()+"").equals(CommonUtil.nullCheck(eorEmpId+""))){
                                String resp = timecardService.matchEorEmployeeToTimecard(eorId, batchId, timecardHeaderId, projEmpId,clEmpId, eorEmpId,updatedUserId, clntId);
                                if (!"SUCCESS".equalsIgnoreCase(resp)) {
                                    //hourTimecard.getMessageList().add(new MessageDto(1, "The EOR Excel:<<" + lastName + ", " + firstName + ">>  Unable to map the employee."));
                                    tmsg.setSeverity("E");
                                    tmsg.setComputeMessage("The EOR Excel:<<" + lastName + ", " + firstName + ">>  Unable to map the employee");
                                    break;
                                }
                                else{
                                    hourTimecard.setEorEmployeeId(eorEmpId);
                                    this.timecardMsgDao.removeErrorMessage(timecardHeaderId);
                                    //hourTimecard.getMessageList().add(new MessageDto(0, "The EOR Excel:<< "+ lastName + ", " + firstName + ">> is assigned to multiple Employee Type’s, please confirm the Employee Type."));
                                    tmsg.setSeverity("W");
                                    tmsg.setComputeMessage("The EOR Excel:<< "+ lastName + ", " + firstName + ">> is assigned to multiple Employee Type’s, please confirm the Employee Type");
                                    break;
                                }
                            }
                        }
                    }
                }
            } else if(eorMappingEmpList.size()  == 0) {
				StringBuilder message = new StringBuilder()
						.append("Employee record not available with <<")
						.append(lastName).append(", ")
						.append(firstName).append(", ")
						.append(last4Ssn)
						.append(">>");
                hourTimecard.getMessageList().add(new MessageDto(1, message.toString()));
                tmsg.setSeverity("E");
                tmsg.setComputeMessage(message.toString());
				eorEmployeeMappingAuditService.processAndPersist(hourTimecard, message.toString());
			}
            if(!"".equals(CommonUtil.nullCheck(tmsg.getComputeMessage()))) {
                List<String> timecardMsg = new ArrayList<>();
                timecardMsg.add(tmsg.getComputeMessage());
                List<String> unresolvedMsgs = timecardMsgDao.checkUnresolvedMsgExists(timecardHeaderId, timecardMsg);
                if (!unresolvedMsgs.contains(tmsg.getComputeMessage())) {
                    this.timecardMsgDao.saveTimecardMessage(tmsg);
                }
            }
        }catch(Exception e){
            commonDao.saveAPILog("saveImportTimecardEmpMapping", "Exception", ExceptionUtils.getStackTrace(e), hourTimecard.getUpdateUser() == null ? "" : hourTimecard.getUpdateUser() + "");
        }
    }
}