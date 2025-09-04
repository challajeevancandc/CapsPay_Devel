package com.capspay.service.eor.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.WorkListDao;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.eor.BatchCoverSheetDto;
import com.capspay.dto.eor.WorkListDto;
import com.capspay.dto.eor.WorkListHistoryDto;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.WorkListService;

@Service(value = "workListService")
@Transactional
public class WorkListServiceImpl extends ConcurrencyControllServiceUtility implements WorkListService {

    private static final Logger logger = LoggerFactory.getLogger(WorkListServiceImpl.class);

    @Autowired
    WorkListDao workListDao;
    
    @Override
	public List<WorkListDto> getWorkListDetails(Integer eorId, Integer clientId, Integer projectId, Long batchId, Integer clientTypeId, Integer projectTypeId, Integer officeId, Integer coordinatorUserId, String batchStatus,
												String fromDueDate, String toDueDate, Integer updatedBy, Integer clientParentId, String checkPrintDate,Integer isToIncludeAdditional) throws Exception {
		logger.info("WorkListServiceImpl -> getWorkList");
		List<WorkListDto> workListDto = new ArrayList<WorkListDto>();
		try {
			if (batchStatus != null && batchStatus.isEmpty()) {
				batchStatus = null;
			} else if (batchStatus != null && !batchStatus.isEmpty() && batchStatus.contains("All")) {
				batchStatus = "All";
			}else if (batchStatus != null && !batchStatus.isEmpty() && "SubmittedETC".equalsIgnoreCase(batchStatus) ) {
				batchStatus="SubmittedETC";
			}
			if (fromDueDate != null && fromDueDate.isEmpty()) {
				fromDueDate = null;
			}
			if (toDueDate != null && toDueDate.isEmpty()) {
				toDueDate = null;
			}
			if (officeId != null && officeId == 0) {
				officeId = null;
			}
			workListDto = this.workListDao.getWorkListDetails(eorId, clientId, projectId, batchId, clientTypeId, projectTypeId, officeId, coordinatorUserId, batchStatus, fromDueDate, toDueDate, updatedBy, clientParentId, checkPrintDate,isToIncludeAdditional);
			List<WorkListDto> sortWorkListDto = new ArrayList<WorkListDto>();
			for(int i = 0; i < workListDto.size(); i++) {
				if (workListDto.get(i).getDetailType().equals("01-details") || workListDto.get(i).getDetailType().equals("03-Totals")) {
					sortWorkListDto.add(workListDto.get(i));
				}
			}
			for(int i = 0; i < sortWorkListDto.size(); i++) {
				List<WorkListHistoryDto> workListHistoryDto = new ArrayList<WorkListHistoryDto>();
				for (int j=0; j < workListDto.size(); j++) {
					if (workListDto.get(j).getDetailType().equals("02-History") && sortWorkListDto.get(i).getBatchId().equals(workListDto.get(j).getBatchId())) {
						WorkListHistoryDto historyData = new WorkListHistoryDto();
						BeanUtils.copyProperties(workListDto.get(j), historyData);
						workListHistoryDto.add(historyData);
					}
				}
				sortWorkListDto.get(i).setWorkListHistoryDto(workListHistoryDto);
			}
			return sortWorkListDto;
		} catch (Exception e) {
			throw e;
		}
	}
    
    @Override
	public List<WorkListDto> updateWorkListDetailsInBatch(List<WorkListDto> workListDto) throws Exception {
		logger.info("WorkListServiceImpl -> updateWorkListDetailsInBatch");
		try {
			for(WorkListDto wl : workListDto) {
				if (wl.getIsMasterfiled() == 0 && wl.getIsMasterfiledModified() == 0) {
					wl.setMasterfiledUpdatedBy(null);
				}
				if (wl.getIsKeyed() == 0 && wl.getIsKeyedModified() == 0) {
					wl.setKeyedUpdatedBy(null);
				}
				if (wl.getIsAuditSent() == 0) {
					wl.setAuditSent(null);
					wl.setAuditSentTime(null);
				}
				if (wl.getIsFollowedUp() == 0) {
					wl.setFollowedUp(null);
				}
				if (wl.getIsQCQA() == 0 && wl.getIsQCQAModified() == 0) {
					wl.setQcqaUpdatedBy(null);
				}
				if (wl.getIsClientApproved() == 0) {
					wl.setClientApprovedOn(null);
				}
				this.workListDao.updateWorkListDetailsInBatch(wl);
			}
			return workListDto;
		} catch (Exception e) {
			throw e;
		}
	}
    
    @Override
    public List<ProjectHeaderComboDto> getProjectComboListByClientId(final Integer clientId) throws Exception {
		logger.info("WorkListServiceImpl -> getProjectComboListByClientId");
		try {
			List<ProjectHeaderComboDto> projectHeaderComboDto = workListDao.getProjectComboListByClientId(clientId);
			return projectHeaderComboDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setWorkListDao(WorkListDao workListDao) {
		this.workListDao = workListDao;
	}

	@Override
	public List<BatchCoverSheetDto> getBatchCoverSheetDataByBatchId(Integer batchId, Integer updatedBy) throws Exception {
		logger.info("WorkListServiceImpl -> getBatchCoverSheetDataByBatchId");
		return workListDao.getBatchCoverSheetDataByBatchId(batchId, updatedBy);
	}
	
	@Override
	public BatchCoverSheetDto updateBatchCoverSheet(BatchCoverSheetDto coverSheetDto) throws Exception {
		logger.info("WorkListServiceImpl -> updateBatchCoverSheet");
		try {
			if(coverSheetDto.getDuplicateCheck().isEmpty()) {
				coverSheetDto.setDuplicateCheck(null);
			}
			if(coverSheetDto.getCoverSheetNotes().isEmpty()) {
				coverSheetDto.setCoverSheetNotes(null);
			}			 
			this.workListDao.updateBatchCoverSheet(coverSheetDto);
			return coverSheetDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@Override
	public String isPayrollCoordinator(Integer securityUserId) {
		logger.info("WorkListServiceImpl -> isPayrollCoordinator securityUserId: " + securityUserId );
		return workListDao.isPayrollCoordinator(securityUserId);
	}
}