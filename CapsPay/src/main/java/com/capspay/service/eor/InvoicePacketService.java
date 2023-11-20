package com.capspay.service.eor;

import java.util.Map;

import com.capspay.dto.eor.BatchAuditEntryDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSDataVO;
import com.jcraft.jsch.ChannelSftp;

/**
 * 
 * @author vyella
 * This service is used to process invoice packet data to FMS
 *
 */
public interface InvoicePacketService {
	
	public Map<String, FMSDataVO> processInvoicePacket(PreInvoiceAuditDto preInvoiceAuditDto, AuthResponse authResponse, Map<String, FMSDataVO> map) throws Exception;


	public	Map<String, FMSDataVO> processBatchEntryAudit(BatchAuditEntryDto batchAuditEntryDto, AuthResponse authResponse,
			Map<String, FMSDataVO> responseMap) throws Exception;

}
