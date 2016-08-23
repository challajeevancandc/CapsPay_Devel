package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.GtnCheckPrintingDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.model.gtn.InvoiceGroup;

public interface InvoiceDao {

	public List<PreInvoiceAuditDto> getInvoiceList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit);

	public Integer unFinalizeInvoice(String executiveInvoiceGrp, String nonExecutiveInvoiceGrp, Integer userId);

	public Integer updateInvoiceGroupOnHold(String invoiceGroups, Integer isOnHold);

	public Integer getInvoiceListCount(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit);

	public InvoiceGroupDto getInvoiceGroupById(Long invoiceGroupId);

	public Integer getReportGroupByProjectId(Integer projectId);

	public InvoiceGroup updateInvoiceGroup(InvoiceGroup invoiceGroup) throws Exception;

	public int updateInvoiceGroupPayDate(long invoiceGroupId, String payDate, long userId);

	public PostGtnDto runPostGtnByInvoiceGroupId(PostGtnDto postGtnDto);

	public void detachInvoiceGroup(InvoiceGroup invoiceGroup);

	void updateInvoiceGroupsForCheck(List<GtnCheckPrintingDto> checkPrintingDtos) throws Exception;
	
}