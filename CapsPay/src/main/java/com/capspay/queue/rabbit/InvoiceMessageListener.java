package com.capspay.queue.rabbit;


import java.util.Date;

import org.springframework.amqp.core.Message;
import org.springframework.amqp.core.MessageListener;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.capspay.dao.system.QueueLogDao;
import com.capspay.dto.eor.QueueLogVO;


@Component
public class InvoiceMessageListener implements MessageListener  {

	@Autowired
	ConsumeTypeService consumeTypeService;

	@Autowired
	QueueLogDao queueLogDao;
	
	@Override
	public void onMessage(Message message) {
		System.out.println("Start InvoiceMessageListener : " + new Date().toLocaleString());
		String type = message.getMessageProperties().getHeaders().get("type")+"" ;
		String messageId = message.getMessageProperties().getHeaders().get("messageId")+"";
		String str = new String(message.getBody());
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
		System.out.println(message.getMessageProperties().getHeaders().get("test") + "  Got message: " + str);
		System.out.println("End  " + new Date().toLocaleString());
	}

}
