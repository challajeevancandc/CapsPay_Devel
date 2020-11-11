package com.capspay.service.eor;

import java.util.Map;

import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSDataVO;

/**
 * 
 * @author ktonduru
 * This service is used to process Client BEA packet data to FMS
 *
 */
public interface ClientBEAPacketService {
	
	public Map<String, FMSDataVO> processClientBEAPacket(PreInvoiceAuditDto preInvoiceAuditDto, AuthResponse authResponse, Map<String, FMSDataVO> map)throws Exception;

}
