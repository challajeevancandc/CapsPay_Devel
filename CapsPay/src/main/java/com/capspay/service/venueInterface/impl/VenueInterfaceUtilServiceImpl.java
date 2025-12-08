package com.capspay.service.venueInterface.impl;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.projects.ProjectLocationDao;
import com.capspay.dao.projects.impl.ProjectLocationDaoImpl;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dao.venueInterface.VenueInterfaceBatchDao;
import com.capspay.dao.venueInterface.VenueInterfaceEmployeeDao;
import com.capspay.dao.venueInterface.VenueInterfaceTimecardDao;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.combo.ProjectLocationComboDto;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.dto.setup.OfficeDto;
import com.capspay.dto.system.LocationDto;
import com.capspay.dto.system.TrackingKeySetDto;
import com.capspay.dto.timecard.*;
import com.capspay.dto.venueInterface.VenueInterfaceBatchDto;
import com.capspay.dto.venueInterface.VenueInterfaceEmployeeDto;
import com.capspay.dto.venueInterface.VenueInterfaceJobDto;
import com.capspay.dto.venueInterface.VenueInterfaceTimecardDto;
import com.capspay.model.batch.TaxOverride;
import com.capspay.service.projects.BatchService;
import com.capspay.service.timecard.*;
import com.capspay.service.venueInterface.VenueInterfaceEmployeeUtilService;
import com.capspay.service.venueInterface.VenueInterfaceUtilService;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;
import static com.capspay.utils.HtgConstants.HOMESTATE;
import com.capspay.utils.SourceUtil;
import com.capspay.utils.VenueInterfaceStatusEnum;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.beanutils.BeanUtilsBean;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;

@Service(value = "VenueInterfaceUtilService")
@Transactional
public class VenueInterfaceUtilServiceImpl implements VenueInterfaceUtilService {
    public static final Logger logger = LoggerFactory.getLogger(VenueInterfaceUtilServiceImpl.class);

    @Autowired
    VenueInterfaceEmployeeDao venueInterfaceEmployeeDao;

    @Autowired
    VenueInterfaceBatchDao venueInterfaceBatchDao;

    @Autowired
    VenueInterfaceTimecardDao venueInterfaceTimecardDao;

    @Autowired
    BatchService batchService;

    @Autowired
    private VenueInterfaceEmployeeUtilService venueInterfaceEmployeeUtilService;

    @Autowired
    private HourTimecardService hourTimecardService;

    @Autowired
    private FringeService fringeService;

    @Autowired
    HtgDeductionService htgDeductionService;

    @Autowired
    ProjectLocationDao projectLocationDao;

    @Autowired
    private TimecardIoService timecardIoService;

    @Autowired
    private HourTimecardDao hourTimecardDao;

    @Autowired
    private OneDaySagTimecardService oneDaySagTimecardService;

    @Autowired
    private CommonDao commonDao;

    @Autowired
    BatchEventProducerFPSProxy batchEventProducerFPSProxy;

    @Autowired
    private TimecardImportService timecardImportService;

    @Autowired
    private ProjectDao projectDao;

    @Override
    public void updateBatchStatus(VenueInterfaceBatchDto batch) throws Exception {
        batch.setStatus(VenueInterfaceStatusEnum.PROCESSED.name());
        venueInterfaceBatchDao.updateBatchStatus(batch);
    }


    public void processVenueEmployees(VenueInterfaceJobDto job) throws Exception {
        logger.info("VenueInterfaceUtilServiceImpl -> processVenueEmployees interface batch id:"+job.getVenueBatch().getInterfaceBatchId());
        if (job.getVenueEmployeeList() == null || job.getVenueEmployeeList().isEmpty()) {
            return;
        }

        // Get a list of SSNs and a list of existing EmEmployees for clientId existingEmEmployees
        List<String> ssscn = new ArrayList<String>();

        for (VenueInterfaceEmployeeDto employee : job.getVenueEmployeeList()) {
            ssscn.add(employee.getSsn());
        }

        if (ssscn.size() > 0) {
            List<ClientEmployeeDto> emEmployees = venueInterfaceEmployeeDao.getClientEmployeeBySsn(job.getClientRow().getClientId(), ssscn);
            // Create a SSN,EmEmployee map
            Map<String, ClientEmployeeDto> emEmployeeMap = new HashMap<String, ClientEmployeeDto>();
            for (ClientEmployeeDto employee : emEmployees) {
                emEmployeeMap.put(employee.getSscn(), employee);
            }
            // Get a list of VenueInterfaceEmployees that need to be created.
            // newEmployeeList
            List<VenueInterfaceEmployeeDto> newEmployeeList = new ArrayList<VenueInterfaceEmployeeDto>();
            for (VenueInterfaceEmployeeDto employee : job.getVenueEmployeeList()) {
                if (emEmployeeMap.containsKey(employee.getSsn())) {
                    continue;
                }
                // If the SSN cannot be found
                newEmployeeList.add(employee);
            }

            if (newEmployeeList != null && !newEmployeeList.isEmpty()) {
                venueInterfaceEmployeeUtilService.processNewEmployees(newEmployeeList, job);
            }
        }

    }

    @Transactional (propagation = Propagation.SUPPORTS)
    public List<TimeCardMessageDto> processVenueTimecards(VenueInterfaceJobDto job) throws Exception {
        logger.info("VenueInterfaceUtilServiceImpl -> processVenueTimecards interface batch id:"+job.getVenueBatch().getInterfaceBatchId());
        List<Map<String, String>> results = new ArrayList<>();
        List<TimeCardMessageDto> timecardMessageList = new ArrayList<TimeCardMessageDto>();

        List<Long> timecardIds = new ArrayList<Long>();
        List<OneDaySagHeaderDto> oneDaySagHeaderDtoList = new ArrayList<OneDaySagHeaderDto>();
        List<VenueInterfaceTimecardDto> invalidTimecards = new ArrayList<VenueInterfaceTimecardDto>();
        if (job.getVenueTimecardList() == null || job.getVenueTimecardList().isEmpty())
            return timecardMessageList;

        List<String> sscns = new ArrayList<String>();
        for (VenueInterfaceTimecardDto employee : job.getVenueTimecardList()) {
            sscns.add(employee.getSsn());
        }

        //Get a list of existing EmEmployees
        List<ClientEmployeeDto>  clientEmployees = venueInterfaceEmployeeDao.getClientEmployeeBySsn(job.getClientRow().getClientId(), sscns);

        // Client Employee Validation
        for (ClientEmployeeDto clientEmployee : clientEmployees) {
            for (VenueInterfaceTimecardDto timecards : job.getVenueTimecardList()) {
                if (timecards.getSsn().equals(clientEmployee.getSscn())) {
                    timecards.setEorEmployeeId(clientEmployee.getEorEmployeeId());
                    timecards.setIsCorpInd(clientEmployee.getIsCorpInd());
                    timecards.setFirstName(clientEmployee.getFirstName());
                    timecards.setLastName(clientEmployee.getLastName());
                    timecards.setEmployeeId(clientEmployee.getClientEmployeeId());
                }
            }
        }
        int isExternalUser = 0;
        //Project Location
        List<ProjectLocationComboDto> projectLocations = projectLocationDao.getProjectLocationComboList(job.getProjectRow().getProjectId(),isExternalUser);
        // Create a map for duplicate states using state+zip as the key
        Map<String, Map<String, ProjectLocationComboDto>> workLocations = new HashMap<String, Map<String, ProjectLocationComboDto>>();
        for (ProjectLocationComboDto row : projectLocations) {
            Map<String, ProjectLocationComboDto> stateZipMap = new HashMap<String, ProjectLocationComboDto>();
            if (!row.getLocationState().trim().isEmpty() && !row.getZip().isEmpty()) {
                if (workLocations.containsKey(row.getLocationState())) {
                    workLocations.get(row.getLocationState()).put(row.getLocationState() + row.getZip(), row);
                } else {
                    stateZipMap.put(row.getLocationState() + row.getZip(), row);
                    workLocations.put(row.getLocationState(), stateZipMap);
                }
            }
        }

        ProjectLocationComboDto[] projectLocationComboDto = new ProjectLocationComboDto[1];
        for (VenueInterfaceTimecardDto timecard : job.getVenueTimecardList()) {
            Map<String, ProjectLocationComboDto> stateZipMap = workLocations.get(timecard.getWorkState());
            if (stateZipMap != null) {
                if (stateZipMap.size() == 1) {
                    ProjectLocationComboDto  location = stateZipMap.values().toArray(projectLocationComboDto)[0];
                    timecard.setLocationId(location.getLocationId());
                    timecard.setProjectLocationId(location.getProjectLocationId());
                } else {
                    // Check if there is state+zip specific location - otherwise use the first row
                    ProjectLocationComboDto location = stateZipMap.get(timecard.getWorkState() + timecard.getWorkZip().trim());
                    if (location == null) {
                        location = stateZipMap.values().toArray(projectLocationComboDto)[0];
                    } else {
                        timecard.setLocationId(location.getLocationId());
                        timecard.setProjectLocationId(location.getProjectLocationId());
                    }
                }
            }
        }

        // Pay Type Validation
        List<String> payTypes = new ArrayList<String>();
        for (VenueInterfaceTimecardDto timecard : job.getVenueTimecardList()) {
            payTypes.add(timecard.getEarningsCode());
        }

        List<PayTypeDto> payTypesList = venueInterfaceTimecardDao.getPayTypeListForPayTypes(payTypes);
        for (PayTypeDto payTypeDto : payTypesList) {
            for (VenueInterfaceTimecardDto timecards : job.getVenueTimecardList()) {
                if (timecards.getEarningsCode().equals(payTypeDto.getPayType())) {
                    timecards.setPayType(payTypeDto);
                }
            }
        }

        invalidTimecards.clear();
        for (VenueInterfaceTimecardDto timecards : job.getVenueTimecardList()) {
            if (timecards.getPayType() == null) {
                invalidTimecards.add(timecards);
            }
        }
        if (invalidTimecards.size() > 0) {
            job.getVenueTimecardList().removeAll(invalidTimecards);
            for (VenueInterfaceTimecardDto timecards : invalidTimecards) {
                timecardIds.add(timecards.getInterfaceTimecardId());
            }
            this.updateTimecardStatus(timecardIds, VenueInterfaceStatusEnum.ERRORED, "VENUE TIMECARDS W/ INVALID EARNINGS_CODE / PAY_TYPE", job.getVenueBatch().getUpdateUser());
        }
        if (job.getVenueTimecardList().isEmpty()) {
            return timecardMessageList;
        }
        //fetch report group id
        Integer reportGroupId = null;
        reportGroupId = venueInterfaceTimecardDao.fetchReportGroupId(job.getProjectRow().getProjectId());

        // Construct locatiion from State
        String batchState = job.getVenueTimecardList().get(0).getWorkState();
        LocationDto batchLocation = venueInterfaceTimecardDao.getLocationByState(batchState);
        // Default Office is LA
        OfficeDto office = venueInterfaceTimecardDao.getOffceByAbrev("LA");
        BatchDto batchDto = new BatchDto();
        batchDto.setLocationId(batchLocation.getLocationId());
        batchDto.setOfficeId(office.getOfficeId());
        batchDto.setOfficeInvoiceId(office.getOfficeId());
        batchDto.setProjectId(job.getProjectRow().getProjectId());
        batchDto.setWorkStartDate(returnEarliestDate(job.getVenueTimecardList()));
        // Set some defaults
//        if(job.getVenueTimecardList().get(0).getTimecardTypeId()!=null && job.getVenueTimecardList().get(0).getTimecardTypeId().compareTo(1)==0){
//            batchDto.setBatchType("Extras");
//        }else {
//            batchDto.setBatchType("Crew");
//        }
        batchDto.setBatchType("Crew");
        batchDto.setBatchDescription("Venue Interface import # " + job.getVenueBatch().getInterfaceBatchId());
        batchDto.setBatchStatus("Open");
        batchDto.setIsAllowWalkingMeals(0);
        batchDto.setIsWaiveMp(0);
        batchDto.setIsIgnorePremiumOT(0);
        batchDto.setLiveChecksOnly(0);
        batchDto.setInvoiceId(null);
        batchDto.setUpdateUser(job.getVenueBatch().getUpdateUser());
        batchDto.setInvoiceId(null);
        batchDto.setUpdateUser(job.getVenueBatch().getUpdateUser());
        batchDto.setCreateDatetime(DateUtil.getFullDate());
        batchDto.setUpdateDatetime(DateUtil.getFullDate());
        batchDto.setReportGroupId(reportGroupId);
        batchDto.setSource("VENUE");
        batchDto.setIsInternalUse(1);
        batchDto.setPayrollSourceId(8);
        batchDto.setIsPaySheetPerTimecard(job.getProjectRow().getIsPaySheetPerTimecard());
        batchDto = batchService.saveOrUpdateBatch(batchDto);
        batchEventProducerFPSProxy.sendEvent(new BatchEventDto(batchDto.getBatchId()), ActionType.CREATE);
        job.getVenueBatch().setBatchId(batchDto.getBatchId());
        commonDao.saveAPILog("processVenueTimecards","Batch Created","Batch Created for Batch Id : "+batchDto.getBatchId(),job.getVenueBatch().getUpdateUser()+"");
        TrackingKeySetDto trakingKeysDto = venueInterfaceTimecardDao.getTrackingKeySetByProject(job.getProjectRow().getProjectId());

        Map<String, HourTimecardDto> map = new HashMap<String, HourTimecardDto>();
        List<HourTimecardGrossDto> hourTimecardGrossDto = null;
        HourTimecardGrossDto timecardGrossDto = null;
        String geoCode = null;
        OneDaySagHeaderDto oneDaySagHeaderDto = new OneDaySagHeaderDto();
        boolean isOneDaySag;
        for (VenueInterfaceTimecardDto venueInterfaceTimecardDto : job.getVenueTimecardList()) {
            geoCode = projectLocationDao.getSymmetryGeoCode(venueInterfaceTimecardDto.getWorkZip());
            timecardGrossDto = new HourTimecardGrossDto();
            String Ssn = venueInterfaceTimecardDto.getSsn();
            venueInterfaceTimecardDto.setGeoCode(geoCode);
//            if(venueInterfaceTimecardDto.getTimecardTypeId()!=null && venueInterfaceTimecardDto.getTimecardTypeId().compareTo(1)==0) {
//                oneDaySagHeaderDto=new OneDaySagHeaderDto();
//                oneDaySagHeaderDto.setProjectLocationId(venueInterfaceTimecardDto.getProjectLocationId());
//                oneDaySagHeaderDto.setLocationId(venueInterfaceTimecardDto.getLocationId());
//                oneDaySagHeaderDto.setWorkLocation(venueInterfaceTimecardDto.getWorkCountry());
//                oneDaySagHeaderDto.setStartOfWeek(venueInterfaceTimecardDto.getWorkStartDate());
//                oneDaySagHeaderDto.setWorkState(venueInterfaceTimecardDto.getWorkState());
//                oneDaySagHeaderDto.setProjectEmployeeId(venueInterfaceTimecardDto.getProjectEmployeeId());
//                oneDaySagHeaderDto.setEmployeeId(venueInterfaceTimecardDto.getEmployeeId());
//                oneDaySagHeaderDto.setContractId(venueInterfaceTimecardDto.getContractId());
//                oneDaySagHeaderDto.setContractType(job.getProjectRow().getContractType());
//                oneDaySagHeaderDto.setOccupationCode(venueInterfaceTimecardDto.getOccupationCode());
//                oneDaySagHeaderDto.setNegotiationRate(venueInterfaceTimecardDto.getPaidRate());
//                oneDaySagHeaderDto.setTimecardTypeId(venueInterfaceTimecardDto.getTimecardTypeId());
//                oneDaySagHeaderDto.setUpdateCount(venueInterfaceTimecardDto.getUpdateCount() == null ? 0 : venueInterfaceTimecardDto.getUpdateCount() + 1);
//                oneDaySagHeaderDto.setTimecardDayId(null);
//                oneDaySagHeaderDto.setUnionLocalId(venueInterfaceTimecardDto.getUnionLocalId());
//                oneDaySagHeaderDto.setTimecardType("1DSAG");
//                oneDaySagHeaderDto.setEorEmployeeId(venueInterfaceTimecardDto.getEorEmployeeId());
//                oneDaySagHeaderDto.setVoucherNumber(venueInterfaceTimecardDto.getVoucherNumber());
//                oneDaySagHeaderDto.setUnionId(venueInterfaceTimecardDto.getUnionId());
//                oneDaySagHeaderDto.setOccupationCode(venueInterfaceTimecardDto.getOccupationCode());
//                oneDaySagHeaderDto.setNegotiationRate(venueInterfaceTimecardDto.getPaidRate());
//                oneDaySagHeaderDto.setGuaranteeHours(venueInterfaceTimecardDto.getGuaranteeHours());
//                oneDaySagHeaderDto.setTaxFrequency(venueInterfaceTimecardDto.getTaxFrequency());
//                oneDaySagHeaderDto.setProjectId(job.getProjectRow().getProjectId());
//                oneDaySagHeaderDto.setBatchId(batchDto.getBatchId());
//                oneDaySagHeaderDto.setBatchStatus("Open");
//                oneDaySagHeaderDto.setBatchType("Extras");
//                oneDaySagHeaderDto.setSsn(venueInterfaceTimecardDto.getSsn());
//                oneDaySagHeaderDto.setFirstName(venueInterfaceTimecardDto.getFirstName());
//                oneDaySagHeaderDto.setLastName(venueInterfaceTimecardDto.getLastName());
//                oneDaySagHeaderDto.setProjectName(job.getProjectRow().getProjectName());
//                oneDaySagHeaderDto.setRoundedGross(BigDecimal.ZERO);
//                oneDaySagHeaderDto.setClientId(job.getClientRow().getClientId());
//                oneDaySagHeaderDto.setTimecardDayId(1l);
//                oneDaySagHeaderDto.setSource(SourceUtil.getSourceByValue(8));
//                oneDaySagHeaderDto.setPayRate(venueInterfaceTimecardDto.getPaidRate());
//                oneDaySagHeaderDto.setRateUnit("D");
//                oneDaySagHeaderDto.setMeal1Start(venueInterfaceTimecardDto.getMeal1Start());
//                oneDaySagHeaderDto.setMeal1Finish(venueInterfaceTimecardDto.getMeal1Finish());
//                oneDaySagHeaderDto.setMeal1Grace(venueInterfaceTimecardDto.getMeal1Grace());
//                oneDaySagHeaderDto.setMeal2Start(venueInterfaceTimecardDto.getMeal2Start());
//                oneDaySagHeaderDto.setMeal2Finish(venueInterfaceTimecardDto.getMeal2Finish());
//                oneDaySagHeaderDto.setMeal2Wrap(venueInterfaceTimecardDto.getMeal2Wrap());
//                oneDaySagHeaderDto.setTravelFinishBeforeWork(venueInterfaceTimecardDto.getTravelFinishBeforeWork());
//                oneDaySagHeaderDto.setTravelStartBeforeWork(venueInterfaceTimecardDto.getTravelStartBeforeWork());
//                oneDaySagHeaderDto.setTravelStartAfterWork(venueInterfaceTimecardDto.getTravelStartAfterWork());
//                oneDaySagHeaderDto.setTravelFinishAfterWork(venueInterfaceTimecardDto.getTravelFinishAfterWork());
//                oneDaySagHeaderDto.setIsHoliday(0);
//                oneDaySagHeaderDto.setIsNdb(venueInterfaceTimecardDto.getIsNdb());
//                oneDaySagHeaderDto.setIsWaiveMp(0);
//                oneDaySagHeaderDto.setNdbStart(venueInterfaceTimecardDto.getNdbStart());
//                oneDaySagHeaderDto.setNdbEnd(venueInterfaceTimecardDto.getNdbEnd());
//                oneDaySagHeaderDto.setWorkStartingTime(venueInterfaceTimecardDto.getWorkStartingTime());
//                oneDaySagHeaderDto.setWorkEndTime(venueInterfaceTimecardDto.getWorkEndTime());
//                oneDaySagHeaderDto.setWardrobe(venueInterfaceTimecardDto.getWardrobe());
//                oneDaySagHeaderDto.setMiles(null);
//                oneDaySagHeaderDto.setIsAuto(0);
//                oneDaySagHeaderDto.setAuto(null);
//                oneDaySagHeaderDto.setIsWet(venueInterfaceTimecardDto.getIsWet());
//                oneDaySagHeaderDto.setIsDust(venueInterfaceTimecardDto.getIsDust());
//                oneDaySagHeaderDto.setIsSmoke(venueInterfaceTimecardDto.getIsSmoke());
//                oneDaySagHeaderDto.setIsSnow(venueInterfaceTimecardDto.getIsSnow());
//                oneDaySagHeaderDto.setIsWig(venueInterfaceTimecardDto.getIsWig());
//                oneDaySagHeaderDto.setIsMakeUp(venueInterfaceTimecardDto.getIsMakeUp());
//                oneDaySagHeaderDto.setBump(venueInterfaceTimecardDto.getBump());
//                oneDaySagHeaderDto.setAllowance(venueInterfaceTimecardDto.getAllowance());
//                oneDaySagHeaderDto.setProps(venueInterfaceTimecardDto.getProps());
//                oneDaySagHeaderDto.setWorkStatusDescription(null);
//                oneDaySagHeaderDto.setIsPhotoDouble(venueInterfaceTimecardDto.getIsPhotoDouble());
//                oneDaySagHeaderDto.setAdjustment(venueInterfaceTimecardDto.getAdjustment());
//                oneDaySagHeaderDto.setForeignUse(venueInterfaceTimecardDto.getForeignUse());
//                oneDaySagHeaderDto.setAdditionalSpot(venueInterfaceTimecardDto.getAdditionalSpot());
//                oneDaySagHeaderDto.setIntegrationFee(venueInterfaceTimecardDto.getIntegrationFee());
//                oneDaySagHeaderDto.setNotes("Batch "+batchDto.getBatchId());
//                oneDaySagHeaderDto.setIsFlagged(venueInterfaceTimecardDto.getIsFlagged());
//                oneDaySagHeaderDto.setEstimatedGross(BigDecimal.ZERO);
//                oneDaySagHeaderDto.setClientType(job.getClientRow().getClientType());
//                oneDaySagHeaderDto.setPrevTimecardType(null);
//                oneDaySagHeaderDto.setPrevTimecardTypeId(null);
//                oneDaySagHeaderDto.setWorkStatus(null);
//                oneDaySagHeaderDto.setIsSickTimeAccrual(0);
//                oneDaySagHeaderDto.setIsClientUser(isExternalUser);
//                oneDaySagHeaderDto.setGuaranteeHours(venueInterfaceTimecardDto.getGuaranteeHours());
//                oneDaySagHeaderDto.setIsHtgCaluculate(1);
//                oneDaySagHeaderDto.setDeleted(0);
//                oneDaySagHeaderDto.setContractUnionScheduleOccupationId(venueInterfaceTimecardDto.getContractUnionScheduleOccupationId());
//                isOneDaySag=true;
//                oneDaySagHeaderDtoList.add(oneDaySagHeaderDto);
//            }
            if (map.containsKey(Ssn)) {
                timecardGrossDto = getHourcardGrossLines(venueInterfaceTimecardDto, trakingKeysDto);
                if (timecardGrossDto.getLocationCode() != null && timecardGrossDto.getLocationCode().equals(HOMESTATE)) {
                    map.get(Ssn).setIsHomeState(1);
                }
                map.get(Ssn).getHourTimecardGrossList().add(timecardGrossDto);
            } else {
                hourTimecardGrossDto = new ArrayList<HourTimecardGrossDto>();
                timecardGrossDto = getHourcardGrossLines(venueInterfaceTimecardDto, trakingKeysDto);

                hourTimecardGrossDto.add(timecardGrossDto);

                // Create hour card header
                HourTimecardDto hourTimecardDto = new HourTimecardDto();
                BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
                BeanUtils.copyProperties(hourTimecardDto, timecardGrossDto);

                hourTimecardDto.setHourTimecardGrossList(hourTimecardGrossDto);

                hourTimecardDto.setProjectId(job.getProjectRow().getProjectId());
                hourTimecardDto.setClientId(job.getClientRow().getClientId());
                hourTimecardDto.setBatchId(batchDto.getBatchId());
                hourTimecardDto.setBatchType(batchDto.getBatchType());
                hourTimecardDto.setUpdateUser(timecardGrossDto.getUserId());
                hourTimecardDto.setClientEmployeeId(venueInterfaceTimecardDto.getEmployeeId());
                hourTimecardDto.setStartOfWeek(timecardGrossDto.getWorkStartDate());
                hourTimecardDto.setWorkStartWeek(timecardGrossDto.getWorkStartDate());
                hourTimecardDto.setGuaranteeDays(0);
                hourTimecardDto.setGuaranteeHours(BigDecimal.ZERO);

                if (timecardGrossDto.getLocationCode().equals(HOMESTATE)) {
                    hourTimecardDto.setIsHomeState(1);
                }
                map.put(Ssn, hourTimecardDto);
            }
            map.get(Ssn).setTimecardTypeId(venueInterfaceTimecardDto.getTimecardTypeId());
        }

        for (Map.Entry<String, HourTimecardDto> entry : map.entrySet()) {
            HourTimecardDto hourTimecardDto =entry.getValue();
            HomeStateDto homeStateDto = new HomeStateDto();
//            if(hourTimecardDto.getTimecardTypeId()!=null && hourTimecardDto.getTimecardTypeId().compareTo(1)==0){
//                List<TimecardGrossDto> timecardGrossList = new ArrayList<>();
//                List<CrewTimecardDayDto> timecardDayList = new ArrayList<>();
//                CrewTimecardDayDto crewTimecardDayDto= new CrewTimecardDayDto();
//                org.springframework.beans.BeanUtils.copyProperties(hourTimecardGrossDto,crewTimecardDayDto);
//                timecardDayList.add(crewTimecardDayDto);
//                for(HourTimecardGrossDto hourTimecardGross:hourTimecardDto.getHourTimecardGrossList()){
//                    TimecardGrossDto crewTimecardDto = new TimecardGrossDto();
//                    org.springframework.beans.BeanUtils.copyProperties(hourTimecardGross,crewTimecardDto);
//                    timecardGrossList.add(crewTimecardDto);
//                }
//                for(CrewTimecardDayDto day:timecardDayList){
//                    day.setTimecardGrossList(timecardGrossList);
//                }
//                oneDaySagHeaderDto.setTimecardDayList(timecardDayList);
//            }else{
                if (hourTimecardDto.getIsHomeState()!=null && hourTimecardDto.getIsHomeState() == 1) {
                    HomeStateDto homeState = new HomeStateDto();
                    homeState.setBatchId(hourTimecardDto.getBatchId());
                    homeState.setProjectId(hourTimecardDto.getProjectId());
                    homeState.setEorEmployeeId(hourTimecardDto.getEorEmployeeId());
                    homeState.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
                    homeState.setUpdateUser(hourTimecardDto.getUpdateUser());
                    homeState.setProcessType("HRC");

                    homeStateDto = hourTimecardService.validateHomeState(homeState);
                    if (homeStateDto != null && homeStateDto.getIsError() == 0) {
                        hourTimecardDto.setHomeStateLocationId(homeStateDto.getLocationId());
                        hourTimecardDto.setHomeStateProjectLocationId(homeStateDto.getProjectLocationId());
                        hourTimecardDto.setHomeStateWorkLocation(homeStateDto.getState());
                    } else if (homeStateDto != null && homeStateDto.getIsError() == 1) {
                        hourTimecardDto.setIsHomeState(1);
                    }
                }
                hourTimecardDto.setSource(SourceUtil.getSourceByValue(8));

                Map<String, Object> details = projectDao.getProjectDetailsByBatchId(hourTimecardDto.getBatchId());
                if (details != null) {
                    hourTimecardDto.setPayPeriodSOW( (String) details.get("payPeriodSOW"));
                    if (details.get("hasPayPeriod") != null) {
                        Boolean hasPayPeriod = Boolean.parseBoolean(details.get("hasPayPeriod").toString());
                        hourTimecardDto.setHasPayPeriod(hasPayPeriod ? 1 : 0);
                    }
                }

                if(CommonUtil.nullCheck(hourTimecardDto.getHasPayPeriod()) == 1 && "Semi-Monthly".equalsIgnoreCase(CommonUtil.nullCheck(hourTimecardDto.getPayPeriodSOW()))) {
                    Map<String, Object> defaultValue = timecardImportService.validateTimecardDates(hourTimecardDto.getHourTimecardGrossList());
                    if (defaultValue != null && !defaultValue.isEmpty()) {
                        if (defaultValue.get("isValid") != null && !(Boolean) defaultValue.get("isValid")) {
                            hourTimecardDto.getMessageList().add(new MessageDto(1, defaultValue.get("error").toString()));
                            hourTimecardDto.setCalcError(1);
                        }
                    }
                }
                hourTimecardDto = hourTimecardService.saveOrUpdateHourTimecard(hourTimecardDto);
                commonDao.saveAPILog("processVenueTimecards","Timecard Created","Timecard Created for Timecard Id : "+hourTimecardDto.getTimecardHeaderId(),job.getVenueBatch().getUpdateUser()+"");
                if (homeStateDto != null && homeStateDto.getIsError() == 1) {
                    TimeCardMessageDto timecardMessage = new TimeCardMessageDto();
                    timecardMessage.setBatchId(hourTimecardDto.getBatchId());
                    timecardMessage.setComputeMessage(homeStateDto.getErrorMessage());
                    timecardMessage.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
                    timecardMessage.setSeverity("E");
                    timecardMessage.setUpdateUser(hourTimecardDto.getUpdateUser());
                    timecardMessage.setDeleted(0);
                    timecardMessage.setCreatedOn(DateUtil.getFullDate());
                    timecardMessageList.add(timecardMessage);
                }
                // Caclulate fringes
                Integer result = -1;

                if ("ACCR-PAYOUT".equalsIgnoreCase(hourTimecardDto.getBatchType())) {
                    result = fringeService.calculateTimeCardFringes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), true, false);
                    if (result < 0) {
                        hourTimecardDto.setFringeStatus("fringeError");
                    }
                } else {
                    result = fringeService.calculateTimeCardFringes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), true, true);
                    if (result < 0) {
                        hourTimecardDto.setFringeStatus("fringeError");
                    }
                }

                if (result >= 0) {
                    timecardIoService.updatePayCodes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getBatchId());
                }

                results = venueInterfaceTimecardDao.getVenueInterfaceTimecardTaxOverrideDataByBatch(job.getVenueBatch().getInterfaceBatchId());

                if(results!=null && !results.isEmpty()) {
                    hourTimecardService.saveOrUpdateTaxOverrideAmount(results, hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getSsn());
                }
            }
       // }
//        if(oneDaySagHeaderDto!=null && oneDaySagHeaderDto.getTimecardTypeId()!=null && oneDaySagHeaderDto.getTimecardTypeId().compareTo(1)==0){
//            for(OneDaySagHeaderDto oneDaySagHeader:oneDaySagHeaderDtoList){
//                oneDaySagHeader.setTimecardDayList(oneDaySagHeaderDto.getTimecardDayList());
//                oneDaySagTimecardService.saveOrUpdateOneDaySagTimecard(oneDaySagHeader, new HashMap<>());
//            }
//        }

        return timecardMessageList;
    }

    private HourTimecardGrossDto getHourcardGrossLines(VenueInterfaceTimecardDto venueInterfaceTimecardDto, TrackingKeySetDto trakingKeysDto) {
        Pattern pattern = Pattern.compile("WORK-DIV|WORK-DEPT|JOB-GL|PROJ-GL|COSTCODE|AICP#"); // Requires all uppercase values!
        HourTimecardGrossDto timecardGrossDto = new HourTimecardGrossDto();
        PayTypeDto payType = venueInterfaceTimecardDto.getPayType();

        timecardGrossDto.setActualWorkHours(BigDecimal.ZERO);
        timecardGrossDto.setScale(venueInterfaceTimecardDto.getScaleRate());
        timecardGrossDto.setPayRate(venueInterfaceTimecardDto.getPaidRate());
        timecardGrossDto.setContractId(venueInterfaceTimecardDto.getContractId());
        timecardGrossDto.setUnionId(venueInterfaceTimecardDto.getUnionId());
        timecardGrossDto.setUnionLocalId(venueInterfaceTimecardDto.getUnionLocalId());
        timecardGrossDto.setContractUnionId(venueInterfaceTimecardDto.getContractUnionId());
        timecardGrossDto.setContractUnionScheduleOccupationId(venueInterfaceTimecardDto.getContractUnionScheduleOccupationId());
        timecardGrossDto.setContractUnionScheduleId(venueInterfaceTimecardDto.getContractUnionScheduleId());
        timecardGrossDto.setClientProductionJobNumberId(venueInterfaceTimecardDto.getClientProdJobNumberId());
        timecardGrossDto.setPayType(venueInterfaceTimecardDto.getEarningsCode());
        timecardGrossDto.setWorkState(venueInterfaceTimecardDto.getWorkState());
        timecardGrossDto.setWorkStartDate(venueInterfaceTimecardDto.getWorkStartDate());
        timecardGrossDto.setWorkEndDate(venueInterfaceTimecardDto.getWorkEndDate());
        timecardGrossDto.setDeleted(0);
        timecardGrossDto.setEorEmployeeId(venueInterfaceTimecardDto.getEorEmployeeId());
        timecardGrossDto.setSsn(venueInterfaceTimecardDto.getSsn());
        timecardGrossDto.setFirstName(venueInterfaceTimecardDto.getFirstName());
        timecardGrossDto.setLastName(venueInterfaceTimecardDto.getLastName());
        timecardGrossDto.setIsHideRate(0);
        timecardGrossDto.setIsMultiple(0);
        timecardGrossDto.setSickTimeHours(BigDecimal.ZERO);
        timecardGrossDto.setIsOverrideSickTimeHours(0);
        timecardGrossDto.setSortOrder(0);
        timecardGrossDto.setPayTypeId(payType.getPayTypeId());
        timecardGrossDto.setPayTypeCode(payType.getDescription());
        timecardGrossDto.setPayTypeDescription(payType.getDescription());
        timecardGrossDto.setIsUsage(payType.getIsUsage());
        timecardGrossDto.setIsVacation(payType.getIsVacation());
        timecardGrossDto.setIsHoliday(payType.getIsHoliday());
        timecardGrossDto.setIsTaxable(payType.getIsTaxable());
        timecardGrossDto.setIsMisc(payType.getIsMisc());
        timecardGrossDto.setIsFringeable(payType.getIsFringeable());
        timecardGrossDto.setIsCommissionable(payType.getIsCommissionable());
        timecardGrossDto.setIsFeesable(payType.getIsFeesable());
        timecardGrossDto.setIsDeductionCalculated(venueInterfaceTimecardDto.getIsDeduction());
        timecardGrossDto.setIsExpense(payType.getIsExpense());
        timecardGrossDto.setLocationId(venueInterfaceTimecardDto.getLocationId());
        timecardGrossDto.setStartOfWeek(venueInterfaceTimecardDto.getWeekStartDate());
        timecardGrossDto.setGeoCode(venueInterfaceTimecardDto.getGeoCode());
        timecardGrossDto.setProjectLocationId(venueInterfaceTimecardDto.getProjectLocationId());
        timecardGrossDto.setUserId(venueInterfaceTimecardDto.getUpdateUser());
        timecardGrossDto.setLocationCode(venueInterfaceTimecardDto.getLocationCode());
        timecardGrossDto.setIsActualWork(0);
        timecardGrossDto.setIsBillable(0);

        BigDecimal payAmount = venueInterfaceTimecardDto.getScaleRate().multiply(venueInterfaceTimecardDto.getPaidRate().multiply(venueInterfaceTimecardDto.getWorkUnits()));
        timecardGrossDto.setPayAmount(payAmount.setScale(2, RoundingMode.HALF_UP));

        if (venueInterfaceTimecardDto.getIsCorpInd() != null && venueInterfaceTimecardDto.getIsCorpInd() == 1) {
            timecardGrossDto.setRevMask(payType.getRevMaskCorp());
            timecardGrossDto.setExpMask(payType.getExpMaskCorp());
        } else {
            timecardGrossDto.setRevMask(payType.getRevMask());
            timecardGrossDto.setExpMask(payType.getExpMask());
        }

        if (payType.getIsFringeable() != null && payType.getIsFringeable() == 1) {
            timecardGrossDto.setPensionHours(venueInterfaceTimecardDto.getWorkUnits());
        }
        else {
            timecardGrossDto.setPensionHours(BigDecimal.ZERO);
        }


        timecardGrossDto.setPayUnits(venueInterfaceTimecardDto.getWorkUnits());

        String tkName = trakingKeysDto.getTk1Name();
        if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
            if (tkName.matches("WORK-DIV")) {
                timecardGrossDto.setTk1Value(venueInterfaceTimecardDto.getWorkDivision());
            } else if (tkName.matches("WORK-DEPT")) {
                timecardGrossDto.setTk1Value(venueInterfaceTimecardDto.getWorkDepartment());
            } else if (tkName.matches("JOB-GL")) {
                timecardGrossDto.setTk1Value(venueInterfaceTimecardDto.getJobGl());
            } else if (tkName.matches("PROJ-GL")) {
                timecardGrossDto.setTk1Value(venueInterfaceTimecardDto.getProjectGl());
            } else if (tkName.matches("COSTCODE")) {
                timecardGrossDto.setTk1Value(venueInterfaceTimecardDto.getCostCode());
            } else if (tkName.matches("AICP#")) {
                timecardGrossDto.setTk1Value(venueInterfaceTimecardDto.getCostCode());
            }
        } else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
            timecardGrossDto.setTk1Value(venueInterfaceTimecardDto.getCostCode());
        }

        tkName = trakingKeysDto.getTk2Name();
        if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
            if (tkName.matches("WORK-DIV")) {
                timecardGrossDto.setTk2Value(venueInterfaceTimecardDto.getWorkDivision());
            } else if (tkName.matches("WORK-DEPT")) {
                timecardGrossDto.setTk2Value(venueInterfaceTimecardDto.getWorkDepartment());
            } else if (tkName.matches("JOB-GL")) {
                timecardGrossDto.setTk2Value(venueInterfaceTimecardDto.getJobGl());
            } else if (tkName.matches("PROJ-GL")) {
                timecardGrossDto.setTk2Value(venueInterfaceTimecardDto.getProjectGl());
            } else if (tkName.matches("COSTCODE")) {
                timecardGrossDto.setTk2Value(venueInterfaceTimecardDto.getCostCode());
            } else if (tkName.matches("AICP#")) {
                timecardGrossDto.setTk2Value(venueInterfaceTimecardDto.getCostCode());
            }
        } else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
            timecardGrossDto.setTk2Value(venueInterfaceTimecardDto.getCostCode());
        }

        tkName = trakingKeysDto.getTk3Name();
        if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
            if (tkName.matches("WORK-DIV")) {
                timecardGrossDto.setTk3Value(venueInterfaceTimecardDto.getWorkDivision());
            } else if (tkName.matches("WORK-DEPT")) {
                timecardGrossDto.setTk3Value(venueInterfaceTimecardDto.getWorkDepartment());
            } else if (tkName.matches("JOB-GL")) {
                timecardGrossDto.setTk3Value(venueInterfaceTimecardDto.getJobGl());
            } else if (tkName.matches("PROJ-GL")) {
                timecardGrossDto.setTk3Value(venueInterfaceTimecardDto.getProjectGl());
            } else if (tkName.matches("COSTCODE")) {
                timecardGrossDto.setTk3Value(venueInterfaceTimecardDto.getCostCode());
            } else if (tkName.matches("AICP#")) {
                timecardGrossDto.setTk3Value(venueInterfaceTimecardDto.getCostCode());
            }
        } else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
            timecardGrossDto.setTk3Value(venueInterfaceTimecardDto.getCostCode());
        }

        tkName = trakingKeysDto.getTk4Name();
        if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
            if (tkName.matches("WORK-DIV")) {
                timecardGrossDto.setTk4Value(venueInterfaceTimecardDto.getWorkDivision());
            } else if (tkName.matches("WORK-DEPT")) {
                timecardGrossDto.setTk4Value(venueInterfaceTimecardDto.getWorkDepartment());
            } else if (tkName.matches("JOB-GL")) {
                timecardGrossDto.setTk4Value(venueInterfaceTimecardDto.getJobGl());
            } else if (tkName.matches("PROJ-GL")) {
                timecardGrossDto.setTk4Value(venueInterfaceTimecardDto.getProjectGl());
            } else if (tkName.matches("COSTCODE")) {
                timecardGrossDto.setTk4Value(venueInterfaceTimecardDto.getCostCode());
            } else if (tkName.matches("AICP#")) {
                timecardGrossDto.setTk4Value(venueInterfaceTimecardDto.getCostCode());
            }
        } else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
            timecardGrossDto.setTk4Value(venueInterfaceTimecardDto.getCostCode());
        }

        tkName = trakingKeysDto.getTk5Name();
        if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
            if (tkName.matches("WORK-DIV")) {
                timecardGrossDto.setTk5Value(venueInterfaceTimecardDto.getWorkDivision());
            } else if (tkName.matches("WORK-DEPT")) {
                timecardGrossDto.setTk5Value(venueInterfaceTimecardDto.getWorkDepartment());
            } else if (tkName.matches("JOB-GL")) {
                timecardGrossDto.setTk5Value(venueInterfaceTimecardDto.getJobGl());
            } else if (tkName.matches("PROJ-GL")) {
                timecardGrossDto.setTk5Value(venueInterfaceTimecardDto.getProjectGl());
            } else if (tkName.matches("COSTCODE")) {
                timecardGrossDto.setTk5Value(venueInterfaceTimecardDto.getCostCode());
            } else if (tkName.matches("AICP#")) {
                timecardGrossDto.setTk5Value(venueInterfaceTimecardDto.getCostCode());
            }
        } else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
            timecardGrossDto.setTk5Value(venueInterfaceTimecardDto.getCostCode());
        }

        tkName = trakingKeysDto.getTk6Name();
        if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
            if (tkName.matches("WORK-DIV")) {
                timecardGrossDto.setTk6Value(venueInterfaceTimecardDto.getWorkDivision());
            } else if (tkName.matches("WORK-DEPT")) {
                timecardGrossDto.setTk6Value(venueInterfaceTimecardDto.getWorkDepartment());
            } else if (tkName.matches("JOB-GL")) {
                timecardGrossDto.setTk6Value(venueInterfaceTimecardDto.getJobGl());
            } else if (tkName.matches("PROJ-GL")) {
                timecardGrossDto.setTk6Value(venueInterfaceTimecardDto.getProjectGl());
            } else if (tkName.matches("COSTCODE")) {
                timecardGrossDto.setTk6Value(venueInterfaceTimecardDto.getCostCode());
            } else if (tkName.matches("AICP#")) {
                timecardGrossDto.setTk6Value(venueInterfaceTimecardDto.getCostCode());
            }
        } else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
            timecardGrossDto.setTk6Value(venueInterfaceTimecardDto.getCostCode());
        }

        tkName = trakingKeysDto.getTk7Name();
        if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
            if (tkName.matches("WORK-DIV")) {
                timecardGrossDto.setTk7Value(venueInterfaceTimecardDto.getWorkDivision());
            } else if (tkName.matches("WORK-DEPT")) {
                timecardGrossDto.setTk7Value(venueInterfaceTimecardDto.getWorkDepartment());
            } else if (tkName.matches("JOB-GL")) {
                timecardGrossDto.setTk7Value(venueInterfaceTimecardDto.getJobGl());
            } else if (tkName.matches("PROJ-GL")) {
                timecardGrossDto.setTk7Value(venueInterfaceTimecardDto.getProjectGl());
            } else if (tkName.matches("COSTCODE")) {
                timecardGrossDto.setTk7Value(venueInterfaceTimecardDto.getCostCode());
            } else if (tkName.matches("AICP#")) {
                timecardGrossDto.setTk7Value(venueInterfaceTimecardDto.getCostCode());
            }
        } else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
            timecardGrossDto.setTk7Value(venueInterfaceTimecardDto.getCostCode());
        }

        tkName = trakingKeysDto.getTk8Name();
        if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
            if (tkName.matches("WORK-DIV")) {
                timecardGrossDto.setTk8Value(venueInterfaceTimecardDto.getWorkDivision());
            } else if (tkName.matches("WORK-DEPT")) {
                timecardGrossDto.setTk8Value(venueInterfaceTimecardDto.getWorkDepartment());
            } else if (tkName.matches("JOB-GL")) {
                timecardGrossDto.setTk8Value(venueInterfaceTimecardDto.getJobGl());
            } else if (tkName.matches("PROJ-GL")) {
                timecardGrossDto.setTk8Value(venueInterfaceTimecardDto.getProjectGl());
            } else if (tkName.matches("COSTCODE")) {
                timecardGrossDto.setTk8Value(venueInterfaceTimecardDto.getCostCode());
            } else if (tkName.matches("AICP#")) {
                timecardGrossDto.setTk8Value(venueInterfaceTimecardDto.getCostCode());
            }
        } else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
            timecardGrossDto.setTk8Value(venueInterfaceTimecardDto.getCostCode());
        }

        tkName = trakingKeysDto.getTk9Name();
        if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
            if (tkName.matches("WORK-DIV")) {
                timecardGrossDto.setTk9Value(venueInterfaceTimecardDto.getWorkDivision());
            } else if (tkName.matches("WORK-DEPT")) {
                timecardGrossDto.setTk9Value(venueInterfaceTimecardDto.getWorkDepartment());
            } else if (tkName.matches("JOB-GL")) {
                timecardGrossDto.setTk9Value(venueInterfaceTimecardDto.getJobGl());
            } else if (tkName.matches("PROJ-GL")) {
                timecardGrossDto.setTk9Value(venueInterfaceTimecardDto.getProjectGl());
            } else if (tkName.matches("COSTCODE")) {
                timecardGrossDto.setTk9Value(venueInterfaceTimecardDto.getCostCode());
            } else if (tkName.matches("AICP#")) {
                timecardGrossDto.setTk9Value(venueInterfaceTimecardDto.getCostCode());
            }
        } else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
            timecardGrossDto.setTk9Value(venueInterfaceTimecardDto.getCostCode());
        }

        tkName = trakingKeysDto.getTk10Name();
        if (StringUtils.isNotBlank(tkName) && pattern.matcher(tkName).matches()) {
            if (tkName.matches("WORK-DIV")) {
                timecardGrossDto.setTk10Value(venueInterfaceTimecardDto.getWorkDivision());
            } else if (tkName.matches("WORK-DEPT")) {
                timecardGrossDto.setTk10Value(venueInterfaceTimecardDto.getWorkDepartment());
            } else if (tkName.matches("JOB-GL")) {
                timecardGrossDto.setTk10Value(venueInterfaceTimecardDto.getJobGl());
            } else if (tkName.matches("PROJ-GL")) {
                timecardGrossDto.setTk10Value(venueInterfaceTimecardDto.getProjectGl());
            } else if (tkName.matches("COSTCODE")) {
                timecardGrossDto.setTk10Value(venueInterfaceTimecardDto.getCostCode());
            } else if (tkName.matches("AICP#")) {
                timecardGrossDto.setTk10Value(venueInterfaceTimecardDto.getCostCode());
            }
        } else if (StringUtils.isNotBlank(tkName) && venueInterfaceTimecardDto.getCostCode() != null) {
            timecardGrossDto.setTk10Value(venueInterfaceTimecardDto.getCostCode());
        }

        return timecardGrossDto;
    }

    private static String returnEarliestDate(List<VenueInterfaceTimecardDto> timecards) {
        String earliestDate = null;
        for (VenueInterfaceTimecardDto timecard : timecards) {
            if (earliestDate == null) {
                earliestDate = timecard.getWorkStartDate();
                continue;
            }
            int comp = earliestDate.compareTo(timecard.getWorkStartDate());
            if (comp == 1) {
                earliestDate = timecard.getWorkStartDate();
            }
        }
        return earliestDate;
    }

    @Override
    public void updateTimecardStatus (List<Long> timecardIds, VenueInterfaceStatusEnum status, String message, Integer updateUser) throws Exception{
        venueInterfaceTimecardDao.updateTimecardStatus(timecardIds, VenueInterfaceStatusEnum.ERRORED, message, updateUser);
    }
}
