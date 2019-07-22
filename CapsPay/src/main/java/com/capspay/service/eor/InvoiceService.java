package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.UnfinalizeInvoiceDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.model.gtn.InvoiceGroup;

public interface InvoiceService {
	
	public List<PreInvoiceAuditDto> getInvoiceList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit) throws Exception;
	
	public Integer unFinalizeInvoice(List<UnfinalizeInvoiceDto> unfinalizeInvoiceList, boolean isAdmin) throws Exception;
	
	public Integer updateInvoiceGroupOnHold(String invoiceGroups, Integer isOnHold) throws Exception;
	
	public Integer updateAchDebit(Long invoiceGroupId);
	
	public Integer achDebitApprove(Long invoiceGroupId, Integer updateUser);
	
	public PostGtnDto remapFringes(Long invoiceGroupId, Integer updateUser) throws Exception;
	
	public String checkACHDebitToConfirmOrNot(String invoiceGroups) throws Exception;

	public void updateInvoiceGroup(InvoiceGroup invoice)throws Exception;

	public InvoiceGroup getInvoiceGroupByInvoiceGroupID(Long invoiceGroupId) throws Exception;
}
