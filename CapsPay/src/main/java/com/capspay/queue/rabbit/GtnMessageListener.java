package com.capspay.queue.rabbit;


import java.util.Date;
import java.util.UUID;

import org.springframework.amqp.core.Message;
import org.springframework.amqp.core.MessageListener;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.capspay.dao.system.QueueLogDao;
import com.capspay.dto.eor.QueueLogVO;


@Component
public class GtnMessageListener implements MessageListener {
	//ChannelAwareMessageListener  {

	@Autowired
	ConsumeTypeService consumeTypeService;
	
	@Autowired
	QueueLogDao queueLogDao;

	@Override
	public void onMessage(Message message) {
		System.out.println("Start GtnMessageListener : " + new Date().toLocaleString());
		String str = new String(message.getBody());
		String messageId = message.getMessageProperties().getHeaders().get("messageId")+"";
		System.out.println("  Got message: " + str);
		 //channel.basicAck(message.getMessageProperties().getDeliveryTag(), false);
		 //channel.basicConsume("gtnQueue", false, consumer);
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
		System.out.println("End  " + new Date().toLocaleString());
	}
	
	
	
	

}
