package com.capspay.service.eor;

import java.util.Date;
import java.util.List;

import com.capspay.dto.batch.InvoiceUploadRequestDto;
import com.capspay.dto.batch.InvoiceUploadResponseDto;
import com.capspay.dto.batch.PreInvoiceAuditUploadRequestDto;
import com.capspay.dto.batch.PreInvoiceAuditUploadResponseDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.UnfinalizeInvoiceDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.dto.setup.InvoiceDataVO;

public interface InvoiceService {
	
	public List<PreInvoiceAuditDto> getInvoiceList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer showAutoMode, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, Integer isFMSrequest) throws Exception;
	
	public Integer unFinalizeInvoice(List<UnfinalizeInvoiceDto> unfinalizeInvoiceList, boolean isAdmin) throws Exception;
	
	public Integer updateInvoiceGroupOnHold(String invoiceGroups, Integer isOnHold) throws Exception;
	
	public Integer updateAchDebit(Long invoiceGroupId, int status);
	
	public Integer achDebitApprove(Long invoiceGroupId, Integer updateUser);
	
	public PostGtnDto remapFringes(Long invoiceGroupId, Integer updateUser) throws Exception;
	
	public String checkACHDebitToConfirmOrNot(String invoiceGroups) throws Exception;

	public void updateInvoiceGroup(String invoiceGroupIds , Date date, Integer userId)throws Exception;

	public List<String> getInvoiceGroupByInvoiceGroupID(String invoiceGroups) throws Exception;

	String getFileRefIdByInvoiceGroupID(Integer invoiceGroupId) throws Exception;

	public Integer sendFundRecMail(Long invoiceGroupId);

	public void updateFileRefIdByInvoiceGroupID(String selectedId);

	public String getFileRefIdByInvoiceGroupIds(String invoiceGroupIds);

	public void updateInvoiceGroup(List<PreInvoiceAuditDto> invoiceGroups)throws Exception;

	public String sendInvoiceToQueue(long invoiceGroupId, Integer eorId, Integer isFinalized, Integer updateUser) throws Exception;

	public String checkInvoiceGroupPreGtnErrorMessage(Long invoiceGroupId, Integer eorId) throws Exception;

	public void saveInvoiceMessage(Long invoiceGroupId, int updateUser, String messageType, String result) throws Exception;

	public void saveApproved(List<String> invoiceGroupIds,Integer updateUser)throws Exception;

	InvoiceUploadResponseDto uploadInvoiceDocument(InvoiceUploadRequestDto invoiceUploadRequestDto) throws Exception;
}
