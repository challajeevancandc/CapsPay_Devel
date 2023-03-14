package com.capspay.service.eor;
import java.util.Map;

import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSDataVO;
import com.jcraft.jsch.ChannelSftp;

public interface InvoiceUploadReportService {
	public Map<String, FMSDataVO> processInvoicePacket(PreInvoiceAuditDto preInvoiceAuditDto,
			AuthResponse authResponse, Map<String, FMSDataVO> responseMap) throws Exception;
	
}
