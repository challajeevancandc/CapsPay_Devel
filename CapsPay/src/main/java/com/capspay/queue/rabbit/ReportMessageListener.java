package com.capspay.queue.rabbit;


import org.springframework.amqp.core.Message;
import org.springframework.amqp.core.MessageListener;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.capspay.dao.system.QueueLogDao;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.QueueLogVO;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ApplicationConstants;
import com.fasterxml.jackson.databind.ObjectMapper;


@Component
public class ReportMessageListener implements MessageListener {

	@Autowired
	ConsumeTypeService consumeTypeService;

	@Autowired
	PreInvoiceAuditService preInvoiceAuditService;

	@Autowired
	QueueLogDao queueLogDao;
	
	@Override
	public void onMessage(Message message) throws NullPointerException{
		String str = new String(message.getBody());
		System.out.println(message.getMessageProperties().getHeaders().get("test") + "Got message to RabbitMQMessageListener1 : " + str);
		String messageId = message.getMessageProperties().getHeaders().get("messageId")+"";
		String type = message.getMessageProperties().getHeaders().get("type")+"" ;
    	try {
			consumeTypeService.processConsumerByType(type, str);
			QueueLogVO vo = new QueueLogVO();
			vo.setMessage("");
			vo.setQueueName("gtnQueue");
			vo.setStatus("COMPLETED");
			vo.setUniqueId(messageId);
			queueLogDao.saveQueueLog(vo);
		} catch (Exception e) {
			QueueLogVO vo = new QueueLogVO();
			vo.setMessage("");
			vo.setQueueName("gtnQueue");
			vo.setStatus("FAILED");
			vo.setUniqueId(messageId);
			queueLogDao.saveQueueLog(vo);
		}
	}

}
