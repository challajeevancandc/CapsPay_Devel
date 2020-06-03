package com.capspay.queue.rabbit;


import java.util.Date;

import org.springframework.amqp.core.Message;
import org.springframework.amqp.core.MessageListener;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;


@Component
public class InvoiceMessageListener implements MessageListener  {

	@Autowired
	ConsumeTypeService consumeTypeService;

	@Override
	public void onMessage(Message message) {
		System.out.println("Start : " + new Date().toLocaleString());
		String type = message.getMessageProperties().getHeaders().get("type")+"" ;
		String str = new String(message.getBody());
		try {
			consumeTypeService.processConsumerByType(type, str);
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		System.out.println(message.getMessageProperties().getHeaders().get("test") + "  Got message: " + str);
		System.out.println("End  " + new Date().toLocaleString());
	}

}
