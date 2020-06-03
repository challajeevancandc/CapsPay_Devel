package com.capspay.queue.rabbit;


import java.util.Date;

import org.springframework.amqp.core.Message;
import org.springframework.amqp.core.MessageListener;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;


@Component
public class GtnMessageListener implements MessageListener {
	//ChannelAwareMessageListener  {

	@Autowired
	ConsumeTypeService consumeTypeService;

	@Override
	public void onMessage(Message message) {
		System.out.println("Start : " + new Date().toLocaleString());
		String str = new String(message.getBody());
		System.out.println(message.getMessageProperties().getHeaders().get("test") + "  Got message: " + str);
		 //channel.basicAck(message.getMessageProperties().getDeliveryTag(), false);
		 //channel.basicConsume("gtnQueue", false, consumer);
		String type = message.getMessageProperties().getHeaders().get("type")+"" ;
    	try {
			consumeTypeService.processConsumerByType(type, str);
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		System.out.println("End  " + new Date().toLocaleString());
	}
	
	
	
	

}
