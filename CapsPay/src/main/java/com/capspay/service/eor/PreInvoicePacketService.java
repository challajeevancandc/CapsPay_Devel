package com.capspay.service.eor;

import java.util.Map;

import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSDataVO;
import com.capspay.quartz.schedule.vo.StudioPlusFileUploadVO;

/**
 * 
 * @author ktonduru
 * This service is used to process Pre-Invoice packet data to FMS
 *
 */
public interface PreInvoicePacketService {

	Map<String, FMSDataVO> processInvoicePacket(PreInvoiceAuditDto preInvoiceAuditDto, AuthResponse authResponse,
			Map<String, FMSDataVO> responseMap, StudioPlusFileUploadVO uploadVO) throws Exception;

}
