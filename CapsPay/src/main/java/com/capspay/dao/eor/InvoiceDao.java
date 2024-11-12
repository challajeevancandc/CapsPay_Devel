package com.capspay.dao.eor;

import java.util.Date;
import java.util.List;

import com.capspay.dto.client.CodClientEmailDto;
import com.capspay.dto.eor.BatchAuditEntryDto;
import com.capspay.dto.eor.FundsReceiveDto;
import com.capspay.dto.eor.InvoiceGroupDataDto;
import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.AutoInvoiceReportDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.dto.projects.ClientCoordinatorEmailDto;
import com.capspay.dto.setup.InvoiceDataVO;
import com.capspay.model.gtn.Invoice;
import com.capspay.model.gtn.InvoiceGroup;

public interface InvoiceDao {

	public List<PreInvoiceAuditDto> getInvoiceList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer showAutoMode, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, Integer isFMSRequest);

	public Integer unFinalizeInvoice(String executiveInvoiceGrp, String nonExecutiveInvoiceGrp, Integer userId);

	public Integer updateInvoiceGroupOnHold(String invoiceGroups, Integer isOnHold);

	public InvoiceGroupDto getInvoiceGroupById(Long invoiceGroupId);

	public List<Integer> getReportGroupByInvoiceGroupId(Long invoiceGroupId );

	public int updateInvoiceGroup(String invoiceGroupIds, Date date, Integer userId) throws Exception;

	public int updateInvoiceGroupPayDate(long invoiceGroupId, String payDate, long userId);

	public PostGtnDto runPostGtnByInvoiceGroupId(PostGtnDto postGtnDto);

	public void detachInvoiceGroup(InvoiceGroup invoiceGroup);
	
	public Integer updateAchDebit(Long invoiceGroupId, int status);
	
	public Integer achDebitApprove(Long invoiceGroupId, Integer updateUser);
	
	public PostGtnDto remapFringes(Long invoiceGroupId, Integer updateUser);
	
	public Integer checkSentToGLOrNot(Long invoiceGroupId);

	public String checkACHDebitToConfirmOrNot(String invoiceGroups);

	public List<String> getInvoiceGroupByInvoiceNumber(String invoiceGroups) throws Exception;
	
	public Integer checkInvoiceGroupLocked(String checkInvoiceGrpLocked);

	Integer updateInvoiceGroupForFMS(Long invoiceGroup, String fileReferenceId, String batchEntryAuditFileId, String costCodeAuditFileId);

	public String getFileRefIdByInvoiceGroupID(Integer invoiceGroupId);

	public List<ClientCoordinatorEmailDto> getClientCoOrdinatorEmailsByInvoiceGroupId(Long invoiceGroupId);

	Long getInvoiceGroupIdByInvoiceNum(Long invoiceNumber);

	public void updateFileRefIdByInvoiceGroupID(String selectedId);
	
	public boolean getBatchLiveChecksOnlyStatus(Long batchId);

	boolean checkBatchesWithLiveChecksEnable(String batchIds);
	
	public String getFileRefIdByInvoiceGroupIds(String invoiceGroupIds);

	int updateInvoiceReportName(Long id, String reportName, String type, String batchEntryRptName, String clientBatchEntryRptName, String updatedBy);

	public String getReportNameByInvoiceGrpId(Long invoiceGroupId, String type);

	public Integer updatePreInvoiceUploadRefId(Long invoiceGroupId, String refId, String versionId);

	public Integer updateClientBEAUploadRefId(Long invoiceGroupId, String refId, String versionId);

	Integer updateInvoiceGroupForUploadInvoice(Long invoiceGroup, String fileReferenceId, String versionId);
	
	public String getPreInvoiceFileRefIdByInvoiceGroupID(Long invoiceGroupId, String type);
	
	public Integer updatePreInvoiceUploadVersionId(Long invoiceGroupId,  String versionId, String type);
	
	List<InvoiceDataVO> getInvoiceDataByInvoiceNumber(String invoiceGroups) throws Exception;

	public List<FundsReceiveDto> getInvoiceAmounts(List<Long> achInvoiceList);

	public void updateFundsReceivedInvoices(List<Long> achMatchedInvoiceList);

	public List<FundsReceiveDto> processFundsReceiveInvoiceList(Date date, Long scheduleUser);

	public List<String> getInvoiceGroupsStatus(String invoiceGroupIds);
	public int updateInvoiceGroup(String invoiceGroupIds, Date checkPrintDate, String approvalStatus, Integer userId, Boolean isAutoMode) throws Exception;

	public String checkInvoiceGroupPreGtnErrorMessage(Long invoiceGroupId, Integer eorId);

	public void updateStudioPlusInvoiceUploadRefId(Long invoiceGroupId, String fileReferenceId);

	public void updateStudioPlusClientBEAUploadRefId(Long invoiceGroupId, String fileReferenceId);
	
	public BatchDto getTcRptParams(Long invoiceGroupId);

	List<AutoInvoiceReportDto> getInvoiceReportDto();
	
	public Integer updateAutoInvoiceReportSent(Integer invoiceGroupId, Integer status);
	
	List <CodClientEmailDto> getCodClientEmailDetails();
	
	void updateFrFirstFollowUp(Long invoiceGroupId);
	
	void updateFrFollowUp(Long invoiceGroupId);
	
	void updateFmsFlagForInterruptedInvoice();

	public List<PreInvoiceAuditDto> getInvoicePacketUploadDetails(Integer limit);

	public void saveApproved (InvoiceGroup invoiceGroup);
	public List<InvoiceGroupDataDto> getInvoicegroupForWiredDeductions(String invoiceGroups);
}